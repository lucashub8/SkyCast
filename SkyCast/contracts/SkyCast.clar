;; SkyCast Smart Contract
;; Advanced weather pattern prediction system
;; Version 1.0.0

;; ============================================================================
;; Error Constants
;; ============================================================================
(define-constant ERR-NO-ACCESS (err u100))
(define-constant ERR-BAD-PATTERN (err u101))
(define-constant ERR-MISSING (err u102))
(define-constant ERR-ALREADY (err u103))
(define-constant ERR-ID-EXISTS (err u104))
(define-constant ERR-OFFLINE (err u105))
(define-constant ERR-INVALID-DATA (err u106))
(define-constant ERR-OUT-OF-RANGE (err u107))
(define-constant ERR-LOW-CONFIDENCE (err u108))

;; ============================================================================
;; Data Variables
;; ============================================================================

;; Chief forecaster
(define-data-var forecaster principal tx-sender)

;; Currently active pattern
(define-data-var live-pattern uint u1)

;; Total patterns registered
(define-data-var pattern-count uint u3)

;; System operational status
(define-data-var offline bool false)

;; Forecaster experience level
(define-data-var experience-level uint u10)

;; Global accuracy score
(define-data-var accuracy-score uint u75)

;; Maximum temperature range
(define-data-var max-temp uint u500)

;; Maximum pressure range
(define-data-var max-pressure uint u2000)

;; Confidence threshold
(define-data-var confidence-threshold uint u60)

;; ============================================================================
;; Data Maps
;; ============================================================================

;; Weather pattern definitions
(define-map patterns
  uint
  {
    tag: (string-ascii 50),
    desc: (string-ascii 200),
    running: bool,
    set: uint,
    casts: uint,
    accuracy: uint,
    reliability: uint
  }
)

;; Forecast records
(define-map casts
  uint
  {
    pattern-id: uint,
    caster: principal,
    tick: uint,
    result: uint,
    temp: uint,
    pressure: uint,
    confidence: uint,
    conditions: uint
  }
)

;; Forecaster statistics
(define-map caster-stats
  principal
  {
    total-casts: uint,
    best-result: uint,
    avg-confidence: uint,
    last-cast: uint,
    preferred-pattern: uint
  }
)

;; Pattern accuracy history
(define-map pattern-accuracy
  uint
  (list 10 uint)
)

;; Regional data
(define-map regional-casts
  { region: uint, pattern-id: uint }
  uint
)

;; Historical averages
(define-map historical-data
  uint
  {
    avg-temp: uint,
    avg-pressure: uint,
    cast-count: uint
  }
)

;; ============================================================================
;; Counters
;; ============================================================================

;; Cast counter
(define-data-var cast-count uint u0)

;; ============================================================================
;; Initial Setup
;; ============================================================================

;; Initialize weather patterns
(map-set patterns u1 {
  tag: "sun-stable",
  desc: "Clear predictable conditions with minimal variation",
  running: true,
  set: block-height,
  casts: u0,
  accuracy: u85,
  reliability: u90
})

(map-set patterns u2 {
  tag: "storm-chaos", 
  desc: "Wild turbulent systems with rapid changes",
  running: false,
  set: block-height,
  casts: u0,
  accuracy: u60,
  reliability: u50
})

(map-set patterns u3 {
  tag: "rain-cycle",
  desc: "Rhythmic precipitation loops with seasonal patterns",
  running: false,
  set: block-height,
  casts: u0,
  accuracy: u75,
  reliability: u70
})

;; Initialize accuracy tracking
(map-set pattern-accuracy u1 (list))
(map-set pattern-accuracy u2 (list))
(map-set pattern-accuracy u3 (list))

;; ============================================================================
;; Private Helper Functions
;; ============================================================================

;; Verify forecaster authorization
(define-private (can-cast (who principal))
  (is-eq who (var-get forecaster))
)

;; Check if system is operational
(define-private (station-online)
  (not (var-get offline))
)

;; Calculate confidence level
(define-private (calc-confidence (temp uint) (pressure uint))
  (let
    (
      (temp-ratio (/ (* temp u100) (var-get max-temp)))
      (pressure-ratio (/ (* pressure u100) (var-get max-pressure)))
      (balance (if (< (abs-diff temp-ratio pressure-ratio) u20) u100 u70))
    )
    balance
  )
)

;; Calculate absolute difference
(define-private (abs-diff (a uint) (b uint))
  (if (> a b)
    (- a b)
    (- b a)
  )
)

;; Calculate weather conditions index
(define-private (calc-conditions (temp uint) (pressure uint))
  (let
    (
      (temp-factor (/ temp u10))
      (pressure-factor (/ pressure u100))
      (combined (+ temp-factor pressure-factor))
    )
    (if (> combined u100) u100 combined)
  )
)

;; Update forecaster statistics
(define-private (update-caster-stats (caster principal) (result uint) (confidence uint) (pattern-id uint))
  (let
    (
      (current-stats (default-to 
        { total-casts: u0, best-result: u0, avg-confidence: u0, last-cast: u0, preferred-pattern: u1 }
        (map-get? caster-stats caster)))
      (new-total (+ (get total-casts current-stats) u1))
      (new-best (if (> result (get best-result current-stats)) result (get best-result current-stats)))
      (new-avg (/ (+ (* (get avg-confidence current-stats) (get total-casts current-stats)) confidence) new-total))
    )
    (map-set caster-stats caster {
      total-casts: new-total,
      best-result: new-best,
      avg-confidence: new-avg,
      last-cast: block-height,
      preferred-pattern: pattern-id
    })
  )
)

;; Validate temperature range
(define-private (valid-temp? (temp uint))
  (and (> temp u0) (<= temp (var-get max-temp)))
)

;; Validate pressure range
(define-private (valid-pressure? (pressure uint))
  (and (> pressure u0) (<= pressure (var-get max-pressure)))
)

;; ============================================================================
;; Read-Only Functions
;; ============================================================================

;; Get active pattern
(define-read-only (which-live)
  (var-get live-pattern)
)

;; Get pattern details
(define-read-only (peek-pattern (id uint))
  (map-get? patterns id)
)

;; List all patterns
(define-read-only (all-patterns)
  (list
    (peek-pattern u1)
    (peek-pattern u2)
    (peek-pattern u3)
  )
)

;; Get forecast details
(define-read-only (peek-cast (id uint))
  (map-get? casts id)
)

;; Get total forecasts
(define-read-only (total-casts)
  (var-get cast-count)
)

;; Get forecaster
(define-read-only (who-casts)
  (var-get forecaster)
)

;; Check if offline
(define-read-only (is-offline)
  (var-get offline)
)

;; Get pattern count
(define-read-only (get-pattern-count)
  (var-get pattern-count)
)

;; Get accuracy score
(define-read-only (get-accuracy)
  (var-get accuracy-score)
)

;; Get experience level
(define-read-only (get-experience)
  (var-get experience-level)
)

;; Get caster statistics
(define-read-only (get-caster-stats (caster principal))
  (map-get? caster-stats caster)
)

;; Get pattern accuracy history
(define-read-only (get-pattern-accuracy (pattern-id uint))
  (default-to (list) (map-get? pattern-accuracy pattern-id))
)

;; Get regional cast count
(define-read-only (get-regional-count (region uint) (pattern-id uint))
  (default-to u0 (map-get? regional-casts { region: region, pattern-id: pattern-id }))
)

;; Get historical data
(define-read-only (get-historical (day uint))
  (map-get? historical-data day)
)

;; Get max temperature
(define-read-only (get-max-temp)
  (var-get max-temp)
)

;; Get max pressure
(define-read-only (get-max-pressure)
  (var-get max-pressure)
)

;; Get confidence threshold
(define-read-only (get-threshold)
  (var-get confidence-threshold)
)

;; ============================================================================
;; Public Functions - Forecaster Only
;; ============================================================================

;; Switch to different pattern
(define-public (swap (new-id uint))
  (let
    (
      (who tx-sender)
      (curr (var-get live-pattern))
      (info (map-get? patterns new-id))
    )
    (asserts! (can-cast who) ERR-NO-ACCESS)
    (asserts! (station-online) ERR-OFFLINE)
    (asserts! (is-some info) ERR-MISSING)
    (asserts! (not (is-eq curr new-id)) ERR-ALREADY)
    
    ;; Deactivate current pattern
    (match (map-get? patterns curr)
      old (map-set patterns curr 
        (merge old { running: false }))
      false
    )
    
    ;; Activate new pattern and increment usage
    (match info
      fresh (map-set patterns new-id
        (merge fresh { 
          running: true,
          casts: (+ (get casts fresh) u1)
        }))
      false
    )
    
    ;; Update live pattern
    (var-set live-pattern new-id)
    
    (ok new-id)
  )
)

;; Add new weather pattern
(define-public (add-pattern (id uint) (tag (string-ascii 50)) (desc (string-ascii 200)))
  (let
    (
      (who tx-sender)
    )
    (asserts! (can-cast who) ERR-NO-ACCESS)
    (asserts! (> (len tag) u0) ERR-BAD-PATTERN)
    (asserts! (is-none (map-get? patterns id)) ERR-ID-EXISTS)
    
    (map-set patterns id {
      tag: tag,
      desc: desc,
      running: false,
      set: block-height,
      casts: u0,
      accuracy: u50,
      reliability: u50
    })
    
    ;; Increment pattern count
    (var-set pattern-count (+ (var-get pattern-count) u1))
    
    ;; Initialize accuracy tracking
    (map-set pattern-accuracy id (list))
    
    (ok id)
  )
)

;; Update pattern accuracy
(define-public (update-accuracy (pattern-id uint) (accuracy uint))
  (let
    (
      (who tx-sender)
      (pattern-data (map-get? patterns pattern-id))
    )
    (asserts! (can-cast who) ERR-NO-ACCESS)
    (asserts! (is-some pattern-data) ERR-MISSING)
    (asserts! (<= accuracy u100) ERR-INVALID-DATA)
    
    (match pattern-data
      data (map-set patterns pattern-id (merge data { accuracy: accuracy }))
      false
    )
    
    (ok true)
  )
)

;; Set confidence threshold
(define-public (set-threshold (threshold uint))
  (let
    (
      (who tx-sender)
    )
    (asserts! (can-cast who) ERR-NO-ACCESS)
    (asserts! (<= threshold u100) ERR-INVALID-DATA)
    
    (var-set confidence-threshold threshold)
    (ok threshold)
  )
)

;; Transfer forecaster role
(define-public (handoff (new-forecaster principal))
  (let
    (
      (who tx-sender)
    )
    (asserts! (can-cast who) ERR-NO-ACCESS)
    (var-set forecaster new-forecaster)
    (ok new-forecaster)
  )
)

;; Shutdown station
(define-public (shutdown)
  (let
    (
      (who tx-sender)
    )
    (asserts! (can-cast who) ERR-NO-ACCESS)
    (var-set offline true)
    (ok true)
  )
)

;; Boot station
(define-public (boot)
  (let
    (
      (who tx-sender)
    )
    (asserts! (can-cast who) ERR-NO-ACCESS)
    (var-set offline false)
    (ok true)
  )
)

;; ============================================================================
;; Public Functions - Anyone
;; ============================================================================

;; Generate weather forecast
(define-public (predict (heat uint) (humid uint))
  (let
    (
      (curr (var-get live-pattern))
      (id (+ (var-get cast-count) u1))
      (result (compute curr heat humid))
      (confidence (calc-confidence heat humid))
      (conditions (calc-conditions heat humid))
    )
    (asserts! (station-online) ERR-OFFLINE)
    (asserts! (valid-temp? heat) ERR-INVALID-DATA)
    (asserts! (valid-pressure? humid) ERR-INVALID-DATA)
    (asserts! (>= confidence (var-get confidence-threshold)) ERR-LOW-CONFIDENCE)
    
    ;; Increment cast count
    (var-set cast-count id)
    
    ;; Log forecast
    (map-set casts id {
      pattern-id: curr,
      caster: tx-sender,
      tick: block-height,
      result: result,
      temp: heat,
      pressure: humid,
      confidence: confidence,
      conditions: conditions
    })
    
    ;; Update statistics
    (update-caster-stats tx-sender result confidence curr)
    
    (ok result)
  )
)

;; Record regional forecast
(define-public (regional-predict (region uint) (heat uint) (humid uint))
  (let
    (
      (curr (var-get live-pattern))
      (current-count (get-regional-count region curr))
    )
    (asserts! (station-online) ERR-OFFLINE)
    (asserts! (valid-temp? heat) ERR-INVALID-DATA)
    (asserts! (valid-pressure? humid) ERR-INVALID-DATA)
    
    (map-set regional-casts { region: region, pattern-id: curr } (+ current-count u1))
    
    ;; Also make regular prediction
    (predict heat humid)
  )
)

;; ============================================================================
;; Private Calculation Functions
;; ============================================================================

;; Compute forecast result based on pattern
(define-private (compute (pattern uint) (h uint) (m uint))
  (if (is-eq pattern u1)
    ;; Sun-stable: linear
    (+ h m)
    (if (is-eq pattern u2)
      ;; Storm-chaos: exponential
      (* h (* m m))
      ;; Rain-cycle: cyclic
      (+ (* h u2) (/ m u2))
    )
  )
)