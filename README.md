
A blockchain-based credential verification platform enabling vocational institutions to mint non-fungible tokens representing verified skill achievements. Students receive tamper-proof digital certificates that can be independently validated by employers and educational bodies.

## Overview

This smart contract system allows authorized training centers and vocational schools to issue blockchain-backed certificates for completed coursework and demonstrated competencies. Each credential exists as a unique NFT containing metadata about the skill, achievement level, and issuing authority.

## Core Capabilities

- **Institution Registration**: Vocational schools register on-chain to gain certification authority
- **Credential Minting**: Authorized institutions create NFTs representing specific skill achievements
- **Ownership Transfer**: Students can transfer certificates between wallet addresses
- **Verification**: Anyone can validate certificate authenticity and check issuer credentials
- **Metadata Storage**: Each NFT stores detailed information about the skill, completion date, and achievement level
- **Authority Management**: Contract owner can approve or revoke institutional certification rights
- **Certificate Revocation**: Institutions can invalidate certificates if fraud is detected

## Technical Architecture

The contract maintains several key data structures:
- Mapping of NFT IDs to owner addresses
- Registry of approved certification institutions
- Storage of certificate metadata (skill name, level, issue date, institution)
- Counter for total certificates issued
- Revocation status tracking

## Usage Scenarios

**For Institutions**:
1. Register with the platform
2. Await administrative approval
3. Issue certificates to students who complete programs
4. Revoke certificates if necessary

**For Students**:
1. Receive certificate NFT upon program completion
2. Transfer certificate to different wallet if needed
3. Present certificate ID for employer verification

**For Employers**:
1. Query certificate by ID to verify authenticity
2. Check issuing institution credentials
3. Validate certificate has not been revoked

## Contract Functions

- `register-institution`: Apply for certification authority
- `approve-institution`: Admin grants issuing rights
- `mint-certificate`: Create new skill credential NFT
- `transfer-certificate`: Move ownership to different address
- `get-certificate-details`: Retrieve full certificate information
- `revoke-certificate`: Invalidate a previously issued credential
- `check-institution-status`: Verify if an institution is authorized

## Security Features

- Only approved institutions can mint certificates
- Certificate ownership is cryptographically secured
- Revocation prevents use of fraudulent credentials
- Immutable record of issuance and transfers
- Admin controls over institutional approval

## Development

Built with Clarity smart contract language for the Stacks blockchain.

### Setup
```bash
clarinet check
```

### Testing
```bash
clarinet test
```

## License

MIT
