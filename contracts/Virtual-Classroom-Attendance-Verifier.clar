(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-input (err u104))
(define-constant err-session-not-active (err u105))
(define-constant err-already-marked (err u106))
(define-constant err-session-ended (err u107))
(define-constant err-not-enrolled (err u108))
(define-constant err-policy-not-set (err u109))
(define-constant err-insufficient-attendance (err u110))
(define-data-var next-classroom-id uint u1)
(define-data-var next-session-id uint u1)

(define-map classrooms
  { classroom-id: uint }
  {
    instructor: principal,
    name: (string-ascii 50),
    description: (string-ascii 200),
    created-at: uint,
    is-active: bool
  }
)

(define-map classroom-students
  { classroom-id: uint, student: principal }
  {
    enrolled-at: uint,
    total-sessions: uint,
    attended-sessions: uint
  }
)

(define-map attendance-sessions
  { session-id: uint }
  {
    classroom-id: uint,
    instructor: principal,
    session-name: (string-ascii 50),
    start-block: uint,
    end-block: uint,
    attendance-window: uint,
    is-active: bool
  }
)

(define-map session-attendance
  { session-id: uint, student: principal }
  {
    marked-at: uint,
    verification-code: (string-ascii 20),
    status: (string-ascii 10)
  }
)

(define-map instructor-classrooms
  { instructor: principal, classroom-id: uint }
  { created-at: uint }
)

(define-map classroom-completion-policies
  { classroom-id: uint }
  { min-attendance-rate: uint }
)

(define-map classroom-completions
  { classroom-id: uint, student: principal }
  {
    is-complete: bool,
    marked-at: uint
  }
)

(define-map student-streaks
  { classroom-id: uint, student: principal }
  {
    current-streak: uint,
    longest-streak: uint,
    last-session-id: uint
  }
)
(define-public (create-classroom (name (string-ascii 50)) (description (string-ascii 200)))
  (let
    (
      (classroom-id (var-get next-classroom-id))
      (current-block stacks-block-height)
    )
    (asserts! (> (len name) u0) err-invalid-input)
    (map-set classrooms
      { classroom-id: classroom-id }
      {
        instructor: tx-sender,
        name: name,
        description: description,
        created-at: current-block,
        is-active: true
      }
    )
    (map-set instructor-classrooms
      { instructor: tx-sender, classroom-id: classroom-id }
      { created-at: current-block }
    )
    (var-set next-classroom-id (+ classroom-id u1))
    (ok classroom-id)
  )
)

(define-public (enroll-student (classroom-id uint) (student principal))
  (let
    (
      (classroom (unwrap! (map-get? classrooms { classroom-id: classroom-id }) err-not-found))
      (current-block stacks-block-height)
    )
    (asserts! (is-eq tx-sender (get instructor classroom)) err-unauthorized)
    (asserts! (get is-active classroom) err-session-not-active)
    (asserts! (is-none (map-get? classroom-students { classroom-id: classroom-id, student: student })) err-already-exists)
    (map-set classroom-students
      { classroom-id: classroom-id, student: student }
      {
        enrolled-at: current-block,
        total-sessions: u0,
        attended-sessions: u0
      }
    )
    (ok true)
  )
)

(define-public (create-attendance-session (classroom-id uint) (session-name (string-ascii 50)) (duration-blocks uint))
  (let
    (
      (classroom (unwrap! (map-get? classrooms { classroom-id: classroom-id }) err-not-found))
      (session-id (var-get next-session-id))
      (current-block stacks-block-height)
      (end-block (+ current-block duration-blocks))
    )
    (asserts! (is-eq tx-sender (get instructor classroom)) err-unauthorized)
    (asserts! (get is-active classroom) err-session-not-active)
    (asserts! (> (len session-name) u0) err-invalid-input)
    (asserts! (> duration-blocks u0) err-invalid-input)
    (map-set attendance-sessions
      { session-id: session-id }
      {
        classroom-id: classroom-id,
        instructor: tx-sender,
        session-name: session-name,
        start-block: current-block,
        end-block: end-block,
        attendance-window: duration-blocks,
        is-active: true
      }
    )
    (var-set next-session-id (+ session-id u1))
    (ok session-id)
  )
)

(define-public (mark-attendance (session-id uint) (verification-code (string-ascii 20)))
  (let
    (
      (session (unwrap! (map-get? attendance-sessions { session-id: session-id }) err-not-found))
      (current-block stacks-block-height)
      (student-record (unwrap! (map-get? classroom-students 
        { classroom-id: (get classroom-id session), student: tx-sender }) err-not-enrolled))
    )
    (asserts! (get is-active session) err-session-not-active)
    (asserts! (<= current-block (get end-block session)) err-session-ended)
    (asserts! (is-none (map-get? session-attendance { session-id: session-id, student: tx-sender })) err-already-marked)
    (asserts! (> (len verification-code) u0) err-invalid-input)
    (map-set session-attendance
      { session-id: session-id, student: tx-sender }
      {
        marked-at: current-block,
        verification-code: verification-code,
        status: "present"
      }
    )
    (map-set classroom-students
      { classroom-id: (get classroom-id session), student: tx-sender }
      {
        enrolled-at: (get enrolled-at student-record),
        total-sessions: (+ (get total-sessions student-record) u1),
        attended-sessions: (+ (get attended-sessions student-record) u1)
      }
    )
    (ok true)
  )
)

(define-public (close-attendance-session (session-id uint))
  (let
    (
      (session (unwrap! (map-get? attendance-sessions { session-id: session-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get instructor session)) err-unauthorized)
    (asserts! (get is-active session) err-session-not-active)
    (map-set attendance-sessions
      { session-id: session-id }
      (merge session { is-active: false })
    )
    (ok true)
  )
)

(define-public (update-classroom-status (classroom-id uint) (is-active bool))
  (let
    (
      (classroom (unwrap! (map-get? classrooms { classroom-id: classroom-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get instructor classroom)) err-unauthorized)
    (map-set classrooms
      { classroom-id: classroom-id }
      (merge classroom { is-active: is-active })
    )
    (ok true)
  )
)

(define-public (set-classroom-completion-policy (classroom-id uint) (min-attendance-rate uint))
  (let
    (
      (classroom (unwrap! (map-get? classrooms { classroom-id: classroom-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get instructor classroom)) err-unauthorized)
    (asserts! (<= min-attendance-rate u100) err-invalid-input)
    (map-set classroom-completion-policies
      { classroom-id: classroom-id }
      { min-attendance-rate: min-attendance-rate }
    )
    (ok true)
  )
)

(define-public (mark-classroom-complete (classroom-id uint) (student principal))
  (let
    (
      (classroom (unwrap! (map-get? classrooms { classroom-id: classroom-id }) err-not-found))
      (policy (unwrap! (map-get? classroom-completion-policies { classroom-id: classroom-id }) err-policy-not-set))
      (student-record (unwrap! (map-get? classroom-students { classroom-id: classroom-id, student: student }) err-not-enrolled))
      (attendance-rate (get-student-attendance-rate classroom-id student))
      (current-block stacks-block-height)
    )
    (asserts! (is-eq tx-sender (get instructor classroom)) err-unauthorized)
    (asserts! (>= attendance-rate (get min-attendance-rate policy)) err-insufficient-attendance)
    (map-set classroom-completions
      { classroom-id: classroom-id, student: student }
      {
        is-complete: true,
        marked-at: current-block
      }
    )
    (ok true)
  )
)

(define-read-only (get-classroom-completion-policy (classroom-id uint))
  (map-get? classroom-completion-policies { classroom-id: classroom-id })
)

(define-read-only (get-classroom-completion (classroom-id uint) (student principal))
  (map-get? classroom-completions { classroom-id: classroom-id, student: student })
)

(define-read-only (has-classroom-completion (classroom-id uint) (student principal))
  (is-some (map-get? classroom-completions { classroom-id: classroom-id, student: student }))
)
(define-read-only (get-classroom (classroom-id uint))
  (map-get? classrooms { classroom-id: classroom-id })
)

(define-read-only (get-student-enrollment (classroom-id uint) (student principal))
  (map-get? classroom-students { classroom-id: classroom-id, student: student })
)

(define-read-only (get-attendance-session (session-id uint))
  (map-get? attendance-sessions { session-id: session-id })
)

(define-read-only (get-attendance-record (session-id uint) (student principal))
  (map-get? session-attendance { session-id: session-id, student: student })
)

(define-read-only (verify-attendance (session-id uint) (student principal) (verification-code (string-ascii 20)))
  (match (map-get? session-attendance { session-id: session-id, student: student })
    attendance-record
    (is-eq (get verification-code attendance-record) verification-code)
    false
  )
)

(define-read-only (get-student-attendance-rate (classroom-id uint) (student principal))
  (match (map-get? classroom-students { classroom-id: classroom-id, student: student })
    student-record
    (if (is-eq (get total-sessions student-record) u0)
      u0
      (/ (* (get attended-sessions student-record) u100) (get total-sessions student-record))
    )
    u0
  )
)

(define-read-only (is-session-active (session-id uint))
  (match (map-get? attendance-sessions { session-id: session-id })
    session
    (and 
      (get is-active session)
      (<= stacks-block-height (get end-block session))
    )
    false
  )
)

(define-read-only (get-current-block)
  stacks-block-height
)

(define-read-only (is-enrollment-valid (classroom-id uint) (student principal))
  (is-some (map-get? classroom-students { classroom-id: classroom-id, student: student }))
)

(define-public (update-attendance-streak (classroom-id uint) (session-id uint) (student principal))
  (let
    (
      (classroom (unwrap! (map-get? classrooms { classroom-id: classroom-id }) err-not-found))
      (session (unwrap! (map-get? attendance-sessions { session-id: session-id }) err-not-found))
      (attendance (unwrap! (map-get? session-attendance { session-id: session-id, student: student }) err-not-found))
      (existing-streak (default-to 
        { current-streak: u0, longest-streak: u0, last-session-id: u0 }
        (map-get? student-streaks { classroom-id: classroom-id, student: student })))
      (last-session (get last-session-id existing-streak))
      (is-consecutive (or (is-eq last-session u0) (is-eq last-session (- session-id u1))))
      (new-current-streak (if is-consecutive (+ (get current-streak existing-streak) u1) u1))
      (new-longest-streak (if (> new-current-streak (get longest-streak existing-streak)) 
        new-current-streak 
        (get longest-streak existing-streak)))
    )
    (asserts! (is-eq tx-sender (get instructor classroom)) err-unauthorized)
    (asserts! (is-eq (get classroom-id session) classroom-id) err-invalid-input)
    (map-set student-streaks
      { classroom-id: classroom-id, student: student }
      {
        current-streak: new-current-streak,
        longest-streak: new-longest-streak,
        last-session-id: session-id
      }
    )
    (ok { current-streak: new-current-streak, longest-streak: new-longest-streak })
  )
)

(define-public (reset-student-streak (classroom-id uint) (student principal))
  (let
    (
      (classroom (unwrap! (map-get? classrooms { classroom-id: classroom-id }) err-not-found))
      (existing-streak (unwrap! (map-get? student-streaks { classroom-id: classroom-id, student: student }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get instructor classroom)) err-unauthorized)
    (map-set student-streaks
      { classroom-id: classroom-id, student: student }
      {
        current-streak: u0,
        longest-streak: (get longest-streak existing-streak),
        last-session-id: u0
      }
    )
    (ok true)
  )
)

(define-read-only (get-student-streak (classroom-id uint) (student principal))
  (map-get? student-streaks { classroom-id: classroom-id, student: student })
)

(define-read-only (get-student-current-streak (classroom-id uint) (student principal))
  (match (map-get? student-streaks { classroom-id: classroom-id, student: student })
    streak-data (get current-streak streak-data)
    u0
  )
)

(define-read-only (get-student-longest-streak (classroom-id uint) (student principal))
  (match (map-get? student-streaks { classroom-id: classroom-id, student: student })
    streak-data (get longest-streak streak-data)
    u0
  )
)
