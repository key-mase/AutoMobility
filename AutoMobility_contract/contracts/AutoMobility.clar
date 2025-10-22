
;; title: AutoMobility
;; version: 1.0.0
;; summary: Autonomous Mobility Index Platform
;; description: A smart contract for tracking and managing autonomous mobility metrics,
;;              including self-driving technology advancement, ride-hailing evolution,
;;              and transportation-as-a-service (TaaS) performance indicators.

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-value (err u103))
(define-constant err-unauthorized (err u104))

;; data vars
;;
(define-data-var mobility-index-value uint u0)
(define-data-var total-vehicles uint u0)
(define-data-var total-providers uint u0)
(define-data-var platform-active bool true)

;; data maps
;;

;; Map for autonomous vehicle registrations
(define-map autonomous-vehicles
    { vehicle-id: uint }
    {
        owner: principal,
        autonomy-level: uint,  ;; SAE levels 0-5
        manufacturer: (string-ascii 50),
        registration-block: uint,
        active: bool
    }
)

;; Map for ride-hailing providers
(define-map mobility-providers
    { provider-id: uint }
    {
        provider-address: principal,
        provider-name: (string-ascii 100),
        total-rides: uint,
        autonomous-fleet-size: uint,
        rating: uint,  ;; Rating out of 100
        registered-block: uint,
        active: bool
    }
)

;; Map for TaaS subscriptions
(define-map taas-subscriptions
    { subscriber: principal }
    {
        subscription-tier: (string-ascii 20),
        start-block: uint,
        end-block: uint,
        rides-consumed: uint,
        active: bool
    }
)

;; Map for mobility metrics tracking
(define-map mobility-metrics
    { metric-id: uint }
    {
        metric-type: (string-ascii 50),  ;; e.g., "safety-score", "efficiency-index"
        value: uint,
        recorded-block: uint,
        recorder: principal
    }
)

;; Map for ride history
(define-map ride-records
    { ride-id: uint }
    {
        provider-id: uint,
        vehicle-id: uint,
        passenger: principal,
        distance: uint,  ;; in meters
        duration: uint,  ;; in minutes
        autonomous-mode: bool,
        completion-block: uint
    }
)

;; Counter maps for ID generation
(define-map vehicle-counter { counter: (string-ascii 10) } { value: uint })
(define-map provider-counter { counter: (string-ascii 10) } { value: uint })
(define-map metric-counter { counter: (string-ascii 10) } { value: uint })
(define-map ride-counter { counter: (string-ascii 10) } { value: uint })

;; public functions
;;

;; Initialize counters
(define-public (initialize-counters)
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set vehicle-counter { counter: "vehicle" } { value: u0 })
        (map-set provider-counter { counter: "provider" } { value: u0 })
        (map-set metric-counter { counter: "metric" } { value: u0 })
        (map-set ride-counter { counter: "ride" } { value: u0 })
        (ok true)
    )
)

;; Register an autonomous vehicle
(define-public (register-vehicle (autonomy-level uint) (manufacturer (string-ascii 50)))
    (let
        (
            (vehicle-id (+ (get-vehicle-counter) u1))
        )
        (asserts! (and (>= autonomy-level u0) (<= autonomy-level u5)) err-invalid-value)
        (asserts! (is-none (map-get? autonomous-vehicles { vehicle-id: vehicle-id })) err-already-exists)
        (map-set autonomous-vehicles
            { vehicle-id: vehicle-id }
            {
                owner: tx-sender,
                autonomy-level: autonomy-level,
                manufacturer: manufacturer,
                registration-block: block-height,
                active: true
            }
        )
        (map-set vehicle-counter { counter: "vehicle" } { value: vehicle-id })
        (var-set total-vehicles (+ (var-get total-vehicles) u1))
        (ok vehicle-id)
    )
)

;; Register a mobility provider
(define-public (register-provider (provider-name (string-ascii 100)) (fleet-size uint))
    (let
        (
            (provider-id (+ (get-provider-counter) u1))
        )
        (asserts! (is-none (map-get? mobility-providers { provider-id: provider-id })) err-already-exists)
        (map-set mobility-providers
            { provider-id: provider-id }
            {
                provider-address: tx-sender,
                provider-name: provider-name,
                total-rides: u0,
                autonomous-fleet-size: fleet-size,
                rating: u100,
                registered-block: block-height,
                active: true
            }
        )
        (map-set provider-counter { counter: "provider" } { value: provider-id })
        (var-set total-providers (+ (var-get total-providers) u1))
        (ok provider-id)
    )
)

;; Create TaaS subscription
(define-public (create-subscription (tier (string-ascii 20)) (duration-blocks uint))
    (begin
        (asserts! (> duration-blocks u0) err-invalid-value)
        (map-set taas-subscriptions
            { subscriber: tx-sender }
            {
                subscription-tier: tier,
                start-block: block-height,
                end-block: (+ block-height duration-blocks),
                rides-consumed: u0,
                active: true
            }
        )
        (ok true)
    )
)

;; Record a ride
(define-public (record-ride
    (provider-id uint)
    (vehicle-id uint)
    (distance uint)
    (duration uint)
    (autonomous-mode bool))
    (let
        (
            (ride-id (+ (get-ride-counter) u1))
            (provider (map-get? mobility-providers { provider-id: provider-id }))
        )
        (asserts! (is-some provider) err-not-found)
        (asserts! (is-some (map-get? autonomous-vehicles { vehicle-id: vehicle-id })) err-not-found)
        (map-set ride-records
            { ride-id: ride-id }
            {
                provider-id: provider-id,
                vehicle-id: vehicle-id,
                passenger: tx-sender,
                distance: distance,
                duration: duration,
                autonomous-mode: autonomous-mode,
                completion-block: block-height
            }
        )
        (map-set ride-counter { counter: "ride" } { value: ride-id })
        ;; Update provider's total rides
        (match provider
            provider-data (map-set mobility-providers
                { provider-id: provider-id }
                (merge provider-data { total-rides: (+ (get total-rides provider-data) u1) })
            )
            false
        )
        (ok ride-id)
    )
)

;; Record mobility metric
(define-public (record-metric (metric-type (string-ascii 50)) (value uint))
    (let
        (
            (metric-id (+ (get-metric-counter) u1))
        )
        (map-set mobility-metrics
            { metric-id: metric-id }
            {
                metric-type: metric-type,
                value: value,
                recorded-block: block-height,
                recorder: tx-sender
            }
        )
        (map-set metric-counter { counter: "metric" } { value: metric-id })
        (ok metric-id)
    )
)

;; Update mobility index (owner only)
(define-public (update-mobility-index (new-value uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set mobility-index-value new-value)
        (ok true)
    )
)

;; Update vehicle status
(define-public (update-vehicle-status (vehicle-id uint) (active bool))
    (let
        (
            (vehicle (map-get? autonomous-vehicles { vehicle-id: vehicle-id }))
        )
        (asserts! (is-some vehicle) err-not-found)
        (match vehicle
            vehicle-data (begin
                (asserts! (is-eq tx-sender (get owner vehicle-data)) err-unauthorized)
                (map-set autonomous-vehicles
                    { vehicle-id: vehicle-id }
                    (merge vehicle-data { active: active })
                )
                (ok true)
            )
            err-not-found
        )
    )
)

;; Update provider rating (owner only)
(define-public (update-provider-rating (provider-id uint) (new-rating uint))
    (let
        (
            (provider (map-get? mobility-providers { provider-id: provider-id }))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (is-some provider) err-not-found)
        (asserts! (<= new-rating u100) err-invalid-value)
        (match provider
            provider-data (begin
                (map-set mobility-providers
                    { provider-id: provider-id }
                    (merge provider-data { rating: new-rating })
                )
                (ok true)
            )
            err-not-found
        )
    )
)

;; Cancel subscription
(define-public (cancel-subscription)
    (let
        (
            (subscription (map-get? taas-subscriptions { subscriber: tx-sender }))
        )
        (asserts! (is-some subscription) err-not-found)
        (match subscription
            sub-data (begin
                (map-set taas-subscriptions
                    { subscriber: tx-sender }
                    (merge sub-data { active: false })
                )
                (ok true)
            )
            err-not-found
        )
    )
)

;; Toggle platform status (owner only)
(define-public (toggle-platform-status)
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set platform-active (not (var-get platform-active)))
        (ok (var-get platform-active))
    )
)

;; read only functions
;;

;; Get current mobility index
(define-read-only (get-mobility-index)
    (ok (var-get mobility-index-value))
)

;; Get vehicle details
(define-read-only (get-vehicle-info (vehicle-id uint))
    (ok (map-get? autonomous-vehicles { vehicle-id: vehicle-id }))
)

;; Get provider details
(define-read-only (get-provider-info (provider-id uint))
    (ok (map-get? mobility-providers { provider-id: provider-id }))
)

;; Get subscription details
(define-read-only (get-subscription-info (subscriber principal))
    (ok (map-get? taas-subscriptions { subscriber: subscriber }))
)

;; Get ride details
(define-read-only (get-ride-info (ride-id uint))
    (ok (map-get? ride-records { ride-id: ride-id }))
)

;; Get metric details
(define-read-only (get-metric-info (metric-id uint))
    (ok (map-get? mobility-metrics { metric-id: metric-id }))
)

;; Get platform statistics
(define-read-only (get-platform-stats)
    (ok {
        total-vehicles: (var-get total-vehicles),
        total-providers: (var-get total-providers),
        mobility-index: (var-get mobility-index-value),
        platform-active: (var-get platform-active)
    })
)

;; Check if subscription is active
(define-read-only (is-subscription-active (subscriber principal))
    (match (map-get? taas-subscriptions { subscriber: subscriber })
        subscription (ok (and
            (get active subscription)
            (< block-height (get end-block subscription))
        ))
        (ok false)
    )
)

;; Get total rides count
(define-read-only (get-total-rides)
    (ok (get-ride-counter))
)

;; private functions
;;

;; Get vehicle counter
(define-private (get-vehicle-counter)
    (default-to u0 (get value (map-get? vehicle-counter { counter: "vehicle" })))
)

;; Get provider counter
(define-private (get-provider-counter)
    (default-to u0 (get value (map-get? provider-counter { counter: "provider" })))
)

;; Get metric counter
(define-private (get-metric-counter)
    (default-to u0 (get value (map-get? metric-counter { counter: "metric" })))
)

;; Get ride counter
(define-private (get-ride-counter)
    (default-to u0 (get value (map-get? ride-counter { counter: "ride" })))
)
