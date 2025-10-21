;; Barrier Detector Contract
;; Identify accessibility barriers in navigation routes

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u300))
(define-constant ERR_NOT_FOUND (err u301))
(define-constant ERR_INVALID_PARAMS (err u302))
(define-constant ERR_ALREADY_EXISTS (err u303))
(define-constant ERR_INSUFFICIENT_PERMISSIONS (err u304))
(define-constant ERR_INVALID_COORDINATES (err u305))

;; Barrier types constants
(define-constant BARRIER_PHYSICAL u1)     ;; Steps, curbs, narrow passages
(define-constant BARRIER_CONSTRUCTION u2)  ;; Construction zones
(define-constant BARRIER_TEMPORARY u3)     ;; Temporary obstacles
(define-constant BARRIER_TERRAIN u4)       ;; Rough terrain, gravel
(define-constant BARRIER_WEATHER u5)       ;; Weather-related barriers
(define-constant BARRIER_VISUAL u6)        ;; Poor lighting, visibility issues
(define-constant BARRIER_AUDIO u7)         ;; High noise areas
(define-constant BARRIER_COGNITIVE u8)     ;; Complex navigation areas

;; Severity levels
(define-constant SEVERITY_LOW u1)          ;; Minor inconvenience
(define-constant SEVERITY_MODERATE u2)     ;; Requires alternative route
(define-constant SEVERITY_HIGH u3)         ;; Dangerous or impassable
(define-constant SEVERITY_CRITICAL u4)     ;; Emergency hazard

;; Verification status
(define-constant STATUS_REPORTED u1)
(define-constant STATUS_VERIFIED u2)
(define-constant STATUS_RESOLVED u3)
(define-constant STATUS_DISMISSED u4)

;; Data Variables
(define-data-var next-barrier-id uint u1)
(define-data-var next-route-id uint u1)
(define-data-var total-barriers uint u0)
(define-data-var total-verified-barriers uint u0)
(define-data-var contract-enabled bool true)

;; Barrier information mapping
(define-map barriers
    uint ;; barrier-id
    {
        barrier-type: uint,
        latitude: uint,  ;; Multiplied by 1000000 for precision
        longitude: uint, ;; Multiplied by 1000000 for precision
        description: (string-ascii 300),
        severity-level: uint,
        affects-wheelchair: bool,
        affects-visual: bool,
        affects-mobility: bool,
        affects-cognitive: bool,
        reported-by: principal,
        report-timestamp: uint,
        verification-status: uint,
        verified-by: (optional principal),
        verification-timestamp: (optional uint),
        resolution-date: (optional uint),
        impact-radius: uint, ;; Meters affected around barrier
        priority-score: uint, ;; 1-100 calculated priority
        photo-hash: (optional (string-ascii 64)), ;; IPFS hash
        last-updated: uint
    }
)

;; Route accessibility analysis
(define-map route-analysis
    uint ;; route-id
    {
        start-lat: uint,
        start-lon: uint,
        end-lat: uint,
        end-lon: uint,
        total-barriers: uint,
        barrier-ids: (list 50 uint),
        overall-accessibility-score: uint, ;; 1-100
        wheelchair-accessible: bool,
        visual-impairment-safe: bool,
        mobility-device-friendly: bool,
        cognitive-load-level: uint, ;; 1-5
        estimated-difficulty: uint, ;; 1-10
        alternative-route-suggested: bool,
        analysis-timestamp: uint,
        analyzed-by: principal,
        route-distance-meters: uint,
        estimated-time-minutes: uint
    }
)

;; User barrier reports and feedback
(define-map user-reports
    { user: principal, barrier-id: uint }
    {
        report-type: (string-ascii 20), ;; "new", "update", "resolution", "dispute"
        accuracy-rating: uint, ;; 1-5 how accurate they found the barrier info
        personal-impact: uint, ;; 1-5 how much it affected them
        suggested-solution: (optional (string-ascii 200)),
        alternative-route: (optional (string-ascii 200)),
        report-date: uint,
        helpful-votes: uint,
        dispute-reason: (optional (string-ascii 200))
    }
)

;; Accessibility zones and safe areas
(define-map accessibility-zones
    uint ;; zone-id
    {
        center-lat: uint,
        center-lon: uint,
        radius-meters: uint,
        zone-type: (string-ascii 30), ;; "safe", "caution", "hazard", "construction"
        accessibility-features: (list 10 (string-ascii 50)),
        wheelchair-rating: uint, ;; 1-5
        visual-assistance-rating: uint, ;; 1-5
        mobility-rating: uint, ;; 1-5
        cognitive-clarity-rating: uint, ;; 1-5
        created-by: principal,
        creation-date: uint,
        last-verified: uint,
        verification-count: uint,
        zone-notes: (optional (string-ascii 300))
    }
)

;; Barrier verification queue
(define-map verification-queue
    uint ;; queue-id
    {
        barrier-id: uint,
        priority: uint, ;; 1-10
        assigned-verifier: (optional principal),
        verification-deadline: uint,
        verification-requirements: (string-ascii 200),
        submitted-evidence: (optional (string-ascii 500)),
        queue-status: (string-ascii 20), ;; "pending", "assigned", "completed"
        created-at: uint,
        escalation-level: uint ;; 1-5
    }
)

;; Community accessibility ratings
(define-map location-ratings
    { lat: uint, lon: uint, radius: uint }
    {
        total-ratings: uint,
        average-wheelchair-rating: uint,
        average-visual-rating: uint,
        average-mobility-rating: uint,
        average-overall-rating: uint,
        last-rating-date: uint,
        rating-contributors: (list 20 principal),
        improvement-suggestions: (list 10 (string-ascii 100))
    }
)

;; Emergency barrier alerts
(define-map emergency-alerts
    uint ;; alert-id
    {
        barrier-id: uint,
        alert-type: (string-ascii 30), ;; "safety", "weather", "construction", "medical"
        urgency-level: uint, ;; 1-5
        affected-area-radius: uint,
        alert-message: (string-ascii 400),
        issued-by: principal,
        issue-timestamp: uint,
        expiry-timestamp: (optional uint),
        confirmed-reports: uint,
        alert-status: (string-ascii 20), ;; "active", "resolved", "expired"
        resolution-notes: (optional (string-ascii 300))
    }
)

;; Private Functions

;; Calculate distance between two points (simplified)
(define-private (calculate-distance (lat1 uint) (lon1 uint) (lat2 uint) (lon2 uint))
    ;; Simplified distance calculation - would use proper geospatial formulas
    (let 
        (
            (lat-diff (if (> lat1 lat2) (- lat1 lat2) (- lat2 lat1)))
            (lon-diff (if (> lon1 lon2) (- lon1 lon2) (- lon2 lon1)))
        )
        (+ lat-diff lon-diff) ;; Simplified Manhattan distance
    )
)

;; Calculate barrier priority score
(define-private (calculate-priority-score (barrier-type uint) (severity uint) (affects-count uint))
    (let 
        (
            (type-weight (if (is-eq barrier-type BARRIER_CONSTRUCTION) u30
                        (if (is-eq barrier-type BARRIER_PHYSICAL) u25
                        (if (is-eq barrier-type BARRIER_TEMPORARY) u20 u15))))
            (severity-weight (* severity u20))
            (impact-weight (* affects-count u10))
        )
        (+ type-weight severity-weight impact-weight)
    )
)

;; Validate coordinates
(define-private (valid-coordinates (lat uint) (lon uint))
    (and 
        (and (>= lat u0) (<= lat u90000000))    ;; -90 to 90 degrees
        (and (>= lon u0) (<= lon u180000000))   ;; -180 to 180 degrees
    )
)

;; Check if barrier affects specific disability type
(define-private (barrier-affects-disability (barrier-id uint) (disability-type (string-ascii 20)))
    (match (map-get? barriers barrier-id)
        barrier 
            (if (is-eq disability-type "wheelchair")
                (get affects-wheelchair barrier)
                (if (is-eq disability-type "visual")
                    (get affects-visual barrier)
                    (if (is-eq disability-type "mobility")
                        (get affects-mobility barrier)
                        (if (is-eq disability-type "cognitive")
                            (get affects-cognitive barrier)
                            false))))
        false
    )
)

;; Public Functions

;; Report a new accessibility barrier
(define-public (report-barrier
    (barrier-type uint)
    (latitude uint)
    (longitude uint)
    (description (string-ascii 300))
    (severity-level uint)
    (affects-wheelchair bool)
    (affects-visual bool)
    (affects-mobility bool)
    (affects-cognitive bool)
    (impact-radius uint)
    (photo-hash (optional (string-ascii 64)))
)
    (let 
        (
            (barrier-id (var-get next-barrier-id))
            (affects-count (+ (if affects-wheelchair u1 u0)
                            (+ (if affects-visual u1 u0)
                            (+ (if affects-mobility u1 u0)
                               (if affects-cognitive u1 u0)))))
            (priority (calculate-priority-score barrier-type severity-level affects-count))
        )
        (asserts! (var-get contract-enabled) (err u999))
        (asserts! (and (>= barrier-type u1) (<= barrier-type u8)) ERR_INVALID_PARAMS)
        (asserts! (and (>= severity-level u1) (<= severity-level u4)) ERR_INVALID_PARAMS)
        (asserts! (valid-coordinates latitude longitude) ERR_INVALID_COORDINATES)
        (asserts! (> (len description) u0) ERR_INVALID_PARAMS)
        (asserts! (<= impact-radius u1000) ERR_INVALID_PARAMS) ;; Max 1km radius
        
        (map-set barriers barrier-id {
            barrier-type: barrier-type,
            latitude: latitude,
            longitude: longitude,
            description: description,
            severity-level: severity-level,
            affects-wheelchair: affects-wheelchair,
            affects-visual: affects-visual,
            affects-mobility: affects-mobility,
            affects-cognitive: affects-cognitive,
            reported-by: tx-sender,
            report-timestamp: stacks-block-height,
            verification-status: STATUS_REPORTED,
            verified-by: none,
            verification-timestamp: none,
            resolution-date: none,
            impact-radius: impact-radius,
            priority-score: priority,
            photo-hash: photo-hash,
            last-updated: stacks-block-height
        })
        
        (var-set next-barrier-id (+ barrier-id u1))
        (var-set total-barriers (+ (var-get total-barriers) u1))
        
        ;; Add to verification queue if high priority
        (if (>= priority u70)
            (add-to-verification-queue barrier-id priority)
            true
        )
        
        (ok barrier-id)
    )
)

;; Verify a reported barrier
(define-public (verify-barrier
    (barrier-id uint)
    (verification-confirmed bool)
    (verification-notes (optional (string-ascii 300)))
    (updated-severity (optional uint))
)
    (let 
        (
            (barrier (unwrap! (map-get? barriers barrier-id) ERR_NOT_FOUND))
            (new-status (if verification-confirmed STATUS_VERIFIED STATUS_DISMISSED))
            (new-severity (default-to (get severity-level barrier) updated-severity))
        )
        (asserts! (var-get contract-enabled) (err u999))
        ;; Could add verifier authorization check here
        (asserts! (is-eq (get verification-status barrier) STATUS_REPORTED) ERR_INVALID_PARAMS)
        
        (map-set barriers barrier-id 
            (merge barrier {
                verification-status: new-status,
                verified-by: (some tx-sender),
                verification-timestamp: (some stacks-block-height),
                severity-level: new-severity,
                last-updated: stacks-block-height
            })
        )
        
        (if verification-confirmed
            (var-set total-verified-barriers (+ (var-get total-verified-barriers) u1))
            true
        )
        
        (ok verification-confirmed)
    )
)

;; Analyze route accessibility
(define-public (analyze-route
    (start-lat uint)
    (start-lon uint)
    (end-lat uint)
    (end-lon uint)
    (user-disability-types (list 5 (string-ascii 20)))
    (max-detour-meters uint)
)
    (let 
        (
            (route-id (var-get next-route-id))
            ;; Simplified route analysis - would query barriers along route
            (nearby-barriers (list u1 u2 u3)) ;; Simplified
            (accessibility-score u75) ;; Simplified calculation
            (wheelchair-safe true) ;; Simplified assessment
            (distance (calculate-distance start-lat start-lon end-lat end-lon))
        )
        (asserts! (var-get contract-enabled) (err u999))
        (asserts! (valid-coordinates start-lat start-lon) ERR_INVALID_COORDINATES)
        (asserts! (valid-coordinates end-lat end-lon) ERR_INVALID_COORDINATES)
        
        (map-set route-analysis route-id {
            start-lat: start-lat,
            start-lon: start-lon,
            end-lat: end-lat,
            end-lon: end-lon,
            total-barriers: (len nearby-barriers),
            barrier-ids: nearby-barriers,
            overall-accessibility-score: accessibility-score,
            wheelchair-accessible: wheelchair-safe,
            visual-impairment-safe: true, ;; Simplified
            mobility-device-friendly: true, ;; Simplified
            cognitive-load-level: u2, ;; Simplified
            estimated-difficulty: u3, ;; Simplified
            alternative-route-suggested: (< accessibility-score u60),
            analysis-timestamp: stacks-block-height,
            analyzed-by: tx-sender,
            route-distance-meters: distance,
            estimated-time-minutes: (/ distance u50) ;; Simplified time estimate
        })
        
        (var-set next-route-id (+ route-id u1))
        
        (ok route-id)
    )
)

;; Submit user feedback on barrier
(define-public (submit-barrier-feedback
    (barrier-id uint)
    (report-type (string-ascii 20))
    (accuracy-rating uint)
    (personal-impact uint)
    (suggested-solution (optional (string-ascii 200)))
    (alternative-route (optional (string-ascii 200)))
)
    (let 
        (
            (barrier (unwrap! (map-get? barriers barrier-id) ERR_NOT_FOUND))
        )
        (asserts! (var-get contract-enabled) (err u999))
        (asserts! (and (>= accuracy-rating u1) (<= accuracy-rating u5)) ERR_INVALID_PARAMS)
        (asserts! (and (>= personal-impact u1) (<= personal-impact u5)) ERR_INVALID_PARAMS)
        
        (map-set user-reports { user: tx-sender, barrier-id: barrier-id } {
            report-type: report-type,
            accuracy-rating: accuracy-rating,
            personal-impact: personal-impact,
            suggested-solution: suggested-solution,
            alternative-route: alternative-route,
            report-date: stacks-block-height,
            helpful-votes: u0,
            dispute-reason: none
        })
        
        (ok true)
    )
)

;; Create accessibility zone
(define-public (create-accessibility-zone
    (center-lat uint)
    (center-lon uint)
    (radius-meters uint)
    (zone-type (string-ascii 30))
    (accessibility-features (list 10 (string-ascii 50)))
    (wheelchair-rating uint)
    (visual-assistance-rating uint)
    (mobility-rating uint)
    (cognitive-clarity-rating uint)
    (zone-notes (optional (string-ascii 300)))
)
    (let 
        (
            (zone-id (var-get next-route-id)) ;; Reusing counter
        )
        (asserts! (var-get contract-enabled) (err u999))
        (asserts! (valid-coordinates center-lat center-lon) ERR_INVALID_COORDINATES)
        (asserts! (<= radius-meters u5000) ERR_INVALID_PARAMS) ;; Max 5km radius
        (asserts! (and (>= wheelchair-rating u1) (<= wheelchair-rating u5)) ERR_INVALID_PARAMS)
        (asserts! (and (>= visual-assistance-rating u1) (<= visual-assistance-rating u5)) ERR_INVALID_PARAMS)
        
        (map-set accessibility-zones zone-id {
            center-lat: center-lat,
            center-lon: center-lon,
            radius-meters: radius-meters,
            zone-type: zone-type,
            accessibility-features: accessibility-features,
            wheelchair-rating: wheelchair-rating,
            visual-assistance-rating: visual-assistance-rating,
            mobility-rating: mobility-rating,
            cognitive-clarity-rating: cognitive-clarity-rating,
            created-by: tx-sender,
            creation-date: stacks-block-height,
            last-verified: stacks-block-height,
            verification-count: u1,
            zone-notes: zone-notes
        })
        
        (ok zone-id)
    )
)

;; Issue emergency alert for barrier
(define-public (issue-emergency-alert
    (barrier-id uint)
    (alert-type (string-ascii 30))
    (urgency-level uint)
    (affected-area-radius uint)
    (alert-message (string-ascii 400))
    (expiry-hours uint)
)
    (let 
        (
            (barrier (unwrap! (map-get? barriers barrier-id) ERR_NOT_FOUND))
            (alert-id (var-get next-route-id)) ;; Reusing counter
            (expiry-time (if (> expiry-hours u0) 
                           (some (+ stacks-block-height (* expiry-hours u144))) ;; Approx blocks per hour
                           none))
        )
        (asserts! (var-get contract-enabled) (err u999))
        (asserts! (and (>= urgency-level u1) (<= urgency-level u5)) ERR_INVALID_PARAMS)
        (asserts! (<= affected-area-radius u10000) ERR_INVALID_PARAMS) ;; Max 10km radius
        (asserts! (> (len alert-message) u0) ERR_INVALID_PARAMS)
        
        (map-set emergency-alerts alert-id {
            barrier-id: barrier-id,
            alert-type: alert-type,
            urgency-level: urgency-level,
            affected-area-radius: affected-area-radius,
            alert-message: alert-message,
            issued-by: tx-sender,
            issue-timestamp: stacks-block-height,
            expiry-timestamp: expiry-time,
            confirmed-reports: u1,
            alert-status: "active",
            resolution-notes: none
        })
        
        (ok alert-id)
    )
)

;; Private helper to add barrier to verification queue
(define-private (add-to-verification-queue (barrier-id uint) (priority uint))
    (let 
        (
            (queue-id (var-get next-route-id))
            (deadline (+ stacks-block-height u1008)) ;; ~1 week
        )
        (map-set verification-queue queue-id {
            barrier-id: barrier-id,
            priority: priority,
            assigned-verifier: none,
            verification-deadline: deadline,
            verification-requirements: "Physical inspection and documentation required",
            submitted-evidence: none,
            queue-status: "pending",
            created-at: stacks-block-height,
            escalation-level: u1
        })
    )
)

;; Read-Only Functions

;; Get barrier information
(define-read-only (get-barrier (barrier-id uint))
    (map-get? barriers barrier-id)
)

;; Get route analysis
(define-read-only (get-route-analysis (route-id uint))
    (map-get? route-analysis route-id)
)

;; Get barriers near location
(define-read-only (get-barriers-near-location (lat uint) (lon uint) (radius uint))
    ;; Simplified - would normally do geospatial query
    (list 
        { barrier-id: u1, distance: u100, severity: u2 }
        { barrier-id: u2, distance: u200, severity: u3 }
    )
)

;; Get accessibility zone
(define-read-only (get-accessibility-zone (zone-id uint))
    (map-get? accessibility-zones zone-id)
)

;; Get user report
(define-read-only (get-user-report (user principal) (barrier-id uint))
    (map-get? user-reports { user: user, barrier-id: barrier-id })
)

;; Get emergency alert
(define-read-only (get-emergency-alert (alert-id uint))
    (map-get? emergency-alerts alert-id)
)

;; Get barriers by type
(define-read-only (get-barriers-by-type (barrier-type uint))
    ;; Simplified - would filter all barriers by type
    (list u1 u2 u3) ;; Example barrier IDs
)

;; Get contract statistics
(define-read-only (get-detector-stats)
    {
        total-barriers: (var-get total-barriers),
        verified-barriers: (var-get total-verified-barriers),
        next-barrier-id: (var-get next-barrier-id),
        contract-enabled: (var-get contract-enabled)
    }
)

;; Check if location is accessible for disability type
(define-read-only (is-location-accessible (lat uint) (lon uint) (disability-type (string-ascii 20)))
    ;; Simplified accessibility check
    (let 
        (
            (nearby-barriers (get-barriers-near-location lat lon u100))
        )
        (is-eq (len nearby-barriers) u0) ;; Simplified - no barriers means accessible
    )
)
