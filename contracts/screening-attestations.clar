;; Screening Attestations Contract
;; Provider-signed Edinburgh scale scores with consent tracking

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-invalid-score (err u102))
(define-constant err-screening-not-found (err u103))
(define-constant err-already-exists (err u104))
(define-constant err-invalid-consent (err u105))
(define-constant err-provider-not-found (err u106))

;; EPDS score thresholds
(define-constant score-low-risk u9)
(define-constant score-moderate-risk u12)
(define-constant score-high-risk u13)
(define-constant max-score u30)

;; Data Variables
(define-data-var screening-counter uint u0)
(define-data-var provider-counter uint u0)

;; Data Maps

;; Provider registry
(define-map providers
  principal
  {
    provider-id: uint,
    credential-hash: (buff 32),
    total-screenings: uint,
    reputation-score: uint,
    is-active: bool,
    registered-at: uint
  }
)

;; Screening records
(define-map screenings
  uint
  {
    patient-id: (buff 32),
    provider: principal,
    epds-score: uint,
    screening-date: uint,
    consent-given: bool,
    consent-timestamp: uint,
    risk-level: (string-ascii 20),
    notes-hash: (optional (buff 32)),
    is-valid: bool
  }
)

;; Patient screening history (patient-id => list of screening IDs)
(define-map patient-screenings
  (buff 32)
  (list 100 uint)
)

;; Provider screening history
(define-map provider-screenings
  principal
  (list 500 uint)
)

;; Read-only functions

;; Get provider details
(define-read-only (get-provider (provider-address principal))
  (map-get? providers provider-address)
)

;; Get screening details
(define-read-only (get-screening (screening-id uint))
  (map-get? screenings screening-id)
)

;; Get patient screening history
(define-read-only (get-patient-screenings (patient-id (buff 32)))
  (default-to (list) (map-get? patient-screenings patient-id))
)

;; Get provider screening history
(define-read-only (get-provider-screenings (provider-address principal))
  (default-to (list) (map-get? provider-screenings provider-address))
)

;; Calculate risk level based on EPDS score
(define-read-only (calculate-risk-level (score uint))
  (if (<= score score-low-risk)
    "low"
    (if (<= score score-moderate-risk)
      "moderate"
      "high"
    )
  )
)

;; Check if provider is registered and active
(define-read-only (is-provider-active (provider-address principal))
  (match (map-get? providers provider-address)
    provider-data (get is-active provider-data)
    false
  )
)

;; Get total screenings count
(define-read-only (get-total-screenings)
  (var-get screening-counter)
)

;; Get total providers count
(define-read-only (get-total-providers)
  (var-get provider-counter)
)

;; Public functions

;; Register a new provider
(define-public (register-provider (credential-hash (buff 32)))
  (let
    (
      (provider-id (+ (var-get provider-counter) u1))
      (caller tx-sender)
    )
    (asserts! (is-none (map-get? providers caller)) err-already-exists)
    (map-set providers caller {
      provider-id: provider-id,
      credential-hash: credential-hash,
      total-screenings: u0,
      reputation-score: u100,
      is-active: true,
      registered-at: stacks-block-height
    })
    (var-set provider-counter provider-id)
    (ok provider-id)
  )
)

;; Submit a new screening
(define-public (submit-screening 
  (patient-id (buff 32))
  (epds-score uint)
  (consent-given bool)
  (notes-hash (optional (buff 32)))
  )
  (let
    (
      (screening-id (+ (var-get screening-counter) u1))
      (caller tx-sender)
      (risk (calculate-risk-level epds-score))
    )
    ;; Validations
    (asserts! (is-provider-active caller) err-not-authorized)
    (asserts! (<= epds-score max-score) err-invalid-score)
    (asserts! consent-given err-invalid-consent)
    
    ;; Create screening record
    (map-set screenings screening-id {
      patient-id: patient-id,
      provider: caller,
      epds-score: epds-score,
      screening-date: stacks-block-height,
      consent-given: consent-given,
      consent-timestamp: stacks-block-height,
      risk-level: risk,
      notes-hash: notes-hash,
      is-valid: true
    })
    
    ;; Update patient screening history
    (map-set patient-screenings patient-id
      (unwrap-panic (as-max-len? 
        (append (get-patient-screenings patient-id) screening-id)
        u100
      ))
    )
    
    ;; Update provider screening history
    (map-set provider-screenings caller
      (unwrap-panic (as-max-len?
        (append (get-provider-screenings caller) screening-id)
        u500
      ))
    )
    
    ;; Update provider stats
    (match (map-get? providers caller)
      provider-data
        (map-set providers caller
          (merge provider-data {
            total-screenings: (+ (get total-screenings provider-data) u1)
          })
        )
      false
    )
    
    (var-set screening-counter screening-id)
    (ok screening-id)
  )
)

;; Update provider status (admin only)
(define-public (update-provider-status (provider-address principal) (is-active bool))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (match (map-get? providers provider-address)
      provider-data
        (begin
          (map-set providers provider-address
            (merge provider-data { is-active: is-active })
          )
          (ok true)
        )
      err-provider-not-found
    )
  )
)

;; Revoke a screening (admin only)
(define-public (revoke-screening (screening-id uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (match (map-get? screenings screening-id)
      screening-data
        (begin
          (map-set screenings screening-id
            (merge screening-data { is-valid: false })
          )
          (ok true)
        )
      err-screening-not-found
    )
  )
)

;; Update provider reputation (admin only)
(define-public (update-provider-reputation (provider-address principal) (new-score uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (match (map-get? providers provider-address)
      provider-data
        (begin
          (map-set providers provider-address
            (merge provider-data { reputation-score: new-score })
          )
          (ok true)
        )
      err-provider-not-found
    )
  )
)

;; title: screening-attestations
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

