# CrossPlay - Cross-Game Asset Portability

CrossPlay is a revolutionary smart contract built on the Stacks blockchain that enables seamless asset portability across multiple games. It allows players to own, transfer, and utilize digital assets across different gaming ecosystems within a secure, decentralized framework.

## Features

- **Cross-Game Asset Transfer**: Move assets between supported games seamlessly
- **Decentralized Ownership**: True ownership of digital assets on the blockchain
- **Multi-Game Support**: Each asset can be supported by multiple games simultaneously
- **Secure Transfers**: Built-in validation and error handling for all transactions
- **Developer-Friendly**: Easy integration for game developers
- **Transparent History**: Complete audit trail of all asset transfers

## Architecture

The CrossPlay smart contract is built using Clarity, Stacks' smart contract language, ensuring:
- **Predictable**: No runtime errors or unexpected behavior
- **Decidable**: All contract calls are guaranteed to terminate
- **Readable**: Human-readable code for transparency and security audits

## Core Components

### Games Registry
- Game developers can register their games
- Each game receives a unique ID
- Supports game activation/deactivation

### Assets Registry
- Digital assets are registered with metadata
- Assets can support multiple games
- Asset creators control minting permissions

### Transfer System
- In-game asset transfers
- Cross-game asset portability
- Complete transfer history tracking

## Getting Started

### Prerequisites

- [Stacks CLI](https://docs.stacks.co/docs/write-smart-contracts/cli-overview) installed
- [Clarinet](https://github.com/hirosystems/clarinet) for testing and deployment
- Node.js (for frontend integration)

### Installation

1. Clone the repository:
```bash
git clone https://github.com/ebilade44/crossplay.git
cd crossplay
```

2. Install Clarinet:
```bash
curl -L https://github.com/hirosystems/clarinet/releases/latest/download/clarinet-linux-x64.tar.gz | tar xz
sudo mv clarinet /usr/local/bin
```

3. Initialize the project:
```bash
clarinet new crossplay-project
cd crossplay-project
```

4. Copy the contract to the contracts folder:
```bash
cp ../crossplay.clar contracts/
```

### Deployment

1. Configure your deployment settings in `Clarinet.toml`

2. Test the contract:
```bash
clarinet test
```

3. Deploy to testnet:
```bash
clarinet deploy --testnet
```

4. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

## Usage

### For Game Developers

#### Register Your Game
```clarity
(contract-call? .crossplay register-game "My Awesome Game")
```

#### Support Existing Assets
Assets are automatically available to your game once registered. Check asset compatibility:
```clarity
(contract-call? .crossplay get-asset-info asset-id)
```

### For Asset Creators

#### Register a New Asset
```clarity
(contract-call? .crossplay register-asset 
  "Epic Sword" 
  "weapon" 
  'SP1234...CONTRACT-ADDRESS
  (list u1 u2 u3)) ;; Supported game IDs
```

#### Mint Assets to Users
```clarity
(contract-call? .crossplay mint-asset asset-id recipient-address amount)
```

### For Players

#### Check Asset Balance
```clarity
(contract-call? .crossplay get-user-balance user-address asset-id)
```

#### Transfer Assets (Same Game)
```clarity
(contract-call? .crossplay transfer-asset 
  asset-id 
  recipient-address 
  amount 
  game-id)
```

#### Cross-Game Transfer
```clarity
(contract-call? .crossplay cross-game-transfer 
  asset-id 
  recipient-address 
  amount 
  from-game-id 
  to-game-id)
```

## Contract Functions

### Public Functions

| Function | Description | Access Level |
|----------|-------------|--------------|
| `register-game` | Register a new game | Anyone |
| `register-asset` | Register a new asset | Anyone |
| `mint-asset` | Mint assets to users | Asset Creator |
| `transfer-asset` | Transfer within same game | Asset Owner |
| `cross-game-transfer` | Transfer between games | Asset Owner |
| `set-contract-owner` | Update contract owner | Contract Owner |
| `deactivate-game` | Deactivate a game | Contract Owner |
| `deactivate-asset` | Deactivate an asset | Owner/Creator |

### Read-Only Functions

| Function | Description |
|----------|-------------|
| `get-user-balance` | Get user's asset balance |
| `get-game-info` | Get game information |
| `get-asset-info` | Get asset information |
| `get-transfer-info` | Get transfer details |
| `get-total-games` | Get total registered games |
| `get-total-assets` | Get total registered assets |
| `get-contract-owner` | Get contract owner |

## Security Features

- **Authorization Checks**: All functions include proper authorization
- **Balance Validation**: Prevents overdrafts and invalid transfers
- **Input Validation**: Comprehensive input sanitization
- **Error Handling**: Clear error messages for debugging
- **Access Control**: Role-based permissions system

## Testing

Run the test suite:
```bash
clarinet test
```

Example test scenarios:
- Game registration and management
- Asset creation and minting
- Same-game transfers
- Cross-game transfers
- Error handling and edge cases
- Permission and authorization

## Frontend Integration

### JavaScript/TypeScript Example

```javascript
import { StacksNetwork, StacksTestnet } from '@stacks/network';
import { ContractCallTx, ContractCallOptions } from '@stacks/transactions';

const network = new StacksTestnet();

// Transfer asset example
const transferOptions: ContractCallOptions = {
  contractAddress: 'SP2PABAF9FTAJYNFZH93XENAJ8FVY99RRM50D2JG9',
  contractName: 'crossplay',
  functionName: 'transfer-asset',
  functionArgs: [
    uintCV(assetId),
    principalCV(recipient),
    uintCV(amount),
    uintCV(gameId)
  ],
  senderKey: privateKey,
  network
};

const transaction = await makeContractCall(transferOptions);
```

## Contributing

We welcome contributions! Please follow these steps:

1. Fork the repository
2. Create a feature branch:
3. Commit your changes:
4. Push to the branch:
5. Open a Pull Request

### Development Guidelines

- Follow Clarity best practices
- Write comprehensive tests
- Update documentation
- Ensure code passes all checks


## Metrics

Track contract usage and adoption:
- Total games registered
- Total assets created
- Cross-game transfers completed
- Active users