;; InventoryHub - Supply Chain Asset Management Smart Contract
;; A decentralized inventory tracking system secured by Bitcoin through Stacks

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-item-not-found (err u101))
(define-constant err-unauthorized-access (err u102))
(define-constant err-item-exists (err u103))
(define-constant err-invalid-status (err u104))

;; Data Variables
(define-data-var item-counter uint u0)

;; Item Status Options
(define-constant STATUS-RECEIVED u0)
(define-constant STATUS-IN-STOCK u1)
(define-constant STATUS-ALLOCATED u2)
(define-constant STATUS-SHIPPED u3)

;; Data Maps
(define-map inventory-items
    { item-id: uint }
    {
        sku-number: (string-ascii 100),
        initial-custodian: principal,
        current-custodian: principal,
        status: uint,
        received-at: uint,
        updated-at: uint,
        warehouse-location: (string-ascii 100),
        category: (string-ascii 100)
    }
)

(define-map movement-log
    { item-id: uint, movement-id: uint }
    {
        handler: principal,
        status: uint,
        location: (string-ascii 100),
        logged-at: uint,
        comment: (string-ascii 256)
    }
)

(define-map movement-counter
    { item-id: uint }
    { total-movements: uint }
)

(define-map approved-handlers
    { handler: principal, initial-custodian: principal }
    { approved: bool }
)

;; Read-only functions
(define-read-only (get-inventory-item (item-id uint))
    (map-get? inventory-items { item-id: item-id })
)

(define-read-only (get-movement (item-id uint) (movement-id uint))
    (map-get? movement-log { item-id: item-id, movement-id: movement-id })
)

(define-read-only (get-movement-count (item-id uint))
    (default-to { total-movements: u0 } (map-get? movement-counter { item-id: item-id }))
)

(define-read-only (is-handler-approved (handler principal) (initial-custodian principal))
    (default-to false (get approved (map-get? approved-handlers { handler: handler, initial-custodian: initial-custodian })))
)

;; Private functions
(define-private (record-movement (item-id uint))
    (let
        (
            (current-count (get total-movements (get-movement-count item-id)))
            (new-count (+ current-count u1))
        )
        (map-set movement-counter
            { item-id: item-id }
            { total-movements: new-count }
        )
        new-count
    )
)

;; Public functions
(define-public (receive-item (sku-number (string-ascii 100)) (warehouse-location (string-ascii 100)) (category (string-ascii 100)))
    (let
        (
            (item-id (var-get item-counter))
        )
        ;; Create inventory item entry
        (map-set inventory-items
            { item-id: item-id }
            {
                sku-number: sku-number,
                initial-custodian: tx-sender,
                current-custodian: tx-sender,
                status: STATUS-RECEIVED,
                received-at: burn-block-height,
                updated-at: burn-block-height,
                warehouse-location: warehouse-location,
                category: category
            }
        )
        ;; Initialize movement counter
        (map-set movement-counter
            { item-id: item-id }
            { total-movements: u0 }
        )
        ;; Log initial movement
        (map-set movement-log
            { item-id: item-id, movement-id: u0 }
            {
                handler: tx-sender,
                status: STATUS-RECEIVED,
                location: warehouse-location,
                logged-at: burn-block-height,
                comment: "Item received and registered in inventory system"
            }
        )
        ;; Increment movement counter
        (record-movement item-id)
        ;; Increment item counter
        (var-set item-counter (+ item-id u1))
        (ok item-id)
    )
)

(define-public (update-item-status (item-id uint) (new-status uint) (location (string-ascii 100)) (comment (string-ascii 256)))
    (let
        (
            (item-data (unwrap! (get-inventory-item item-id) err-item-not-found))
            (next-movement (get total-movements (get-movement-count item-id)))
        )
        ;; Check if caller is current custodian or approved handler
        (asserts! (or 
            (is-eq tx-sender (get current-custodian item-data))
            (is-handler-approved tx-sender (get initial-custodian item-data))
        ) err-unauthorized-access)
        
        ;; Validate status
        (asserts! (<= new-status STATUS-SHIPPED) err-invalid-status)
        
        ;; Update inventory item
        (map-set inventory-items
            { item-id: item-id }
            (merge item-data {
                status: new-status,
                updated-at: burn-block-height
            })
        )
        
        ;; Add movement log entry
        (map-set movement-log
            { item-id: item-id, movement-id: next-movement }
            {
                handler: tx-sender,
                status: new-status,
                location: location,
                logged-at: burn-block-height,
                comment: comment
            }
        )
        
        ;; Record movement
        (record-movement item-id)
        (ok true)
    )
)

(define-public (transfer-custody (item-id uint) (new-custodian principal) (location (string-ascii 100)) (comment (string-ascii 256)))
    (let
        (
            (item-data (unwrap! (get-inventory-item item-id) err-item-not-found))
            (next-movement (get total-movements (get-movement-count item-id)))
        )
        ;; Check if caller is current custodian or approved handler
        (asserts! (or 
            (is-eq tx-sender (get current-custodian item-data))
            (is-handler-approved tx-sender (get initial-custodian item-data))
        ) err-unauthorized-access)
        
        ;; Update item custodian
        (map-set inventory-items
            { item-id: item-id }
            (merge item-data {
                current-custodian: new-custodian,
                updated-at: burn-block-height,
                status: STATUS-ALLOCATED
            })
        )
        
        ;; Add movement log entry
        (map-set movement-log
            { item-id: item-id, movement-id: next-movement }
            {
                handler: new-custodian,
                status: STATUS-ALLOCATED,
                location: location,
                logged-at: burn-block-height,
                comment: comment
            }
        )
        
        ;; Record movement
        (record-movement item-id)
        (ok true)
    )
)

(define-public (approve-handler (handler principal))
    (begin
        (map-set approved-handlers
            { handler: handler, initial-custodian: tx-sender }
            { approved: true }
        )
        (ok true)
    )
)

(define-public (revoke-handler (handler principal))
    (begin
        (map-set approved-handlers
            { handler: handler, initial-custodian: tx-sender }
            { approved: false }
        )
        (ok true)
    )
)