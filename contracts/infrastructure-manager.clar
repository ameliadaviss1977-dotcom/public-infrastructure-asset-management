(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_ASSET_NOT_FOUND (err u101))
(define-constant ERR_INVALID_DATA (err u102))
(define-constant ERR_WORK_ORDER_NOT_FOUND (err u103))

(define-map infrastructure-assets
  { asset-id: uint }
  {
    asset-name: (string-ascii 100),
    asset-type: (string-ascii 50),
    location: (string-ascii 100),
    installation-date: uint,
    condition-score: uint,
    replacement-cost: uint,
    last-inspection: uint,
    maintenance-due: uint,
    manager: principal
  }
)

(define-map maintenance-records
  { asset-id: uint, record-id: uint }
  {
    maintenance-type: (string-ascii 50),
    performed-date: uint,
    cost: uint,
    technician: principal,
    notes: (string-ascii 200),
    next-service-due: uint
  }
)

(define-map work-orders
  { work-order-id: uint }
  {
    asset-id: uint,
    priority: (string-ascii 20),
    description: (string-ascii 200),
    estimated-cost: uint,
    status: (string-ascii 20),
    created-date: uint,
    assigned-to: (optional principal),
    completion-date: (optional uint)
  }
)

(define-map capital-budgets
  { budget-year: uint }
  {
    total-budget: uint,
    allocated-funds: uint,
    remaining-funds: uint,
    budget-manager: principal,
    approval-date: uint
  }
)

(define-data-var next-asset-id uint u1)
(define-data-var next-work-order-id uint u1)
(define-data-var next-record-id uint u1)

(define-public (register-infrastructure-asset
  (asset-name (string-ascii 100))
  (replacement-cost uint))
  (let ((asset-id (var-get next-asset-id)))
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (> replacement-cost u0) ERR_INVALID_DATA)
    (map-set infrastructure-assets
      { asset-id: asset-id }
      {
        asset-name: asset-name,
        asset-type: "general",
        location: "unspecified",
        installation-date: stacks-block-height,
        condition-score: u100,
        replacement-cost: replacement-cost,
        last-inspection: stacks-block-height,
        maintenance-due: (+ stacks-block-height u2160),
        manager: tx-sender
      })
    (var-set next-asset-id (+ asset-id u1))
    (ok asset-id)))

(define-public (create-work-order
  (asset-id uint)
  (work-data { description: (string-ascii 200), estimated-cost: uint }))
  (let 
    ((asset (unwrap! (map-get? infrastructure-assets { asset-id: asset-id }) ERR_ASSET_NOT_FOUND))
     (work-order-id (var-get next-work-order-id)))
    (asserts! (> (get estimated-cost work-data) u0) ERR_INVALID_DATA)
    (map-set work-orders
      { work-order-id: work-order-id }
      {
        asset-id: asset-id,
        priority: "medium",
        description: (get description work-data),
        estimated-cost: (get estimated-cost work-data),
        status: "open",
        created-date: stacks-block-height,
        assigned-to: none,
        completion-date: none
      })
    (var-set next-work-order-id (+ work-order-id u1))
    (ok work-order-id)))

(define-public (update-asset-condition
  (asset-id uint)
  (new-condition-score uint))
  (let ((asset (unwrap! (map-get? infrastructure-assets { asset-id: asset-id }) ERR_ASSET_NOT_FOUND)))
    (asserts! (is-eq (get manager asset) tx-sender) ERR_UNAUTHORIZED)
    (asserts! (<= new-condition-score u100) ERR_INVALID_DATA)
    (map-set infrastructure-assets
      { asset-id: asset-id }
      (merge asset {
        condition-score: new-condition-score,
        last-inspection: stacks-block-height
      }))
    (ok true)))

(define-read-only (get-infrastructure-asset (asset-id uint))
  (map-get? infrastructure-assets { asset-id: asset-id }))

(define-read-only (get-work-order (work-order-id uint))
  (map-get? work-orders { work-order-id: work-order-id }))

(define-read-only (get-asset-condition (asset-id uint))
  (match (map-get? infrastructure-assets { asset-id: asset-id })
    asset (ok (get condition-score asset))
    (err ERR_ASSET_NOT_FOUND)))

(define-read-only (get-next-asset-id)
  (var-get next-asset-id))
