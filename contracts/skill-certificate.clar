;; Skill Certification NFT Contract
;; A decentralized system for vocational institutions to issue verifiable skill credentials

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-not-found (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-owner (err u104))
(define-constant err-certificate-revoked (err u105))
(define-constant err-invalid-parameters (err u106))
(define-constant err-institution-not-approved (err u107))
(define-constant err-already-approved (err u108))
(define-constant err-self-transfer (err u109))

;; Data Variables
(define-data-var certificate-id-nonce uint u0)
(define-data-var total-institutions uint u0)
(define-data-var total-certificates-issued uint u0)

;; Data Maps

;; Certificate ownership mapping
(define-map certificates
  uint
  {
    owner: principal,
    institution: principal,
    skill-name: (string-ascii 100),
    skill-level: (string-ascii 50),
    issue-date: uint,
    revoked: bool
  }
)

;; Institution registry
(define-map institutions
  principal
  {
    name: (string-ascii 100),
    registration-date: uint,
    approved: bool,
    certificates-issued: uint
  }
)

;; Certificate metadata storage
(define-map certificate-metadata
  uint
  {
    description: (string-ascii 200),
    completion-hours: uint,
    assessment-score: uint
  }
)

;; Institution pending approvals
(define-map pending-institutions
  principal
  {
    name: (string-ascii 100),
    application-date: uint
  }
)

;; Student certificate count
(define-map student-certificate-count
  principal
  uint
)

;; Read-only functions

;; Get certificate details by ID
(define-read-only (get-certificate-details (certificate-id uint))
  (ok (map-get? certificates certificate-id))
)

;; Get certificate metadata
(define-read-only (get-certificate-metadata (certificate-id uint))
  (ok (map-get? certificate-metadata certificate-id))
)

;; Get institution information
(define-read-only (get-institution-info (institution principal))
  (ok (map-get? institutions institution))
)

;; Check if institution is approved
(define-read-only (is-institution-approved (institution principal))
  (match (map-get? institutions institution)
    institution-data (ok (get approved institution-data))
    (ok false)
  )
)

;; Get certificate owner
(define-read-only (get-certificate-owner (certificate-id uint))
  (match (map-get? certificates certificate-id)
    certificate (ok (get owner certificate))
    err-not-found
  )
)

;; Check if certificate is revoked
(define-read-only (is-certificate-revoked (certificate-id uint))
  (match (map-get? certificates certificate-id)
    certificate (ok (get revoked certificate))
    err-not-found
  )
)

;; Get total certificates issued
(define-read-only (get-total-certificates)
  (ok (var-get total-certificates-issued))
)

;; Get total registered institutions
(define-read-only (get-total-institutions)
  (ok (var-get total-institutions))
)

;; Get student's certificate count
(define-read-only (get-student-certificate-count (student principal))
  (ok (default-to u0 (map-get? student-certificate-count student)))
)

;; Verify certificate authenticity
(define-read-only (verify-certificate (certificate-id uint))
  (match (map-get? certificates certificate-id)
    certificate
      (ok {
        exists: true,
        owner: (get owner certificate),
        institution: (get institution certificate),
        skill-name: (get skill-name certificate),
        revoked: (get revoked certificate)
      })
    (ok {
      exists: false,
      owner: contract-owner,
      institution: contract-owner,
      skill-name: "",
      revoked: false
    })
  )
)

;; Public functions

;; Register institution for certification authority
(define-public (register-institution (institution-name (string-ascii 100)))
  (let
    (
      (caller tx-sender)
      (current-height stacks-block-height)
    )
    (asserts! (> (len institution-name) u0) err-invalid-parameters)
    (asserts! (is-none (map-get? institutions caller)) err-already-exists)
    (asserts! (is-none (map-get? pending-institutions caller)) err-already-exists)
    
    (map-set pending-institutions
      caller
      {
        name: institution-name,
        application-date: current-height
      }
    )
    (ok true)
  )
)

;; Approve institution (owner only)
(define-public (approve-institution (institution principal))
  (let
    (
      (pending-info (unwrap! (map-get? pending-institutions institution) err-not-found))
      (current-height stacks-block-height)
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-none (map-get? institutions institution)) err-already-approved)
    
    (map-set institutions
      institution
      {
        name: (get name pending-info),
        registration-date: current-height,
        approved: true,
        certificates-issued: u0
      }
    )
    (map-delete pending-institutions institution)
    (var-set total-institutions (+ (var-get total-institutions) u1))
    (ok true)
  )
)

;; Revoke institution approval (owner only)
(define-public (revoke-institution (institution principal))
  (let
    (
      (institution-data (unwrap! (map-get? institutions institution) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (get approved institution-data) err-not-authorized)
    
    (map-set institutions
      institution
      (merge institution-data { approved: false })
    )
    (ok true)
  )
)

;; Mint new skill certificate
(define-public (mint-certificate 
  (recipient principal)
  (skill-name (string-ascii 100))
  (skill-level (string-ascii 50))
  (description (string-ascii 200))
  (completion-hours uint)
  (assessment-score uint)
  )
  (let
    (
      (certificate-id (+ (var-get certificate-id-nonce) u1))
      (institution-data (unwrap! (map-get? institutions tx-sender) err-institution-not-approved))
      (current-height stacks-block-height)
    )
    (asserts! (get approved institution-data) err-not-authorized)
    (asserts! (> (len skill-name) u0) err-invalid-parameters)
    (asserts! (> (len skill-level) u0) err-invalid-parameters)
    (asserts! (<= assessment-score u100) err-invalid-parameters)
    
    (map-set certificates
      certificate-id
      {
        owner: recipient,
        institution: tx-sender,
        skill-name: skill-name,
        skill-level: skill-level,
        issue-date: current-height,
        revoked: false
      }
    )
    
    (map-set certificate-metadata
      certificate-id
      {
        description: description,
        completion-hours: completion-hours,
        assessment-score: assessment-score
      }
    )
    
    (map-set institutions
      tx-sender
      (merge institution-data { certificates-issued: (+ (get certificates-issued institution-data) u1) })
    )
    
    (map-set student-certificate-count
      recipient
      (+ (default-to u0 (map-get? student-certificate-count recipient)) u1)
    )
    
    (var-set certificate-id-nonce certificate-id)
    (var-set total-certificates-issued (+ (var-get total-certificates-issued) u1))
    (ok certificate-id)
  )
)

;; Transfer certificate to another address
(define-public (transfer-certificate (certificate-id uint) (new-owner principal))
  (let
    (
      (certificate (unwrap! (map-get? certificates certificate-id) err-not-found))
      (current-owner (get owner certificate))
    )
    (asserts! (is-eq tx-sender current-owner) err-invalid-owner)
    (asserts! (not (is-eq current-owner new-owner)) err-self-transfer)
    (asserts! (not (get revoked certificate)) err-certificate-revoked)
    
    (map-set certificates
      certificate-id
      (merge certificate { owner: new-owner })
    )
    
    (map-set student-certificate-count
      current-owner
      (- (default-to u0 (map-get? student-certificate-count current-owner)) u1)
    )
    
    (map-set student-certificate-count
      new-owner
      (+ (default-to u0 (map-get? student-certificate-count new-owner)) u1)
    )
    
    (ok true)
  )
)

;; Revoke certificate (institution only)
(define-public (revoke-certificate (certificate-id uint))
  (let
    (
      (certificate (unwrap! (map-get? certificates certificate-id) err-not-found))
      (institution (get institution certificate))
    )
    (asserts! (is-eq tx-sender institution) err-not-authorized)
    (asserts! (not (get revoked certificate)) err-certificate-revoked)
    
    (map-set certificates
      certificate-id
      (merge certificate { revoked: true })
    )
    (ok true)
  )
)

;; Update certificate metadata (institution only)
(define-public (update-certificate-metadata
  (certificate-id uint)
  (description (string-ascii 200))
  (completion-hours uint)
  (assessment-score uint)
  )
  (let
    (
      (certificate (unwrap! (map-get? certificates certificate-id) err-not-found))
      (institution (get institution certificate))
    )
    (asserts! (is-eq tx-sender institution) err-not-authorized)
    (asserts! (<= assessment-score u100) err-invalid-parameters)
    
    (map-set certificate-metadata
      certificate-id
      {
        description: description,
        completion-hours: completion-hours,
        assessment-score: assessment-score
      }
    )
    (ok true)
  )
)

;; title: skill-certificate
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

