;; title: TwinFlow
;; version: 1.0.0
;; summary: Connected industry protocol for sensor-linked manufacturing derivatives
;; description: Mints derivatives tied to sensor network density, virtualized production
;;              systems, and cyber-physical manufacturing integration metrics

;; traits
;;

;; token definitions
(define-fungible-token twin-flow-token)
(define-non-fungible-token derivative-nft uint)

;; constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-INVALID-PARAMS (err u101))
(define-constant ERR-SENSOR-NOT-FOUND (err u102))
(define-constant ERR-DERIVATIVE-NOT-FOUND (err u103))
(define-constant ERR-INSUFFICIENT-DENSITY (err u104))
(define-constant ERR-PRODUCTION-SYSTEM-EXISTS (err u105))
(define-constant ERR-PRODUCTION-SYSTEM-NOT-FOUND (err u106))
(define-constant ERR-DERIVATIVE-EXISTS (err u107))
(define-constant ERR-MINT-FAILED (err u108))
(define-constant ERR-TRANSFER-FAILED (err u109))

;; Thresholds for derivative minting
(define-constant MIN-SENSOR-DENSITY u10)
(define-constant MIN-INTEGRATION-SCORE u50)
(define-constant BASE-DERIVATIVE-VALUE u1000)

;; data vars
(define-data-var next-sensor-id uint u1)
(define-data-var next-derivative-id uint u1)
(define-data-var next-production-system-id uint u1)
(define-data-var total-network-density uint u0)
(define-data-var protocol-paused bool false)

;; data maps

;; Sensor network nodes
(define-map sensors
  uint
  {
    owner: principal,
    location-hash: (buff 32),
    sensor-type: (string-ascii 64),
    density-contribution: uint,
    active: bool,
    registered-at: uint
  }
)

;; Virtualized production systems
(define-map production-systems
  uint
  {
    owner: principal,
    name: (string-ascii 128),
    capacity: uint,
    utilization: uint,
    linked-sensors: (list 20 uint),
    created-at: uint
  }
)

;; Cyber-physical integration metrics
(define-map integration-metrics
  principal
  {
    sensor-count: uint,
    production-count: uint,
    integration-score: uint,
    last-updated: uint
  }
)

;; Derivative tokens linked to manufacturing data
(define-map derivatives
  uint
  {
    owner: principal,
    linked-production-system: uint,
    sensor-density-snapshot: uint,
    integration-score-snapshot: uint,
    value: uint,
    minted-at: uint
  }
)

;; Tracks user's registered sensors
(define-map user-sensors
  principal
  (list 50 uint)
)

;; Tracks user's derivatives
(define-map user-derivatives
  principal
  (list 100 uint)
)

;; public functions

;; Register a new sensor node in the network
(define-public (register-sensor
    (location-hash (buff 32))
    (sensor-type (string-ascii 64))
    (density-contribution uint))
  (let
    (
      (sensor-id (var-get next-sensor-id))
      (current-user-sensors (default-to (list) (map-get? user-sensors tx-sender)))
    )
    ;; Validate inputs
    (asserts! (> density-contribution u0) ERR-INVALID-PARAMS)
    (asserts! (not (var-get protocol-paused)) ERR-NOT-AUTHORIZED)

    ;; Create sensor record
    (map-set sensors sensor-id {
      owner: tx-sender,
      location-hash: location-hash,
      sensor-type: sensor-type,
      density-contribution: density-contribution,
      active: true,
      registered-at: stacks-block-height
    })

    ;; Update user's sensor list
    (map-set user-sensors tx-sender
      (unwrap! (as-max-len? (append current-user-sensors sensor-id) u50) ERR-INVALID-PARAMS))

    ;; Update total network density
    (var-set total-network-density (+ (var-get total-network-density) density-contribution))

    ;; Update integration metrics
    (update-integration-metrics tx-sender)

    ;; Increment sensor ID counter
    (var-set next-sensor-id (+ sensor-id u1))

    (ok sensor-id)
  )
)

;; Create a virtualized production system
(define-public (create-production-system
    (name (string-ascii 128))
    (capacity uint)
    (linked-sensors (list 20 uint)))
  (let
    (
      (system-id (var-get next-production-system-id))
    )
    ;; Validate inputs
    (asserts! (> capacity u0) ERR-INVALID-PARAMS)
    (asserts! (not (var-get protocol-paused)) ERR-NOT-AUTHORIZED)
    (asserts! (validate-sensor-ownership linked-sensors tx-sender) ERR-NOT-AUTHORIZED)

    ;; Create production system
    (map-set production-systems system-id {
      owner: tx-sender,
      name: name,
      capacity: capacity,
      utilization: u0,
      linked-sensors: linked-sensors,
      created-at: stacks-block-height
    })

    ;; Update integration metrics
    (update-integration-metrics tx-sender)

    ;; Increment system ID counter
    (var-set next-production-system-id (+ system-id u1))

    (ok system-id)
  )
)

;; Update production system utilization
(define-public (update-utilization (system-id uint) (new-utilization uint))
  (let
    (
      (system (unwrap! (map-get? production-systems system-id) ERR-PRODUCTION-SYSTEM-NOT-FOUND))
    )
    ;; Only owner can update
    (asserts! (is-eq (get owner system) tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (<= new-utilization u100) ERR-INVALID-PARAMS)

    ;; Update utilization
    (map-set production-systems system-id
      (merge system { utilization: new-utilization }))

    (ok true)
  )
)

;; Mint a derivative NFT tied to manufacturing metrics
(define-public (mint-derivative (production-system-id uint))
  (let
    (
      (derivative-id (var-get next-derivative-id))
      (system (unwrap! (map-get? production-systems production-system-id) ERR-PRODUCTION-SYSTEM-NOT-FOUND))
      (user-metrics (unwrap! (map-get? integration-metrics tx-sender) ERR-INVALID-PARAMS))
      (current-density (var-get total-network-density))
      (integration-score (get integration-score user-metrics))
      (derivative-value (calculate-derivative-value current-density integration-score (get utilization system)))
      (current-user-derivatives (default-to (list) (map-get? user-derivatives tx-sender)))
    )
    ;; Validate minting requirements
    (asserts! (is-eq (get owner system) tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (>= current-density MIN-SENSOR-DENSITY) ERR-INSUFFICIENT-DENSITY)
    (asserts! (>= integration-score MIN-INTEGRATION-SCORE) ERR-INSUFFICIENT-DENSITY)
    (asserts! (not (var-get protocol-paused)) ERR-NOT-AUTHORIZED)

    ;; Mint the NFT
    (try! (nft-mint? derivative-nft derivative-id tx-sender))

    ;; Store derivative metadata
    (map-set derivatives derivative-id {
      owner: tx-sender,
      linked-production-system: production-system-id,
      sensor-density-snapshot: current-density,
      integration-score-snapshot: integration-score,
      value: derivative-value,
      minted-at: stacks-block-height
    })

    ;; Update user's derivative list
    (map-set user-derivatives tx-sender
      (unwrap! (as-max-len? (append current-user-derivatives derivative-id) u100) ERR-INVALID-PARAMS))

    ;; Mint corresponding fungible tokens based on derivative value
    (try! (ft-mint? twin-flow-token derivative-value tx-sender))

    ;; Increment derivative ID counter
    (var-set next-derivative-id (+ derivative-id u1))

    (ok derivative-id)
  )
)

;; Transfer derivative NFT
(define-public (transfer-derivative (derivative-id uint) (recipient principal))
  (let
    (
      (derivative (unwrap! (map-get? derivatives derivative-id) ERR-DERIVATIVE-NOT-FOUND))
    )
    ;; Validate ownership
    (asserts! (is-eq (get owner derivative) tx-sender) ERR-NOT-AUTHORIZED)

    ;; Transfer NFT
    (try! (nft-transfer? derivative-nft derivative-id tx-sender recipient))

    ;; Update derivative ownership record
    (map-set derivatives derivative-id
      (merge derivative { owner: recipient }))

    (ok true)
  )
)

;; Transfer fungible tokens
(define-public (transfer-tokens (amount uint) (recipient principal))
  (begin
    (asserts! (> amount u0) ERR-INVALID-PARAMS)
    (try! (ft-transfer? twin-flow-token amount tx-sender recipient))
    (ok true)
  )
)

;; Deactivate a sensor
(define-public (deactivate-sensor (sensor-id uint))
  (let
    (
      (sensor (unwrap! (map-get? sensors sensor-id) ERR-SENSOR-NOT-FOUND))
    )
    ;; Only owner can deactivate
    (asserts! (is-eq (get owner sensor) tx-sender) ERR-NOT-AUTHORIZED)

    ;; Update sensor status
    (map-set sensors sensor-id
      (merge sensor { active: false }))

    ;; Reduce network density
    (var-set total-network-density
      (- (var-get total-network-density) (get density-contribution sensor)))

    ;; Update integration metrics
    (update-integration-metrics tx-sender)

    (ok true)
  )
)

;; Admin function to pause protocol
(define-public (set-protocol-paused (paused bool))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (var-set protocol-paused paused)
    (ok true)
  )
)

;; read only functions

;; Get sensor details
(define-read-only (get-sensor (sensor-id uint))
  (map-get? sensors sensor-id)
)

;; Get production system details
(define-read-only (get-production-system (system-id uint))
  (map-get? production-systems system-id)
)

;; Get derivative details
(define-read-only (get-derivative (derivative-id uint))
  (map-get? derivatives derivative-id)
)

;; Get user's integration metrics
(define-read-only (get-user-metrics (user principal))
  (map-get? integration-metrics user)
)

;; Get total network density
(define-read-only (get-total-network-density)
  (var-get total-network-density)
)

;; Get user's sensor list
(define-read-only (get-user-sensors (user principal))
  (default-to (list) (map-get? user-sensors user))
)

;; Get user's derivative list
(define-read-only (get-user-derivatives (user principal))
  (default-to (list) (map-get? user-derivatives user))
)

;; Get token balance
(define-read-only (get-token-balance (user principal))
  (ft-get-balance twin-flow-token user)
)

;; Check if protocol is paused
(define-read-only (is-protocol-paused)
  (var-get protocol-paused)
)

;; Get derivative NFT owner
(define-read-only (get-derivative-owner (derivative-id uint))
  (nft-get-owner? derivative-nft derivative-id)
)

;; Get next IDs for tracking
(define-read-only (get-protocol-stats)
  {
    next-sensor-id: (var-get next-sensor-id),
    next-derivative-id: (var-get next-derivative-id),
    next-production-system-id: (var-get next-production-system-id),
    total-network-density: (var-get total-network-density),
    protocol-paused: (var-get protocol-paused)
  }
)

;; private functions

;; Update integration metrics for a user
(define-private (update-integration-metrics (user principal))
  (let
    (
      (user-sensor-list (default-to (list) (map-get? user-sensors user)))
      (sensor-count (len user-sensor-list))
      (current-metrics (default-to
        { sensor-count: u0, production-count: u0, integration-score: u0, last-updated: u0 }
        (map-get? integration-metrics user)))
      (production-count (get production-count current-metrics))
      (new-score (calculate-integration-score sensor-count production-count))
    )
    (map-set integration-metrics user {
      sensor-count: sensor-count,
      production-count: (+ production-count u1),
      integration-score: new-score,
      last-updated: stacks-block-height
    })
  )
)

;; Calculate integration score based on sensors and production systems
(define-private (calculate-integration-score (sensor-count uint) (production-count uint))
  (let
    (
      (base-score (* sensor-count u10))
      (production-bonus (* production-count u25))
    )
    (+ base-score production-bonus)
  )
)

;; Calculate derivative value based on metrics
(define-private (calculate-derivative-value (density uint) (integration-score uint) (utilization uint))
  (let
    (
      (density-factor (/ (* density u100) (+ density u100)))
      (integration-factor (/ (* integration-score u100) (+ integration-score u100)))
      (utilization-factor (+ u50 (/ utilization u2)))
    )
    (/ (* (* BASE-DERIVATIVE-VALUE density-factor) (+ integration-factor utilization-factor)) u10000)
  )
)

;; Validate that all sensors in list are owned by specified principal
(define-private (validate-sensor-ownership (sensor-ids (list 20 uint)) (owner principal))
  (is-eq (len (filter check-sensor-owner sensor-ids)) (len sensor-ids))
)

;; Helper to check sensor ownership (uses tx-sender for validation)
(define-private (check-sensor-owner (sensor-id uint))
  (match (map-get? sensors sensor-id)
    sensor (is-eq (get owner sensor) tx-sender)
    false
  )
)
