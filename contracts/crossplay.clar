;; CrossPlay - Cross-Game Asset Portability Contract
;; Built for Stacks Blockchain
;; Version 1.0.0

;; Trait definition for cross-game assets
(define-trait crossplay-asset
  (
    (get-balance (principal) (response uint uint))
    (transfer (uint principal principal) (response bool uint))
    (get-metadata () (response {name: (string-ascii 32), symbol: (string-ascii 10), decimals: uint} uint))
  )
)

;; Constants
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-INSUFFICIENT-BALANCE (err u101))
(define-constant ERR-INVALID-RECIPIENT (err u102))
(define-constant ERR-GAME-NOT-REGISTERED (err u103))
(define-constant ERR-ASSET-NOT-SUPPORTED (err u104))
(define-constant ERR-TRANSFER-FAILED (err u105))
(define-constant ERR-ALREADY-REGISTERED (err u106))

;; Data Variables
(define-data-var contract-owner principal tx-sender)
(define-data-var total-games uint u0)
(define-data-var total-assets uint u0)

;; Data Maps
;; Game registry: game-id -> game info
(define-map games
  uint
  {
    name: (string-ascii 50),
    developer: principal,
    is-active: bool,
    registered-at: uint
  }
)

;; Asset registry: asset-id -> asset info
(define-map assets
  uint
  {
    name: (string-ascii 50),
    asset-type: (string-ascii 20),
    contract-address: principal,
    creator: principal,
    supported-games: (list 10 uint),
    is-active: bool
  }
)

;; User assets: (user, asset-id) -> balance
(define-map user-assets
  {user: principal, asset-id: uint}
  uint
)

;; Asset transfers: transfer-id -> transfer info
(define-map asset-transfers
  uint
  {
    from-user: principal,
    to-user: principal,
    asset-id: uint,
    amount: uint,
    from-game: uint,
    to-game: uint,
    timestamp: uint,
    status: (string-ascii 10)
  }
)

(define-data-var transfer-counter uint u0)

;; Helper Functions
(define-private (is-contract-owner)
  (is-eq tx-sender (var-get contract-owner))
)

(define-private (is-game-developer (game-id uint))
  (match (map-get? games game-id)
    game (is-eq tx-sender (get developer game))
    false
  )
)

;; Public Functions

;; Register a new game
(define-public (register-game (name (string-ascii 50)))
  (let
    (
      (game-id (+ (var-get total-games) u1))
    )
    (asserts! (> (len name) u0) ERR-NOT-AUTHORIZED)

    (map-set games game-id
      {
        name: name,
        developer: tx-sender,
        is-active: true,
        registered-at: block-height
      }
    )
    (var-set total-games game-id)
    (ok game-id)
  )
)

;; Register a new cross-game asset
(define-public (register-asset 
  (name (string-ascii 50))
  (asset-type (string-ascii 20))
  (contract-address principal)
  (supported-games (list 10 uint))
)
  (let
    (
      (asset-id (+ (var-get total-assets) u1))
    )
    (asserts! (> (len name) u0) ERR-NOT-AUTHORIZED)
    (asserts! (> (len supported-games) u0) ERR-NOT-AUTHORIZED)
    (map-set assets asset-id
      {
        name: name,
        asset-type: asset-type,
        contract-address: contract-address,
        creator: tx-sender,
        supported-games: supported-games,
        is-active: true
      }
    )
    (var-set total-assets asset-id)
    (ok asset-id)
  )
)

;; Mint assets to user (only asset creator can mint)
(define-public (mint-asset (asset-id uint) (recipient principal) (amount uint))
  (let
    (
      (asset-info (unwrap! (map-get? assets asset-id) ERR-ASSET-NOT-SUPPORTED))
      (current-balance (default-to u0 (map-get? user-assets {user: recipient, asset-id: asset-id})))
    )
    (asserts! (is-eq tx-sender (get creator asset-info)) ERR-NOT-AUTHORIZED)
    (asserts! (get is-active asset-info) ERR-ASSET-NOT-SUPPORTED)
    (asserts! (> amount u0) ERR-NOT-AUTHORIZED)
    (map-set user-assets 
      {user: recipient, asset-id: asset-id}
      (+ current-balance amount)
    )
    (ok true)
  )
)

;; Transfer assets between users within the same game
(define-public (transfer-asset 
  (asset-id uint) 
  (recipient principal) 
  (amount uint)
  (game-id uint)
)
  (let
    (
      (sender-balance (default-to u0 (map-get? user-assets {user: tx-sender, asset-id: asset-id})))
      (recipient-balance (default-to u0 (map-get? user-assets {user: recipient, asset-id: asset-id})))
      (asset-info (unwrap! (map-get? assets asset-id) ERR-ASSET-NOT-SUPPORTED))
      (transfer-id (+ (var-get transfer-counter) u1))
    )
    (asserts! (>= sender-balance amount) ERR-INSUFFICIENT-BALANCE)
    (asserts! (not (is-eq tx-sender recipient)) ERR-INVALID-RECIPIENT)
    (asserts! (get is-active asset-info) ERR-ASSET-NOT-SUPPORTED)
    (asserts! (is-some (index-of (get supported-games asset-info) game-id)) ERR-GAME-NOT-REGISTERED)
    
    ;; Update balances
    (map-set user-assets 
      {user: tx-sender, asset-id: asset-id}
      (- sender-balance amount)
    )
    (map-set user-assets 
      {user: recipient, asset-id: asset-id}
      (+ recipient-balance amount)
    )
    
    ;; Record transfer
    (map-set asset-transfers transfer-id
      {
        from-user: tx-sender,
        to-user: recipient,
        asset-id: asset-id,
        amount: amount,
        from-game: game-id,
        to-game: game-id,
        timestamp: block-height,
        status: "completed"
      }
    )
    (var-set transfer-counter transfer-id)
    (ok transfer-id)
  )
)

;; Cross-game asset transfer
(define-public (cross-game-transfer 
  (asset-id uint) 
  (recipient principal) 
  (amount uint)
  (from-game uint)
  (to-game uint)
)
  (let
    (
      (sender-balance (default-to u0 (map-get? user-assets {user: tx-sender, asset-id: asset-id})))
      (recipient-balance (default-to u0 (map-get? user-assets {user: recipient, asset-id: asset-id})))
      (asset-info (unwrap! (map-get? assets asset-id) ERR-ASSET-NOT-SUPPORTED))
      (transfer-id (+ (var-get transfer-counter) u1))
    )
    (asserts! (>= sender-balance amount) ERR-INSUFFICIENT-BALANCE)
    (asserts! (not (is-eq tx-sender recipient)) ERR-INVALID-RECIPIENT)
    (asserts! (get is-active asset-info) ERR-ASSET-NOT-SUPPORTED)
    (asserts! (is-some (index-of (get supported-games asset-info) from-game)) ERR-GAME-NOT-REGISTERED)
    (asserts! (is-some (index-of (get supported-games asset-info) to-game)) ERR-GAME-NOT-REGISTERED)
    
    ;; Update balances
    (map-set user-assets 
      {user: tx-sender, asset-id: asset-id}
      (- sender-balance amount)
    )
    (map-set user-assets 
      {user: recipient, asset-id: asset-id}
      (+ recipient-balance amount)
    )
    
    ;; Record cross-game transfer
    (map-set asset-transfers transfer-id
      {
        from-user: tx-sender,
        to-user: recipient,
        asset-id: asset-id,
        amount: amount,
        from-game: from-game,
        to-game: to-game,
        timestamp: block-height,
        status: "completed"
      }
    )
    (var-set transfer-counter transfer-id)
    (ok transfer-id)
  )
)

;; Read-only functions

;; Get user asset balance
(define-read-only (get-user-balance (user principal) (asset-id uint))
  (default-to u0 (map-get? user-assets {user: user, asset-id: asset-id}))
)

;; Get game information
(define-read-only (get-game-info (game-id uint))
  (map-get? games game-id)
)

;; Get asset information
(define-read-only (get-asset-info (asset-id uint))
  (map-get? assets asset-id)
)

;; Get transfer information
(define-read-only (get-transfer-info (transfer-id uint))
  (map-get? asset-transfers transfer-id)
)

;; Get total number of registered games
(define-read-only (get-total-games)
  (var-get total-games)
)

;; Get total number of registered assets
(define-read-only (get-total-assets)
  (var-get total-assets)
)

;; Get contract owner
(define-read-only (get-contract-owner)
  (var-get contract-owner)
)

;; Admin functions

;; Update contract owner (only current owner)
(define-public (set-contract-owner (new-owner principal))
  (begin
    (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
    (var-set contract-owner new-owner)
    (ok true)
  )
)

;; Deactivate game (only contract owner)
(define-public (deactivate-game (game-id uint))
  (let
    (
      (game-info (unwrap! (map-get? games game-id) ERR-GAME-NOT-REGISTERED))
    )
    (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
    (map-set games game-id
      (merge game-info {is-active: false})
    )
    (ok true)
  )
)

;; Deactivate asset (only contract owner or asset creator)
(define-public (deactivate-asset (asset-id uint))
  (let
    (
      (asset-info (unwrap! (map-get? assets asset-id) ERR-ASSET-NOT-SUPPORTED))
    )
    (asserts! (or (is-contract-owner) (is-eq tx-sender (get creator asset-info))) ERR-NOT-AUTHORIZED)
    (map-set assets asset-id
      (merge asset-info {is-active: false})
    )
    (ok true)
  )
)