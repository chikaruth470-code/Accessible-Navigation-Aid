;; Voice Navigator Contract
;; Provide detailed voice-guided navigation instructions

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u400))
(define-constant ERR_NOT_FOUND (err u401))
(define-constant ERR_INVALID_PARAMS (err u402))
(define-constant ERR_ALREADY_EXISTS (err u403))
(define-constant ERR_SESSION_EXPIRED (err u404))
(define-constant ERR_INVALID_PROFILE (err u405))

;; Voice instruction types
(define-constant INSTRUCTION_TURN u1)
(define-constant INSTRUCTION_STRAIGHT u2)
(define-constant INSTRUCTION_LANDMARK u3)
(define-constant INSTRUCTION_HAZARD u4)
(define-constant INSTRUCTION_DESTINATION u5)
(define-constant INSTRUCTION_EMERGENCY u6)
(define-constant INSTRUCTION_ACCESSIBILITY u7)
(define-constant INSTRUCTION_CROSSING u8)

;; Voice profile types
(define-constant PROFILE_VISUAL_IMPAIRMENT u1)
(define-constant PROFILE_MOBILITY_IMPAIRMENT u2)
(define-constant PROFILE_COGNITIVE_ASSISTANCE u3)
(define-constant PROFILE_HEARING_IMPAIRMENT u4)
(define-constant PROFILE_ELDERLY_ASSISTANCE u5)
(define-constant PROFILE_GENERAL_NAVIGATION u6)

;; Language codes
(define-constant LANG_ENGLISH u1)
(define-constant LANG_SPANISH u2)
(define-constant LANG_FRENCH u3)
(define-constant LANG_GERMAN u4)
(define-constant LANG_MANDARIN u5)

;; Voice settings
(define-constant VOICE_SPEED_SLOW u1)
(define-constant VOICE_SPEED_NORMAL u2)
(define-constant VOICE_SPEED_FAST u3)

(define-constant VOICE_VOLUME_LOW u1)
(define-constant VOICE_VOLUME_NORMAL u2)
(define-constant VOICE_VOLUME_HIGH u3)

;; Data Variables
(define-data-var next-session-id uint u1)
(define-data-var next-instruction-id uint u1)
(define-data-var next-profile-id uint u1)
(define-data-var total-navigation-sessions uint u0)
(define-data-var total-voice-instructions uint u0)
(define-data-var contract-enabled bool true)

;; User voice profiles
(define-map voice-profiles
    principal ;; user address
    {
        profile-type: uint,
        preferred-language: uint,
        voice-speed: uint,
        voice-volume: uint,
        detailed-descriptions: bool,
        landmark-notifications: bool,
        hazard-alerts: bool,
        distance-units: (string-ascii 10), ;; "meters", "feet"
        time-announcements: bool,
        emergency-contact: (optional (string-ascii 100)),
        accessibility-needs: (list 10 (string-ascii 50)),
        custom-phrases: (list 5 (string-ascii 100)),
        audio-beacon-enabled: bool,
        vibration-enabled: bool,
        created-at: uint,
        last-updated: uint,
        profile-verified: bool
    }
)

;; Navigation sessions
(define-map navigation-sessions
    uint ;; session-id
    {
        user: principal,
        start-lat: uint,
        start-lon: uint,
        destination-lat: uint,
        destination-lon: uint,
        session-start-time: uint,
        session-end-time: (optional uint),
        total-instructions: uint,
        current-instruction: uint,
        session-status: (string-ascii 20), ;; "active", "paused", "completed", "cancelled"
        route-difficulty: uint, ;; 1-10
        estimated-duration: uint, ;; minutes
        actual-duration: (optional uint),
        emergency-mode: bool,
        assistance-level: uint, ;; 1-5 how much help needed
        completion-rating: (optional uint), ;; 1-5 user satisfaction
        notes: (optional (string-ascii 300))
    }
)

;; Voice instructions for navigation
(define-map voice-instructions
    uint ;; instruction-id
    {
        session-id: uint,
        instruction-type: uint,
        instruction-text: (string-ascii 500),
        audio-description: (string-ascii 800),
        landmark-reference: (optional (string-ascii 200)),
        distance-meters: uint,
        estimated-time-seconds: uint,
        coordinate-lat: uint,
        coordinate-lon: uint,
        priority-level: uint, ;; 1-5
        repeat-count: uint,
        user-acknowledged: bool,
        instruction-timestamp: uint,
        accessibility-note: (optional (string-ascii 200)),
        emergency-flag: bool,
        custom-audio-url: (optional (string-ascii 200))
    }
)

;; Audio landmarks and points of interest
(define-map audio-landmarks
    uint ;; landmark-id
    {
        latitude: uint,
        longitude: uint,
        landmark-name: (string-ascii 100),
        landmark-type: (string-ascii 50), ;; "building", "intersection", "park", etc.
        audio-description: (string-ascii 400),
        accessibility-features: (list 10 (string-ascii 50)),
        sound-characteristics: (optional (string-ascii 200)),
        tactile_features: (optional (string-ascii 200)),
        landmark-reliability: uint, ;; 1-5
        contributed-by: principal,
        verification-count: uint,
        last-verified: uint,
        seasonal-availability: bool,
        time-dependent: bool
    }
)

;; Emergency response protocols
(define-map emergency-protocols
    uint ;; protocol-id
    {
        user: principal,
        emergency-type: (string-ascii 30), ;; "medical", "safety", "lost", "panic"
        current-location-lat: uint,
        current-location-lon: uint,
        emergency-message: (string-ascii 400),
        emergency-contacts: (list 5 (string-ascii 100)),
        medical-conditions: (list 5 (string-ascii 100)),
        medication-info: (optional (string-ascii 200)),
        nearest-safe-location: (optional (string-ascii 200)),
        emergency-services-contacted: bool,
        response-time: (optional uint),
        protocol-timestamp: uint,
        resolution-status: (string-ascii 20), ;; "active", "responding", "resolved"
        resolution-notes: (optional (string-ascii 300))
    }
)

;; Audio feedback and user interactions
(define-map user-feedback
    { user: principal, session-id: uint }
    {
        instruction-clarity: uint, ;; 1-5
        audio-quality: uint, ;; 1-5
        timing-accuracy: uint, ;; 1-5
        landmark-helpfulness: uint, ;; 1-5
        overall-satisfaction: uint, ;; 1-5
        suggested-improvements: (optional (string-ascii 300)),
        technical-issues: (optional (string-ascii 200)),
        accessibility-rating: uint, ;; 1-5
        would_recommend: bool,
        feedback_timestamp: uint,
        follow_up_needed: bool
    }
)

;; Contextual audio cues
(define-map audio-cues
    uint ;; cue-id
    {
        cue-type: (string-ascii 30), ;; "approach", "arrival", "hazard", "landmark"
        trigger-distance: uint, ;; meters
        audio-message: (string-ascii 300),
        repetition-interval: uint, ;; seconds
        volume-adjustment: int, ;; -5 to +5
        priority: uint, ;; 1-10
        context-dependent: bool,
        weather-sensitive: bool,
        time_sensitive: bool,
        user-customizable: bool
    }
)

;; Route learning and adaptation
(define-map route-learning
    { user: principal, route-hash: (string-ascii 64) }
    {
        times-navigated: uint,
        success-rate: uint, ;; percentage
        average-completion-time: uint,
        preferred-instructions: (list 10 uint), ;; instruction types
        problematic-points: (list 10 uint), ;; coordinate pairs
        user-modifications: (list 5 (string-ascii 200)),
        confidence-level: uint, ;; 1-100
        last-navigated: uint,
        learning-enabled: bool,
        adaptation-score: uint
    }
)

;; Private Functions

;; Calculate instruction priority based on user profile and context
(define-private (calculate-instruction-priority (instruction-type uint) (profile-type uint) (emergency bool))
    (let 
        (
            (base-priority (if (is-eq instruction-type INSTRUCTION_HAZARD) u9
                          (if (is-eq instruction-type INSTRUCTION_EMERGENCY) u10
                          (if (is-eq instruction-type INSTRUCTION_CROSSING) u7
                          (if (is-eq instruction-type INSTRUCTION_TURN) u5 u3)))))
            (profile-modifier (if (is-eq profile-type PROFILE_VISUAL_IMPAIRMENT) u2
                             (if (is-eq profile-type PROFILE_COGNITIVE_ASSISTANCE) u1 u0)))
            (emergency-modifier (if emergency u5 u0))
        )
        (+ base-priority profile-modifier emergency-modifier)
    )
)

;; Generate contextual audio description
(define-private (generate-audio-description (instruction-type uint) (distance uint) (landmark (optional (string-ascii 200))))
    ;; Simplified description generation - would use more sophisticated logic
    (if (is-eq instruction-type INSTRUCTION_TURN)
        "Turn at the next intersection"
        (if (is-eq instruction-type INSTRUCTION_LANDMARK)
            "Landmark ahead on your route"
            "Continue straight ahead"
        )
    )
)

;; Validate voice profile parameters
(define-private (valid-voice-profile (profile-type uint) (language uint) (speed uint) (volume uint))
    (and 
        (and (>= profile-type u1) (<= profile-type u6))
        (and (>= language u1) (<= language u5))
        (and (>= speed u1) (<= speed u3))
        (and (>= volume u1) (<= volume u3))
    )
)

;; Calculate estimated instruction time
(define-private (estimate-instruction-time (distance uint) (instruction-type uint))
    ;; Simplified time estimation based on distance and instruction complexity
    (let 
        (
            (base-time (/ distance u2)) ;; roughly 2 m/s walking speed
            (complexity-modifier (if (is-eq instruction-type INSTRUCTION_CROSSING) u30
                                 (if (is-eq instruction-type INSTRUCTION_TURN) u15 u5)))
        )
        (+ base-time complexity-modifier)
    )
)

;; Public Functions

;; Create or update user voice profile
(define-public (create-voice-profile
    (profile-type uint)
    (preferred-language uint)
    (voice-speed uint)
    (voice-volume uint)
    (detailed-descriptions bool)
    (landmark-notifications bool)
    (hazard-alerts bool)
    (distance-units (string-ascii 10))
    (time-announcements bool)
    (emergency-contact (optional (string-ascii 100)))
    (accessibility-needs (list 10 (string-ascii 50)))
    (audio-beacon-enabled bool)
    (vibration-enabled bool)
)
    (begin
        (asserts! (var-get contract-enabled) (err u999))
        (asserts! (valid-voice-profile profile-type preferred-language voice-speed voice-volume) ERR_INVALID_PROFILE)
        
        (map-set voice-profiles tx-sender {
            profile-type: profile-type,
            preferred-language: preferred-language,
            voice-speed: voice-speed,
            voice-volume: voice-volume,
            detailed-descriptions: detailed-descriptions,
            landmark-notifications: landmark-notifications,
            hazard-alerts: hazard-alerts,
            distance-units: distance-units,
            time-announcements: time-announcements,
            emergency-contact: emergency-contact,
            accessibility-needs: accessibility-needs,
            custom-phrases: (list),
            audio-beacon-enabled: audio-beacon-enabled,
            vibration-enabled: vibration-enabled,
            created-at: stacks-block-height,
            last-updated: stacks-block-height,
            profile-verified: false
        })
        
        (ok true)
    )
)

;; Start new navigation session
(define-public (start-navigation-session
    (start-lat uint)
    (start-lon uint)
    (destination-lat uint)
    (destination-lon uint)
    (route-difficulty uint)
    (estimated-duration uint)
    (assistance-level uint)
)
    (let 
        (
            (session-id (var-get next-session-id))
            (user-profile (map-get? voice-profiles tx-sender))
        )
        (asserts! (var-get contract-enabled) (err u999))
        (asserts! (is-some user-profile) ERR_NOT_FOUND)
        (asserts! (and (>= route-difficulty u1) (<= route-difficulty u10)) ERR_INVALID_PARAMS)
        (asserts! (and (>= assistance-level u1) (<= assistance-level u5)) ERR_INVALID_PARAMS)
        
        (map-set navigation-sessions session-id {
            user: tx-sender,
            start-lat: start-lat,
            start-lon: start-lon,
            destination-lat: destination-lat,
            destination-lon: destination-lon,
            session-start-time: stacks-block-height,
            session-end-time: none,
            total-instructions: u0,
            current-instruction: u0,
            session-status: "active",
            route-difficulty: route-difficulty,
            estimated-duration: estimated-duration,
            actual-duration: none,
            emergency-mode: false,
            assistance-level: assistance-level,
            completion-rating: none,
            notes: none
        })
        
        (var-set next-session-id (+ session-id u1))
        (var-set total-navigation-sessions (+ (var-get total-navigation-sessions) u1))
        
        (ok session-id)
    )
)

;; Add voice instruction to navigation session
(define-public (add-voice-instruction
    (session-id uint)
    (instruction-type uint)
    (instruction-text (string-ascii 500))
    (landmark-reference (optional (string-ascii 200)))
    (distance-meters uint)
    (coordinate-lat uint)
    (coordinate-lon uint)
    (emergency-flag bool)
)
    (let 
        (
            (instruction-id (var-get next-instruction-id))
            (session (unwrap! (map-get? navigation-sessions session-id) ERR_NOT_FOUND))
            (user-profile (unwrap! (map-get? voice-profiles (get user session)) ERR_NOT_FOUND))
            (priority (calculate-instruction-priority instruction-type (get profile-type user-profile) emergency-flag))
            (estimated-time (estimate-instruction-time distance-meters instruction-type))
            (audio-desc (generate-audio-description instruction-type distance-meters landmark-reference))
        )
        (asserts! (var-get contract-enabled) (err u999))
        (asserts! (is-eq (get session-status session) "active") ERR_SESSION_EXPIRED)
        (asserts! (and (>= instruction-type u1) (<= instruction-type u8)) ERR_INVALID_PARAMS)
        
        (map-set voice-instructions instruction-id {
            session-id: session-id,
            instruction-type: instruction-type,
            instruction-text: instruction-text,
            audio-description: audio-desc,
            landmark-reference: landmark-reference,
            distance-meters: distance-meters,
            estimated-time-seconds: estimated-time,
            coordinate-lat: coordinate-lat,
            coordinate-lon: coordinate-lon,
            priority-level: priority,
            repeat-count: u0,
            user-acknowledged: false,
            instruction-timestamp: stacks-block-height,
            accessibility-note: none,
            emergency-flag: emergency-flag,
            custom-audio-url: none
        })
        
        ;; Update session instruction count
        (map-set navigation-sessions session-id 
            (merge session {
                total-instructions: (+ (get total-instructions session) u1),
                current-instruction: instruction-id
            })
        )
        
        (var-set next-instruction-id (+ instruction-id u1))
        (var-set total-voice-instructions (+ (var-get total-voice-instructions) u1))
        
        (ok instruction-id)
    )
)

;; Acknowledge voice instruction
(define-public (acknowledge-instruction (instruction-id uint))
    (let 
        (
            (instruction (unwrap! (map-get? voice-instructions instruction-id) ERR_NOT_FOUND))
        )
        (asserts! (var-get contract-enabled) (err u999))
        
        (map-set voice-instructions instruction-id 
            (merge instruction {
                user-acknowledged: true,
                repeat-count: (+ (get repeat-count instruction) u1)
            })
        )
        
        (ok true)
    )
)

;; Complete navigation session
(define-public (complete-navigation-session
    (session-id uint)
    (completion-rating uint)
    (session-notes (optional (string-ascii 300)))
)
    (let 
        (
            (session (unwrap! (map-get? navigation-sessions session-id) ERR_NOT_FOUND))
            (actual-duration (- stacks-block-height (get session-start-time session)))
        )
        (asserts! (var-get contract-enabled) (err u999))
        (asserts! (is-eq (get user session) tx-sender) ERR_UNAUTHORIZED)
        (asserts! (and (>= completion-rating u1) (<= completion-rating u5)) ERR_INVALID_PARAMS)
        
        (map-set navigation-sessions session-id 
            (merge session {
                session-status: "completed",
                session-end-time: (some stacks-block-height),
                actual-duration: (some actual-duration),
                completion-rating: (some completion-rating),
                notes: session-notes
            })
        )
        
        (ok true)
    )
)

;; Submit user feedback for session
(define-public (submit-session-feedback
    (session-id uint)
    (instruction-clarity uint)
    (audio-quality uint)
    (timing-accuracy uint)
    (landmark-helpfulness uint)
    (overall-satisfaction uint)
    (suggested-improvements (optional (string-ascii 300)))
    (accessibility-rating uint)
    (would_recommend bool)
)
    (let 
        (
            (session (unwrap! (map-get? navigation-sessions session-id) ERR_NOT_FOUND))
        )
        (asserts! (var-get contract-enabled) (err u999))
        (asserts! (is-eq (get user session) tx-sender) ERR_UNAUTHORIZED)
        (asserts! (and (>= instruction-clarity u1) (<= instruction-clarity u5)) ERR_INVALID_PARAMS)
        (asserts! (and (>= audio-quality u1) (<= audio-quality u5)) ERR_INVALID_PARAMS)
        
        (map-set user-feedback { user: tx-sender, session-id: session-id } {
            instruction-clarity: instruction-clarity,
            audio-quality: audio-quality,
            timing-accuracy: timing-accuracy,
            landmark-helpfulness: landmark-helpfulness,
            overall-satisfaction: overall-satisfaction,
            suggested-improvements: suggested-improvements,
            technical-issues: none,
            accessibility-rating: accessibility-rating,
            would_recommend: would_recommend,
            feedback_timestamp: stacks-block-height,
            follow_up_needed: false
        })
        
        (ok true)
    )
)

;; Add audio landmark
(define-public (add-audio-landmark
    (latitude uint)
    (longitude uint)
    (landmark-name (string-ascii 100))
    (landmark-type (string-ascii 50))
    (audio-description (string-ascii 400))
    (accessibility-features (list 10 (string-ascii 50)))
    (sound-characteristics (optional (string-ascii 200)))
    (tactile_features (optional (string-ascii 200)))
)
    (let 
        (
            (landmark-id (var-get next-instruction-id)) ;; Reusing counter
        )
        (asserts! (var-get contract-enabled) (err u999))
        (asserts! (> (len landmark-name) u0) ERR_INVALID_PARAMS)
        (asserts! (> (len audio-description) u0) ERR_INVALID_PARAMS)
        
        (map-set audio-landmarks landmark-id {
            latitude: latitude,
            longitude: longitude,
            landmark-name: landmark-name,
            landmark-type: landmark-type,
            audio-description: audio-description,
            accessibility-features: accessibility-features,
            sound-characteristics: sound-characteristics,
            tactile_features: tactile_features,
            landmark-reliability: u3, ;; Default moderate reliability
            contributed-by: tx-sender,
            verification-count: u1,
            last-verified: stacks-block-height,
            seasonal-availability: true,
            time-dependent: false
        })
        
        (ok landmark-id)
    )
)

;; Trigger emergency protocol
(define-public (trigger-emergency
    (emergency-type (string-ascii 30))
    (current-location-lat uint)
    (current-location-lon uint)
    (emergency-message (string-ascii 400))
    (medical-conditions (list 5 (string-ascii 100)))
)
    (let 
        (
            (protocol-id (var-get next-instruction-id)) ;; Reusing counter
            (user-profile (map-get? voice-profiles tx-sender))
            (emergency-contacts (match user-profile
                                profile (list (default-to "911" (get emergency-contact profile)))
                                (list "911")))
        )
        (asserts! (var-get contract-enabled) (err u999))
        (asserts! (> (len emergency-message) u0) ERR_INVALID_PARAMS)
        
        (map-set emergency-protocols protocol-id {
            user: tx-sender,
            emergency-type: emergency-type,
            current-location-lat: current-location-lat,
            current-location-lon: current-location-lon,
            emergency-message: emergency-message,
            emergency-contacts: emergency-contacts,
            medical-conditions: medical-conditions,
            medication-info: none,
            nearest-safe-location: none,
            emergency-services-contacted: false,
            response-time: none,
            protocol-timestamp: stacks-block-height,
            resolution-status: "active",
            resolution-notes: none
        })
        
        (ok protocol-id)
    )
)

;; Read-Only Functions

;; Get user voice profile
(define-read-only (get-voice-profile (user principal))
    (map-get? voice-profiles user)
)

;; Get navigation session
(define-read-only (get-navigation-session (session-id uint))
    (map-get? navigation-sessions session-id)
)

;; Get voice instruction
(define-read-only (get-voice-instruction (instruction-id uint))
    (map-get? voice-instructions instruction-id)
)

;; Get audio landmark
(define-read-only (get-audio-landmark (landmark-id uint))
    (map-get? audio-landmarks landmark-id)
)

;; Get user feedback
(define-read-only (get-user-feedback (user principal) (session-id uint))
    (map-get? user-feedback { user: user, session-id: session-id })
)

;; Get emergency protocol
(define-read-only (get-emergency-protocol (protocol-id uint))
    (map-get? emergency-protocols protocol-id)
)

;; Get active sessions for user
(define-read-only (get-user-active-sessions (user principal))
    ;; Simplified - would normally query all active sessions for user
    (list u1 u2) ;; Example session IDs
)

;; Get instructions for session
(define-read-only (get-session-instructions (session-id uint))
    ;; Simplified - would return all instructions for session
    (list u1 u2 u3) ;; Example instruction IDs
)

;; Get landmarks near location
(define-read-only (get-landmarks-near-location (lat uint) (lon uint) (radius uint))
    ;; Simplified - would do geospatial query
    (list u1 u2) ;; Example landmark IDs
)

;; Get contract statistics
(define-read-only (get-navigator-stats)
    {
        total-sessions: (var-get total-navigation-sessions),
        total-instructions: (var-get total-voice-instructions),
        next-session-id: (var-get next-session-id),
        contract-enabled: (var-get contract-enabled)
    }
)

;; Check if user has voice profile
(define-read-only (user-has-voice-profile (user principal))
    (is-some (map-get? voice-profiles user))
)
