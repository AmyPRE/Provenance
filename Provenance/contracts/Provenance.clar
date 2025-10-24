;; Provenance - Supply Chain Tracking Smart Contract
;; A decentralized supply chain tracker secured by Bitcoin through Stacks

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-status (err u104))

;; Data Variables
(define-data-var product-nonce uint u0)

;; Product Status Options
(define-constant STATUS-CREATED u0)
(define-constant STATUS-IN-TRANSIT u1)
(define-constant STATUS-DELIVERED u2)
(define-constant STATUS-VERIFIED u3)

;; Data Maps
(define-map products
    { product-id: uint }
    {
        name: (string-ascii 100),
        manufacturer: principal,
        current-holder: principal,
        status: uint,
        created-at: uint,
        updated-at: uint,
        origin: (string-ascii 100),
        destination: (string-ascii 100)
    }
)

(define-map product-history
    { product-id: uint, checkpoint: uint }
    {
        holder: principal,
        status: uint,
        location: (string-ascii 100),
        timestamp: uint,
        notes: (string-ascii 256)
    }
)

(define-map product-checkpoint-count
    { product-id: uint }
    { count: uint }
)

(define-map authorized-operators
    { operator: principal, manufacturer: principal }
    { authorized: bool }
)

;; Read-only functions
(define-read-only (get-product (product-id uint))
    (map-get? products { product-id: product-id })
)

(define-read-only (get-checkpoint (product-id uint) (checkpoint uint))
    (map-get? product-history { product-id: product-id, checkpoint: checkpoint })
)

(define-read-only (get-checkpoint-count (product-id uint))
    (default-to { count: u0 } (map-get? product-checkpoint-count { product-id: product-id }))
)

(define-read-only (is-authorized-operator (operator principal) (manufacturer principal))
    (default-to false (get authorized (map-get? authorized-operators { operator: operator, manufacturer: manufacturer })))
)

;; Private functions
(define-private (increment-checkpoint-count (product-id uint))
    (let
        (
            (current-count (get count (get-checkpoint-count product-id)))
            (new-count (+ current-count u1))
        )
        (map-set product-checkpoint-count
            { product-id: product-id }
            { count: new-count }
        )
        new-count
    )
)

;; Public functions
(define-public (create-product (name (string-ascii 100)) (origin (string-ascii 100)) (destination (string-ascii 100)))
    (let
        (
            (product-id (var-get product-nonce))
            (timestamp stacks-block-height)
        )
        ;; Create product
        (map-set products
            { product-id: product-id }
            {
                name: name,
                manufacturer: tx-sender,
                current-holder: tx-sender,
                status: STATUS-CREATED,
                created-at: timestamp,
                updated-at: timestamp,
                origin: origin,
                destination: destination
            }
        )
        ;; Initialize checkpoint count
        (map-set product-checkpoint-count
            { product-id: product-id }
            { count: u0 }
        )
        ;; Add initial checkpoint
        (map-set product-history
            { product-id: product-id, checkpoint: u0 }
            {
                holder: tx-sender,
                status: STATUS-CREATED,
                location: origin,
                timestamp: timestamp,
                notes: "Product created"
            }
        )
        ;; Increment checkpoint count
        (increment-checkpoint-count product-id)
        ;; Increment product nonce
        (var-set product-nonce (+ product-id u1))
        (ok product-id)
    )
)

(define-public (update-status (product-id uint) (new-status uint) (location (string-ascii 100)) (notes (string-ascii 256)))
    (let
        (
            (product (unwrap! (get-product product-id) err-not-found))
            (checkpoint (get count (get-checkpoint-count product-id)))
            (timestamp stacks-block-height)
        )
        ;; Check if caller is current holder or authorized operator
        (asserts! (or 
            (is-eq tx-sender (get current-holder product))
            (is-authorized-operator tx-sender (get manufacturer product))
        ) err-unauthorized)
        
        ;; Validate status
        (asserts! (<= new-status STATUS-VERIFIED) err-invalid-status)
        
        ;; Update product
        (map-set products
            { product-id: product-id }
            (merge product {
                status: new-status,
                updated-at: timestamp
            })
        )
        
        ;; Add checkpoint
        (map-set product-history
            { product-id: product-id, checkpoint: checkpoint }
            {
                holder: tx-sender,
                status: new-status,
                location: location,
                timestamp: timestamp,
                notes: notes
            }
        )
        
        ;; Increment checkpoint count
        (increment-checkpoint-count product-id)
        (ok true)
    )
)

(define-public (transfer-product (product-id uint) (new-holder principal) (location (string-ascii 100)) (notes (string-ascii 256)))
    (let
        (
            (product (unwrap! (get-product product-id) err-not-found))
            (checkpoint (get count (get-checkpoint-count product-id)))
            (timestamp stacks-block-height)
        )
        ;; Check if caller is current holder or authorized operator
        (asserts! (or 
            (is-eq tx-sender (get current-holder product))
            (is-authorized-operator tx-sender (get manufacturer product))
        ) err-unauthorized)
        
        ;; Update product holder
        (map-set products
            { product-id: product-id }
            (merge product {
                current-holder: new-holder,
                updated-at: timestamp,
                status: STATUS-IN-TRANSIT
            })
        )
        
        ;; Add checkpoint
        (map-set product-history
            { product-id: product-id, checkpoint: checkpoint }
            {
                holder: new-holder,
                status: STATUS-IN-TRANSIT,
                location: location,
                timestamp: timestamp,
                notes: notes
            }
        )
        
        ;; Increment checkpoint count
        (increment-checkpoint-count product-id)
        (ok true)
    )
)

(define-public (authorize-operator (operator principal))
    (begin
        (map-set authorized-operators
            { operator: operator, manufacturer: tx-sender }
            { authorized: true }
        )
        (ok true)
    )
)

(define-public (revoke-operator (operator principal))
    (begin
        (map-set authorized-operators
            { operator: operator, manufacturer: tx-sender }
            { authorized: false }
        )
        (ok true)
    )
)