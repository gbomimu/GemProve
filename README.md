# GemProve

A Clarity smart contract for minting digital certificates (NFTs) for precious stones, ensuring on-chain, verifiable provenance and certification on the Stacks blockchain.

## Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Technical Specifications](#technical-specifications)
- [Installation](#installation)
- [Usage Examples](#usage-examples)
- [Contract Functions](#contract-functions)
- [Data Structures](#data-structures)
- [Deployment Guide](#deployment-guide)
- [Security Notes](#security-notes)
- [License](#license)

## Overview

GemProve provides a decentralized solution for certifying precious stones through NFTs on the Stacks blockchain. Each certificate captures comprehensive gemological data including the 4Cs (carat, cut, color, clarity), origin information, and maintains a complete provenance history of ownership transfers.

The system implements an authorized certifier model where only approved gemologists or certification bodies can mint new certificates, ensuring the integrity of the certification process.

## Features

- **NFT-Based Certificates**: Each gem certificate is a unique non-fungible token on the Stacks blockchain
- **Comprehensive Gem Metadata**: Stores gem type, carat weight, cut grade, color grade, clarity grade, origin country, and unique identifier
- **Provenance Tracking**: Maintains a history of up to 20 ownership transfers with timestamps and notes
- **Authorized Certifier System**: Only approved certifiers can mint new certificates
- **Certificate Verification**: On-chain verification of certificate authenticity and ownership
- **Transfer with History**: Ownership transfers automatically update the provenance chain
- **Certificate Burning**: Owners can permanently destroy certificates when needed
- **Emergency Pause**: Contract owner can pause operations in case of emergencies

## Technical Specifications

| Specification | Value |
|---------------|-------|
| Contract Version | 1.0.0 |
| Blockchain | Stacks |
| Language | Clarity |
| NFT Standard | SIP-009 Compatible |
| Maximum Provenance History | 20 entries |
| Gem Type Field | 50 characters (ASCII) |
| Grade Fields | 20 characters (ASCII) |
| Origin Country Field | 50 characters (ASCII) |
| Unique Identifier Field | 100 characters (ASCII) |
| Transfer Notes Field | 200 characters (ASCII) |

### Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | ERR_NOT_AUTHORIZED | Caller is not authorized for this operation |
| u101 | ERR_NOT_FOUND | Certificate does not exist |
| u102 | ERR_ALREADY_EXISTS | Certificate already exists |
| u103 | ERR_INVALID_INPUT | Invalid input parameters |
| u104 | ERR_NOT_OWNER | Caller is not the certificate owner |
| u105 | ERR_TRANSFER_FAILED | NFT transfer operation failed |

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- [Node.js](https://nodejs.org/) (v16 or higher) - For running tests
- [Stacks Wallet](https://www.hiro.so/wallet) - For deployment and interaction

### Setup

1. Clone the repository:
```bash
git clone https://github.com/your-username/GemProve.git
cd GemProve
```

2. Navigate to the contract directory:
```bash
cd GemProve_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify the setup:
```bash
clarinet check
```

### Running Tests

Execute the test suite using Vitest:
```bash
npm test
```

Or run tests with Clarinet console:
```bash
clarinet test
```

## Usage Examples

### Using Clarinet Console

Start the Clarinet console for interactive testing:
```bash
clarinet console
```

### Adding an Authorized Certifier

Only the contract owner can add certifiers:
```clarity
(contract-call? .GemProve add-certifier 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Minting a New Certificate

As an authorized certifier:
```clarity
(contract-call? .GemProve mint-certificate
    'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG  ;; recipient
    "Diamond"                                     ;; gem-type
    u150                                          ;; carat-weight (1.50 carats as u150)
    "Excellent"                                   ;; cut-grade
    "D"                                           ;; color-grade
    "VVS1"                                        ;; clarity-grade
    "South Africa"                                ;; origin-country
    "GIA-2024-12345678"                          ;; unique-identifier
)
```

### Transferring a Certificate

As the certificate owner:
```clarity
(contract-call? .GemProve transfer-certificate
    u1                                            ;; certificate-id
    'ST3NBRSFKX28FQ2ZJ1MAKX58HKHSDTV2X34YNDHC4  ;; new-recipient
    "Sold to verified collector"                  ;; transfer-notes
)
```

### Verifying a Certificate

Anyone can verify a certificate:
```clarity
(contract-call? .GemProve verify-certificate u1)
```

### Viewing Certificate Details

```clarity
;; Get metadata
(contract-call? .GemProve get-certificate-metadata u1)

;; Get provenance history
(contract-call? .GemProve get-certificate-provenance u1)

;; Get current owner
(contract-call? .GemProve get-certificate-owner u1)
```

## Contract Functions

### Public Functions

#### `add-certifier`
```clarity
(define-public (add-certifier (certifier principal)) (response bool uint))
```
Adds an authorized certifier who can mint new certificates. Only callable by the contract owner.

#### `remove-certifier`
```clarity
(define-public (remove-certifier (certifier principal)) (response bool uint))
```
Removes an authorized certifier. Only callable by the contract owner.

#### `mint-certificate`
```clarity
(define-public (mint-certificate
    (recipient principal)
    (gem-type (string-ascii 50))
    (carat-weight uint)
    (cut-grade (string-ascii 20))
    (color-grade (string-ascii 20))
    (clarity-grade (string-ascii 20))
    (origin-country (string-ascii 50))
    (unique-identifier (string-ascii 100)))
    (response uint uint))
```
Mints a new gem certificate NFT with the provided metadata. Only callable by the contract owner or authorized certifiers. Returns the new certificate ID.

#### `transfer-certificate`
```clarity
(define-public (transfer-certificate
    (certificate-id uint)
    (recipient principal)
    (notes (string-ascii 200)))
    (response bool uint))
```
Transfers certificate ownership to a new recipient and records the transfer in the provenance history. Only callable by the current certificate owner.

#### `burn-certificate`
```clarity
(define-public (burn-certificate (certificate-id uint)) (response bool uint))
```
Permanently destroys a certificate and removes all associated metadata. Only callable by the certificate owner.

#### `set-contract-paused`
```clarity
(define-public (set-contract-paused (paused bool)) (response bool uint))
```
Enables or disables the emergency pause on the contract. When paused, minting and transfers are blocked. Only callable by the contract owner.

### Read-Only Functions

#### `is-authorized-certifier`
```clarity
(define-read-only (is-authorized-certifier (certifier principal)) bool)
```
Returns `true` if the specified principal is an authorized certifier.

#### `get-certificate-metadata`
```clarity
(define-read-only (get-certificate-metadata (certificate-id uint)) (optional {...}))
```
Returns the complete metadata for a certificate, or `none` if it does not exist.

#### `get-certificate-provenance`
```clarity
(define-read-only (get-certificate-provenance (certificate-id uint)) (optional (list 20 {...})))
```
Returns the provenance history for a certificate, or `none` if it does not exist.

#### `get-certificate-owner`
```clarity
(define-read-only (get-certificate-owner (certificate-id uint)) (optional principal))
```
Returns the current owner of a certificate, or `none` if it does not exist.

#### `get-last-certificate-id`
```clarity
(define-read-only (get-last-certificate-id) uint)
```
Returns the ID of the most recently minted certificate.

#### `is-contract-paused`
```clarity
(define-read-only (is-contract-paused) bool)
```
Returns `true` if the contract is currently paused.

#### `verify-certificate`
```clarity
(define-read-only (verify-certificate (certificate-id uint)) (response {...} uint))
```
Verifies that a certificate exists and returns its validity status, owner, and metadata.

#### `get-contract-owner`
```clarity
(define-read-only (get-contract-owner) principal)
```
Returns the principal address of the contract owner.

## Data Structures

### Gem Metadata
```clarity
{
    gem-type: (string-ascii 50),
    carat-weight: uint,
    cut-grade: (string-ascii 20),
    color-grade: (string-ascii 20),
    clarity-grade: (string-ascii 20),
    origin-country: (string-ascii 50),
    certifier: principal,
    certification-date: uint,
    unique-identifier: (string-ascii 100)
}
```

### Provenance Entry
```clarity
{
    previous-owner: principal,
    transfer-date: uint,
    notes: (string-ascii 200)
}
```

## Deployment Guide

### Testnet Deployment

1. Configure your Stacks testnet wallet in Clarinet.toml or settings:
```toml
[accounts.deployer]
mnemonic = "your-testnet-mnemonic-phrase"
```

2. Deploy to testnet:
```bash
clarinet deployments apply -p deployments/default.testnet-plan.yaml
```

### Mainnet Deployment

1. Ensure you have sufficient STX for deployment fees

2. Configure mainnet deployment settings in `settings/Mainnet.toml`

3. Deploy to mainnet:
```bash
clarinet deployments apply -p deployments/default.mainnet-plan.yaml
```

4. Verify the deployment on the [Stacks Explorer](https://explorer.stacks.co/)

### Post-Deployment Setup

After deployment, the contract owner should:

1. Add authorized certifiers:
```clarity
(contract-call? '<deployed-contract-address>.GemProve add-certifier '<certifier-address>)
```

2. Verify the contract is operational:
```clarity
(contract-call? '<deployed-contract-address>.GemProve is-contract-paused)
```

## Security Notes

### Access Control

- **Contract Owner**: The deploying wallet address becomes the permanent contract owner with administrative privileges
- **Authorized Certifiers**: Only principals explicitly added by the contract owner can mint certificates
- **Certificate Owners**: Only the current NFT holder can transfer or burn their certificate

### Best Practices

1. **Certifier Management**: Carefully vet and verify all certifiers before authorization. Maintain an off-chain registry of approved certifiers.

2. **Unique Identifiers**: Use industry-standard identifiers (e.g., GIA report numbers) to prevent duplicate certifications of the same stone.

3. **Emergency Pause**: Monitor the contract and be prepared to pause operations if suspicious activity is detected.

4. **Private Key Security**: The contract owner private key should be secured using hardware wallets or multi-signature schemes.

5. **Input Validation**: The contract validates carat weight is greater than zero. Off-chain applications should implement additional validation for realistic gem specifications.

### Limitations

- Provenance history is limited to 20 entries per certificate
- Certificate metadata is immutable after minting
- The contract owner cannot be changed after deployment
- String fields are limited to ASCII characters

### Auditing

Before mainnet deployment, consider:
- Professional smart contract audit
- Extensive testnet testing
- Community review of the contract code

## License

This project is licensed under the MIT License. See the LICENSE file for details.

---

For questions or support, please open an issue in the repository.
