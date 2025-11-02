;; title: card-registry
;; version: 1.0.0
;; summary: A blockchain-based collectible card game registry with NFT cards
;; description: Mints collectible cards with unique attributes and rarity, manages card metadata and artwork references,
;; handles card evolution and upgrades, and maintains card balance for competitive gameplay.

;; token definitions
(define-non-fungible-token collectible-card uint)

;; constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-CARD-NOT-FOUND (err u101))
(define-constant ERR-ALREADY-OWNED (err u102))
(define-constant ERR-INVALID-CARD (err u103))
(define-constant ERR-INVALID-RARITY (err u104))
(define-constant ERR-INSUFFICIENT-LEVEL (err u105))
(define-constant ERR-MAX-LEVEL-REACHED (err u106))
(define-constant ERR-INVALID-STATS (err u107))

;; rarity constants
(define-constant RARITY-COMMON u1)
(define-constant RARITY-RARE u2)
(define-constant RARITY-EPIC u3)
(define-constant RARITY-LEGENDARY u4)

(define-constant MAX-LEVEL u10)
(define-constant MAX-STAT-VALUE u100)

;; data vars
(define-data-var card-id-nonce uint u0)
(define-data-var total-cards-minted uint u0)

;; data maps
(define-map cards
  uint
  {
    name: (string-ascii 50),
    rarity: uint,
    attack: uint,
    defense: uint,
    level: uint,
    artwork-uri: (string-ascii 256),
    ability: (string-ascii 100),
    created-at: uint
  }
)

(define-map card-owners
  uint
  principal
)

(define-map user-card-count
  principal
  uint
)

(define-map evolution-requirements
  uint
  {
    min-level: uint,
    target-rarity: uint
  }
)

;; private functions
(define-private (is-card-owner (card-id uint) (user principal))
  (is-eq (some user) (map-get? card-owners card-id))
)

(define-private (validate-rarity (rarity uint))
  (and 
    (>= rarity RARITY-COMMON)
    (<= rarity RARITY-LEGENDARY)
  )
)

(define-private (validate-stats (attack uint) (defense uint))
  (and
    (<= attack MAX-STAT-VALUE)
    (<= defense MAX-STAT-VALUE)
    (> attack u0)
    (> defense u0)
  )
)

(define-private (increment-user-cards (user principal))
  (let
    (
      (current-count (default-to u0 (map-get? user-card-count user)))
    )
    (map-set user-card-count user (+ current-count u1))
  )
)

(define-private (decrement-user-cards (user principal))
  (let
    (
      (current-count (default-to u0 (map-get? user-card-count user)))
    )
    (if (> current-count u0)
      (map-set user-card-count user (- current-count u1))
      false
    )
  )
)

;; public functions
(define-public (mint-card 
    (name (string-ascii 50))
    (rarity uint)
    (attack uint)
    (defense uint)
    (artwork-uri (string-ascii 256))
    (ability (string-ascii 100))
  )
  (let
    (
      (new-card-id (+ (var-get card-id-nonce) u1))
    )
    (asserts! (validate-rarity rarity) ERR-INVALID-RARITY)
    (asserts! (validate-stats attack defense) ERR-INVALID-STATS)
    
    (try! (nft-mint? collectible-card new-card-id tx-sender))
    
    (map-set cards new-card-id {
      name: name,
      rarity: rarity,
      attack: attack,
      defense: defense,
      level: u1,
      artwork-uri: artwork-uri,
      ability: ability,
      created-at: stacks-block-height
    })
    
    (map-set card-owners new-card-id tx-sender)
    (increment-user-cards tx-sender)
    
    (var-set card-id-nonce new-card-id)
    (var-set total-cards-minted (+ (var-get total-cards-minted) u1))
    
    (ok new-card-id)
  )
)

(define-public (transfer-card (card-id uint) (recipient principal))
  (let
    (
      (card-owner (unwrap! (map-get? card-owners card-id) ERR-CARD-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender card-owner) ERR-NOT-AUTHORIZED)
    (asserts! (not (is-eq tx-sender recipient)) ERR-ALREADY-OWNED)
    
    (try! (nft-transfer? collectible-card card-id tx-sender recipient))
    
    (map-set card-owners card-id recipient)
    (decrement-user-cards tx-sender)
    (increment-user-cards recipient)
    
    (ok true)
  )
)

(define-public (upgrade-card (card-id uint))
  (let
    (
      (card (unwrap! (map-get? cards card-id) ERR-CARD-NOT-FOUND))
      (card-owner (unwrap! (map-get? card-owners card-id) ERR-CARD-NOT-FOUND))
      (current-level (get level card))
      (new-level (+ current-level u1))
    )
    (asserts! (is-eq tx-sender card-owner) ERR-NOT-AUTHORIZED)
    (asserts! (< current-level MAX-LEVEL) ERR-MAX-LEVEL-REACHED)
    
    (map-set cards card-id (merge card {
      level: new-level,
      attack: (+ (get attack card) u5),
      defense: (+ (get defense card) u5)
    }))
    
    (ok new-level)
  )
)

(define-public (evolve-card (card-id uint) (new-rarity uint))
  (let
    (
      (card (unwrap! (map-get? cards card-id) ERR-CARD-NOT-FOUND))
      (card-owner (unwrap! (map-get? card-owners card-id) ERR-CARD-NOT-FOUND))
      (current-rarity (get rarity card))
      (current-level (get level card))
    )
    (asserts! (is-eq tx-sender card-owner) ERR-NOT-AUTHORIZED)
    (asserts! (validate-rarity new-rarity) ERR-INVALID-RARITY)
    (asserts! (> new-rarity current-rarity) ERR-INVALID-RARITY)
    (asserts! (>= current-level u5) ERR-INSUFFICIENT-LEVEL)
    
    (map-set cards card-id (merge card {
      rarity: new-rarity,
      attack: (* (get attack card) u2),
      defense: (* (get defense card) u2),
      level: u1
    }))
    
    (ok true)
  )
)

;; read only functions
(define-read-only (get-card-info (card-id uint))
  (map-get? cards card-id)
)

(define-read-only (get-card-owner (card-id uint))
  (map-get? card-owners card-id)
)

(define-read-only (get-user-card-count (user principal))
  (default-to u0 (map-get? user-card-count user))
)

(define-read-only (get-total-cards-minted)
  (ok (var-get total-cards-minted))
)

(define-read-only (is-owner (card-id uint) (user principal))
  (is-card-owner card-id user)
)

(define-read-only (get-card-stats (card-id uint))
  (match (map-get? cards card-id)
    card (ok {
      attack: (get attack card),
      defense: (get defense card),
      level: (get level card),
      rarity: (get rarity card)
    })
    ERR-CARD-NOT-FOUND
  )
)

(define-read-only (get-card-rarity (card-id uint))
  (match (map-get? cards card-id)
    card (ok (get rarity card))
    ERR-CARD-NOT-FOUND
  )
)

(define-read-only (can-upgrade (card-id uint))
  (match (map-get? cards card-id)
    card (ok (< (get level card) MAX-LEVEL))
    ERR-CARD-NOT-FOUND
  )
)

(define-read-only (can-evolve (card-id uint))
  (match (map-get? cards card-id)
    card (ok (and 
      (>= (get level card) u5)
      (< (get rarity card) RARITY-LEGENDARY)
    ))
    ERR-CARD-NOT-FOUND
  )
)
