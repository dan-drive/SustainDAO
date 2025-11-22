;; title: SustainDAO
;; version: 1.0.0
;; summary: Environmental responsibility voting contract for green practice adoption
;; description: A decentralized platform for voting on sustainability initiatives,
;; tracking green practices, community benchmarking, and distributing reward tokens

;; traits
;;

;; token definitions
(define-fungible-token green-token)

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-voted (err u102))
(define-constant err-proposal-inactive (err u103))
(define-constant err-insufficient-balance (err u104))
(define-constant err-invalid-parameter (err u105))
(define-constant err-already-claimed (err u106))
(define-constant err-not-member (err u107))
(define-constant err-practice-exists (err u108))

(define-constant voting-period u144) ;; approximately 24 hours in blocks
(define-constant reward-per-vote u10)
(define-constant practice-completion-reward u100)
(define-constant quorum-percentage u20) ;; 20% of members needed

;; data vars
(define-data-var proposal-counter uint u0)
(define-data-var practice-counter uint u0)
(define-data-var total-members uint u0)
(define-data-var total-green-tokens uint u0)

;; data maps

;; Member registry with sustainability score
(define-map members
    principal
    {
        joined-at: uint,
        sustainability-score: uint,
        practices-completed: uint,
        votes-cast: uint,
        rewards-earned: uint
    }
)

;; Green practice definitions
(define-map green-practices
    uint
    {
        name: (string-ascii 100),
        description: (string-ascii 500),
        carbon-offset: uint, ;; estimated CO2 offset in kg
        difficulty: uint, ;; 1-5 scale
        created-by: principal,
        active: bool
    }
)

;; Member practice completion tracking
(define-map member-practices
    { member: principal, practice-id: uint }
    {
        completed-at: uint,
        verified: bool,
        reward-claimed: bool
    }
)

;; Sustainability proposals
(define-map proposals
    uint
    {
        title: (string-ascii 100),
        description: (string-ascii 500),
        proposer: principal,
        created-at: uint,
        ends-at: uint,
        yes-votes: uint,
        no-votes: uint,
        executed: bool,
        active: bool,
        proposal-type: (string-ascii 50)
    }
)

;; Vote tracking
(define-map votes
    { proposal-id: uint, voter: principal }
    { vote: bool, voted-at: uint }
)

;; Community benchmarking leaderboard
(define-map leaderboard-rankings
    uint ;; rank position
    principal
)

;; public functions

;; Member registration
(define-public (register-member)
    (let
        (
            (caller tx-sender)
        )
        (asserts! (is-none (map-get? members caller)) err-not-member)
        (map-set members caller {
            joined-at: stacks-block-height,
            sustainability-score: u0,
            practices-completed: u0,
            votes-cast: u0,
            rewards-earned: u0
        })
        (var-set total-members (+ (var-get total-members) u1))
        ;; Mint initial green tokens as welcome bonus
        (try! (ft-mint? green-token u50 caller))
        (var-set total-green-tokens (+ (var-get total-green-tokens) u50))
        (ok true)
    )
)

;; Create a new green practice
(define-public (create-practice (name (string-ascii 100))
                                (description (string-ascii 500))
                                (carbon-offset uint)
                                (difficulty uint))
    (let
        (
            (practice-id (+ (var-get practice-counter) u1))
            (caller tx-sender)
        )
        (asserts! (is-some (map-get? members caller)) err-not-member)
        (asserts! (and (>= difficulty u1) (<= difficulty u5)) err-invalid-parameter)

        (map-set green-practices practice-id {
            name: name,
            description: description,
            carbon-offset: carbon-offset,
            difficulty: difficulty,
            created-by: caller,
            active: true
        })
        (var-set practice-counter practice-id)
        (ok practice-id)
    )
)

;; Complete a green practice
(define-public (complete-practice (practice-id uint))
    (let
        (
            (caller tx-sender)
            (practice (unwrap! (map-get? green-practices practice-id) err-not-found))
            (member-data (unwrap! (map-get? members caller) err-not-member))
        )
        (asserts! (get active practice) err-proposal-inactive)
        (asserts! (is-none (map-get? member-practices { member: caller, practice-id: practice-id }))
                  err-already-claimed)

        ;; Record practice completion
        (map-set member-practices
            { member: caller, practice-id: practice-id }
            {
                completed-at: stacks-block-height,
                verified: false, ;; Can be verified by community later
                reward-claimed: false
            }
        )

        ;; Update member stats
        (map-set members caller (merge member-data {
            practices-completed: (+ (get practices-completed member-data) u1),
            sustainability-score: (+ (get sustainability-score member-data)
                                    (* (get difficulty practice) u10))
        }))

        (ok true)
    )
)

;; Claim rewards for completed practice
(define-public (claim-practice-reward (practice-id uint))
    (let
        (
            (caller tx-sender)
            (practice (unwrap! (map-get? green-practices practice-id) err-not-found))
            (completion (unwrap! (map-get? member-practices
                                          { member: caller, practice-id: practice-id })
                                err-not-found))
            (member-data (unwrap! (map-get? members caller) err-not-member))
            (reward-amount (* practice-completion-reward (get difficulty practice)))
        )
        (asserts! (not (get reward-claimed completion)) err-already-claimed)

        ;; Mark reward as claimed
        (map-set member-practices
            { member: caller, practice-id: practice-id }
            (merge completion { reward-claimed: true })
        )

        ;; Mint reward tokens
        (try! (ft-mint? green-token reward-amount caller))
        (var-set total-green-tokens (+ (var-get total-green-tokens) reward-amount))

        ;; Update member rewards earned
        (map-set members caller (merge member-data {
            rewards-earned: (+ (get rewards-earned member-data) reward-amount)
        }))

        (ok reward-amount)
    )
)

;; Create a sustainability proposal
(define-public (create-proposal (title (string-ascii 100))
                                (description (string-ascii 500))
                                (proposal-type (string-ascii 50)))
    (let
        (
            (proposal-id (+ (var-get proposal-counter) u1))
            (caller tx-sender)
        )
        (asserts! (is-some (map-get? members caller)) err-not-member)

        (map-set proposals proposal-id {
            title: title,
            description: description,
            proposer: caller,
            created-at: stacks-block-height,
            ends-at: (+ stacks-block-height voting-period),
            yes-votes: u0,
            no-votes: u0,
            executed: false,
            active: true,
            proposal-type: proposal-type
        })
        (var-set proposal-counter proposal-id)
        (ok proposal-id)
    )
)

;; Vote on a proposal
(define-public (vote-on-proposal (proposal-id uint) (vote-yes bool))
    (let
        (
            (caller tx-sender)
            (proposal (unwrap! (map-get? proposals proposal-id) err-not-found))
            (member-data (unwrap! (map-get? members caller) err-not-member))
        )
        (asserts! (get active proposal) err-proposal-inactive)
        (asserts! (< stacks-block-height (get ends-at proposal)) err-proposal-inactive)
        (asserts! (is-none (map-get? votes { proposal-id: proposal-id, voter: caller }))
                  err-already-voted)

        ;; Record vote
        (map-set votes
            { proposal-id: proposal-id, voter: caller }
            { vote: vote-yes, voted-at: stacks-block-height }
        )

        ;; Update proposal vote counts
        (map-set proposals proposal-id
            (merge proposal {
                yes-votes: (if vote-yes
                              (+ (get yes-votes proposal) u1)
                              (get yes-votes proposal)),
                no-votes: (if vote-yes
                             (get no-votes proposal)
                             (+ (get no-votes proposal) u1))
            })
        )

        ;; Update member voting stats and mint reward tokens
        (map-set members caller (merge member-data {
            votes-cast: (+ (get votes-cast member-data) u1),
            sustainability-score: (+ (get sustainability-score member-data) u5),
            rewards-earned: (+ (get rewards-earned member-data) reward-per-vote)
        }))

        (try! (ft-mint? green-token reward-per-vote caller))
        (var-set total-green-tokens (+ (var-get total-green-tokens) reward-per-vote))

        (ok true)
    )
)

;; Execute a proposal (admin function)
(define-public (execute-proposal (proposal-id uint))
    (let
        (
            (proposal (unwrap! (map-get? proposals proposal-id) err-not-found))
            (total-votes (+ (get yes-votes proposal) (get no-votes proposal)))
            (quorum-needed (/ (* (var-get total-members) quorum-percentage) u100))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (get active proposal) err-proposal-inactive)
        (asserts! (>= stacks-block-height (get ends-at proposal)) err-proposal-inactive)
        (asserts! (not (get executed proposal)) err-already-claimed)
        (asserts! (>= total-votes quorum-needed) err-invalid-parameter)

        ;; Mark as executed
        (map-set proposals proposal-id
            (merge proposal {
                executed: true,
                active: false
            })
        )

        (ok (> (get yes-votes proposal) (get no-votes proposal)))
    )
)

;; Transfer green tokens
(define-public (transfer-tokens (amount uint) (recipient principal))
    (let
        (
            (caller tx-sender)
        )
        (asserts! (is-some (map-get? members caller)) err-not-member)
        (asserts! (is-some (map-get? members recipient)) err-not-member)
        (try! (ft-transfer? green-token amount caller recipient))
        (ok true)
    )
)

;; Burn tokens to offset carbon (symbolic)
(define-public (burn-for-offset (amount uint))
    (let
        (
            (caller tx-sender)
        )
        (asserts! (is-some (map-get? members caller)) err-not-member)
        (try! (ft-burn? green-token amount caller))
        (var-set total-green-tokens (- (var-get total-green-tokens) amount))
        (ok true)
    )
)

;; read only functions

;; Get member information
(define-read-only (get-member (member principal))
    (ok (map-get? members member))
)

;; Get green practice details
(define-read-only (get-practice (practice-id uint))
    (ok (map-get? green-practices practice-id))
)

;; Get proposal details
(define-read-only (get-proposal (proposal-id uint))
    (ok (map-get? proposals proposal-id))
)

;; Get member's practice completion
(define-read-only (get-member-practice (member principal) (practice-id uint))
    (ok (map-get? member-practices { member: member, practice-id: practice-id }))
)

;; Get vote information
(define-read-only (get-vote (proposal-id uint) (voter principal))
    (ok (map-get? votes { proposal-id: proposal-id, voter: voter }))
)

;; Get token balance
(define-read-only (get-balance (account principal))
    (ok (ft-get-balance green-token account))
)

;; Get total supply of green tokens
(define-read-only (get-total-supply)
    (ok (var-get total-green-tokens))
)

;; Get total members count
(define-read-only (get-total-members)
    (ok (var-get total-members))
)

;; Get proposal count
(define-read-only (get-proposal-count)
    (ok (var-get proposal-counter))
)

;; Get practice count
(define-read-only (get-practice-count)
    (ok (var-get practice-counter))
)

;; Check if proposal has reached quorum
(define-read-only (check-quorum (proposal-id uint))
    (match (map-get? proposals proposal-id)
        proposal
            (let
                (
                    (total-votes (+ (get yes-votes proposal) (get no-votes proposal)))
                    (quorum-needed (/ (* (var-get total-members) quorum-percentage) u100))
                )
                (ok (>= total-votes quorum-needed))
            )
        (err err-not-found)
    )
)

;; Get member's sustainability rank (simplified)
(define-read-only (get-member-rank (member principal))
    (match (map-get? members member)
        member-data
            (ok (get sustainability-score member-data))
        (err err-not-member)
    )
)

;; private functions

;; Calculate sustainability score based on multiple factors
(define-private (calculate-sustainability-score (practices uint) (votes-count uint) (difficulty-sum uint))
    (+ (* practices u10) (* votes-count u5) difficulty-sum)
)
