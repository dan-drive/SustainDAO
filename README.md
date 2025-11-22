# SustainDAO

A decentralized autonomous organization (DAO) smart contract for environmental responsibility voting, green practice adoption, and sustainability initiatives. Built on the Stacks blockchain using Clarity smart contract language.

## Description

SustainDAO enables communities to collaborate on environmental sustainability through a transparent, blockchain-based governance system. Members can propose and vote on sustainability initiatives, complete green practices, earn reward tokens, and participate in community benchmarking. The platform incentivizes environmental action through a native green token system that rewards participation and achievement.

## Features

### Member Management
- Member registration with automatic welcome bonus (50 green tokens)
- Sustainability score tracking based on practices and voting participation
- Personal statistics including practices completed, votes cast, and rewards earned
- Community benchmarking and ranking system

### Green Practice System
- Create and define green practices with carbon offset estimates
- 5-tier difficulty rating system
- Practice completion tracking and verification
- Reward distribution based on practice difficulty (100 tokens per difficulty level)
- Prevention of duplicate practice claims

### Governance and Voting
- Create sustainability proposals with customizable types
- Time-bound voting periods (approximately 24 hours)
- Quorum requirements (20% of members)
- Automatic vote counting and proposal execution
- Vote rewards (10 green tokens per vote)
- Double-voting prevention

### Token Economics
- Native green-token fungible token
- Rewards for voting participation
- Rewards for completing green practices
- Token transfers between members
- Carbon offset mechanism through token burning
- Total supply tracking

### Community Features
- Leaderboard rankings based on sustainability scores
- Practice verification system
- Community-driven practice creation
- Transparent proposal tracking

## Technical Specifications

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Contract Version**: 1.0.0
- **Token Standard**: SIP-010 compatible fungible token
- **Voting Period**: 144 blocks (approximately 24 hours)
- **Quorum Requirement**: 20% of total members
- **Difficulty Scale**: 1-5

### Constants

| Constant | Value | Description |
|----------|-------|-------------|
| `voting-period` | 144 | Blocks until proposal voting ends |
| `reward-per-vote` | 10 | Tokens awarded per vote cast |
| `practice-completion-reward` | 100 | Base reward tokens per practice |
| `quorum-percentage` | 20 | Minimum voter participation percentage |

### Error Codes

| Code | Error | Description |
|------|-------|-------------|
| u100 | `err-owner-only` | Operation restricted to contract owner |
| u101 | `err-not-found` | Resource not found |
| u102 | `err-already-voted` | User has already voted on proposal |
| u103 | `err-proposal-inactive` | Proposal is not active or expired |
| u104 | `err-insufficient-balance` | Insufficient token balance |
| u105 | `err-invalid-parameter` | Invalid parameter provided |
| u106 | `err-already-claimed` | Reward already claimed |
| u107 | `err-not-member` | User is not a registered member |
| u108 | `err-practice-exists` | Practice already exists |

## Installation

### Prerequisites

- Node.js (v18 or higher)
- Clarinet CLI
- Stacks Wallet

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd SustainDAO
```

2. Install dependencies:
```bash
cd SustainDAO_contract
npm install
```

3. Run tests:
```bash
npm test
```

4. Run tests with coverage:
```bash
npm run test:report
```

5. Watch mode for development:
```bash
npm run test:watch
```

## Usage Examples

### Register as a Member

```clarity
(contract-call? .SustainDAO register-member)
```

Members receive 50 green tokens upon registration.

### Create a Green Practice

```clarity
(contract-call? .SustainDAO create-practice
    "Solar Panel Installation"
    "Install solar panels to reduce grid dependency and carbon emissions"
    u500  ;; 500 kg CO2 offset
    u4    ;; Difficulty level 4
)
```

### Complete a Practice

```clarity
(contract-call? .SustainDAO complete-practice u1)
```

### Claim Practice Rewards

```clarity
(contract-call? .SustainDAO claim-practice-reward u1)
```

Rewards are calculated as: `difficulty × 100 tokens`

### Create a Proposal

```clarity
(contract-call? .SustainDAO create-proposal
    "Community Solar Farm Initiative"
    "Proposal to establish a community-owned solar farm for renewable energy generation"
    "infrastructure"
)
```

### Vote on a Proposal

```clarity
(contract-call? .SustainDAO vote-on-proposal u1 true)
```

Voting yes on proposal ID 1. Voters receive 10 green tokens.

### Transfer Tokens

```clarity
(contract-call? .SustainDAO transfer-tokens u100 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

### Burn Tokens for Carbon Offset

```clarity
(contract-call? .SustainDAO burn-for-offset u500)
```

Symbolically offset carbon by burning tokens.

## Contract Functions Documentation

### Public Functions

#### Member Management

**register-member**
- Parameters: None
- Returns: `(response bool uint)`
- Description: Registers a new member and mints 50 welcome tokens

#### Green Practices

**create-practice**
- Parameters: `name`, `description`, `carbon-offset`, `difficulty`
- Returns: `(response uint uint)`
- Description: Creates a new green practice definition
- Constraints: Difficulty must be between 1-5

**complete-practice**
- Parameters: `practice-id`
- Returns: `(response bool uint)`
- Description: Records practice completion for the caller

**claim-practice-reward**
- Parameters: `practice-id`
- Returns: `(response uint uint)`
- Description: Claims reward tokens for completed practice

#### Governance

**create-proposal**
- Parameters: `title`, `description`, `proposal-type`
- Returns: `(response uint uint)`
- Description: Creates a new sustainability proposal

**vote-on-proposal**
- Parameters: `proposal-id`, `vote-yes`
- Returns: `(response bool uint)`
- Description: Casts a vote on an active proposal

**execute-proposal**
- Parameters: `proposal-id`
- Returns: `(response bool uint)`
- Description: Executes a proposal after voting period (owner only)
- Constraints: Requires quorum to be met

#### Token Operations

**transfer-tokens**
- Parameters: `amount`, `recipient`
- Returns: `(response bool uint)`
- Description: Transfers tokens between members

**burn-for-offset**
- Parameters: `amount`
- Returns: `(response bool uint)`
- Description: Burns tokens to symbolically offset carbon

### Read-Only Functions

**get-member**
- Parameters: `member`
- Returns: Member data including sustainability score and statistics

**get-practice**
- Parameters: `practice-id`
- Returns: Green practice details

**get-proposal**
- Parameters: `proposal-id`
- Returns: Proposal details including vote counts

**get-member-practice**
- Parameters: `member`, `practice-id`
- Returns: Practice completion status for a member

**get-vote**
- Parameters: `proposal-id`, `voter`
- Returns: Vote details for a specific voter

**get-balance**
- Parameters: `account`
- Returns: Token balance of an account

**get-total-supply**
- Parameters: None
- Returns: Total green token supply

**get-total-members**
- Parameters: None
- Returns: Total registered members

**get-proposal-count**
- Parameters: None
- Returns: Total number of proposals created

**get-practice-count**
- Parameters: None
- Returns: Total number of practices created

**check-quorum**
- Parameters: `proposal-id`
- Returns: Whether proposal has reached quorum

**get-member-rank**
- Parameters: `member`
- Returns: Member's sustainability score for ranking

## Deployment Guide

### Local Deployment (Clarinet)

1. Initialize Clarinet project (if not already done):
```bash
clarinet integrate
```

2. Check contract syntax:
```bash
clarinet check
```

3. Deploy to local devnet:
```bash
clarinet integrate
```

### Testnet Deployment

1. Configure your testnet deployment settings in `Clarinet.toml`

2. Deploy to testnet:
```bash
clarinet deploy --testnet
```

3. Verify deployment:
```bash
clarinet console --testnet
```

### Mainnet Deployment

1. Ensure thorough testing on testnet

2. Update configuration for mainnet in `Clarinet.toml`

3. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

4. Verify contract on Stacks Explorer

### Post-Deployment Steps

1. Verify contract ownership
2. Test core functions (register, create practice, vote)
3. Initialize any required contract state
4. Document deployed contract address
5. Set up monitoring for contract events

## Security Notes

### Access Control

- **Owner-Only Functions**: `execute-proposal` is restricted to contract owner
- **Member-Only Functions**: Most public functions require member registration
- The contract owner is set at deployment and cannot be changed

### Safety Mechanisms

- **Double-Voting Prevention**: Users cannot vote twice on the same proposal
- **Duplicate Claim Prevention**: Rewards cannot be claimed multiple times
- **Practice Validation**: Difficulty must be within valid range (1-5)
- **Active Status Checks**: Proposals must be active and within voting period
- **Quorum Requirements**: Proposals need minimum participation for execution

### Best Practices

1. **Member Registration**: Always register as a member before interacting with the contract
2. **Token Management**: Keep track of token balances before transfers or burns
3. **Proposal Timing**: Be aware of the 144-block voting window
4. **Practice Claims**: Claim rewards promptly after completing practices
5. **Parameter Validation**: Verify all input parameters before submitting transactions

### Known Limitations

- Leaderboard ranking system requires off-chain computation for complete sorting
- Practice verification is recorded but not automatically enforced
- Token burning for carbon offset is symbolic and not linked to real-world offsets
- Quorum calculation may round down due to integer division
- No mechanism to update contract parameters after deployment

### Audit Status

This contract has not undergone a formal security audit. Users should exercise caution and conduct their own due diligence before interacting with the contract on mainnet.

### Recommended Security Measures

- Test all functions thoroughly on testnet before mainnet deployment
- Limit initial token distribution to prevent economic attacks
- Monitor contract activity for unusual patterns
- Implement off-chain verification for practice completions
- Consider multi-sig control for owner functions in production

## Token Economics

### Token Distribution

- **Welcome Bonus**: 50 tokens per new member
- **Voting Rewards**: 10 tokens per vote cast
- **Practice Rewards**: 100 tokens × difficulty level
- **Total Supply**: Dynamic, increases with activity

### Sustainability Score Calculation

Members earn sustainability scores through:
- Completing practices: `difficulty × 10 points`
- Casting votes: `5 points per vote`
- Scores determine community ranking

### Token Utility

- Transfer between community members
- Burn to symbolically offset carbon emissions
- Represents participation and environmental contribution
- Future governance weight (potential upgrade)

## Contributing

Contributions are welcome. Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Add tests for new functionality
4. Ensure all tests pass
5. Submit a pull request with clear description

## License

This project is licensed under the ISC License.

## Support

For questions, issues, or contributions:
- Open an issue in the repository
- Review existing documentation
- Check Clarity language documentation
- Consult Stacks blockchain resources

## Acknowledgments

Built with Clarity smart contract language on the Stacks blockchain, enabling Bitcoin-secured smart contracts for environmental sustainability initiatives.
