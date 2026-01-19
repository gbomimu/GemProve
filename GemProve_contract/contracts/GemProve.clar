;; title: GemProve
;; version: 1.0.0
;; summary: Digital certification NFTs for precious stones
;; description: Mints digital certificates (NFTs) for precious stones, ensuring on-chain, verifiable provenance and certification.

;; traits
;;

;; token definitions
(define-non-fungible-token gem-certificate uint)

;; constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_NOT_AUTHORIZED (err u100))
(define-constant ERR_NOT_FOUND (err u101))
(define-constant ERR_ALREADY_EXISTS (err u102))
(define-constant ERR_INVALID_INPUT (err u103))
(define-constant ERR_NOT_OWNER (err u104))
(define-constant ERR_TRANSFER_FAILED (err u105))

;; data vars
(define-data-var last-certificate-id uint u0)
(define-data-var contract-paused bool false)

;; data maps
;; Stores gem certificate metadata
(define-map gem-metadata uint {
    gem-type: (string-ascii 50),
    carat-weight: uint,
    cut-grade: (string-ascii 20),
    color-grade: (string-ascii 20),
    clarity-grade: (string-ascii 20),
    origin-country: (string-ascii 50),
    certifier: principal,
    certification-date: uint,
    unique-identifier: (string-ascii 100)
})

;; Stores provenance history for each gem
(define-map gem-provenance uint (list 20 {
    previous-owner: principal,
    transfer-date: uint,
    notes: (string-ascii 200)
}))

;; Authorized certifiers who can mint certificates
(define-map authorized-certifiers principal bool)

;; public functions

;; Add an authorized certifier (only contract owner)
(define-public (add-certifier (certifier principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
        (ok (map-set authorized-certifiers certifier true))
    )
)

;; Remove an authorized certifier (only contract owner)
(define-public (remove-certifier (certifier principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
        (ok (map-delete authorized-certifiers certifier))
    )
)

;; Mint a new gem certificate (only authorized certifiers)
(define-public (mint-certificate
    (recipient principal)
    (gem-type (string-ascii 50))
    (carat-weight uint)
    (cut-grade (string-ascii 20))
    (color-grade (string-ascii 20))
    (clarity-grade (string-ascii 20))
    (origin-country (string-ascii 50))
    (unique-identifier (string-ascii 100)))
    (let
        (
            (new-id (+ (var-get last-certificate-id) u1))
        )
        ;; Check if caller is authorized
        (asserts! (or (is-eq tx-sender CONTRACT_OWNER) (is-authorized-certifier tx-sender)) ERR_NOT_AUTHORIZED)
        ;; Check contract is not paused
        (asserts! (not (var-get contract-paused)) ERR_NOT_AUTHORIZED)
        ;; Validate inputs
        (asserts! (> carat-weight u0) ERR_INVALID_INPUT)
        ;; Mint the NFT
        (try! (nft-mint? gem-certificate new-id recipient))
        ;; Store metadata
        (map-set gem-metadata new-id {
            gem-type: gem-type,
            carat-weight: carat-weight,
            cut-grade: cut-grade,
            color-grade: color-grade,
            clarity-grade: clarity-grade,
            origin-country: origin-country,
            certifier: tx-sender,
            certification-date: stacks-block-height,
            unique-identifier: unique-identifier
        })
        ;; Initialize empty provenance
        (map-set gem-provenance new-id (list))
        ;; Update last certificate id
        (var-set last-certificate-id new-id)
        (ok new-id)
    )
)

;; Transfer a gem certificate with provenance tracking
(define-public (transfer-certificate (certificate-id uint) (recipient principal) (notes (string-ascii 200)))
    (let
        (
            (current-owner (unwrap! (nft-get-owner? gem-certificate certificate-id) ERR_NOT_FOUND))
            (current-provenance (default-to (list) (map-get? gem-provenance certificate-id)))
        )
        ;; Check caller is the owner
        (asserts! (is-eq tx-sender current-owner) ERR_NOT_OWNER)
        ;; Check contract is not paused
        (asserts! (not (var-get contract-paused)) ERR_NOT_AUTHORIZED)
        ;; Transfer the NFT
        (try! (nft-transfer? gem-certificate certificate-id current-owner recipient))
        ;; Update provenance
        (map-set gem-provenance certificate-id
            (unwrap! (as-max-len? (append current-provenance {
                previous-owner: current-owner,
                transfer-date: stacks-block-height,
                notes: notes
            }) u20) ERR_INVALID_INPUT)
        )
        (ok true)
    )
)

;; Burn a certificate (only owner can burn)
(define-public (burn-certificate (certificate-id uint))
    (let
        (
            (current-owner (unwrap! (nft-get-owner? gem-certificate certificate-id) ERR_NOT_FOUND))
        )
        (asserts! (is-eq tx-sender current-owner) ERR_NOT_OWNER)
        (try! (nft-burn? gem-certificate certificate-id current-owner))
        (map-delete gem-metadata certificate-id)
        (map-delete gem-provenance certificate-id)
        (ok true)
    )
)

;; Pause contract (emergency stop - only owner)
(define-public (set-contract-paused (paused bool))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
        (ok (var-set contract-paused paused))
    )
)

;; read only functions

;; Check if a principal is an authorized certifier
(define-read-only (is-authorized-certifier (certifier principal))
    (default-to false (map-get? authorized-certifiers certifier))
)

;; Get certificate metadata
(define-read-only (get-certificate-metadata (certificate-id uint))
    (map-get? gem-metadata certificate-id)
)

;; Get certificate provenance history
(define-read-only (get-certificate-provenance (certificate-id uint))
    (map-get? gem-provenance certificate-id)
)

;; Get current owner of a certificate
(define-read-only (get-certificate-owner (certificate-id uint))
    (nft-get-owner? gem-certificate certificate-id)
)

;; Get the last minted certificate ID
(define-read-only (get-last-certificate-id)
    (var-get last-certificate-id)
)

;; Get contract paused status
(define-read-only (is-contract-paused)
    (var-get contract-paused)
)

;; Verify a certificate exists and get full details
(define-read-only (verify-certificate (certificate-id uint))
    (let
        (
            (metadata (map-get? gem-metadata certificate-id))
            (owner (nft-get-owner? gem-certificate certificate-id))
        )
        (if (and (is-some metadata) (is-some owner))
            (ok {
                valid: true,
                owner: (unwrap-panic owner),
                metadata: (unwrap-panic metadata)
            })
            ERR_NOT_FOUND
        )
    )
)

;; Get contract owner
(define-read-only (get-contract-owner)
    CONTRACT_OWNER
)

;; private functions
;;
