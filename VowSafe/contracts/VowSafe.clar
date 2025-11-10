;; VowSafe - A Marriage Vow Registry and Verification System
;; This contract allows couples to register their marriage vows on the blockchain

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-already-registered (err u102))
(define-constant err-not-found (err u103))
(define-constant err-invalid-partner (err u104))
(define-constant err-already-confirmed (err u105))
(define-constant err-not-confirmed (err u106))

;; Data Variables
(define-data-var vow-counter uint u0)
(define-data-var contract-paused bool false)

;; Data Maps
(define-map vows
    uint
    {
        partner-one: principal,
        partner-two: principal,
        vow-text: (string-utf8 500),
        vow-date: uint,
        location: (string-utf8 100),
        confirmed-by-partner-one: bool,
        confirmed-by-partner-two: bool,
        active: bool
    }
)

(define-map user-vows
    principal
    (list 10 uint)
)

(define-map vow-witnesses
    uint
    (list 5 principal)
)

;; Read-only functions
(define-read-only (get-vow (vow-id uint))
    (map-get? vows vow-id)
)

(define-read-only (get-user-vows (user principal))
    (default-to (list) (map-get? user-vows user))
)

(define-read-only (get-vow-witnesses (vow-id uint))
    (default-to (list) (map-get? vow-witnesses vow-id))
)

(define-read-only (get-vow-counter)
    (ok (var-get vow-counter))
)

(define-read-only (is-contract-paused)
    (ok (var-get contract-paused))
)

(define-read-only (is-vow-fully-confirmed (vow-id uint))
    (match (map-get? vows vow-id)
        vow-data (ok (and (get confirmed-by-partner-one vow-data) 
                          (get confirmed-by-partner-two vow-data)))
        (err err-not-found)
    )
)

;; Private functions
(define-private (is-partner (vow-id uint) (user principal))
    (match (map-get? vows vow-id)
        vow-data (or (is-eq user (get partner-one vow-data))
                     (is-eq user (get partner-two vow-data)))
        false
    )
)

(define-private (add-vow-to-user (user principal) (vow-id uint))
    (let
        (
            (current-vows (default-to (list) (map-get? user-vows user)))
        )
        (map-set user-vows user (unwrap-panic (as-max-len? (append current-vows vow-id) u10)))
    )
)

;; Public functions
(define-public (create-vow 
    (partner-two principal)
    (vow-text (string-utf8 500))
    (location (string-utf8 100))
)
    (let
        (
            (new-vow-id (+ (var-get vow-counter) u1))
            (partner-one tx-sender)
        )
        (asserts! (not (var-get contract-paused)) err-not-authorized)
        (asserts! (not (is-eq partner-one partner-two)) err-invalid-partner)
        
        (map-set vows new-vow-id {
            partner-one: partner-one,
            partner-two: partner-two,
            vow-text: vow-text,
            vow-date: stacks-block-height,
            location: location,
            confirmed-by-partner-one: true,
            confirmed-by-partner-two: false,
            active: true
        })
        
        (add-vow-to-user partner-one new-vow-id)
        (add-vow-to-user partner-two new-vow-id)
        
        (var-set vow-counter new-vow-id)
        (ok new-vow-id)
    )
)

(define-public (confirm-vow (vow-id uint))
    (let
        (
            (vow-data (unwrap! (map-get? vows vow-id) err-not-found))
            (confirmer tx-sender)
        )
        (asserts! (not (var-get contract-paused)) err-not-authorized)
        (asserts! (is-partner vow-id confirmer) err-not-authorized)
        
        (if (is-eq confirmer (get partner-one vow-data))
            (begin
                (asserts! (not (get confirmed-by-partner-one vow-data)) err-already-confirmed)
                (map-set vows vow-id (merge vow-data { confirmed-by-partner-one: true }))
                (ok true)
            )
            (begin
                (asserts! (not (get confirmed-by-partner-two vow-data)) err-already-confirmed)
                (map-set vows vow-id (merge vow-data { confirmed-by-partner-two: true }))
                (ok true)
            )
        )
    )
)

(define-public (add-witness (vow-id uint) (witness principal))
    (let
        (
            (vow-data (unwrap! (map-get? vows vow-id) err-not-found))
            (current-witnesses (default-to (list) (map-get? vow-witnesses vow-id)))
        )
        (asserts! (not (var-get contract-paused)) err-not-authorized)
        (asserts! (is-partner vow-id tx-sender) err-not-authorized)
        (asserts! (and (get confirmed-by-partner-one vow-data) 
                      (get confirmed-by-partner-two vow-data)) err-not-confirmed)
        
        (map-set vow-witnesses vow-id 
            (unwrap-panic (as-max-len? (append current-witnesses witness) u5)))
        (ok true)
    )
)

(define-public (deactivate-vow (vow-id uint))
    (let
        (
            (vow-data (unwrap! (map-get? vows vow-id) err-not-found))
        )
        (asserts! (is-partner vow-id tx-sender) err-not-authorized)
        (asserts! (get active vow-data) err-not-found)
        
        (map-set vows vow-id (merge vow-data { active: false }))
        (ok true)
    )
)

;; Admin functions
(define-public (toggle-pause)
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set contract-paused (not (var-get contract-paused)))
        (ok (var-get contract-paused))
    )
)