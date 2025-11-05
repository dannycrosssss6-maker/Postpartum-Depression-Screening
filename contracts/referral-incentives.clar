;; Referral Incentives Contract
;; Payouts for completed assessments and follow-ups

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-insufficient-funds (err u201))
(define-constant err-incentive-not-found (err u202))
(define-constant err-already-claimed (err u203))
(define-constant err-not-eligible (err u204))
(define-constant err-invalid-amount (err u205))
(define-constant err-referral-not-found (err u206))
(define-constant err-invalid-status (err u207))

;; Payment amounts (in microSTX)
(define-constant base-screening-reward u1000000) ;; 1 STX
(define-constant followup-reward u500000) ;; 0.5 STX
(define-constant high-risk-bonus u2000000) ;; 2 STX
(define-constant provider-base-payment u3000000) ;; 3 STX

;; Data Variables
(define-data-var incentive-counter uint u0)
(define-data-var referral-counter uint u0)
(define-data-var total-distributed uint u0)

;; Data Maps

;; Incentive records
(define-map incentives
  uint
  {
    recipient: principal,
    amount: uint,
    incentive-type: (string-ascii 30),
    screening-id: uint,
    claimed: bool,
    claimed-at: (optional uint),
    created-at: uint,
    is-valid: bool
  }
)

;; Referral tracking
(define-map referrals
  uint
  {
    screening-id: uint,
    patient-id: (buff 32),
    provider: principal,
    specialist: (optional principal),
    referral-date: uint,
    followup-date: (optional uint),
    status: (string-ascii 20),
    notes-hash: (optional (buff 32)),
    completed: bool
  }
)

;; User incentive history
(define-map user-incentives
  principal
  (list 200 uint)
)

;; Screening to incentive mapping
(define-map screening-incentives
  uint
  (list 10 uint)
)

;; Provider earnings tracking
(define-map provider-earnings
  principal
  {
    total-earned: uint,
    total-screenings: uint,
    total-followups: uint,
    pending-amount: uint
  }
)

;; Read-only functions

;; Get incentive details
(define-read-only (get-incentive (incentive-id uint))
  (map-get? incentives incentive-id)
)

;; Get referral details
(define-read-only (get-referral (referral-id uint))
  (map-get? referrals referral-id)
)

;; Get user incentive history
(define-read-only (get-user-incentives (user principal))
  (default-to (list) (map-get? user-incentives user))
)

;; Get screening incentives
(define-read-only (get-screening-incentives (screening-id uint))
  (default-to (list) (map-get? screening-incentives screening-id))
)

;; Get provider earnings
(define-read-only (get-provider-earnings (provider principal))
  (map-get? provider-earnings provider)
)

;; Get total distributed amount
(define-read-only (get-total-distributed)
  (var-get total-distributed)
)

;; Get total incentives count
(define-read-only (get-total-incentives)
  (var-get incentive-counter)
)

;; Get total referrals count
(define-read-only (get-total-referrals)
  (var-get referral-counter)
)

;; Calculate incentive amount based on type and risk level
(define-read-only (calculate-incentive-amount (incentive-type (string-ascii 30)) (is-high-risk bool))
  (if (is-eq incentive-type "screening-completion")
    (if is-high-risk
      (+ base-screening-reward high-risk-bonus)
      base-screening-reward
    )
    (if (is-eq incentive-type "followup-completion")
      followup-reward
      (if (is-eq incentive-type "provider-payment")
        provider-base-payment
        u0
      )
    )
  )
)

;; Private functions

;; Add incentive to user history
(define-private (add-to-user-history (user principal) (incentive-id uint))
  (map-set user-incentives user
    (unwrap-panic (as-max-len?
      (append (get-user-incentives user) incentive-id)
      u200
    ))
  )
)

;; Add incentive to screening mapping
(define-private (add-to-screening-mapping (screening-id uint) (incentive-id uint))
  (map-set screening-incentives screening-id
    (unwrap-panic (as-max-len?
      (append (get-screening-incentives screening-id) incentive-id)
      u10
    ))
  )
)

;; Public functions

;; Create an incentive for screening completion
(define-public (create-screening-incentive 
  (recipient principal)
  (screening-id uint)
  (is-high-risk bool)
  )
  (let
    (
      (incentive-id (+ (var-get incentive-counter) u1))
      (amount (calculate-incentive-amount "screening-completion" is-high-risk))
    )
    (asserts! (> amount u0) err-invalid-amount)
    
    ;; Create incentive record
    (map-set incentives incentive-id {
      recipient: recipient,
      amount: amount,
      incentive-type: "screening-completion",
      screening-id: screening-id,
      claimed: false,
      claimed-at: none,
      created-at: stacks-block-height,
      is-valid: true
    })
    
    ;; Update tracking
    (add-to-user-history recipient incentive-id)
    (add-to-screening-mapping screening-id incentive-id)
    (var-set incentive-counter incentive-id)
    
    (ok incentive-id)
  )
)

;; Create provider payment incentive
(define-public (create-provider-incentive
  (provider principal)
  (screening-id uint)
  )
  (let
    (
      (incentive-id (+ (var-get incentive-counter) u1))
      (amount provider-base-payment)
    )
    ;; Create incentive record
    (map-set incentives incentive-id {
      recipient: provider,
      amount: amount,
      incentive-type: "provider-payment",
      screening-id: screening-id,
      claimed: false,
      claimed-at: none,
      created-at: stacks-block-height,
      is-valid: true
    })
    
    ;; Update provider earnings
    (match (map-get? provider-earnings provider)
      earnings-data
        (map-set provider-earnings provider
          (merge earnings-data {
            total-screenings: (+ (get total-screenings earnings-data) u1),
            pending-amount: (+ (get pending-amount earnings-data) amount)
          })
        )
      (map-set provider-earnings provider {
        total-earned: u0,
        total-screenings: u1,
        total-followups: u0,
        pending-amount: amount
      })
    )
    
    ;; Update tracking
    (add-to-user-history provider incentive-id)
    (add-to-screening-mapping screening-id incentive-id)
    (var-set incentive-counter incentive-id)
    
    (ok incentive-id)
  )
)

;; Claim an incentive
(define-public (claim-incentive (incentive-id uint))
  (let
    (
      (incentive-data (unwrap! (map-get? incentives incentive-id) err-incentive-not-found))
      (caller tx-sender)
    )
    ;; Validations
    (asserts! (is-eq (get recipient incentive-data) caller) err-not-eligible)
    (asserts! (not (get claimed incentive-data)) err-already-claimed)
    (asserts! (get is-valid incentive-data) err-not-eligible)
    (asserts! (>= (stx-get-balance (as-contract tx-sender)) (get amount incentive-data)) err-insufficient-funds)
    
    ;; Transfer payment
    (try! (as-contract (stx-transfer? (get amount incentive-data) tx-sender caller)))
    
    ;; Update incentive record
    (map-set incentives incentive-id
      (merge incentive-data {
        claimed: true,
        claimed-at: (some stacks-block-height)
      })
    )
    
    ;; Update provider earnings if applicable
    (if (is-eq (get incentive-type incentive-data) "provider-payment")
      (match (map-get? provider-earnings caller)
        earnings-data
          (map-set provider-earnings caller
            (merge earnings-data {
              total-earned: (+ (get total-earned earnings-data) (get amount incentive-data)),
              pending-amount: (- (get pending-amount earnings-data) (get amount incentive-data))
            })
          )
        false
      )
      true
    )
    
    ;; Update total distributed
    (var-set total-distributed (+ (var-get total-distributed) (get amount incentive-data)))
    
    (ok true)
  )
)

;; Create a referral
(define-public (create-referral
  (screening-id uint)
  (patient-id (buff 32))
  (specialist (optional principal))
  (notes-hash (optional (buff 32)))
  )
  (let
    (
      (referral-id (+ (var-get referral-counter) u1))
      (caller tx-sender)
    )
    (map-set referrals referral-id {
      screening-id: screening-id,
      patient-id: patient-id,
      provider: caller,
      specialist: specialist,
      referral-date: stacks-block-height,
      followup-date: none,
      status: "pending",
      notes-hash: notes-hash,
      completed: false
    })
    
    (var-set referral-counter referral-id)
    (ok referral-id)
  )
)

;; Complete a referral and create followup incentive
(define-public (complete-referral (referral-id uint))
  (let
    (
      (referral-data (unwrap! (map-get? referrals referral-id) err-referral-not-found))
      (caller tx-sender)
      (incentive-id (+ (var-get incentive-counter) u1))
    )
    ;; Validations
    (asserts! (or (is-eq (get provider referral-data) caller) 
                  (is-eq (some caller) (get specialist referral-data)))
              err-not-eligible)
    (asserts! (not (get completed referral-data)) err-already-claimed)
    
    ;; Update referral
    (map-set referrals referral-id
      (merge referral-data {
        followup-date: (some stacks-block-height),
        status: "completed",
        completed: true
      })
    )
    
    ;; Create followup incentive
    (map-set incentives incentive-id {
      recipient: (get provider referral-data),
      amount: followup-reward,
      incentive-type: "followup-completion",
      screening-id: (get screening-id referral-data),
      claimed: false,
      claimed-at: none,
      created-at: stacks-block-height,
      is-valid: true
    })
    
    ;; Update provider earnings
    (match (map-get? provider-earnings (get provider referral-data))
      earnings-data
        (map-set provider-earnings (get provider referral-data)
          (merge earnings-data {
            total-followups: (+ (get total-followups earnings-data) u1),
            pending-amount: (+ (get pending-amount earnings-data) followup-reward)
          })
        )
      false
    )
    
    (add-to-user-history (get provider referral-data) incentive-id)
    (var-set incentive-counter incentive-id)
    
    (ok incentive-id)
  )
)

;; Fund the contract (owner only)
(define-public (fund-contract (amount uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    (ok true)
  )
)

;; Revoke an incentive (owner only)
(define-public (revoke-incentive (incentive-id uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (match (map-get? incentives incentive-id)
      incentive-data
        (begin
          (map-set incentives incentive-id
            (merge incentive-data { is-valid: false })
          )
          (ok true)
        )
      err-incentive-not-found
    )
  )
)

;; title: referral-incentives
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

