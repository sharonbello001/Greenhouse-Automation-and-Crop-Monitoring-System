;; Energy Monitor Contract
;; Tracks and optimizes greenhouse energy consumption

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-OWNER-ONLY (err u500))
(define-constant ERR-INVALID-INPUT (err u501))
(define-constant ERR-EQUIPMENT-NOT-FOUND (err u502))
(define-constant ERR-INVALID-CONSUMPTION (err u503))

;; Data Variables
(define-data-var next-equipment-id uint u1)
(define-data-var next-consumption-id uint u1)
(define-data-var total-energy-consumed uint u0)
(define-data-var energy-cost-per-kwh uint u15)
(define-data-var system-monitoring bool true)

;; Data Maps
(define-map equipment-registry
  { equipment-id: uint }
  {
    equipment-name: (string-ascii 30),
    equipment-type: (string-ascii 20),
    power-rating: uint,
    efficiency-rating: uint,
    installation-date: uint,
    maintenance-schedule: uint,
    status: (string-ascii 15)
  }
)

(define-map energy-consumption
  { consumption-id: uint }
  {
    equipment-id: uint,
    timestamp: uint,
    energy-used: uint,
    duration: uint,
    cost: uint,
    efficiency-score: uint,
    carbon-footprint: uint
  }
)

(define-map daily-energy-summary
  { date: uint }
  {
    total-consumption: uint,
    peak-usage-hour: uint,
    average-efficiency: uint,
    total-cost: uint,
    renewable-percentage: uint,
    carbon-emissions: uint
  }
)

(define-map renewable-energy-sources
  { source-id: uint }
  {
    source-type: (string-ascii 20),
    capacity: uint,
    current-output: uint,
    efficiency: uint,
    installation-cost: uint,
    energy-generated-today: uint
  }
)

(define-data-var next-source-id uint u1)

(define-map energy-optimization-settings
  { setting-type: (string-ascii 20) }
  {
    target-value: uint,
    current-value: uint,
    optimization-active: bool,
    last-updated: uint
  }
)

;; Private Functions
(define-private (is-owner)
  (is-eq tx-sender CONTRACT-OWNER)
)

(define-private (validate-power-rating (rating uint))
  (and (> rating u0) (< rating u100000))
)

(define-private (calculate-energy-cost (energy-kwh uint) (cost-per-kwh uint))
  (/ (* energy-kwh cost-per-kwh) u100)
)

(define-private (calculate-carbon-footprint (energy-kwh uint))
  ;; Simplified calculation: 0.5 kg CO2 per kWh
  (/ (* energy-kwh u50) u100)
)

(define-private (calculate-efficiency-score (energy-used uint) (power-rating uint) (duration uint))
  (let
    (
      (expected-consumption (* power-rating duration))
      (efficiency-ratio (if (> expected-consumption u0)
                          (/ (* energy-used u100) expected-consumption)
                          u100))
    )
    ;; Replace min function with conditional logic
    (if (<= u100 efficiency-ratio) u100 efficiency-ratio)
  )
)

;; Public Functions

;; Register equipment
(define-public (register-equipment
  (equipment-name (string-ascii 30)) (equipment-type (string-ascii 20))
  (power-rating uint) (efficiency-rating uint) (maintenance-schedule uint))
  (let
    (
      (equipment-id (var-get next-equipment-id))
    )
    (asserts! (is-owner) ERR-OWNER-ONLY)
    (asserts! (> (len equipment-name) u0) ERR-INVALID-INPUT)
    (asserts! (validate-power-rating power-rating) ERR-INVALID-INPUT)
    (asserts! (and (>= efficiency-rating u1) (<= efficiency-rating u100)) ERR-INVALID-INPUT)

    (map-set equipment-registry
      { equipment-id: equipment-id }
      {
        equipment-name: equipment-name,
        equipment-type: equipment-type,
        power-rating: power-rating,
        efficiency-rating: efficiency-rating,
        installation-date: block-height,
        maintenance-schedule: maintenance-schedule,
        status: "active"
      }
    )

    (var-set next-equipment-id (+ equipment-id u1))
    (ok equipment-id)
  )
)

;; Record energy consumption
(define-public (record-consumption (equipment-id uint) (energy-used uint) (duration uint))
  (let
    (
      (consumption-id (var-get next-consumption-id))
      (equipment (unwrap! (map-get? equipment-registry { equipment-id: equipment-id }) ERR-EQUIPMENT-NOT-FOUND))
      (cost (calculate-energy-cost energy-used (var-get energy-cost-per-kwh)))
      (carbon-footprint (calculate-carbon-footprint energy-used))
      (efficiency-score (calculate-efficiency-score energy-used (get power-rating equipment) duration))
    )
    (asserts! (> energy-used u0) ERR-INVALID-CONSUMPTION)
    (asserts! (> duration u0) ERR-INVALID-INPUT)

    ;; Record consumption
    (map-set energy-consumption
      { consumption-id: consumption-id }
      {
        equipment-id: equipment-id,
        timestamp: block-height,
        energy-used: energy-used,
        duration: duration,
        cost: cost,
        efficiency-score: efficiency-score,
        carbon-footprint: carbon-footprint
      }
    )

    ;; Update total consumption
    (var-set total-energy-consumed (+ (var-get total-energy-consumed) energy-used))
    (var-set next-consumption-id (+ consumption-id u1))

    (ok consumption-id)
  )
)

;; Update daily energy summary
(define-public (update-daily-summary
  (date uint) (total-consumption uint) (peak-usage-hour uint)
  (average-efficiency uint) (total-cost uint) (renewable-percentage uint))
  (begin
    (asserts! (is-owner) ERR-OWNER-ONLY)
    (asserts! (> total-consumption u0) ERR-INVALID-INPUT)
    (asserts! (<= renewable-percentage u100) ERR-INVALID-INPUT)

    (map-set daily-energy-summary
      { date: date }
      {
        total-consumption: total-consumption,
        peak-usage-hour: peak-usage-hour,
        average-efficiency: average-efficiency,
        total-cost: total-cost,
        renewable-percentage: renewable-percentage,
        carbon-emissions: (calculate-carbon-footprint total-consumption)
      }
    )

    (ok true)
  )
)

;; Register renewable energy source
(define-public (register-renewable-source
  (source-type (string-ascii 20)) (capacity uint) (efficiency uint) (installation-cost uint))
  (let
    (
      (source-id (var-get next-source-id))
    )
    (asserts! (is-owner) ERR-OWNER-ONLY)
    (asserts! (> (len source-type) u0) ERR-INVALID-INPUT)
    (asserts! (> capacity u0) ERR-INVALID-INPUT)
    (asserts! (<= efficiency u100) ERR-INVALID-INPUT)

    (map-set renewable-energy-sources
      { source-id: source-id }
      {
        source-type: source-type,
        capacity: capacity,
        current-output: u0,
        efficiency: efficiency,
        installation-cost: installation-cost,
        energy-generated-today: u0
      }
    )

    (var-set next-source-id (+ source-id u1))
    (ok source-id)
  )
)

;; Update renewable energy output
(define-public (update-renewable-output (source-id uint) (current-output uint) (energy-generated-today uint))
  (let
    (
      (source (unwrap! (map-get? renewable-energy-sources { source-id: source-id }) ERR-EQUIPMENT-NOT-FOUND))
    )
    (asserts! (<= current-output (get capacity source)) ERR-INVALID-INPUT)

    (map-set renewable-energy-sources
      { source-id: source-id }
      (merge source {
        current-output: current-output,
        energy-generated-today: energy-generated-today
      })
    )

    (ok true)
  )
)

;; Set optimization targets
(define-public (set-optimization-target (setting-type (string-ascii 20)) (target-value uint))
  (begin
    (asserts! (is-owner) ERR-OWNER-ONLY)
    (asserts! (> (len setting-type) u0) ERR-INVALID-INPUT)

    (map-set energy-optimization-settings
      { setting-type: setting-type }
      {
        target-value: target-value,
        current-value: u0,
        optimization-active: true,
        last-updated: block-height
      }
    )

    (ok true)
  )
)

;; Update energy cost per kWh
(define-public (update-energy-cost (cost-per-kwh uint))
  (begin
    (asserts! (is-owner) ERR-OWNER-ONLY)
    (asserts! (> cost-per-kwh u0) ERR-INVALID-INPUT)

    (var-set energy-cost-per-kwh cost-per-kwh)
    (ok cost-per-kwh)
  )
)

;; Toggle monitoring system
(define-public (toggle-monitoring (active bool))
  (begin
    (asserts! (is-owner) ERR-OWNER-ONLY)
    (var-set system-monitoring active)
    (ok active)
  )
)

;; Read-only Functions

;; Get equipment information
(define-read-only (get-equipment (equipment-id uint))
  (map-get? equipment-registry { equipment-id: equipment-id })
)

;; Get consumption record
(define-read-only (get-consumption-record (consumption-id uint))
  (map-get? energy-consumption { consumption-id: consumption-id })
)

;; Get daily summary
(define-read-only (get-daily-summary (date uint))
  (map-get? daily-energy-summary { date: date })
)

;; Get renewable source information
(define-read-only (get-renewable-source (source-id uint))
  (map-get? renewable-energy-sources { source-id: source-id })
)

;; Get optimization settings
(define-read-only (get-optimization-setting (setting-type (string-ascii 20)))
  (map-get? energy-optimization-settings { setting-type: setting-type })
)

;; Get system status
(define-read-only (get-energy-system-status)
  {
    monitoring-active: (var-get system-monitoring),
    total-energy-consumed: (var-get total-energy-consumed),
    current-cost-per-kwh: (var-get energy-cost-per-kwh),
    total-equipment: (- (var-get next-equipment-id) u1),
    total-consumption-records: (- (var-get next-consumption-id) u1),
    renewable-sources: (- (var-get next-source-id) u1)
  }
)

;; Calculate equipment efficiency
(define-read-only (calculate-equipment-efficiency (equipment-id uint) (period-days uint))
  (match (map-get? equipment-registry { equipment-id: equipment-id })
    equipment
    (let
      (
        (power-rating (get power-rating equipment))
        (efficiency-rating (get efficiency-rating equipment))
      )
      {
        theoretical-max: (* power-rating period-days u24),
        efficiency-rating: efficiency-rating,
        status: (get status equipment)
      }
    )
    { theoretical-max: u0, efficiency-rating: u0, status: "not-found" }
  )
)

;; Get energy cost projection
(define-read-only (get-cost-projection (energy-kwh uint))
  {
    estimated-cost: (calculate-energy-cost energy-kwh (var-get energy-cost-per-kwh)),
    carbon-footprint: (calculate-carbon-footprint energy-kwh),
    cost-per-kwh: (var-get energy-cost-per-kwh)
  }
)
