;; Streaming Analytics Services Contract
;; Audience platform with viewing metrics, engagement analysis, and content performance

(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-metric (err u102))

(define-map content-metrics
  { content-id: (string-ascii 64) }
  {
    total-views: uint,
    unique-viewers: uint,
    avg-watch-time: uint,
    engagement-score: uint,
    last-updated: uint
  }
)

(define-map viewer-engagement
  { viewer: principal, content-id: (string-ascii 64) }
  {
    view-count: uint,
    total-watch-time: uint,
    last-watched: uint,
    completed: bool
  }
)

(define-map recommendations
  { recommendation-id: uint }
  {
    content-id: (string-ascii 64),
    target-viewer: principal,
    relevance-score: uint,
    generated-at: uint
  }
)

(define-data-var recommendation-nonce uint u0)

(define-read-only (get-content-metrics (content-id (string-ascii 64)))
  (ok (map-get? content-metrics { content-id: content-id }))
)

(define-read-only (get-viewer-engagement (viewer principal) (content-id (string-ascii 64)))
  (ok (map-get? viewer-engagement { viewer: viewer, content-id: content-id }))
)

(define-read-only (get-recommendation (recommendation-id uint))
  (ok (map-get? recommendations { recommendation-id: recommendation-id }))
)

(define-public (track-view
  (content-id (string-ascii 64))
  (watch-time uint))
  (let
    (
      (existing-metrics (default-to 
        { total-views: u0, unique-viewers: u0, avg-watch-time: u0, engagement-score: u0, last-updated: u0 }
        (map-get? content-metrics { content-id: content-id })))
      (existing-engagement (map-get? viewer-engagement { viewer: tx-sender, content-id: content-id }))
      (is-new-viewer (is-none existing-engagement))
    )
    (map-set content-metrics
      { content-id: content-id }
      {
        total-views: (+ (get total-views existing-metrics) u1),
        unique-viewers: (if is-new-viewer 
          (+ (get unique-viewers existing-metrics) u1)
          (get unique-viewers existing-metrics)),
        avg-watch-time: watch-time,
        engagement-score: (+ (get engagement-score existing-metrics) u1),
        last-updated: burn-block-height
      }
    )
    (map-set viewer-engagement
      { viewer: tx-sender, content-id: content-id }
      (if is-new-viewer
        { view-count: u1, total-watch-time: watch-time, last-watched: burn-block-height, completed: false }
        (let
          (
            (prev (unwrap-panic existing-engagement))
          )
          {
            view-count: (+ (get view-count prev) u1),
            total-watch-time: (+ (get total-watch-time prev) watch-time),
            last-watched: burn-block-height,
            completed: (get completed prev)
          }
        )
      )
    )
    (ok true)
  )
)

(define-public (generate-recommendation
  (content-id (string-ascii 64))
  (target-viewer principal)
  (relevance-score uint))
  (let
    (
      (recommendation-id (+ (var-get recommendation-nonce) u1))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= relevance-score u100) err-invalid-metric)
    (map-set recommendations
      { recommendation-id: recommendation-id }
      {
        content-id: content-id,
        target-viewer: target-viewer,
        relevance-score: relevance-score,
        generated-at: burn-block-height
      }
    )
    (var-set recommendation-nonce recommendation-id)
    (ok recommendation-id)
  )
)

