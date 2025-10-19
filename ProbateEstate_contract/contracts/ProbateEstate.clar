;; title: ProbateEstate
;; version: 1.0.0
;; summary: Multi-signature wallet for probate proceedings
;; description: A smart contract that manages estate funds requiring approval from both executor and beneficiaries

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-executor (err u101))
(define-constant err-not-beneficiary (err u102))
(define-constant err-proposal-not-found (err u103))
(define-constant err-already-approved (err u104))
(define-constant err-already-executed (err u105))
(define-constant err-insufficient-approvals (err u106))
(define-constant err-transfer-failed (err u107))
(define-constant err-beneficiary-exists (err u108))
(define-constant err-beneficiary-not-found (err u109))
(define-constant err-invalid-amount (err u110))

;; data vars
;;
(define-data-var executor principal contract-owner)
(define-data-var proposal-nonce uint u0)
(define-data-var estate-balance uint u0)

;; data maps
;;
;; Track beneficiaries and their status
(define-map beneficiaries principal bool)

;; Store withdrawal proposals
(define-map proposals
  uint
  {
    recipient: principal,
    amount: uint,
    description: (string-ascii 256),
    executor-approved: bool,
    beneficiary-approvals: uint,
    executed: bool,
    created-at: uint
  }
)

;; Track which beneficiaries have approved which proposals
(define-map beneficiary-approvals
  { proposal-id: uint, beneficiary: principal }
  bool
)

;; public functions
;;

;; Initialize the contract with executor
(define-public (initialize (new-executor principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set executor new-executor)
    (ok true)
  )
)

;; Add a beneficiary to the estate
(define-public (add-beneficiary (beneficiary principal))
  (begin
    (asserts! (is-eq tx-sender (var-get executor)) err-not-executor)
    (asserts! (is-none (map-get? beneficiaries beneficiary)) err-beneficiary-exists)
    (map-set beneficiaries beneficiary true)
    (ok true)
  )
)

;; Remove a beneficiary from the estate
(define-public (remove-beneficiary (beneficiary principal))
  (begin
    (asserts! (is-eq tx-sender (var-get executor)) err-not-executor)
    (asserts! (is-some (map-get? beneficiaries beneficiary)) err-beneficiary-not-found)
    (map-delete beneficiaries beneficiary)
    (ok true)
  )
)

;; Deposit STX into the estate
(define-public (deposit (amount uint))
  (begin
    (asserts! (> amount u0) err-invalid-amount)
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    (var-set estate-balance (+ (var-get estate-balance) amount))
    (ok true)
  )
)

;; Create a withdrawal proposal
(define-public (create-proposal (recipient principal) (amount uint) (description (string-ascii 256)))
  (let
    (
      (proposal-id (var-get proposal-nonce))
    )
    (asserts! (is-eq tx-sender (var-get executor)) err-not-executor)
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (<= amount (var-get estate-balance)) err-invalid-amount)

    (map-set proposals proposal-id
      {
        recipient: recipient,
        amount: amount,
        description: description,
        executor-approved: true,
        beneficiary-approvals: u0,
        executed: false,
        created-at: block-height
      }
    )

    (var-set proposal-nonce (+ proposal-id u1))
    (ok proposal-id)
  )
)

;; Beneficiary approves a proposal
(define-public (approve-proposal (proposal-id uint))
  (let
    (
      (proposal (unwrap! (map-get? proposals proposal-id) err-proposal-not-found))
      (is-beneficiary (default-to false (map-get? beneficiaries tx-sender)))
      (already-approved (default-to false (map-get? beneficiary-approvals { proposal-id: proposal-id, beneficiary: tx-sender })))
    )
    (asserts! is-beneficiary err-not-beneficiary)
    (asserts! (not already-approved) err-already-approved)
    (asserts! (not (get executed proposal)) err-already-executed)

    ;; Mark this beneficiary as having approved
    (map-set beneficiary-approvals
      { proposal-id: proposal-id, beneficiary: tx-sender }
      true
    )

    ;; Increment approval count
    (map-set proposals proposal-id
      (merge proposal { beneficiary-approvals: (+ (get beneficiary-approvals proposal) u1) })
    )

    (ok true)
  )
)

;; Execute a proposal if it has sufficient approvals
(define-public (execute-proposal (proposal-id uint))
  (let
    (
      (proposal (unwrap! (map-get? proposals proposal-id) err-proposal-not-found))
      (beneficiary-count (count-beneficiaries))
    )
    (asserts! (is-eq tx-sender (var-get executor)) err-not-executor)
    (asserts! (not (get executed proposal)) err-already-executed)
    (asserts! (get executor-approved proposal) err-insufficient-approvals)

    ;; Require at least one beneficiary approval
    (asserts! (>= (get beneficiary-approvals proposal) u1) err-insufficient-approvals)

    ;; Execute the transfer
    (try! (as-contract (stx-transfer? (get amount proposal) tx-sender (get recipient proposal))))

    ;; Update estate balance
    (var-set estate-balance (- (var-get estate-balance) (get amount proposal)))

    ;; Mark proposal as executed
    (map-set proposals proposal-id
      (merge proposal { executed: true })
    )

    (ok true)
  )
)

;; Change executor (only current executor can do this)
(define-public (change-executor (new-executor principal))
  (begin
    (asserts! (is-eq tx-sender (var-get executor)) err-not-executor)
    (var-set executor new-executor)
    (ok true)
  )
)

;; read only functions
;;

;; Get the current executor
(define-read-only (get-executor)
  (ok (var-get executor))
)

;; Check if an address is a beneficiary
(define-read-only (is-beneficiary (address principal))
  (ok (default-to false (map-get? beneficiaries address)))
)

;; Get proposal details
(define-read-only (get-proposal (proposal-id uint))
  (ok (map-get? proposals proposal-id))
)

;; Get estate balance
(define-read-only (get-estate-balance)
  (ok (var-get estate-balance))
)

;; Get next proposal ID
(define-read-only (get-proposal-nonce)
  (ok (var-get proposal-nonce))
)

;; Check if a beneficiary has approved a proposal
(define-read-only (has-approved (proposal-id uint) (beneficiary principal))
  (ok (default-to false (map-get? beneficiary-approvals { proposal-id: proposal-id, beneficiary: beneficiary })))
)

;; private functions
;;

;; Count total number of beneficiaries
(define-private (count-beneficiaries)
  ;; This is a simplified version. In production, you might want to maintain a counter
  u1
)
