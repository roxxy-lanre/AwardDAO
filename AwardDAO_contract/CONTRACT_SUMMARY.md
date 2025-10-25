# AwardDAO Smart Contract

## Overview
AwardDAO is a decentralized scholarship distribution platform built on the Stacks blockchain using Clarity smart contracts. It provides transparent, merit-based evaluation and distribution of scholarship funds.

## Key Features

### 1. **Role-Based Access Control**
- **Contract Owner**: Deployer of the contract with admin privileges
- **Evaluators**: Authorized individuals who can review and score applications
- **Applicants**: Students who apply for scholarships
- **Donors**: Anyone who can create or fund scholarships

### 2. **Scholarship Management**
- Create new scholarship funds with custom parameters
- Set minimum merit scores for approval
- Add additional funds to existing scholarships
- Toggle active/inactive status
- Track total and distributed funds

### 3. **Application System**
- Students can apply with personal statements
- One application per student per scholarship
- Applications tracked with timestamps
- Prevents duplicate applications

### 4. **Transparent Evaluation**
- Authorized evaluators review applications
- Merit scores from 0-100
- Evaluations recorded on-chain with evaluator identity
- Automatic approval based on minimum score threshold
- Prevents re-evaluation

### 5. **Automated Distribution**
- Funds distributed only to approved applications
- Prevents double distribution
- Automatic fund tracking
- STX transfers handled by contract

## Public Functions

### Admin Functions
- `add-evaluator(evaluator: principal)` - Add an authorized evaluator
- `remove-evaluator(evaluator: principal)` - Remove an evaluator

### Scholarship Functions
- `create-scholarship(name, description, amount, min-score)` - Create a new scholarship
- `fund-scholarship(scholarship-id, amount)` - Add funds to existing scholarship
- `toggle-scholarship-status(scholarship-id)` - Activate/deactivate scholarship

### Application Functions
- `apply-for-scholarship(scholarship-id, applicant-name, statement)` - Submit application
- `evaluate-application(application-id, merit-score)` - Score an application (evaluators only)
- `distribute-scholarship(application-id)` - Transfer funds to approved applicant

## Read-Only Functions
- `is-evaluator(address)` - Check if address is an evaluator
- `get-scholarship(scholarship-id)` - Get scholarship details
- `get-application(application-id)` - Get application details
- `get-user-application(applicant, scholarship-id)` - Get user's application
- `get-available-funds(scholarship-id)` - Get remaining funds
- `get-contract-owner()` - Get contract owner address
- `get-scholarship-count()` - Get total scholarships created
- `get-application-count()` - Get total applications submitted

## Data Structures

### Scholarship
```clarity
{
  creator: principal,
  name: string-ascii 100,
  description: string-utf8 500,
  amount: uint,                    // Per scholarship amount
  total-funds: uint,               // Total available
  distributed-funds: uint,         // Total distributed
  min-score: uint,                 // Minimum score for approval
  active: bool,
  created-at: uint
}
```

### Application
```clarity
{
  scholarship-id: uint,
  applicant: principal,
  name: string-ascii 100,
  statement: string-utf8 1000,
  merit-score: uint,
  evaluated: bool,
  approved: bool,
  distributed: bool,
  evaluator: optional principal,
  applied-at: uint,
  evaluated-at: optional uint
}
```

## Error Codes
- `u100` - Owner-only operation
- `u101` - Not an authorized evaluator
- `u102` - Scholarship not found
- `u103` - Application not found
- `u104` - Already applied to this scholarship
- `u105` - Insufficient funds
- `u106` - Application already evaluated
- `u107` - Funds already distributed
- `u108` - Application not approved
- `u109` - Invalid score (must be 0-100)
- `u110` - Scholarship is inactive

## Workflow Example

1. **Setup**:
   - Contract owner deploys contract
   - Owner adds evaluators using `add-evaluator`

2. **Create Scholarship**:
   - Donor calls `create-scholarship` with 10 STX, min-score 70
   - Funds transferred to contract
   - Scholarship ID returned

3. **Apply**:
   - Student calls `apply-for-scholarship` with statement
   - Application recorded with unique ID

4. **Evaluate**:
   - Evaluator calls `evaluate-application` with score 85
   - Application automatically approved (85 >= 70)

5. **Distribute**:
   - Anyone calls `distribute-scholarship`
   - 10 STX transferred to student
   - Application marked as distributed

## Security Features
- ✅ No re-evaluation allowed
- ✅ No double distribution
- ✅ No duplicate applications per user per scholarship
- ✅ Role-based access control
- ✅ Funds held in contract until distribution
- ✅ Transparent on-chain evaluation records
- ✅ Validation of score ranges (0-100)
- ✅ Active status checks

## Compilation Status
✅ **Successfully compiled with Clarity v3**

Warnings present are from Clarinet's static analysis checker and are expected for user input validation patterns. All inputs are properly validated within the contract logic.

## Next Steps
1. Run tests: `npm install && npm test`
2. Deploy to testnet for testing
3. Add frontend integration
4. Consider adding multi-evaluator consensus mechanisms
5. Consider adding appeal process for rejected applications
