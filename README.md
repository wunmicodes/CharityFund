# CharityFund Smart Contract

A decentralized charity registry and donation platform built on the Stacks blockchain using Clarity smart contracts.

## Overview

CharityFund is a transparent and auditable smart contract that enables:
- Registration and verification of charitable organizations
- Direct STX donations to verified charities
- Complete transparency of all donations and charity information
- Auditing and status management of registered charities

## Features

### 🏛️ **Charity Registry**
- Register charitable organizations with detailed information
- Audit and verify charity legitimacy
- Manage charity active/inactive status
- Track charity wallet addresses and metadata

### 💰 **Donation System**
- Direct STX transfers to charity wallets
- Optional donation messages
- Complete donation history tracking
- Per-user donation totals for each charity

### 🔐 **Security & Access Control**
- Owner-only functions for sensitive operations
- Charity self-management capabilities
- Input validation and error handling
- Emergency withdrawal functionality

### 📊 **Transparency**
- Public read access to all charity and donation data
- Real-time statistics and totals
- Block-level transaction tracking

## Contract Functions

### Public Functions

#### Donations
```clarity
(donate charity-id amount message)
```
Make a donation to a registered charity with an optional message.

#### Charity Management
```clarity
(register-charity name description wallet-address)
```
Register a new charity (owner only).

```clarity
(audit-charity charity-id auditor)
```
Mark a charity as audited (owner only).

```clarity
(update-charity-info charity-id name description)
```
Update charity information (charity owner only).

```clarity
(toggle-charity-status charity-id)
```
Toggle charity active/inactive status (owner only).

### Read-Only Functions

#### Query Charities
```clarity
(get-charity charity-id)
(get-charity-by-address wallet-address)
(is-charity-audited charity-id)
(is-charity-active charity-id)
```

#### Query Donations
```clarity
(get-donation donation-id)
(get-user-total-donations user charity-id)
```

#### Contract Stats
```clarity
(get-contract-stats)
```

## Data Structures

### Charity Record
```clarity
{
  name: string-utf8,
  description: string-utf8,
  wallet-address: principal,
  is-active: bool,
  is-audited: bool,
  total-received: uint,
  registration-block: uint,
  auditor: optional principal
}
```

### Donation Record
```clarity
{
  donor: principal,
  charity-id: uint,
  amount: uint,
  donation-block: uint,
  message: optional string-utf8
}
```

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | ERR_UNAUTHORIZED | Unauthorized access attempt |
| u101 | ERR_CHARITY_NOT_FOUND | Charity ID does not exist |
| u102 | ERR_CHARITY_ALREADY_EXISTS | Charity wallet already registered |
| u103 | ERR_INSUFFICIENT_FUNDS | Insufficient STX balance |
| u104 | ERR_INVALID_AMOUNT | Invalid donation amount (must be > 0) |
| u105 | ERR_CHARITY_NOT_ACTIVE | Charity is not currently active |

## Deployment

### Prerequisites
- Stacks CLI installed
- Testnet/Mainnet STX for deployment
- Clarity development environment

### Deploy Steps

1. **Save the contract** as `CharityFund.clar`

2. **Deploy to testnet:**
```bash
stx deploy_contract CharityFund CharityFund.clar --testnet
```

3. **Deploy to mainnet:**
```bash
stx deploy_contract CharityFund CharityFund.clar --mainnet
```

## Usage Examples

### Register a Charity (Contract Owner)
```clarity
(contract-call? .CharityFund register-charity 
  u"Red Cross" 
  u"International humanitarian organization providing emergency assistance"
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

### Make a Donation
```clarity
(contract-call? .CharityFund donate 
  u1 
  u1000000  ;; 1 STX in microSTX
  (some u"Keep up the great work!"))
```

### Audit a Charity (Contract Owner)
```clarity
(contract-call? .CharityFund audit-charity 
  u1 
  'SP3FBR2AGK5H9QBDH3EEN6DF8EK8JY7RX8QJ5SVTE)
```

### Query Charity Information
```clarity
(contract-call? .CharityFund get-charity u1)
```

## Security Considerations

### Access Control
- Only contract owner can register and audit charities
- Only charity owners can update their own information
- Anyone can donate to active charities

### Fund Security
- Donations transfer directly to charity wallets (not held in contract)
- Emergency withdrawal function for stuck funds (owner only)
- No reentrancy risks due to direct STX transfers

### Input Validation
- All inputs are validated before processing
- Amount checks prevent zero or negative donations
- Active status checks prevent donations to inactive charities

## Development

### Testing
Create comprehensive tests covering:
- Charity registration and management
- Donation processing and tracking
- Access control and error handling
- Edge cases and error conditions

### Integration
The contract can be integrated with:
- Web3 frontends for user interfaces
- Charity verification services
- Donation tracking dashboards
- Tax reporting systems

## Contributing

1. Fork the repository
2. Create a feature branch
3. Add tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

## License

This smart contract is released under the MIT License.

## Disclaimer

This smart contract is provided as-is. Users should conduct their own security audits before deploying to mainnet. The contract owner has significant privileges and should be a trusted entity or multisig wallet.