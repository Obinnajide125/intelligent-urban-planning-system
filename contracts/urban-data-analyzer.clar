;; title: urban-data-analyzer
;; version: 1.0.0
;; summary: Analyzes urban metrics for intelligent city planning
;; description: This contract collects and analyzes traffic patterns, environmental metrics,
;;              population data, and infrastructure performance for urban planning optimization.

;; Error constants
(define-constant ERR-UNAUTHORIZED (err u100))
(define-constant ERR-INVALID-DATA (err u101))
(define-constant ERR-NOT-FOUND (err u102))
(define-constant ERR-ALREADY-EXISTS (err u103))
(define-constant ERR-INVALID-ZONE (err u104))
(define-constant ERR-INVALID-SCORE (err u105))

;; Contract owner
(define-data-var contract-owner principal tx-sender)

;; Data counters
(define-data-var total-zones uint u0)
(define-data-var total-traffic-reports uint u0)
(define-data-var total-environmental-reports uint u0)

;; Zone registration map
(define-map zones
  { zone-id: uint }
  {
    name: (string-ascii 50),
    population: uint,
    area-sqkm: uint,
    registered-by: principal,
    active: bool
  }
)

;; Traffic data map
(define-map traffic-data
  { zone-id: uint, timestamp: uint }
  {
    congestion-level: uint,  ;; 0-100 scale
    avg-speed: uint,         ;; km/h
    public-transit-usage: uint,  ;; percentage
    accident-count: uint,
    peak-hour-delay: uint    ;; minutes
  }
)

;; Environmental data map
(define-map environmental-data
  { zone-id: uint, timestamp: uint }
  {
    air-quality-index: uint,  ;; 0-500 scale (lower is better)
    noise-level: uint,        ;; decibels
    green-space-ratio: uint,  ;; percentage
    co2-emissions: uint,      ;; tons per day
    temperature: uint         ;; celsius * 10
  }
)

;; Infrastructure performance map
(define-map infrastructure-metrics
  { zone-id: uint }
  {
    road-quality-score: uint,     ;; 0-100 scale
    public-service-score: uint,   ;; 0-100 scale
    utility-efficiency: uint,     ;; percentage
    maintenance-needed: bool,
    last-updated: uint
  }
)

;; Demographic data map
(define-map demographic-data
  { zone-id: uint }
  {
    population-density: uint,  ;; people per sq km
    age-median: uint,
    employment-rate: uint,     ;; percentage
    education-level: uint,     ;; 0-100 scale
    income-median: uint        ;; in thousands
  }
)

;; Zone analytics summary
(define-map zone-analytics
  { zone-id: uint }
  {
    overall-score: uint,           ;; 0-100 scale
    traffic-score: uint,
    environmental-score: uint,
    livability-score: uint,
    total-reports: uint
  }
)

;; Register a new urban zone
(define-public (register-zone (name (string-ascii 50)) (population uint) (area-sqkm uint))
  (let
    (
      (zone-id (+ (var-get total-zones) u1))
    )
    (asserts! (> (len name) u0) ERR-INVALID-DATA)
    (asserts! (> population u0) ERR-INVALID-DATA)
    (asserts! (> area-sqkm u0) ERR-INVALID-DATA)
    
    (map-set zones
      { zone-id: zone-id }
      {
        name: name,
        population: population,
        area-sqkm: area-sqkm,
        registered-by: tx-sender,
        active: true
      }
    )
    
    (var-set total-zones zone-id)
    (ok zone-id)
  )
)

;; Submit traffic data for a zone
(define-public (submit-traffic-data 
    (zone-id uint)
    (congestion-level uint)
    (avg-speed uint)
    (public-transit-usage uint)
    (accident-count uint)
    (peak-hour-delay uint)
  )
  (let
    (
      (timestamp stacks-block-height)
    )
    (asserts! (is-zone-active zone-id) ERR-INVALID-ZONE)
    (asserts! (<= congestion-level u100) ERR-INVALID-DATA)
    (asserts! (<= public-transit-usage u100) ERR-INVALID-DATA)
    
    (map-set traffic-data
      { zone-id: zone-id, timestamp: timestamp }
      {
        congestion-level: congestion-level,
        avg-speed: avg-speed,
        public-transit-usage: public-transit-usage,
        accident-count: accident-count,
        peak-hour-delay: peak-hour-delay
      }
    )
    
    (var-set total-traffic-reports (+ (var-get total-traffic-reports) u1))
    (unwrap-panic (update-zone-analytics zone-id))
    (ok true)
  )
)

;; Submit environmental data for a zone
(define-public (submit-environmental-data
    (zone-id uint)
    (air-quality-index uint)
    (noise-level uint)
    (green-space-ratio uint)
    (co2-emissions uint)
    (temperature uint)
  )
  (let
    (
      (timestamp stacks-block-height)
    )
    (asserts! (is-zone-active zone-id) ERR-INVALID-ZONE)
    (asserts! (<= air-quality-index u500) ERR-INVALID-DATA)
    (asserts! (<= green-space-ratio u100) ERR-INVALID-DATA)
    
    (map-set environmental-data
      { zone-id: zone-id, timestamp: timestamp }
      {
        air-quality-index: air-quality-index,
        noise-level: noise-level,
        green-space-ratio: green-space-ratio,
        co2-emissions: co2-emissions,
        temperature: temperature
      }
    )
    
    (var-set total-environmental-reports (+ (var-get total-environmental-reports) u1))
    (unwrap-panic (update-zone-analytics zone-id))
    (ok true)
  )
)

;; Update infrastructure metrics
(define-public (update-infrastructure-metrics
    (zone-id uint)
    (road-quality-score uint)
    (public-service-score uint)
    (utility-efficiency uint)
    (maintenance-needed bool)
  )
  (let
    (
      (timestamp stacks-block-height)
    )
    (asserts! (is-zone-active zone-id) ERR-INVALID-ZONE)
    (asserts! (is-eq tx-sender (var-get contract-owner)) ERR-UNAUTHORIZED)
    (asserts! (<= road-quality-score u100) ERR-INVALID-SCORE)
    (asserts! (<= public-service-score u100) ERR-INVALID-SCORE)
    (asserts! (<= utility-efficiency u100) ERR-INVALID-SCORE)
    
    (map-set infrastructure-metrics
      { zone-id: zone-id }
      {
        road-quality-score: road-quality-score,
        public-service-score: public-service-score,
        utility-efficiency: utility-efficiency,
        maintenance-needed: maintenance-needed,
        last-updated: timestamp
      }
    )
    
    (ok true)
  )
)

;; Update demographic data
(define-public (update-demographic-data
    (zone-id uint)
    (population-density uint)
    (age-median uint)
    (employment-rate uint)
    (education-level uint)
    (income-median uint)
  )
  (begin
    (asserts! (is-zone-active zone-id) ERR-INVALID-ZONE)
    (asserts! (is-eq tx-sender (var-get contract-owner)) ERR-UNAUTHORIZED)
    (asserts! (<= employment-rate u100) ERR-INVALID-DATA)
    (asserts! (<= education-level u100) ERR-INVALID-DATA)
    
    (map-set demographic-data
      { zone-id: zone-id }
      {
        population-density: population-density,
        age-median: age-median,
        employment-rate: employment-rate,
        education-level: education-level,
        income-median: income-median
      }
    )
    
    (ok true)
  )
)

;; Private function to update zone analytics
(define-private (update-zone-analytics (zone-id uint))
  (let
    (
      (traffic-score (calculate-traffic-score zone-id))
      (env-score (calculate-environmental-score zone-id))
      (overall (/ (+ traffic-score env-score) u2))
    )
    (map-set zone-analytics
      { zone-id: zone-id }
      {
        overall-score: overall,
        traffic-score: traffic-score,
        environmental-score: env-score,
        livability-score: (calculate-livability-score zone-id),
        total-reports: (+ (var-get total-traffic-reports) (var-get total-environmental-reports))
      }
    )
    (ok true)
  )
)

;; Calculate traffic score (higher is better)
(define-private (calculate-traffic-score (zone-id uint))
  (let
    (
      (infra (get-infrastructure-metrics zone-id))
    )
    (match infra
      metrics (get road-quality-score metrics)
      u50
    )
  )
)

;; Calculate environmental score (higher is better)
(define-private (calculate-environmental-score (zone-id uint))
  u70  ;; Simplified calculation
)

;; Calculate livability score
(define-private (calculate-livability-score (zone-id uint))
  u75  ;; Simplified calculation
)

;; Check if zone is active
(define-private (is-zone-active (zone-id uint))
  (match (map-get? zones { zone-id: zone-id })
    zone (get active zone)
    false
  )
)

;; Read-only function to get zone info
(define-read-only (get-zone-info (zone-id uint))
  (ok (map-get? zones { zone-id: zone-id }))
)

;; Read-only function to get zone analytics
(define-read-only (get-zone-analytics (zone-id uint))
  (ok (map-get? zone-analytics { zone-id: zone-id }))
)

;; Read-only function to get infrastructure metrics
(define-read-only (get-infrastructure-metrics (zone-id uint))
  (map-get? infrastructure-metrics { zone-id: zone-id })
)

;; Read-only function to get demographic data
(define-read-only (get-demographic-data (zone-id uint))
  (ok (map-get? demographic-data { zone-id: zone-id }))
)

;; Read-only function to get total zones
(define-read-only (get-total-zones)
  (ok (var-get total-zones))
)

;; Read-only function to get total reports
(define-read-only (get-total-reports)
  (ok {
    traffic: (var-get total-traffic-reports),
    environmental: (var-get total-environmental-reports)
  })
)
