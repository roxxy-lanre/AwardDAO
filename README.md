# AwardDAO

A decentralized autonomous organization for managing scholarship funds with transparent, merit-based evaluation and distribution on the Stacks blockchain.

## Overview

AwardDAO provides a trustless platform for creating scholarship funds, accepting applications, evaluating candidates based on merit, and distributing awards transparently. The smart contract ensures that all evaluations are recorded on-chain and funds are distributed only to approved applicants who meet merit criteria.

## Features

- **Decentralized Scholarship Management**: Create and manage multiple scholarship funds on-chain
- **Transparent Application Process**: All applications are recorded immutably on the blockchain
- **Merit-Based Evaluation**: Authorized evaluators assess applications using standardized scoring (0-100)
- **Flexible Funding**: Scholarships can be funded initially and receive additional contributions
- **Automated Distribution**: Approved applicants automatically receive funds based on evaluation scores
- **Role-Based Access Control**: Contract owner manages evaluators who review applications
- **Fund Tracking**: Real-time monitoring of total funds, distributed amounts, and available balances
- **Duplicate Prevention**: Users cannot apply multiple times to the same scholarship
- **Configurable Thresholds**: Each scholarship sets its own minimum merit score for approval

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Clarity Version**: 3
- **Contract Name**: AwardDAO
- **Version**: 1.0.0

### Data Structures

**Scholarships**
- Unique ID (uint)
- Creator (principal)
- Name (string-ascii 100)
- Description (string-utf8 500)
- Award amount per recipient (uint)
- Total funds available (uint)
- Distributed funds tracking (uint)
- Minimum merit score threshold (uint)
- Active status (bool)
- Creation block height (uint)

**Applications**
- Unique ID (uint)
- Scholarship ID reference (uint)
- Applicant address (principal)
- Applicant name (string-ascii 100)
- Personal statement (string-utf8 1000)
- Merit score (0-100 uint)
- Evaluation status (bool)
- Approval status (bool)
- Distribution status (bool)
- Evaluator address (optional principal)
- Application block height (uint)
- Evaluation block height (optional uint)

**Evaluators**
- Authorized principals with evaluation permissions
- Managed by contract owner

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- [Node.js](https://nodejs.org/) (v16 or higher)
- [Stacks wallet](https://www.hiro.so/wallet) for deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd AwardDAO
```

2. Navigate to the contract directory:
```bash
cd AwardDAO_contract
```

3. Install dependencies:
```bash
npm install
```

4. Run tests:
```bash
clarinet test
```

5. Check contract syntax:
```bash
clarinet check
```

## Usage Examples

### Creating a Scholarship Fund

```clarity
(contract-call? .AwardDAO create-scholarship
  "Computer Science Excellence Award"
  u"Annual scholarship for outstanding CS students demonstrating innovation and academic excellence"
  u1000000000  ;; 1000 STX in microSTX
  u75          ;; Minimum score of 75/100 required
)
```

### Adding Funds to Existing Scholarship

```clarity
(contract-call? .AwardDAO fund-scholarship
  u1           ;; scholarship-id
  u500000000   ;; 500 STX in microSTX
)
```

### Applying for a Scholarship

```clarity
(contract-call? .AwardDAO apply-for-scholarship
  u1  ;; scholarship-id
  "Jane Doe"
  u"I am a passionate computer science student with a strong track record in open-source contributions and academic excellence. This scholarship would enable me to continue my research in distributed systems..."
)
```

### Evaluating an Application (Evaluator Only)

```clarity
(contract-call? .AwardDAO evaluate-application
  u1   ;; application-id
  u85  ;; merit score (0-100)
)
```

### Distributing Scholarship Funds

```clarity
(contract-call? .AwardDAO distribute-scholarship
  u1  ;; application-id
)
```

### Reading Scholarship Information

```clarity
(contract-call? .AwardDAO get-scholarship u1)
(contract-call? .AwardDAO get-available-funds u1)
(contract-call? .AwardDAO get-scholarship-count)
```

### Reading Application Information

```clarity
(contract-call? .AwardDAO get-application u1)
(contract-call? .AwardDAO get-user-application tx-sender u1)
(contract-call? .AwardDAO get-application-count)
```

## Contract Functions Documentation

### Public Functions

#### Administrative Functions

**add-evaluator**
```clarity
(define-public (add-evaluator (evaluator principal)))
```
Adds an authorized evaluator. Only callable by contract owner.
- Parameters: `evaluator` - Principal address to authorize
- Returns: `(ok bool)` on success
- Error: `err-owner-only (u100)` if caller is not contract owner

**remove-evaluator**
```clarity
(define-public (remove-evaluator (evaluator principal)))
```
Removes an evaluator's authorization. Only callable by contract owner.
- Parameters: `evaluator` - Principal address to remove
- Returns: `(ok bool)` on success
- Error: `err-owner-only (u100)` if caller is not contract owner

#### Scholarship Management

**create-scholarship**
```clarity
(define-public (create-scholarship
  (name (string-ascii 100))
  (description (string-utf8 500))
  (amount uint)
  (min-score uint)))
```
Creates a new scholarship fund and transfers initial funding.
- Parameters:
  - `name` - Scholarship name
  - `description` - Detailed description
  - `amount` - Award amount per recipient (in microSTX)
  - `min-score` - Minimum merit score for approval (0-100)
- Returns: `(ok uint)` with new scholarship ID
- Errors:
  - `err-insufficient-funds (u105)` if amount is zero

**fund-scholarship**
```clarity
(define-public (fund-scholarship (scholarship-id uint) (amount uint)))
```
Adds additional funds to an existing scholarship.
- Parameters:
  - `scholarship-id` - Target scholarship ID
  - `amount` - Additional funds (in microSTX)
- Returns: `(ok bool)` on success
- Errors:
  - `err-scholarship-not-found (u102)` if scholarship doesn't exist
  - `err-insufficient-funds (u105)` if amount is zero

**toggle-scholarship-status**
```clarity
(define-public (toggle-scholarship-status (scholarship-id uint)))
```
Activates or deactivates a scholarship. Only callable by scholarship creator.
- Parameters: `scholarship-id` - Target scholarship ID
- Returns: `(ok bool)` on success
- Errors:
  - `err-scholarship-not-found (u102)` if scholarship doesn't exist
  - `err-owner-only (u100)` if caller is not the creator

#### Application Process

**apply-for-scholarship**
```clarity
(define-public (apply-for-scholarship
  (scholarship-id uint)
  (applicant-name (string-ascii 100))
  (statement (string-utf8 1000))))
```
Submit an application for a scholarship.
- Parameters:
  - `scholarship-id` - Target scholarship ID
  - `applicant-name` - Applicant's full name
  - `statement` - Personal statement (max 1000 characters)
- Returns: `(ok uint)` with new application ID
- Errors:
  - `err-scholarship-not-found (u102)` if scholarship doesn't exist
  - `err-scholarship-inactive (u110)` if scholarship is not active
  - `err-already-applied (u104)` if user already applied
  - `err-insufficient-funds (u105)` if scholarship has insufficient remaining funds

**evaluate-application**
```clarity
(define-public (evaluate-application
  (application-id uint)
  (merit-score uint)))
```
Evaluate an application and assign a merit score. Only callable by authorized evaluators or contract owner.
- Parameters:
  - `application-id` - Target application ID
  - `merit-score` - Score from 0-100
- Returns: `(ok bool)` on success
- Automatically approves if score meets minimum threshold
- Errors:
  - `err-application-not-found (u103)` if application doesn't exist
  - `err-not-evaluator (u101)` if caller is not authorized
  - `err-already-evaluated (u106)` if already evaluated
  - `err-invalid-score (u109)` if score exceeds 100

**distribute-scholarship**
```clarity
(define-public (distribute-scholarship (application-id uint)))
```
Distributes scholarship funds to an approved applicant. Callable by anyone once application is approved.
- Parameters: `application-id` - Target application ID
- Returns: `(ok bool)` on success
- Errors:
  - `err-application-not-found (u103)` if application doesn't exist
  - `err-not-approved (u108)` if application not approved
  - `err-already-distributed (u107)` if already distributed
  - `err-insufficient-funds (u105)` if scholarship lacks funds

### Read-Only Functions

**is-evaluator**
```clarity
(define-read-only (is-evaluator (address principal)))
```
Check if an address is an authorized evaluator.
- Returns: `bool`

**get-scholarship**
```clarity
(define-read-only (get-scholarship (scholarship-id uint)))
```
Retrieve complete scholarship details.
- Returns: `(optional scholarship-data)`

**get-application**
```clarity
(define-read-only (get-application (application-id uint)))
```
Retrieve complete application details.
- Returns: `(optional application-data)`

**get-user-application**
```clarity
(define-read-only (get-user-application (applicant principal) (scholarship-id uint)))
```
Get a specific user's application for a scholarship.
- Returns: `(optional application-data)`

**get-available-funds**
```clarity
(define-read-only (get-available-funds (scholarship-id uint)))
```
Calculate remaining funds available for distribution.
- Returns: `(response uint uint)` with available amount

**get-contract-owner**
```clarity
(define-read-only (get-contract-owner))
```
Returns the contract owner's principal.
- Returns: `principal`

**get-scholarship-count**
```clarity
(define-read-only (get-scholarship-count))
```
Returns total number of scholarships created.
- Returns: `uint`

**get-application-count**
```clarity
(define-read-only (get-application-count))
```
Returns total number of applications submitted.
- Returns: `uint`

## Deployment Guide

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

3. Verify deployment:
```bash
clarinet console --testnet
```

### Mainnet Deployment

1. Review and update `settings/Mainnet.toml`

2. Ensure you have sufficient STX for deployment fees

3. Deploy to mainnet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

4. Verify contract deployment on [Stacks Explorer](https://explorer.stacks.co/)

### Post-Deployment Setup

1. Add initial evaluators:
```clarity
(contract-call? .AwardDAO add-evaluator 'SP...)
```

2. Create initial scholarship funds

3. Announce scholarship opportunities to potential applicants

## Security Notes

### Access Control

- **Contract Owner**: Has exclusive rights to add/remove evaluators
- **Scholarship Creators**: Can toggle their scholarship's active status
- **Evaluators**: Can evaluate applications but cannot modify scholarships or transfer funds outside the contract logic
- **Applicants**: Can only apply once per scholarship and cannot modify their applications after submission

### Fund Safety

- All scholarship funds are held by the contract using `as-contract tx-sender`
- Funds can only be distributed through the `distribute-scholarship` function
- Distribution requires:
  1. Application must be evaluated
  2. Application must be approved (score >= minimum)
  3. Application must not already be distributed
  4. Sufficient funds must be available
- No function allows direct withdrawal of funds except to approved applicants

### Validation Checks

- Merit scores are capped at 100
- Duplicate applications are prevented per user per scholarship
- Applications to inactive scholarships are rejected
- Evaluation cannot be performed twice on the same application
- Fund availability is verified before accepting applications and distributions

### Best Practices

1. **Evaluator Management**: Carefully vet evaluators before authorization
2. **Score Thresholds**: Set realistic minimum scores (recommended: 60-80)
3. **Fund Planning**: Ensure scholarships are adequately funded before accepting applications
4. **Regular Monitoring**: Check scholarship balances and pending applications regularly
5. **Clear Criteria**: Provide detailed scholarship descriptions with evaluation criteria
6. **Audit Trail**: All actions are recorded on-chain for transparency and accountability

### Known Limitations

- Applications cannot be withdrawn or modified after submission
- Evaluations are final and cannot be changed once submitted
- Scholarship creators cannot withdraw unused funds (future enhancement)
- No appeal mechanism for rejected applications
- Merit scoring is subjective and depends on evaluator judgment

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Action restricted to contract owner |
| u101 | err-not-evaluator | Caller is not an authorized evaluator |
| u102 | err-scholarship-not-found | Scholarship ID does not exist |
| u103 | err-application-not-found | Application ID does not exist |
| u104 | err-already-applied | User has already applied to this scholarship |
| u105 | err-insufficient-funds | Insufficient funds for operation |
| u106 | err-already-evaluated | Application has already been evaluated |
| u107 | err-already-distributed | Scholarship has already been distributed |
| u108 | err-not-approved | Application was not approved |
| u109 | err-invalid-score | Merit score exceeds maximum (100) |
| u110 | err-scholarship-inactive | Scholarship is not currently active |

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass with `clarinet test`
5. Submit a pull request with a clear description

## License

This project is released under the MIT License.

## Support

For questions, issues, or feature requests, please open an issue on the project repository.

## Acknowledgments

Built with Clarity on the Stacks blockchain for transparent, decentralized scholarship management.
