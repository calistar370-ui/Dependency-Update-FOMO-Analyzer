;; Breaking Change Roulette Simulator
;; Predicts which minor version bump will destroy your entire production build
;; This contract tracks package updates and calculates the probability of breaking changes

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-version (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-severity (err u104))
(define-constant err-unauthorized (err u105))

;; Version bump types with risk multipliers
(define-constant major-bump-risk u100) ;; 100% - major versions can break things
(define-constant minor-bump-risk u30)  ;; 30% - minor versions "shouldn't" break... but do
(define-constant patch-bump-risk u5)   ;; 5% - even patches can surprise you

;; Severity levels (0-10 scale)
(define-constant max-severity u10)

;; Data structures
(define-map packages
  { package-name: (string-ascii 64) }
  {
    current-major: uint,
    current-minor: uint,
    current-patch: uint,
    total-updates: uint,
    breaking-updates: uint,
    maintainer: principal,
    risk-score: uint,
    last-update-block: uint
  }
)

(define-map update-history
  { package-name: (string-ascii 64), update-id: uint }
  {
    from-major: uint,
    from-minor: uint,
    from-patch: uint,
    to-major: uint,
    to-minor: uint,
    to-patch: uint,
    was-breaking: bool,
    severity: uint,
    reported-by: principal,
    block-height: uint
  }
)

(define-map package-predictions
  { package-name: (string-ascii 64), predictor: principal }
  {
    predicted-risk: uint,
    prediction-count: uint,
    correct-predictions: uint,
    last-prediction-block: uint
  }
)

;; Data vars
(define-data-var total-packages uint u0)
(define-data-var total-predictions uint u0)
(define-data-var global-breaking-rate uint u0)

;; Private helper functions
(define-private (calculate-version-diff (from-major uint) (from-minor uint) (from-patch uint)
                                        (to-major uint) (to-minor uint) (to-patch uint))
  (if (> to-major from-major)
    major-bump-risk
    (if (> to-minor from-minor)
      minor-bump-risk
      (if (> to-patch from-patch)
        patch-bump-risk
        u0
      )
    )
  )
)

(define-private (update-global-stats (was-breaking bool))
  (let
    (
      (current-rate (var-get global-breaking-rate))
      (total-pkgs (var-get total-packages))
    )
    (if was-breaking
      (var-set global-breaking-rate (+ current-rate u1))
      true
    )
  )
)

(define-private (calculate-historical-risk (total-updates uint) (breaking-updates uint))
  (if (is-eq total-updates u0)
    u50  ;; Default 50% risk for new packages
    (/ (* breaking-updates u100) total-updates)
  )
)

;; Public functions

;; Register a new package for tracking
(define-public (register-package (package-name (string-ascii 64)) 
                                 (major uint) (minor uint) (patch uint))
  (let
    (
      (existing (map-get? packages { package-name: package-name }))
    )
    (asserts! (is-none existing) err-already-exists)
    (asserts! (and (>= major u0) (>= minor u0) (>= patch u0)) err-invalid-version)
    (map-set packages
      { package-name: package-name }
      {
        current-major: major,
        current-minor: minor,
        current-patch: patch,
        total-updates: u0,
        breaking-updates: u0,
        maintainer: tx-sender,
        risk-score: u50,
        last-update-block: stacks-block-height
      }
    )
    (var-set total-packages (+ (var-get total-packages) u1))
    (ok true)
  )
)

;; Record a package update and whether it was breaking
(define-public (record-update (package-name (string-ascii 64))
                              (new-major uint) (new-minor uint) (new-patch uint)
                              (was-breaking bool) (severity uint))
  (let
    (
      (package (unwrap! (map-get? packages { package-name: package-name }) err-not-found))
      (update-id (get total-updates package))
    )
    (asserts! (is-eq (get maintainer package) tx-sender) err-unauthorized)
    (asserts! (<= severity max-severity) err-invalid-severity)
    (asserts! (and (>= new-major u0) (>= new-minor u0) (>= new-patch u0)) err-invalid-version)
    
    ;; Store update history
    (map-set update-history
      { package-name: package-name, update-id: update-id }
      {
        from-major: (get current-major package),
        from-minor: (get current-minor package),
        from-patch: (get current-patch package),
        to-major: new-major,
        to-minor: new-minor,
        to-patch: new-patch,
        was-breaking: was-breaking,
        severity: severity,
        reported-by: tx-sender,
        block-height: stacks-block-height
      }
    )
    
    ;; Update package data
    (map-set packages
      { package-name: package-name }
      (merge package {
        current-major: new-major,
        current-minor: new-minor,
        current-patch: new-patch,
        total-updates: (+ (get total-updates package) u1),
        breaking-updates: (if was-breaking 
                            (+ (get breaking-updates package) u1)
                            (get breaking-updates package)),
        risk-score: (calculate-historical-risk 
                      (+ (get total-updates package) u1)
                      (if was-breaking 
                        (+ (get breaking-updates package) u1)
                        (get breaking-updates package))),
        last-update-block: stacks-block-height
      })
    )
    
    (update-global-stats was-breaking)
    (ok true)
  )
)

;; Calculate risk score for a proposed update
(define-public (calculate-risk (package-name (string-ascii 64))
                               (target-major uint) (target-minor uint) (target-patch uint))
  (let
    (
      (package (unwrap! (map-get? packages { package-name: package-name }) err-not-found))
      (version-risk (calculate-version-diff 
                      (get current-major package) (get current-minor package) (get current-patch package)
                      target-major target-minor target-patch))
      (historical-risk (get risk-score package))
      (combined-risk (/ (+ version-risk historical-risk) u2))
    )
    (ok combined-risk)
  )
)

;; Submit a prediction for a package's next update
(define-public (submit-prediction (package-name (string-ascii 64)) (predicted-risk uint))
  (let
    (
      (package (unwrap! (map-get? packages { package-name: package-name }) err-not-found))
      (existing-prediction (map-get? package-predictions 
                            { package-name: package-name, predictor: tx-sender }))
    )
    (asserts! (<= predicted-risk u100) err-invalid-severity)
    (match existing-prediction
      prediction
        (map-set package-predictions
          { package-name: package-name, predictor: tx-sender }
          (merge prediction {
            predicted-risk: predicted-risk,
            prediction-count: (+ (get prediction-count prediction) u1),
            last-prediction-block: stacks-block-height
          })
        )
      (map-set package-predictions
        { package-name: package-name, predictor: tx-sender }
        {
          predicted-risk: predicted-risk,
          prediction-count: u1,
          correct-predictions: u0,
          last-prediction-block: stacks-block-height
        }
      )
    )
    (var-set total-predictions (+ (var-get total-predictions) u1))
    (ok true)
  )
)

;; Read-only functions

(define-read-only (get-package-info (package-name (string-ascii 64)))
  (map-get? packages { package-name: package-name })
)

(define-read-only (get-update-details (package-name (string-ascii 64)) (update-id uint))
  (map-get? update-history { package-name: package-name, update-id: update-id })
)

(define-read-only (get-prediction-stats (package-name (string-ascii 64)) (predictor principal))
  (map-get? package-predictions { package-name: package-name, predictor: predictor })
)

(define-read-only (get-global-stats)
  (ok {
    total-packages: (var-get total-packages),
    total-predictions: (var-get total-predictions),
    global-breaking-rate: (var-get global-breaking-rate)
  })
)

(define-read-only (get-package-risk-score (package-name (string-ascii 64)))
  (match (map-get? packages { package-name: package-name })
    package (ok (get risk-score package))
    err-not-found
  )
)

;; Calculate accuracy rating for a predictor
(define-read-only (get-predictor-accuracy (package-name (string-ascii 64)) (predictor principal))
  (match (map-get? package-predictions { package-name: package-name, predictor: predictor })
    prediction
      (let
        (
          (total (get prediction-count prediction))
          (correct (get correct-predictions prediction))
        )
        (if (is-eq total u0)
          (ok u0)
          (ok (/ (* correct u100) total))
        )
      )
    err-not-found
  )
)

;; title: breaking-change-roulette-simulator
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

