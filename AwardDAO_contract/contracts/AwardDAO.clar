;; title: AwardDAO
;; version: 1.0.0
;; summary: Merit-based scholarship distribution with transparent evaluation
;; description: A decentralized autonomous organization for managing scholarship funds,
;; applications, and transparent merit-based evaluations

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-evaluator (err u101))
(define-constant err-scholarship-not-found (err u102))
(define-constant err-application-not-found (err u103))
(define-constant err-already-applied (err u104))
(define-constant err-insufficient-funds (err u105))
(define-constant err-already-evaluated (err u106))
(define-constant err-already-distributed (err u107))
(define-constant err-not-approved (err u108))
(define-constant err-invalid-score (err u109))
(define-constant err-scholarship-inactive (err u110))

;; data vars
;;
(define-data-var scholarship-id-nonce uint u0)
(define-data-var application-id-nonce uint u0)

;; data maps
;;

;; Evaluators authorized to review applications
(define-map evaluators principal bool)

;; Scholarship funds
(define-map scholarships
  uint
  {
    creator: principal,
    name: (string-ascii 100),
    description: (string-utf8 500),
    amount: uint,
    total-funds: uint,
    distributed-funds: uint,
    min-score: uint,
    active: bool,
    created-at: uint
  }
)

;; Scholarship applications
(define-map applications
  uint
  {
    scholarship-id: uint,
    applicant: principal,
    name: (string-ascii 100),
    statement: (string-utf8 1000),
    merit-score: uint,
    evaluated: bool,
    approved: bool,
    distributed: bool,
    evaluator: (optional principal),
    applied-at: uint,
    evaluated-at: (optional uint)
  }
)

;; Track if a user has applied to a specific scholarship
(define-map user-applications
  { applicant: principal, scholarship-id: uint }
  uint  ;; application-id
)

;; public functions
;;

;; Admin function: Add an evaluator
(define-public (add-evaluator (evaluator principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set evaluators evaluator true))
  )
)

;; Admin function: Remove an evaluator
(define-public (remove-evaluator (evaluator principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-delete evaluators evaluator))
  )
)

;; Create a new scholarship fund
(define-public (create-scholarship
    (name (string-ascii 100))
    (description (string-utf8 500))
    (amount uint)
    (min-score uint))
  (let
    (
      (new-id (+ (var-get scholarship-id-nonce) u1))
    )
    (asserts! (> amount u0) err-insufficient-funds)
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    (map-set scholarships new-id
      {
        creator: tx-sender,
        name: name,
        description: description,
        amount: amount,
        total-funds: amount,
        distributed-funds: u0,
        min-score: min-score,
        active: true,
        created-at: stacks-block-height
      }
    )
    (var-set scholarship-id-nonce new-id)
    (ok new-id)
  )
)

;; Add funds to an existing scholarship
(define-public (fund-scholarship (scholarship-id uint) (amount uint))
  (let
    (
      (scholarship (unwrap! (map-get? scholarships scholarship-id) err-scholarship-not-found))
    )
    (asserts! (> amount u0) err-insufficient-funds)
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    (ok (map-set scholarships scholarship-id
      (merge scholarship { total-funds: (+ (get total-funds scholarship) amount) })
    ))
  )
)

;; Toggle scholarship active status
(define-public (toggle-scholarship-status (scholarship-id uint))
  (let
    (
      (scholarship (unwrap! (map-get? scholarships scholarship-id) err-scholarship-not-found))
    )
    (asserts! (is-eq tx-sender (get creator scholarship)) err-owner-only)
    (ok (map-set scholarships scholarship-id
      (merge scholarship { active: (not (get active scholarship)) })
    ))
  )
)

;; Apply for a scholarship
(define-public (apply-for-scholarship
    (scholarship-id uint)
    (applicant-name (string-ascii 100))
    (statement (string-utf8 1000)))
  (let
    (
      (scholarship (unwrap! (map-get? scholarships scholarship-id) err-scholarship-not-found))
      (new-id (+ (var-get application-id-nonce) u1))
      (existing-application (map-get? user-applications { applicant: tx-sender, scholarship-id: scholarship-id }))
    )
    (asserts! (get active scholarship) err-scholarship-inactive)
    (asserts! (is-none existing-application) err-already-applied)
    (asserts! (>= (- (get total-funds scholarship) (get distributed-funds scholarship)) (get amount scholarship)) err-insufficient-funds)

    (map-set applications new-id
      {
        scholarship-id: scholarship-id,
        applicant: tx-sender,
        name: applicant-name,
        statement: statement,
        merit-score: u0,
        evaluated: false,
        approved: false,
        distributed: false,
        evaluator: none,
        applied-at: stacks-block-height,
        evaluated-at: none
      }
    )
    (map-set user-applications { applicant: tx-sender, scholarship-id: scholarship-id } new-id)
    (var-set application-id-nonce new-id)
    (ok new-id)
  )
)

;; Evaluate an application (evaluators only)
(define-public (evaluate-application
    (application-id uint)
    (merit-score uint))
  (let
    (
      (application (unwrap! (map-get? applications application-id) err-application-not-found))
      (scholarship (unwrap! (map-get? scholarships (get scholarship-id application)) err-scholarship-not-found))
      (is-evaluator (default-to false (map-get? evaluators tx-sender)))
    )
    (asserts! (or is-evaluator (is-eq tx-sender contract-owner)) err-not-evaluator)
    (asserts! (not (get evaluated application)) err-already-evaluated)
    (asserts! (<= merit-score u100) err-invalid-score)

    (let
      (
        (approved (>= merit-score (get min-score scholarship)))
      )
      (ok (map-set applications application-id
        (merge application
          {
            merit-score: merit-score,
            evaluated: true,
            approved: approved,
            evaluator: (some tx-sender),
            evaluated-at: (some stacks-block-height)
          }
        )
      ))
    )
  )
)

;; Distribute scholarship funds to approved applicants
(define-public (distribute-scholarship (application-id uint))
  (let
    (
      (application (unwrap! (map-get? applications application-id) err-application-not-found))
      (scholarship (unwrap! (map-get? scholarships (get scholarship-id application)) err-scholarship-not-found))
    )
    (asserts! (get evaluated application) err-application-not-found)
    (asserts! (get approved application) err-not-approved)
    (asserts! (not (get distributed application)) err-already-distributed)
    (asserts! (>= (- (get total-funds scholarship) (get distributed-funds scholarship)) (get amount scholarship)) err-insufficient-funds)

    ;; Transfer funds from contract to applicant
    (try! (as-contract (stx-transfer? (get amount scholarship) tx-sender (get applicant application))))

    ;; Update application status
    (map-set applications application-id
      (merge application { distributed: true })
    )

    ;; Update scholarship distributed funds
    (ok (map-set scholarships (get scholarship-id application)
      (merge scholarship
        { distributed-funds: (+ (get distributed-funds scholarship) (get amount scholarship)) }
      )
    ))
  )
)

;; read only functions
;;

;; Check if an address is an evaluator
(define-read-only (is-evaluator (address principal))
  (default-to false (map-get? evaluators address))
)

;; Get scholarship details
(define-read-only (get-scholarship (scholarship-id uint))
  (map-get? scholarships scholarship-id)
)

;; Get application details
(define-read-only (get-application (application-id uint))
  (map-get? applications application-id)
)

;; Get user's application for a specific scholarship
(define-read-only (get-user-application (applicant principal) (scholarship-id uint))
  (let
    (
      (app-id (map-get? user-applications { applicant: applicant, scholarship-id: scholarship-id }))
    )
    (match app-id
      id (map-get? applications id)
      none
    )
  )
)

;; Get available funds for a scholarship
(define-read-only (get-available-funds (scholarship-id uint))
  (match (map-get? scholarships scholarship-id)
    scholarship (ok (- (get total-funds scholarship) (get distributed-funds scholarship)))
    err-scholarship-not-found
  )
)

;; Get contract owner
(define-read-only (get-contract-owner)
  contract-owner
)

;; Get current scholarship ID nonce
(define-read-only (get-scholarship-count)
  (var-get scholarship-id-nonce)
)

;; Get current application ID nonce
(define-read-only (get-application-count)
  (var-get application-id-nonce)
)

;; private functions
;;
