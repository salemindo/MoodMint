# MoodMint

Emotion AI protocol minting synthetic tokens tied to sentiment analytics, affective computing, and emotional data infrastructure growth.

## Overview

MoodMint is a decentralized protocol built on the Stacks blockchain that enables the creation and distribution of synthetic tokens based on emotional data and sentiment analytics. The protocol connects affective computing infrastructure with blockchain tokenomics, allowing users to mint MOOD tokens by submitting validated sentiment data.

## Features

- **SIP-010 Compliant Fungible Token**: Full implementation of the SIP-010 token standard for MOOD tokens
- **Sentiment-Based Token Minting**: Dynamic token allocation based on sentiment scores and emotional data
- **User Profile Management**: Track individual user submissions, average sentiment, and minting history
- **Oracle Integration**: Support for authorized oracles to perform batch minting operations
- **Configurable Sentiment Scoring**: Eight predefined emotional categories with adjustable scoring ranges
- **Protocol Governance**: Owner-controlled settings for mint rates, sentiment ranges, and protocol status
- **Data Integrity**: Cryptographic hash storage for sentiment data verification
- **Batch Processing**: Efficient bulk minting capabilities for oracle operators

## Technical Specifications

### Blockchain Platform
- **Network**: Stacks Blockchain
- **Language**: Clarity (Version 3)
- **Token Standard**: SIP-010 Fungible Token
- **Epoch**: Latest

### Token Details
- **Name**: MoodMint Token
- **Symbol**: MOOD
- **Decimals**: 6
- **Base Mint Rate**: 1,000,000 micro-tokens (1 MOOD)

### Sentiment Categories

The protocol supports eight emotional sentiment categories with predefined scores:

| Sentiment | Score |
|-----------|-------|
| Joy | 100 |
| Trust | 90 |
| Anticipation | 85 |
| Fear | 80 |
| Surprise | 70 |
| Sadness | 60 |
| Disgust | 50 |
| Anger | 40 |

Default sentiment score range: 40-100 (configurable by contract owner)

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity smart contract development tool
- Node.js (v16 or higher)
- npm or yarn package manager

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd MoodMint
```

2. Navigate to the contract directory:
```bash
cd MoodMint_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify installation:
```bash
clarinet check
```

## Usage Examples

### User Registration

Before submitting sentiment data, users must register with the protocol:

```clarity
(contract-call? .MoodMint register-user)
```

### Submit Sentiment Data

Users can submit sentiment data to mint MOOD tokens:

```clarity
(contract-call? .MoodMint submit-sentiment-data
  "joy"                    ;; sentiment-type
  u100                     ;; sentiment-score
  0x1234...               ;; data-hash (32 bytes)
)
```

The function returns the amount of tokens minted based on the sentiment score.

### Transfer Tokens

Transfer MOOD tokens between addresses:

```clarity
(contract-call? .MoodMint transfer
  u1000000                ;; amount (1 MOOD token)
  tx-sender               ;; sender
  'SP2...                 ;; recipient
  none                    ;; optional memo
)
```

### Query User Profile

Retrieve user profile information:

```clarity
(contract-call? .MoodMint get-user-profile 'SP2...)
```

Returns:
- `total-submissions`: Number of sentiment submissions
- `average-sentiment`: Average sentiment score across all submissions
- `total-minted`: Total MOOD tokens minted by the user
- `registered-at`: Block height at registration

### Check Token Balance

```clarity
(contract-call? .MoodMint get-balance 'SP2...)
```

### View Protocol Statistics

```clarity
(contract-call? .MoodMint get-protocol-stats)
```

Returns global protocol metrics including total submissions, tokens minted, and current settings.

## Contract Functions Documentation

### Core Protocol Functions

#### `register-user`
Registers a new user in the MoodMint protocol.
- **Parameters**: None
- **Returns**: `(ok true)` on success
- **Errors**:
  - `err-already-registered (u104)`: User already registered
  - `err-not-authorized (u101)`: Protocol is disabled

#### `submit-sentiment-data`
Submits sentiment data and mints MOOD tokens.
- **Parameters**:
  - `sentiment-type`: ASCII string (max 20 chars) describing the emotion
  - `sentiment-score`: Uint between min/max sentiment range
  - `data-hash`: 32-byte buffer containing data verification hash
- **Returns**: `(ok token-amount)` - Amount of tokens minted
- **Errors**:
  - `err-not-registered (u105)`: User not registered
  - `err-invalid-sentiment (u102)`: Score outside valid range
  - `err-not-authorized (u101)`: Protocol disabled

#### `oracle-batch-mint`
Allows authorized oracles to mint tokens for multiple recipients.
- **Parameters**:
  - `recipients`: List of up to 100 recipients with sentiment data
- **Returns**: `(ok list)` - List of minted amounts
- **Authorization**: Authorized oracles only
- **Errors**: `err-not-authorized (u101)`

### SIP-010 Token Functions

#### `transfer`
Transfers tokens from sender to recipient.
- **Parameters**: `amount`, `sender`, `recipient`, `memo` (optional)
- **Returns**: `(ok true)`

#### `get-balance`
Returns token balance for an account.
- **Parameters**: `account` (principal)
- **Returns**: `(ok uint)`

#### `get-total-supply`
Returns total token supply.
- **Returns**: `(ok uint)`

#### `get-name`, `get-symbol`, `get-decimals`, `get-token-uri`
Standard token metadata functions.

### Administrative Functions

#### `add-authorized-oracle`
Authorizes an oracle to perform batch minting.
- **Parameters**: `oracle` (principal)
- **Authorization**: Contract owner only
- **Returns**: `(ok true)`

#### `remove-authorized-oracle`
Revokes oracle authorization.
- **Parameters**: `oracle` (principal)
- **Authorization**: Contract owner only

#### `update-base-mint-rate`
Updates the base token minting rate.
- **Parameters**: `new-rate` (uint, must be > 0)
- **Authorization**: Contract owner only

#### `toggle-protocol`
Enables or disables the protocol.
- **Parameters**: `enabled` (bool)
- **Authorization**: Contract owner only

#### `update-sentiment-range`
Updates valid sentiment score range.
- **Parameters**: `min-score`, `max-score` (uint)
- **Authorization**: Contract owner only
- **Validation**: min-score must be less than max-score

### Read-Only Functions

#### `get-user-profile`
Returns user profile data or none if not registered.

#### `get-sentiment-data`
Retrieves specific sentiment submission by user and submission ID.

#### `get-protocol-stats`
Returns global protocol statistics.

#### `is-oracle`
Checks if a principal is an authorized oracle.

#### `get-oracle-stats`
Returns statistics for a specific oracle.

#### `calculate-mint-amount`
Calculates token amount for a given sentiment score without minting.

#### `get-contract-owner`
Returns the contract owner principal.

## Development

### Running Tests

Execute the test suite:

```bash
npm test
```

Run tests with coverage and cost analysis:

```bash
npm run test:report
```

Watch mode for continuous testing during development:

```bash
npm run test:watch
```

### Local Development with Clarinet

Check contract syntax and validity:

```bash
clarinet check
```

Open Clarinet console for interactive testing:

```bash
clarinet console
```

Run Clarinet integrated tests:

```bash
clarinet test
```

## Deployment Guide

### Testnet Deployment

1. Configure your deployment settings in `Clarinet.toml`

2. Ensure you have STX tokens on testnet for deployment fees

3. Deploy using Clarinet:

```bash
clarinet deployment generate --testnet
clarinet deployment apply -p <deployment-plan>
```

### Mainnet Deployment

1. Audit the contract thoroughly before mainnet deployment

2. Configure mainnet deployment settings:

```bash
clarinet deployment generate --mainnet
```

3. Review the deployment plan carefully

4. Deploy to mainnet:

```bash
clarinet deployment apply -p <deployment-plan> --mainnet
```

### Post-Deployment Configuration

After deployment, the contract owner should:

1. **Add Authorized Oracles**: Authorize trusted oracles for batch minting
```clarity
(contract-call? .MoodMint add-authorized-oracle 'SP2...)
```

2. **Configure Mint Rate**: Set appropriate base mint rate if different from default
```clarity
(contract-call? .MoodMint update-base-mint-rate u1000000)
```

3. **Set Sentiment Range**: Adjust min/max sentiment scores if needed
```clarity
(contract-call? .MoodMint update-sentiment-range u40 u100)
```

4. **Enable Protocol**: Ensure protocol is enabled
```clarity
(contract-call? .MoodMint toggle-protocol true)
```

## Security Considerations

### Access Control

- **Owner Functions**: Only the contract deployer can modify protocol settings, manage oracles, and toggle protocol status
- **Oracle Authorization**: Batch minting restricted to explicitly authorized oracle principals
- **User Authorization**: Token transfers require sender to be the transaction originator

### Validation

- **Sentiment Score Validation**: All scores validated against configured min/max range
- **Amount Validation**: Transfer and mint amounts must be greater than zero
- **Registration Checks**: Users must register before submitting sentiment data

### Data Integrity

- **Hash Storage**: Each sentiment submission includes a 32-byte cryptographic hash for off-chain data verification
- **Immutable Records**: Sentiment data and user profiles stored permanently on-chain
- **Timestamp Tracking**: All submissions timestamped with block height

### Best Practices

1. **Oracle Security**: Carefully vet oracle principals before authorization
2. **Rate Limiting**: Consider implementing time-based submission limits for production use
3. **Monitoring**: Track protocol statistics and unusual minting patterns
4. **Upgrades**: Contract is immutable; plan migration strategy for major updates
5. **Testing**: Thoroughly test on testnet before mainnet deployment
6. **Audits**: Conduct professional security audits for production deployment

### Known Limitations

- **No Burning Mechanism**: Contract does not support token burning
- **Oracle Trust**: Batch minting relies on oracle trustworthiness
- **Fixed Calculation**: Token amount calculation based on linear score multiplier
- **List Limits**: Batch minting limited to 100 recipients per transaction
- **No Pause**: Protocol can be disabled but existing balances cannot be frozen

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Function restricted to contract owner |
| u101 | err-not-authorized | Unauthorized access or protocol disabled |
| u102 | err-invalid-sentiment | Sentiment score outside valid range |
| u103 | err-invalid-amount | Invalid amount (zero or negative) |
| u104 | err-already-registered | User already registered |
| u105 | err-not-registered | User not found in registry |
| u106 | err-insufficient-balance | Insufficient token balance for operation |

## License

ISC

## Contributing

Contributions are welcome. Please ensure all tests pass and follow Clarity best practices when submitting pull requests.

## Support

For issues, questions, or contributions, please open an issue in the project repository.

## Version

Current Version: 1.0.0
