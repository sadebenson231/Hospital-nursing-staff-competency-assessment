;; Hospital Nursing Staff Competency Assessment System
;; Evaluates clinical skills, documents validation, and ensures nursing competence

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-nurse (err u103))
(define-constant err-invalid-competency (err u104))
(define-constant err-invalid-assessment (err u105))
(define-constant err-already-exists (err u106))
(define-constant err-invalid-score (err u107))
(define-constant err-not-evaluator (err u108))

;; Data Variables
(define-data-var nurse-nonce uint u0)
(define-data-var competency-nonce uint u0)
(define-data-var assessment-nonce uint u0)
(define-data-var validation-nonce uint u0)
(define-data-var education-nonce uint u0)

;; Data Maps

;; Nurses Map
(define-map nurses
  { nurse-id: uint }
  {
    nurse-principal: principal,
    name: (string-ascii 100),
    license-number: (string-ascii 50),
    credentials: (string-ascii 100),
    department: (string-ascii 50),
    hire-date: uint,
    status: (string-ascii 20)
  }
)

;; Competency Standards Map
(define-map competencies
  { competency-id: uint }
  {
    name: (string-ascii 100),
    description: (string-ascii 300),
    category: (string-ascii 30),
    department: (string-ascii 50),
    validity-period: uint,
    required-score: uint,
    created-by: principal
  }
)

;; Assessment Records Map
(define-map assessments
  { assessment-id: uint }
  {
    nurse-id: uint,
    competency-id: uint,
    assessment-date: uint,
    evaluator: principal,
    score: uint,
    passed: bool,
    notes: (string-ascii 300),
    next-assessment-due: uint
  }
)

;; Skill Validations Map
(define-map skill-validations
  { validation-id: uint }
  {
    nurse-id: uint,
    skill-name: (string-ascii 100),
    validation-date: uint,
    level: (string-ascii 20),
    evaluator: principal,
    expiration-date: uint,
    valid: bool
  }
)

;; Education Records Map
(define-map education-records
  { education-id: uint }
  {
    nurse-id: uint,
    course-name: (string-ascii 150),
    completion-date: uint,
    hours: uint,
    competency-id: uint,
    provider: (string-ascii 100)
  }
)

;; Authorized Evaluators Map
(define-map authorized-evaluators
  { evaluator: principal }
  { authorized: bool, added-date: uint, specialty: (string-ascii 50) }
)

;; Nurse Assessment Count
(define-map nurse-assessment-count
  { nurse-id: uint }
  { count: uint }
)

;; Nurse Education Hours
(define-map nurse-education-hours
  { nurse-id: uint }
  { total-hours: uint }
)

;; Authorization Functions

(define-public (add-evaluator (evaluator principal) (specialty (string-ascii 50)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set authorized-evaluators
      { evaluator: evaluator }
      { authorized: true, added-date: block-height, specialty: specialty }
    ))
  )
)

(define-public (remove-evaluator (evaluator principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set authorized-evaluators
      { evaluator: evaluator }
      { authorized: false, added-date: block-height, specialty: "" }
    ))
  )
)

(define-read-only (is-authorized-evaluator (evaluator principal))
  (default-to false
    (get authorized (map-get? authorized-evaluators { evaluator: evaluator }))
  )
)

;; Nurse Management Functions

(define-public (register-nurse
  (nurse-principal principal)
  (name (string-ascii 100))
  (license-number (string-ascii 50))
  (credentials (string-ascii 100))
  (department (string-ascii 50)))
  (let
    (
      (nurse-id (+ (var-get nurse-nonce) u1))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> (len name) u0) err-invalid-nurse)
    (var-set nurse-nonce nurse-id)
    (map-set nurses
      { nurse-id: nurse-id }
      {
        nurse-principal: nurse-principal,
        name: name,
        license-number: license-number,
        credentials: credentials,
        department: department,
        hire-date: block-height,
        status: "active"
      }
    )
    (map-set nurse-assessment-count { nurse-id: nurse-id } { count: u0 })
    (map-set nurse-education-hours { nurse-id: nurse-id } { total-hours: u0 })
    (ok nurse-id)
  )
)

(define-public (update-nurse-status (nurse-id uint) (new-status (string-ascii 20)))
  (let
    (
      (nurse (unwrap! (map-get? nurses { nurse-id: nurse-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set nurses
      { nurse-id: nurse-id }
      (merge nurse { status: new-status })
    ))
  )
)

(define-read-only (get-nurse (nurse-id uint))
  (ok (unwrap! (map-get? nurses { nurse-id: nurse-id }) err-not-found))
)

;; Competency Standard Functions

(define-public (define-competency
  (name (string-ascii 100))
  (description (string-ascii 300))
  (category (string-ascii 30))
  (department (string-ascii 50))
  (validity-period uint)
  (required-score uint))
  (let
    (
      (competency-id (+ (var-get competency-nonce) u1))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> (len name) u0) err-invalid-competency)
    (asserts! (<= required-score u100) err-invalid-score)
    (var-set competency-nonce competency-id)
    (map-set competencies
      { competency-id: competency-id }
      {
        name: name,
        description: description,
        category: category,
        department: department,
        validity-period: validity-period,
        required-score: required-score,
        created-by: tx-sender
      }
    )
    (ok competency-id)
  )
)

(define-read-only (get-competency (competency-id uint))
  (ok (unwrap! (map-get? competencies { competency-id: competency-id }) err-not-found))
)

;; Assessment Functions

(define-public (record-assessment
  (nurse-id uint)
  (competency-id uint)
  (score uint)
  (notes (string-ascii 300)))
  (let
    (
      (assessment-id (+ (var-get assessment-nonce) u1))
      (nurse (unwrap! (map-get? nurses { nurse-id: nurse-id }) err-invalid-nurse))
      (competency (unwrap! (map-get? competencies { competency-id: competency-id }) err-invalid-competency))
      (passed (>= score (get required-score competency)))
      (validity-period (get validity-period competency))
      (next-due (+ block-height validity-period))
      (current-count (get count (default-to { count: u0 } (map-get? nurse-assessment-count { nurse-id: nurse-id }))))
    )
    (asserts! (is-authorized-evaluator tx-sender) err-not-evaluator)
    (asserts! (<= score u100) err-invalid-score)
    (var-set assessment-nonce assessment-id)
    (map-set assessments
      { assessment-id: assessment-id }
      {
        nurse-id: nurse-id,
        competency-id: competency-id,
        assessment-date: block-height,
        evaluator: tx-sender,
        score: score,
        passed: passed,
        notes: notes,
        next-assessment-due: next-due
      }
    )
    (map-set nurse-assessment-count
      { nurse-id: nurse-id }
      { count: (+ current-count u1) }
    )
    (ok assessment-id)
  )
)

(define-read-only (get-assessment (assessment-id uint))
  (ok (unwrap! (map-get? assessments { assessment-id: assessment-id }) err-not-found))
)

(define-read-only (get-nurse-assessment-count (nurse-id uint))
  (ok (default-to { count: u0 } (map-get? nurse-assessment-count { nurse-id: nurse-id })))
)

;; Skill Validation Functions

(define-public (validate-skill
  (nurse-id uint)
  (skill-name (string-ascii 100))
  (level (string-ascii 20))
  (validity-months uint))
  (let
    (
      (validation-id (+ (var-get validation-nonce) u1))
      (nurse (unwrap! (map-get? nurses { nurse-id: nurse-id }) err-invalid-nurse))
      (expiration (+ block-height validity-months))
    )
    (asserts! (is-authorized-evaluator tx-sender) err-not-evaluator)
    (var-set validation-nonce validation-id)
    (map-set skill-validations
      { validation-id: validation-id }
      {
        nurse-id: nurse-id,
        skill-name: skill-name,
        validation-date: block-height,
        level: level,
        evaluator: tx-sender,
        expiration-date: expiration,
        valid: true
      }
    )
    (ok validation-id)
  )
)

(define-public (invalidate-skill-validation (validation-id uint))
  (let
    (
      (validation (unwrap! (map-get? skill-validations { validation-id: validation-id }) err-not-found))
    )
    (asserts! (or (is-eq tx-sender contract-owner) (is-authorized-evaluator tx-sender)) err-unauthorized)
    (ok (map-set skill-validations
      { validation-id: validation-id }
      (merge validation { valid: false })
    ))
  )
)

(define-read-only (get-skill-validation (validation-id uint))
  (ok (unwrap! (map-get? skill-validations { validation-id: validation-id }) err-not-found))
)

;; Education Tracking Functions

(define-public (record-education
  (nurse-id uint)
  (course-name (string-ascii 150))
  (hours uint)
  (competency-id uint)
  (provider (string-ascii 100)))
  (let
    (
      (education-id (+ (var-get education-nonce) u1))
      (nurse (unwrap! (map-get? nurses { nurse-id: nurse-id }) err-invalid-nurse))
      (current-hours (get total-hours (default-to { total-hours: u0 } (map-get? nurse-education-hours { nurse-id: nurse-id }))))
    )
    (asserts! (or (is-eq tx-sender contract-owner) (is-authorized-evaluator tx-sender)) err-unauthorized)
    (var-set education-nonce education-id)
    (map-set education-records
      { education-id: education-id }
      {
        nurse-id: nurse-id,
        course-name: course-name,
        completion-date: block-height,
        hours: hours,
        competency-id: competency-id,
        provider: provider
      }
    )
    (map-set nurse-education-hours
      { nurse-id: nurse-id }
      { total-hours: (+ current-hours hours) }
    )
    (ok education-id)
  )
)

(define-read-only (get-education-record (education-id uint))
  (ok (unwrap! (map-get? education-records { education-id: education-id }) err-not-found))
)

(define-read-only (get-nurse-education-hours (nurse-id uint))
  (ok (default-to { total-hours: u0 } (map-get? nurse-education-hours { nurse-id: nurse-id })))
)

;; Analytics and Reporting Functions

(define-read-only (get-total-nurses)
  (ok (var-get nurse-nonce))
)

(define-read-only (get-total-competencies)
  (ok (var-get competency-nonce))
)

(define-read-only (get-total-assessments)
  (ok (var-get assessment-nonce))
)

(define-read-only (get-total-validations)
  (ok (var-get validation-nonce))
)

(define-read-only (get-total-education-records)
  (ok (var-get education-nonce))
)

(define-read-only (get-contract-owner)
  (ok contract-owner)
)


;; title: nursing-competency-assessor
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

