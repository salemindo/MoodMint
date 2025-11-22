;; title: MoodMint
;; version: 1.0.0
;; summary: Emotion AI protocol minting synthetic tokens tied to sentiment analytics
;; description: MoodMint enables minting of synthetic tokens based on emotional data,
;;              sentiment analytics, and affective computing infrastructure growth.

;; traits
;; Note: SIP-010 trait implementation without external dependency

;; token definitions
(define-fungible-token mood-token)

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-invalid-sentiment (err u102))
(define-constant err-invalid-amount (err u103))
(define-constant err-already-registered (err u104))
(define-constant err-not-registered (err u105))
(define-constant err-insufficient-balance (err u106))

;; Sentiment categories (mapped to scores)
(define-constant sentiment-joy u100)
(define-constant sentiment-trust u90)
(define-constant sentiment-fear u80)
(define-constant sentiment-surprise u70)
(define-constant sentiment-sadness u60)
(define-constant sentiment-disgust u50)
(define-constant sentiment-anger u40)
(define-constant sentiment-anticipation u85)

;; Token settings
(define-constant token-name "MoodMint Token")
(define-constant token-symbol "MOOD")
(define-constant token-decimals u6)

;; data vars
(define-data-var total-sentiment-submissions uint u0)
(define-data-var total-tokens-minted uint u0)
(define-data-var base-mint-rate uint u1000000) ;; 1 MOOD token = 1,000,000 micro-tokens
(define-data-var protocol-enabled bool true)
(define-data-var min-sentiment-score uint u40)
(define-data-var max-sentiment-score uint u100)

;; data maps
(define-map authorized-oracles principal bool)
(define-map user-profiles
  principal
  {
    total-submissions: uint,
    average-sentiment: uint,
    total-minted: uint,
    registered-at: uint
  }
)

(define-map sentiment-data
  { user: principal, submission-id: uint }
  {
    sentiment-type: (string-ascii 20),
    sentiment-score: uint,
    token-amount: uint,
    timestamp: uint,
    data-hash: (buff 32)
  }
)

(define-map oracle-submissions
  principal
  {
    total-processed: uint,
    last-submission: uint
  }
)

;; private functions

(define-private (is-authorized-oracle (oracle principal))
  (default-to false (map-get? authorized-oracles oracle))
)

(define-private (calculate-token-amount (sentiment-score uint))
  (let
    (
      (base-rate (var-get base-mint-rate))
      (score-multiplier (/ (* sentiment-score u100) (var-get max-sentiment-score)))
    )
    (/ (* base-rate score-multiplier) u100)
  )
)

(define-private (validate-sentiment-score (score uint))
  (and
    (>= score (var-get min-sentiment-score))
    (<= score (var-get max-sentiment-score))
  )
)

;; public functions

;; SIP-010 trait functions
(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
  (begin
    (asserts! (is-eq tx-sender sender) err-not-authorized)
    (asserts! (> amount u0) err-invalid-amount)
    (try! (ft-transfer? mood-token amount sender recipient))
    (match memo to-print (print to-print) 0x)
    (ok true)
  )
)

(define-read-only (get-name)
  (ok token-name)
)

(define-read-only (get-symbol)
  (ok token-symbol)
)

(define-read-only (get-decimals)
  (ok token-decimals)
)

(define-read-only (get-balance (account principal))
  (ok (ft-get-balance mood-token account))
)

(define-read-only (get-total-supply)
  (ok (ft-get-supply mood-token))
)

(define-read-only (get-token-uri)
  (ok (some u"https://moodmint.protocol/metadata.json"))
)

;; Core protocol functions

(define-public (register-user)
  (let
    (
      (user tx-sender)
      (existing-profile (map-get? user-profiles user))
    )
    (asserts! (is-none existing-profile) err-already-registered)
    (asserts! (var-get protocol-enabled) err-not-authorized)
    (map-set user-profiles user {
      total-submissions: u0,
      average-sentiment: u0,
      total-minted: u0,
      registered-at: stacks-block-height
    })
    (ok true)
  )
)

(define-public (submit-sentiment-data
  (sentiment-type (string-ascii 20))
  (sentiment-score uint)
  (data-hash (buff 32))
)
  (let
    (
      (user tx-sender)
      (user-profile (unwrap! (map-get? user-profiles user) err-not-registered))
      (submission-id (get total-submissions user-profile))
      (token-amount (calculate-token-amount sentiment-score))
    )
    (asserts! (var-get protocol-enabled) err-not-authorized)
    (asserts! (validate-sentiment-score sentiment-score) err-invalid-sentiment)

    ;; Store sentiment data
    (map-set sentiment-data
      { user: user, submission-id: submission-id }
      {
        sentiment-type: sentiment-type,
        sentiment-score: sentiment-score,
        token-amount: token-amount,
        timestamp: stacks-block-height,
        data-hash: data-hash
      }
    )

    ;; Update user profile
    (map-set user-profiles user {
      total-submissions: (+ submission-id u1),
      average-sentiment: (/ (+ (* (get average-sentiment user-profile) submission-id) sentiment-score) (+ submission-id u1)),
      total-minted: (+ (get total-minted user-profile) token-amount),
      registered-at: (get registered-at user-profile)
    })

    ;; Mint tokens
    (try! (ft-mint? mood-token token-amount user))

    ;; Update global stats
    (var-set total-sentiment-submissions (+ (var-get total-sentiment-submissions) u1))
    (var-set total-tokens-minted (+ (var-get total-tokens-minted) token-amount))

    (ok token-amount)
  )
)

(define-public (oracle-batch-mint
  (recipients (list 100 { user: principal, sentiment-score: uint, data-hash: (buff 32) }))
)
  (let
    (
      (oracle tx-sender)
      (oracle-data (default-to { total-processed: u0, last-submission: u0 }
                                (map-get? oracle-submissions oracle)))
    )
    (asserts! (is-authorized-oracle oracle) err-not-authorized)
    (asserts! (var-get protocol-enabled) err-not-authorized)

    ;; Process batch minting
    (ok (map process-oracle-mint recipients))
  )
)

(define-private (process-oracle-mint (recipient-data { user: principal, sentiment-score: uint, data-hash: (buff 32) }))
  (let
    (
      (user (get user recipient-data))
      (score (get sentiment-score recipient-data))
      (token-amount (calculate-token-amount score))
    )
    (if (validate-sentiment-score score)
      (begin
        (unwrap-panic (ft-mint? mood-token token-amount user))
        token-amount
      )
      u0
    )
  )
)

;; Admin functions

(define-public (add-authorized-oracle (oracle principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set authorized-oracles oracle true)
    (ok true)
  )
)

(define-public (remove-authorized-oracle (oracle principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set authorized-oracles oracle false)
    (ok true)
  )
)

(define-public (update-base-mint-rate (new-rate uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> new-rate u0) err-invalid-amount)
    (var-set base-mint-rate new-rate)
    (ok true)
  )
)

(define-public (toggle-protocol (enabled bool))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set protocol-enabled enabled)
    (ok true)
  )
)

(define-public (update-sentiment-range (min-score uint) (max-score uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (< min-score max-score) err-invalid-sentiment)
    (var-set min-sentiment-score min-score)
    (var-set max-sentiment-score max-score)
    (ok true)
  )
)

;; read only functions

(define-read-only (get-user-profile (user principal))
  (map-get? user-profiles user)
)

(define-read-only (get-sentiment-data (user principal) (submission-id uint))
  (map-get? sentiment-data { user: user, submission-id: submission-id })
)

(define-read-only (get-protocol-stats)
  (ok {
    total-submissions: (var-get total-sentiment-submissions),
    total-tokens-minted: (var-get total-tokens-minted),
    base-mint-rate: (var-get base-mint-rate),
    protocol-enabled: (var-get protocol-enabled),
    total-supply: (ft-get-supply mood-token)
  })
)

(define-read-only (is-oracle (oracle principal))
  (ok (is-authorized-oracle oracle))
)

(define-read-only (get-oracle-stats (oracle principal))
  (map-get? oracle-submissions oracle)
)

(define-read-only (calculate-mint-amount (sentiment-score uint))
  (ok (calculate-token-amount sentiment-score))
)

(define-read-only (get-contract-owner)
  (ok contract-owner)
)
