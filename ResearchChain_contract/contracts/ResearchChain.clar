;; title: ResearchChain
;; version: 1.0.0
;; summary: Scientific investigation governance with peer-driven selection
;; description: A decentralized platform for proposing, reviewing, and funding scientific research through peer consensus

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-voted (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-proposal-closed (err u105))
(define-constant err-insufficient-votes (err u106))
(define-constant err-already-registered (err u107))
(define-constant err-not-registered (err u108))

;; Proposal status constants
(define-constant status-pending u0)
(define-constant status-active u1)
(define-constant status-approved u2)
(define-constant status-rejected u3)
(define-constant status-completed u4)

;; Minimum votes required for a decision
(define-constant min-votes-required u3)

;; data vars
;;
(define-data-var proposal-nonce uint u0)
(define-data-var peer-count uint u0)

;; data maps
;;

;; Map to track registered peer researchers
(define-map peer-researchers
    principal
    {
        reputation: uint,
        proposals-submitted: uint,
        reviews-completed: uint,
        registered-at: uint
    }
)

;; Map to store research proposals
(define-map proposals
    uint
    {
        proposer: principal,
        title: (string-ascii 100),
        description: (string-utf8 500),
        funding-amount: uint,
        status: uint,
        votes-for: uint,
        votes-against: uint,
        created-at: uint,
        decided-at: (optional uint)
    }
)

;; Map to track votes on proposals
(define-map proposal-votes
    { proposal-id: uint, voter: principal }
    { vote: bool, voted-at: uint }
)

;; Map to track peer reviews
(define-map peer-reviews
    { proposal-id: uint, reviewer: principal }
    {
        score: uint,
        comments: (string-utf8 300),
        reviewed-at: uint
    }
)

;; public functions
;;

;; Register as a peer researcher
(define-public (register-peer)
    (let
        (
            (caller tx-sender)
        )
        (asserts! (is-none (map-get? peer-researchers caller)) err-already-registered)
        (map-set peer-researchers caller
            {
                reputation: u0,
                proposals-submitted: u0,
                reviews-completed: u0,
                registered-at: stacks-block-height
            }
        )
        (var-set peer-count (+ (var-get peer-count) u1))
        (ok true)
    )
)

;; Submit a research proposal
(define-public (submit-proposal (title (string-ascii 100)) (description (string-utf8 500)) (funding-amount uint))
    (let
        (
            (proposal-id (+ (var-get proposal-nonce) u1))
            (caller tx-sender)
            (peer-data (unwrap! (map-get? peer-researchers caller) err-not-registered))
        )
        (map-set proposals proposal-id
            {
                proposer: caller,
                title: title,
                description: description,
                funding-amount: funding-amount,
                status: status-active,
                votes-for: u0,
                votes-against: u0,
                created-at: stacks-block-height,
                decided-at: none
            }
        )
        (map-set peer-researchers caller
            (merge peer-data { proposals-submitted: (+ (get proposals-submitted peer-data) u1) })
        )
        (var-set proposal-nonce proposal-id)
        (ok proposal-id)
    )
)

;; Vote on a proposal
(define-public (vote-on-proposal (proposal-id uint) (vote-for bool))
    (let
        (
            (caller tx-sender)
            (proposal (unwrap! (map-get? proposals proposal-id) err-not-found))
            (peer-data (unwrap! (map-get? peer-researchers caller) err-not-registered))
        )
        ;; Check if proposal is active
        (asserts! (is-eq (get status proposal) status-active) err-proposal-closed)

        ;; Check if already voted
        (asserts! (is-none (map-get? proposal-votes { proposal-id: proposal-id, voter: caller })) err-already-voted)

        ;; Record vote
        (map-set proposal-votes { proposal-id: proposal-id, voter: caller }
            { vote: vote-for, voted-at: stacks-block-height }
        )

        ;; Update proposal vote counts
        (if vote-for
            (map-set proposals proposal-id
                (merge proposal { votes-for: (+ (get votes-for proposal) u1) })
            )
            (map-set proposals proposal-id
                (merge proposal { votes-against: (+ (get votes-against proposal) u1) })
            )
        )

        ;; Check if we have enough votes to make a decision
        (try! (finalize-proposal-if-ready proposal-id))

        (ok true)
    )
)

;; Submit a peer review for a proposal
(define-public (submit-review (proposal-id uint) (score uint) (comments (string-utf8 300)))
    (let
        (
            (caller tx-sender)
            (proposal (unwrap! (map-get? proposals proposal-id) err-not-found))
            (peer-data (unwrap! (map-get? peer-researchers caller) err-not-registered))
        )
        ;; Ensure proposal exists and score is valid (0-100)
        (asserts! (<= score u100) err-invalid-status)

        ;; Record review
        (map-set peer-reviews { proposal-id: proposal-id, reviewer: caller }
            {
                score: score,
                comments: comments,
                reviewed-at: stacks-block-height
            }
        )

        ;; Update reviewer's stats and reputation
        (map-set peer-researchers caller
            (merge peer-data
                {
                    reviews-completed: (+ (get reviews-completed peer-data) u1),
                    reputation: (+ (get reputation peer-data) u1)
                }
            )
        )

        (ok true)
    )
)

;; Mark proposal as completed (only proposer can do this)
(define-public (complete-proposal (proposal-id uint))
    (let
        (
            (caller tx-sender)
            (proposal (unwrap! (map-get? proposals proposal-id) err-not-found))
        )
        (asserts! (is-eq caller (get proposer proposal)) err-unauthorized)
        (asserts! (is-eq (get status proposal) status-approved) err-invalid-status)

        (map-set proposals proposal-id
            (merge proposal { status: status-completed })
        )

        ;; Increase proposer's reputation
        (let
            (
                (peer-data (unwrap! (map-get? peer-researchers caller) err-not-registered))
            )
            (map-set peer-researchers caller
                (merge peer-data { reputation: (+ (get reputation peer-data) u5) })
            )
        )

        (ok true)
    )
)

;; read only functions
;;

;; Get proposal details
(define-read-only (get-proposal (proposal-id uint))
    (ok (map-get? proposals proposal-id))
)

;; Get peer researcher details
(define-read-only (get-peer-researcher (peer principal))
    (ok (map-get? peer-researchers peer))
)

;; Get vote for a proposal
(define-read-only (get-vote (proposal-id uint) (voter principal))
    (ok (map-get? proposal-votes { proposal-id: proposal-id, voter: voter }))
)

;; Get peer review
(define-read-only (get-review (proposal-id uint) (reviewer principal))
    (ok (map-get? peer-reviews { proposal-id: proposal-id, reviewer: reviewer }))
)

;; Get total number of proposals
(define-read-only (get-proposal-count)
    (ok (var-get proposal-nonce))
)

;; Get total number of registered peers
(define-read-only (get-peer-count)
    (ok (var-get peer-count))
)

;; Check if an address is a registered peer
(define-read-only (is-registered-peer (peer principal))
    (ok (is-some (map-get? peer-researchers peer)))
)

;; private functions
;;

;; Finalize proposal if enough votes are collected
(define-private (finalize-proposal-if-ready (proposal-id uint))
    (let
        (
            (proposal (unwrap! (map-get? proposals proposal-id) err-not-found))
            (total-votes (+ (get votes-for proposal) (get votes-against proposal)))
        )
        (if (>= total-votes min-votes-required)
            (let
                (
                    (new-status (if (> (get votes-for proposal) (get votes-against proposal))
                        status-approved
                        status-rejected
                    ))
                )
                (map-set proposals proposal-id
                    (merge proposal
                        {
                            status: new-status,
                            decided-at: (some stacks-block-height)
                        }
                    )
                )

                ;; Update proposer's reputation based on outcome
                (let
                    (
                        (proposer-data (unwrap! (map-get? peer-researchers (get proposer proposal)) err-not-found))
                        (reputation-change (if (is-eq new-status status-approved) u3 u0))
                    )
                    (map-set peer-researchers (get proposer proposal)
                        (merge proposer-data { reputation: (+ (get reputation proposer-data) reputation-change) })
                    )
                )

                (ok true)
            )
            (ok false)
        )
    )
)
