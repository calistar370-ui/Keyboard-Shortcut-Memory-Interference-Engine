;; title: vim-modal-editing-trauma-inducer
;; version: 1.0.0
;; summary: Traps users in insert mode during presentations while making escape key mysteriously unresponsive
;; description: This contract specializes in creating vim-specific nightmares through modal state manipulation,
;; escape key suppression, and command sequence scrambling for maximum editing trauma

;; traits
;;

;; token definitions
;;

;; constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u200))
(define-constant ERR_INVALID_MODE (err u201))
(define-constant ERR_SESSION_NOT_FOUND (err u202))
(define-constant ERR_TRAUMA_NOT_INITIALIZED (err u203))
(define-constant ERR_INVALID_TRAUMA_LEVEL (err u204))
(define-constant ERR_MAXIMUM_SESSIONS_REACHED (err u205))
(define-constant ERR_ESCAPE_SUPPRESSION_ACTIVE (err u206))
(define-constant ERR_INVALID_COMMAND_SEQUENCE (err u207))
(define-constant ERR_PRESENTATION_MODE_LOCKED (err u208))

(define-constant MAX_COMMAND_LENGTH u100)
(define-constant MAX_SESSION_NAME_LENGTH u50)
(define-constant MAX_ACTIVE_SESSIONS u25)
(define-constant ESCAPE_SUPPRESSION_DURATION u15)
(define-constant DEFAULT_TRAUMA_LEVEL u6)
(define-constant MAX_TRAUMA_LEVEL u10)
(define-constant INSERT_MODE_TRAP_PROBABILITY u80)
(define-constant PRESENTATION_MODE_MULTIPLIER u3)

;; Vim mode constants
(define-constant VIM_MODE_NORMAL u0)
(define-constant VIM_MODE_INSERT u1)
(define-constant VIM_MODE_VISUAL u2)
(define-constant VIM_MODE_COMMAND u3)
(define-constant VIM_MODE_REPLACE u4)

;; data vars
(define-data-var trauma-system-initialized bool false)
(define-data-var total-trauma-events uint u0)
(define-data-var global-trauma-level uint DEFAULT_TRAUMA_LEVEL)
(define-data-var active-vim-sessions uint u0)
(define-data-var presentation-mode-active bool false)
(define-data-var total-escape-suppressions uint u0)
(define-data-var total-mode-traps uint u0)
(define-data-var chaos-amplification-factor uint u2)

;; data maps
;; Maps vim session to its current traumatic state
(define-map vim-session-states
  { session-id: (string-ascii 50) }
  {
    current-mode: uint,
    intended-mode: uint,
    escape-suppressed: bool,
    escape-suppression-ends: uint,
    insert-mode-trapped: bool,
    trap-duration: uint,
    trauma-level: uint,
    user: principal,
    presentation-mode: bool
  }
)

;; Maps command sequences to their scrambled versions
(define-map command-scrambling
  { original-command: (string-ascii 100) }
  {
    scrambled-command: (string-ascii 100),
    scramble-probability: uint,
    trauma-weight: uint,
    activation-contexts: (list 5 uint),
    success-count: uint,
    last-triggered: uint
  }
)

;; Maps user principals to their vim trauma statistics
(define-map user-trauma-stats
  { user: principal }
  {
    total-mode-traps: uint,
    total-escape-suppressions: uint,
    total-command-scrambles: uint,
    max-consecutive-traps: uint,
    current-trap-streak: uint,
    trauma-tolerance: uint,
    preferred-trauma-level: uint,
    presentation-trauma-count: uint
  }
)

;; Maps trauma events to detailed logs
(define-map trauma-event-log
  { event-id: uint }
  {
    event-type: uint, ;; 0=mode-trap, 1=escape-suppress, 2=command-scramble
    affected-user: principal,
    session-involved: (string-ascii 50),
    trauma-intensity: uint,
    duration: uint,
    presentation-mode: bool,
    block-height: uint,
    recovery-time: uint
  }
)

;; Maps presentation contexts to enhanced trauma settings
(define-map presentation-contexts
  { context-id: (string-ascii 50) }
  {
    active-participants: uint,
    trauma-multiplier: uint,
    maximum-embarrassment-mode: bool,
    auto-trap-probability: uint,
    escape-suppression-length: uint,
    command-scramble-rate: uint
  }
)

;; public functions

;; Initialize the vim trauma system
(define-public (initialize-trauma-system)
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (not (var-get trauma-system-initialized)) ERR_TRAUMA_NOT_INITIALIZED)
    (var-set trauma-system-initialized true)
    (var-set total-trauma-events u0)
    (ok "Vim trauma system initialized successfully")
  )
)

;; Create a new vim editing session
(define-public (create-vim-session 
  (session-name (string-ascii 50)) 
  (user principal) 
  (initial-trauma-level uint)
  (is-presentation bool))
  (let (
    (current-sessions (var-get active-vim-sessions))
  )
    (asserts! (var-get trauma-system-initialized) ERR_TRAUMA_NOT_INITIALIZED)
    (asserts! (< current-sessions MAX_ACTIVE_SESSIONS) ERR_MAXIMUM_SESSIONS_REACHED)
    (asserts! (<= initial-trauma-level MAX_TRAUMA_LEVEL) ERR_INVALID_TRAUMA_LEVEL)
    
    ;; Create vim session with normal mode as default
    (map-set vim-session-states
      { session-id: session-name }
      {
        current-mode: VIM_MODE_NORMAL,
        intended-mode: VIM_MODE_NORMAL,
        escape-suppressed: false,
        escape-suppression-ends: u0,
        insert-mode-trapped: false,
        trap-duration: u0,
        trauma-level: initial-trauma-level,
        user: user,
        presentation-mode: is-presentation
      }
    )
    
    ;; Initialize user stats if needed
    (match (map-get? user-trauma-stats { user: user })
      existing-stats
        true ;; User already exists
      (map-set user-trauma-stats
        { user: user }
        {
          total-mode-traps: u0,
          total-escape-suppressions: u0,
          total-command-scrambles: u0,
          max-consecutive-traps: u0,
          current-trap-streak: u0,
          trauma-tolerance: DEFAULT_TRAUMA_LEVEL,
          preferred-trauma-level: DEFAULT_TRAUMA_LEVEL,
          presentation-trauma-count: u0
        }
      )
    )
    
    (var-set active-vim-sessions (+ current-sessions u1))
    (if is-presentation (var-set presentation-mode-active true) true)
    (ok session-name)
  )
)

;; Trap user in insert mode (the classic vim nightmare)
(define-public (trap-in-insert-mode (session-name (string-ascii 50)) (trap-duration uint))
  (let (
    (session-data (unwrap! (map-get? vim-session-states { session-id: session-name }) ERR_SESSION_NOT_FOUND))
    (event-id (+ (var-get total-trauma-events) u1))
    (current-block stacks-block-height)
    (trauma-multiplier (if (get presentation-mode session-data) PRESENTATION_MODE_MULTIPLIER u1))
    (effective-duration (* trap-duration trauma-multiplier))
  )
    (asserts! (var-get trauma-system-initialized) ERR_TRAUMA_NOT_INITIALIZED)
    (asserts! (not (get insert-mode-trapped session-data)) ERR_PRESENTATION_MODE_LOCKED)
    
    ;; Force into insert mode and trap
    (map-set vim-session-states
      { session-id: session-name }
      (merge session-data {
        current-mode: VIM_MODE_INSERT,
        intended-mode: VIM_MODE_NORMAL,
        insert-mode-trapped: true,
        trap-duration: effective-duration
      })
    )
    
    ;; Update user statistics
    (match (map-get? user-trauma-stats { user: (get user session-data) })
      user-stats
        (map-set user-trauma-stats
          { user: (get user session-data) }
          (merge user-stats {
            total-mode-traps: (+ (get total-mode-traps user-stats) u1),
            current-trap-streak: (+ (get current-trap-streak user-stats) u1),
            presentation-trauma-count: (if (get presentation-mode session-data)
              (+ (get presentation-trauma-count user-stats) u1)
              (get presentation-trauma-count user-stats)
            )
          })
        )
      true ;; Should not reach here due to session creation
    )
    
    ;; Log the trauma event
    (map-set trauma-event-log
      { event-id: event-id }
      {
        event-type: u0, ;; mode-trap
        affected-user: (get user session-data),
        session-involved: session-name,
        trauma-intensity: (* (get trauma-level session-data) trauma-multiplier),
        duration: effective-duration,
        presentation-mode: (get presentation-mode session-data),
        block-height: current-block,
        recovery-time: u0
      }
    )
    
    (var-set total-trauma-events event-id)
    (var-set total-mode-traps (+ (var-get total-mode-traps) u1))
    
    (ok {
      trapped-in-mode: VIM_MODE_INSERT,
      duration: effective-duration,
      presentation-multiplier: trauma-multiplier,
      trauma-event-id: event-id
    })
  )
)

;; Suppress escape key functionality
(define-public (suppress-escape-key (session-name (string-ascii 50)))
  (let (
    (session-data (unwrap! (map-get? vim-session-states { session-id: session-name }) ERR_SESSION_NOT_FOUND))
    (event-id (+ (var-get total-trauma-events) u1))
    (current-block stacks-block-height)
    (suppression-duration (if (get presentation-mode session-data) 
      (* ESCAPE_SUPPRESSION_DURATION PRESENTATION_MODE_MULTIPLIER)
      ESCAPE_SUPPRESSION_DURATION
    ))
  )
    (asserts! (var-get trauma-system-initialized) ERR_TRAUMA_NOT_INITIALIZED)
    (asserts! (not (get escape-suppressed session-data)) ERR_ESCAPE_SUPPRESSION_ACTIVE)
    
    ;; Activate escape suppression
    (map-set vim-session-states
      { session-id: session-name }
      (merge session-data {
        escape-suppressed: true,
        escape-suppression-ends: (+ current-block suppression-duration)
      })
    )
    
    ;; Update user statistics
    (match (map-get? user-trauma-stats { user: (get user session-data) })
      user-stats
        (map-set user-trauma-stats
          { user: (get user session-data) }
          (merge user-stats {
            total-escape-suppressions: (+ (get total-escape-suppressions user-stats) u1)
          })
        )
      true
    )
    
    ;; Log the trauma event
    (map-set trauma-event-log
      { event-id: event-id }
      {
        event-type: u1, ;; escape-suppress
        affected-user: (get user session-data),
        session-involved: session-name,
        trauma-intensity: (get trauma-level session-data),
        duration: suppression-duration,
        presentation-mode: (get presentation-mode session-data),
        block-height: current-block,
        recovery-time: (+ current-block suppression-duration)
      }
    )
    
    (var-set total-trauma-events event-id)
    (var-set total-escape-suppressions (+ (var-get total-escape-suppressions) u1))
    
    (ok {
      suppression-duration: suppression-duration,
      recovery-block: (+ current-block suppression-duration),
      trauma-event-id: event-id
    })
  )
)

;; Register command scrambling pattern
(define-public (register-command-scramble 
  (original (string-ascii 100)) 
  (scrambled (string-ascii 100)) 
  (probability uint)
  (trauma-weight uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (var-get trauma-system-initialized) ERR_TRAUMA_NOT_INITIALIZED)
    (asserts! (and (> (len original) u0) (<= (len original) MAX_COMMAND_LENGTH)) ERR_INVALID_COMMAND_SEQUENCE)
    (asserts! (<= probability u100) ERR_INVALID_TRAUMA_LEVEL)
    (asserts! (<= trauma-weight MAX_TRAUMA_LEVEL) ERR_INVALID_TRAUMA_LEVEL)
    
    (map-set command-scrambling
      { original-command: original }
      {
        scrambled-command: scrambled,
        scramble-probability: probability,
        trauma-weight: trauma-weight,
        activation-contexts: (list VIM_MODE_NORMAL VIM_MODE_INSERT),
        success-count: u0,
        last-triggered: u0
      }
    )
    
    (ok "Command scrambling pattern registered")
  )
)

;; read only functions

;; Get vim session state
(define-read-only (get-session-state (session-name (string-ascii 50)))
  (map-get? vim-session-states { session-id: session-name })
)

;; Get user trauma statistics
(define-read-only (get-user-trauma-stats (user principal))
  (map-get? user-trauma-stats { user: user })
)

;; Get trauma system status
(define-read-only (get-trauma-system-status)
  {
    trauma-initialized: (var-get trauma-system-initialized),
    global-trauma-level: (var-get global-trauma-level),
    total-trauma-events: (var-get total-trauma-events),
    active-vim-sessions: (var-get active-vim-sessions),
    presentation-mode-active: (var-get presentation-mode-active),
    total-escape-suppressions: (var-get total-escape-suppressions),
    total-mode-traps: (var-get total-mode-traps)
  }
)

;; Get trauma event details
(define-read-only (get-trauma-event (event-id uint))
  (map-get? trauma-event-log { event-id: event-id })
)

;; Get command scrambling pattern
(define-read-only (get-command-scrambling (command (string-ascii 100)))
  (map-get? command-scrambling { original-command: command })
)

;; Check if escape key is currently suppressed for session
(define-read-only (is-escape-suppressed (session-name (string-ascii 50)))
  (match (map-get? vim-session-states { session-id: session-name })
    session-data
      (and 
        (get escape-suppressed session-data)
        (> (get escape-suppression-ends session-data) stacks-block-height)
      )
    false
  )
)

;; private functions

;; Calculate trauma amplification based on context
(define-private (calculate-trauma-amplification (session-name (string-ascii 50)))
  (match (map-get? vim-session-states { session-id: session-name })
    session-data
      (let (
        (base-amplification u1)
        (presentation-multiplier (if (get presentation-mode session-data) PRESENTATION_MODE_MULTIPLIER u1))
        (trauma-level-factor (get trauma-level session-data))
        (global-factor (var-get chaos-amplification-factor))
      )
        (* (* base-amplification presentation-multiplier) (* trauma-level-factor global-factor))
      )
    u1
  )
)

;; Generate mode confusion for maximum disorientation
(define-private (generate-mode-confusion (intended-mode uint) (trauma-level uint))
  (let (
    (confusion-factor (* trauma-level u13))
    (mode-offset (mod confusion-factor u5))
  )
    (if (< mode-offset u5)
      mode-offset
      intended-mode
    )
  )
)
