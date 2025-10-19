# ProbateEstate

A multi-signature wallet smart contract for probate proceedings requiring executor and beneficiary approval on the Stacks blockchain.

## Description

ProbateEstate is a secure smart contract designed to manage estate funds during probate proceedings. It implements a multi-signature approval system where an executor creates withdrawal proposals that must be approved by beneficiaries before funds can be distributed. This ensures transparency and consensus in estate management while leveraging blockchain technology for immutability and security.

## Features

- **Multi-Signature Approval**: Withdrawal proposals require both executor creation and beneficiary approval
- **Executor Management**: Designated executor controls proposal creation and execution
- **Beneficiary Registry**: Dynamic addition and removal of beneficiaries by the executor
- **Proposal System**: Structured withdrawal proposals with descriptions and tracking
- **STX Deposits**: Secure deposit functionality to fund the estate
- **Balance Tracking**: Real-time tracking of estate balance
- **Approval Tracking**: Individual tracking of beneficiary approvals per proposal
- **Execution Control**: Proposals can only be executed once and require minimum approvals
- **Executor Transfer**: Ability to change executor if needed

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Version**: 1.0.0
- **Token**: STX (native Stacks token)
- **Contract Type**: Multi-signature wallet

### Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Action restricted to contract owner |
| u101 | err-not-executor | Action restricted to executor |
| u102 | err-not-beneficiary | Action restricted to beneficiaries |
| u103 | err-proposal-not-found | Proposal ID does not exist |
| u104 | err-already-approved | Beneficiary has already approved this proposal |
| u105 | err-already-executed | Proposal has already been executed |
| u106 | err-insufficient-approvals | Not enough approvals to execute |
| u107 | err-transfer-failed | STX transfer failed |
| u108 | err-beneficiary-exists | Beneficiary already registered |
| u109 | err-beneficiary-not-found | Beneficiary not found in registry |
| u110 | err-invalid-amount | Invalid amount specified |

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity runtime for development
- [Node.js](https://nodejs.org/) (v16 or higher)
- [npm](https://www.npmjs.com/) or [yarn](https://yarnpkg.com/)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd ProbateEstate
```

2. Navigate to the contract directory:
```bash
cd ProbateEstate_contract
```

3. Install dependencies:
```bash
npm install
```

4. Run tests:
```bash
npm test
```

5. Run tests with coverage and cost analysis:
```bash
npm run test:report
```

6. Watch mode for continuous testing:
```bash
npm run test:watch
```

## Usage Examples

### Initialize the Contract

```clarity
;; Set the executor (only contract owner can do this)
(contract-call? .ProbateEstate initialize 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Add Beneficiaries

```clarity
;; Executor adds beneficiaries to the estate
(contract-call? .ProbateEstate add-beneficiary 'ST1SJ3DTE5DN7X54YDH5D64R3BCB6A2AG2ZQ8YPD5)
(contract-call? .ProbateEstate add-beneficiary 'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG)
```

### Deposit Funds

```clarity
;; Anyone can deposit STX into the estate
(contract-call? .ProbateEstate deposit u1000000) ;; Deposit 1 STX (1,000,000 microSTX)
```

### Create a Withdrawal Proposal

```clarity
;; Executor creates a proposal to withdraw funds
(contract-call? .ProbateEstate create-proposal
  'ST1SJ3DTE5DN7X54YDH5D64R3BCB6A2AG2ZQ8YPD5  ;; recipient
  u500000                                      ;; amount (0.5 STX)
  "Legal fees payment")                        ;; description
```

### Approve a Proposal

```clarity
;; Beneficiary approves a proposal
(contract-call? .ProbateEstate approve-proposal u0) ;; proposal-id
```

### Execute a Proposal

```clarity
;; Executor executes an approved proposal
(contract-call? .ProbateEstate execute-proposal u0) ;; proposal-id
```

### Read-Only Functions

```clarity
;; Get current executor
(contract-call? .ProbateEstate get-executor)

;; Check if address is a beneficiary
(contract-call? .ProbateEstate is-beneficiary 'ST1SJ3DTE5DN7X54YDH5D64R3BCB6A2AG2ZQ8YPD5)

;; Get proposal details
(contract-call? .ProbateEstate get-proposal u0)

;; Get estate balance
(contract-call? .ProbateEstate get-estate-balance)

;; Check if beneficiary has approved a proposal
(contract-call? .ProbateEstate has-approved u0 'ST1SJ3DTE5DN7X54YDH5D64R3BCB6A2AG2ZQ8YPD5)
```

## Contract Functions Documentation

### Public Functions

#### `initialize`
Initializes the contract with a designated executor.

**Parameters:**
- `new-executor` (principal): Address of the executor

**Access:** Contract owner only

**Returns:** `(ok true)` on success

---

#### `add-beneficiary`
Adds a new beneficiary to the estate.

**Parameters:**
- `beneficiary` (principal): Address to add as beneficiary

**Access:** Executor only

**Returns:** `(ok true)` on success

**Errors:**
- `err-not-executor`: Caller is not the executor
- `err-beneficiary-exists`: Beneficiary already exists

---

#### `remove-beneficiary`
Removes a beneficiary from the estate.

**Parameters:**
- `beneficiary` (principal): Address to remove

**Access:** Executor only

**Returns:** `(ok true)` on success

**Errors:**
- `err-not-executor`: Caller is not the executor
- `err-beneficiary-not-found`: Beneficiary does not exist

---

#### `deposit`
Deposits STX into the estate.

**Parameters:**
- `amount` (uint): Amount in microSTX to deposit

**Access:** Public (anyone can deposit)

**Returns:** `(ok true)` on success

**Errors:**
- `err-invalid-amount`: Amount must be greater than 0
- `err-transfer-failed`: STX transfer failed

---

#### `create-proposal`
Creates a new withdrawal proposal.

**Parameters:**
- `recipient` (principal): Address to receive funds
- `amount` (uint): Amount in microSTX to withdraw
- `description` (string-ascii 256): Description of the withdrawal

**Access:** Executor only

**Returns:** `(ok proposal-id)` on success

**Errors:**
- `err-not-executor`: Caller is not the executor
- `err-invalid-amount`: Amount must be greater than 0 and not exceed estate balance

---

#### `approve-proposal`
Allows a beneficiary to approve a proposal.

**Parameters:**
- `proposal-id` (uint): ID of the proposal to approve

**Access:** Beneficiaries only

**Returns:** `(ok true)` on success

**Errors:**
- `err-not-beneficiary`: Caller is not a beneficiary
- `err-proposal-not-found`: Proposal does not exist
- `err-already-approved`: Beneficiary already approved this proposal
- `err-already-executed`: Proposal has already been executed

---

#### `execute-proposal`
Executes an approved proposal and transfers funds.

**Parameters:**
- `proposal-id` (uint): ID of the proposal to execute

**Access:** Executor only

**Returns:** `(ok true)` on success

**Errors:**
- `err-not-executor`: Caller is not the executor
- `err-proposal-not-found`: Proposal does not exist
- `err-already-executed`: Proposal has already been executed
- `err-insufficient-approvals`: Not enough beneficiary approvals (requires at least 1)
- `err-transfer-failed`: STX transfer failed

---

#### `change-executor`
Changes the executor to a new address.

**Parameters:**
- `new-executor` (principal): Address of the new executor

**Access:** Current executor only

**Returns:** `(ok true)` on success

**Errors:**
- `err-not-executor`: Caller is not the current executor

---

### Read-Only Functions

#### `get-executor`
Returns the current executor address.

**Returns:** `(ok principal)`

---

#### `is-beneficiary`
Checks if an address is registered as a beneficiary.

**Parameters:**
- `address` (principal): Address to check

**Returns:** `(ok bool)`

---

#### `get-proposal`
Retrieves details of a proposal.

**Parameters:**
- `proposal-id` (uint): ID of the proposal

**Returns:** `(ok (optional proposal-data))`

**Proposal Data Structure:**
```clarity
{
  recipient: principal,
  amount: uint,
  description: (string-ascii 256),
  executor-approved: bool,
  beneficiary-approvals: uint,
  executed: bool,
  created-at: uint
}
```

---

#### `get-estate-balance`
Returns the current estate balance.

**Returns:** `(ok uint)`

---

#### `get-proposal-nonce`
Returns the next proposal ID that will be used.

**Returns:** `(ok uint)`

---

#### `has-approved`
Checks if a specific beneficiary has approved a proposal.

**Parameters:**
- `proposal-id` (uint): ID of the proposal
- `beneficiary` (principal): Address of the beneficiary

**Returns:** `(ok bool)`

## Deployment Guide

### Using Clarinet

1. Configure your deployment settings in `Clarinet.toml`

2. Deploy to devnet for testing:
```bash
clarinet integrate
```

3. Deploy to testnet:
```bash
clarinet deploy --testnet
```

4. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

### Post-Deployment Steps

1. **Initialize the contract** with the executor address:
```clarity
(contract-call? .ProbateEstate initialize '<executor-address>)
```

2. **Add beneficiaries** to the estate:
```clarity
(contract-call? .ProbateEstate add-beneficiary '<beneficiary-address>)
```

3. **Deposit initial funds** if needed:
```clarity
(contract-call? .ProbateEstate deposit <amount>)
```

### Verification

After deployment, verify the contract by:
- Checking the executor address
- Verifying beneficiary list
- Confirming estate balance
- Testing the proposal workflow with small amounts

## Security Notes

### Access Control

- **Contract Owner**: Can only initialize the executor (one-time action)
- **Executor**: Can create proposals, add/remove beneficiaries, execute approved proposals, and change executor
- **Beneficiaries**: Can only approve proposals
- **Public**: Can deposit funds and view read-only data

### Best Practices

1. **Executor Selection**: Choose a trusted and secure address as executor
2. **Beneficiary Verification**: Verify beneficiary addresses before adding them
3. **Proposal Review**: Always review proposal details before approval
4. **Amount Validation**: Contract validates amounts to prevent overdrafts
5. **Approval Threshold**: Currently requires minimum 1 beneficiary approval; consider your use case
6. **Immutability**: Executed proposals cannot be reversed

### Known Limitations

1. **Beneficiary Count**: The `count-beneficiaries` function is simplified and returns `u1`. For production use with variable approval thresholds, implement proper beneficiary counting.
2. **Approval Threshold**: Currently hardcoded to require at least 1 beneficiary approval. May need customization based on estate requirements.
3. **No Time Locks**: Proposals can be executed immediately after approval. Consider adding time delays if needed.
4. **Single Executor**: Only one executor at a time. For multi-executor scenarios, the contract would need modification.

### Audit Recommendations

Before mainnet deployment, consider:
- Professional smart contract audit
- Comprehensive unit and integration testing
- Testnet deployment with realistic scenarios
- Review of approval threshold logic for your specific use case
- Implementation of emergency pause functionality if required
- Addition of event logging for off-chain tracking

## Testing

The project includes a comprehensive test suite using Vitest and the Clarinet SDK.

### Run Tests

```bash
# Run all tests
npm test

# Run tests with coverage and cost analysis
npm run test:report

# Watch mode for development
npm run test:watch
```

### Test Coverage

Ensure tests cover:
- Initialization and setup
- Beneficiary management (add/remove)
- Deposit functionality
- Proposal creation
- Approval workflow
- Execution with various approval states
- Error conditions
- Edge cases

## License

ISC

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request with a clear description

## Support

For issues, questions, or contributions, please open an issue in the repository.

---

Built with Clarity on Stacks blockchain
