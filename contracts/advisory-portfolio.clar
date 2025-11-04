(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))

(define-map client-portfolios
  { client: principal }
  {
    total-assets: uint,
    asset-allocation-strategy: (string-ascii 100),
    risk-profile: (string-ascii 50),
    rebalance-frequency: uint,
    created-at: uint
  }
)

(define-map manager-selections
  { client: principal, asset-class: (string-ascii 50) }
  {
    manager-id: (string-ascii 100),
    allocation-percentage: uint,
    selected-at: uint
  }
)

(define-map performance-reviews
  { client: principal, review-period: uint }
  {
    return-percentage: uint,
    benchmark-comparison: int,
    reviewed-at: uint
  }
)

(define-public (create-client-portfolio (client principal) (total-assets uint) (strategy (string-ascii 100)) (risk (string-ascii 50)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-none (map-get? client-portfolios { client: client })) err-already-exists)
    (ok (map-set client-portfolios
      { client: client }
      {
        total-assets: total-assets,
        asset-allocation-strategy: strategy,
        risk-profile: risk,
        rebalance-frequency: u4,
        created-at: stacks-block-height
      }
    ))
  )
)

(define-public (update-asset-allocation (client principal) (new-assets uint) (new-strategy (string-ascii 100)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (match (map-get? client-portfolios { client: client })
      portfolio (ok (map-set client-portfolios
        { client: client }
        (merge portfolio { total-assets: new-assets, asset-allocation-strategy: new-strategy })
      ))
      err-not-found
    )
  )
)

(define-public (select-manager (client principal) (asset-class (string-ascii 50)) (manager-id (string-ascii 100)) (allocation uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set manager-selections
      { client: client, asset-class: asset-class }
      {
        manager-id: manager-id,
        allocation-percentage: allocation,
        selected-at: stacks-block-height
      }
    ))
  )
)

(define-public (record-performance-review (client principal) (period uint) (returns uint) (vs-benchmark int))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set performance-reviews
      { client: client, review-period: period }
      {
        return-percentage: returns,
        benchmark-comparison: vs-benchmark,
        reviewed-at: stacks-block-height
      }
    ))
  )
)

(define-read-only (get-client-portfolio (client principal))
  (map-get? client-portfolios { client: client })
)

(define-read-only (get-manager-selection (client principal) (asset-class (string-ascii 50)))
  (map-get? manager-selections { client: client, asset-class: asset-class })
)

(define-read-only (get-performance-review (client principal) (period uint))
  (map-get? performance-reviews { client: client, review-period: period })
)
