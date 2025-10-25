# ResearchChain

A decentralized platform for proposing, reviewing, and funding scientific research through peer consensus on the Stacks blockchain.

## Overview

ResearchChain enables scientific investigation governance with peer-driven selection. The platform allows researchers to register as peers, submit research proposals, vote on proposals, and provide peer reviews. The system uses a reputation-based mechanism to incentivize quality contributions and collaborative decision-making in the scientific community.

## Features

- **Peer Registration**: Researchers can register as peer reviewers on the platform
- **Proposal Submission**: Registered peers can submit research proposals with titles, descriptions, and funding requirements
- **Decentralized Voting**: Community-driven voting mechanism for proposal approval or rejection
- **Peer Review System**: Structured peer review process with scoring and comments
- **Reputation System**: Track and reward active participants based on their contributions
- **Automated Finalization**: Proposals automatically finalize once minimum vote threshold is reached
- **Status Tracking**: Complete lifecycle management from submission to completion
- **Transparent History**: All votes, reviews, and proposal changes are recorded on-chain

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Clarity Version**: 3
- **Epoch**: Latest
- **Contract Name**: ResearchChain

### Proposal Status States

| Status | Code | Description |
|--------|------|-------------|
| Pending | `u0` | Initial state (not currently used) |
| Active | `u1` | Proposal is open for voting |
| Approved | `u2` | Proposal has been approved by peers |
| Rejected | `u3` | Proposal has been rejected by peers |
| Completed | `u4` | Approved proposal has been completed |

### Constants

- **Minimum Votes Required**: 3 votes needed to finalize a proposal decision
- **Review Score Range**: 0-100 points
- **Reputation Rewards**:
  - Completing a review: +1 reputation
  - Approved proposal: +3 reputation
  - Completing an approved proposal: +5 reputation

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed on your system
- Node.js and npm (for testing utilities)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd ResearchChain
```

2. Navigate to the contract directory:
```bash
cd ResearchChain_contract
```

3. Install dependencies:
```bash
npm install
```

4. Check contract syntax:
```bash
clarinet check
```

5. Run tests:
```bash
clarinet test
```

## Usage Examples

### Registering as a Peer Researcher

```clarity
(contract-call? .ResearchChain register-peer)
```

### Submitting a Research Proposal

```clarity
(contract-call? .ResearchChain submit-proposal
    "Novel Approach to Quantum Computing"
    u"This research proposes a new method for error correction in quantum systems using topological principles."
    u50000)
```

### Voting on a Proposal

Vote in favor:
```clarity
(contract-call? .ResearchChain vote-on-proposal u1 true)
```

Vote against:
```clarity
(contract-call? .ResearchChain vote-on-proposal u1 false)
```

### Submitting a Peer Review

```clarity
(contract-call? .ResearchChain submit-review
    u1
    u85
    u"Excellent methodology and clear objectives. Minor concerns about sample size.")
```

### Completing a Proposal

```clarity
(contract-call? .ResearchChain complete-proposal u1)
```

### Querying Proposal Information

```clarity
(contract-call? .ResearchChain get-proposal u1)
```

### Checking Peer Researcher Details

```clarity
(contract-call? .ResearchChain get-peer-researcher 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

## Contract Functions Documentation

### Public Functions

#### register-peer

Registers the caller as a peer researcher on the platform.

**Parameters**: None

**Returns**: `(response bool uint)`

**Errors**:
- `err-already-registered (u107)`: User is already registered

**Effects**:
- Creates a new peer researcher entry with initial reputation of 0
- Increments the total peer count

---

#### submit-proposal

Submits a new research proposal for peer review and voting.

**Parameters**:
- `title (string-ascii 100)`: Proposal title
- `description (string-utf8 500)`: Detailed proposal description
- `funding-amount (uint)`: Requested funding amount

**Returns**: `(response uint uint)` - Returns the new proposal ID on success

**Errors**:
- `err-not-registered (u108)`: Caller must be a registered peer

**Effects**:
- Creates a new proposal with status `active`
- Increments proposer's proposals-submitted count
- Returns unique proposal ID

---

#### vote-on-proposal

Casts a vote on an active research proposal.

**Parameters**:
- `proposal-id (uint)`: ID of the proposal to vote on
- `vote-for (bool)`: true for approval, false for rejection

**Returns**: `(response bool uint)`

**Errors**:
- `err-not-found (u101)`: Proposal does not exist
- `err-not-registered (u108)`: Voter must be a registered peer
- `err-proposal-closed (u105)`: Proposal is no longer active
- `err-already-voted (u103)`: Voter has already voted on this proposal

**Effects**:
- Records the vote with timestamp
- Updates proposal vote counts
- Automatically finalizes proposal if minimum votes reached
- Updates proposer reputation if finalized

---

#### submit-review

Submits a peer review for a research proposal.

**Parameters**:
- `proposal-id (uint)`: ID of the proposal to review
- `score (uint)`: Review score (0-100)
- `comments (string-utf8 300)`: Review comments

**Returns**: `(response bool uint)`

**Errors**:
- `err-not-found (u101)`: Proposal does not exist
- `err-not-registered (u108)`: Reviewer must be a registered peer
- `err-invalid-status (u104)`: Score must be between 0-100

**Effects**:
- Records the peer review with score and comments
- Increments reviewer's reviews-completed count
- Increases reviewer's reputation by 1

---

#### complete-proposal

Marks an approved proposal as completed.

**Parameters**:
- `proposal-id (uint)`: ID of the proposal to complete

**Returns**: `(response bool uint)`

**Errors**:
- `err-not-found (u101)`: Proposal does not exist
- `err-unauthorized (u102)`: Only the proposer can complete their proposal
- `err-invalid-status (u104)`: Proposal must be in approved status

**Effects**:
- Updates proposal status to `completed`
- Increases proposer's reputation by 5

---

### Read-Only Functions

#### get-proposal

Retrieves proposal details by ID.

**Parameters**:
- `proposal-id (uint)`: ID of the proposal

**Returns**: `(response (optional proposal-data) uint)`

---

#### get-peer-researcher

Retrieves peer researcher information.

**Parameters**:
- `peer (principal)`: Address of the peer researcher

**Returns**: `(response (optional peer-data) uint)`

---

#### get-vote

Retrieves a specific vote on a proposal.

**Parameters**:
- `proposal-id (uint)`: ID of the proposal
- `voter (principal)`: Address of the voter

**Returns**: `(response (optional vote-data) uint)`

---

#### get-review

Retrieves a peer review for a proposal.

**Parameters**:
- `proposal-id (uint)`: ID of the proposal
- `reviewer (principal)`: Address of the reviewer

**Returns**: `(response (optional review-data) uint)`

---

#### get-proposal-count

Returns the total number of proposals submitted.

**Returns**: `(response uint uint)`

---

#### get-peer-count

Returns the total number of registered peer researchers.

**Returns**: `(response uint uint)`

---

#### is-registered-peer

Checks if an address is a registered peer researcher.

**Parameters**:
- `peer (principal)`: Address to check

**Returns**: `(response bool uint)`

---

## Deployment Guide

### Local Deployment (Devnet)

1. Start the local Clarinet console:
```bash
clarinet console
```

2. Deploy the contract:
```clarity
(contract-call? .ResearchChain register-peer)
```

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Review and configure mainnet settings in `settings/Mainnet.toml`

2. Thoroughly test on testnet before mainnet deployment

3. Deploy to mainnet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

4. Verify contract deployment:
```bash
clarinet deployments check --mainnet
```

## Data Structures

### Peer Researcher
```clarity
{
    reputation: uint,
    proposals-submitted: uint,
    reviews-completed: uint,
    registered-at: uint
}
```

### Proposal
```clarity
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
```

### Vote
```clarity
{
    vote: bool,
    voted-at: uint
}
```

### Review
```clarity
{
    score: uint,
    comments: (string-utf8 300),
    reviewed-at: uint
}
```

## Security Considerations

### Access Control

- **Registration**: Any principal can register as a peer researcher once
- **Proposal Submission**: Only registered peers can submit proposals
- **Voting**: Only registered peers can vote; one vote per proposal per peer
- **Reviews**: Only registered peers can submit reviews
- **Completion**: Only the original proposer can mark their approved proposal as complete

### Validation Checks

- Double-voting prevention through vote tracking
- Duplicate registration prevention
- Proposal status validation before state changes
- Review score validation (0-100 range)
- Authorization checks for proposal completion

### Best Practices

1. **Test Thoroughly**: Always test on devnet and testnet before mainnet deployment
2. **Peer Registration**: Users should register as peers before attempting other operations
3. **Review Scores**: Keep review scores objective and within the 0-100 range
4. **Proposal Management**: Ensure proposals are only marked complete when actually finished
5. **Voting Strategy**: Encourage minimum 3 votes for fair decision-making

### Known Limitations

- No mechanism to revoke or modify votes after submission
- No appeal process for rejected proposals
- Reviews cannot be updated once submitted
- No funding distribution mechanism (proposals track amounts but don't handle transfers)
- Reputation cannot decrease (no penalty mechanism)
- No time-based expiration for proposals

## Project Structure

```
ResearchChain/
├── ResearchChain_contract/
│   ├── contracts/
│   │   └── ResearchChain.clar          # Main smart contract
│   ├── settings/
│   │   ├── Devnet.toml                 # Local development settings
│   │   ├── Testnet.toml                # Testnet configuration
│   │   └── Mainnet.toml                # Mainnet configuration
│   ├── Clarinet.toml                   # Project configuration
│   ├── package.json                    # Node.js dependencies
│   └── tsconfig.json                   # TypeScript configuration
└── README.md                           # This file
```

## Contributing

Contributions are welcome! When contributing to this project:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass with `clarinet test`
5. Submit a pull request with a clear description

## License

This project is available for use under the terms specified by the project maintainers.

## Support

For questions, issues, or contributions:
- Open an issue in the repository
- Review existing documentation
- Test thoroughly on devnet before deploying

## Version History

- **v1.0.0**: Initial release with core functionality
  - Peer registration system
  - Proposal submission and voting
  - Peer review mechanism
  - Reputation tracking
  - Automated proposal finalization
