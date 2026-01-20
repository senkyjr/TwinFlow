# TwinFlow

Connected industry protocol for minting derivatives tied to sensor network density, virtualized production systems, and cyber-physical manufacturing integration metrics.

## Overview

TwinFlow is a Stacks blockchain smart contract that creates a bridge between physical manufacturing systems and decentralized finance. The protocol enables manufacturers to tokenize their operational data by registering sensor networks, creating virtualized production systems, and minting derivative tokens that represent the value of their cyber-physical integration.

## Features

### Sensor Network Management
- Register IoT sensors with location data and type specifications
- Track sensor density contributions across the network
- Activate/deactivate sensors to manage network participation
- Support for up to 50 sensors per user

### Virtualized Production Systems
- Create digital twins of manufacturing systems
- Link up to 20 sensors per production system
- Track capacity and utilization metrics
- Real-time utilization updates

### Derivative Minting
- Mint NFT derivatives tied to production system performance
- Receive fungible TwinFlow tokens based on derivative value
- Value calculation based on network density, integration score, and utilization
- Hold up to 100 derivatives per user

### Integration Metrics
- Automated integration score calculation
- Score based on sensor count and production system participation
- Minimum thresholds required for derivative minting

### Dual Token System
- **twin-flow-token**: Fungible token representing derivative value
- **derivative-nft**: Non-fungible tokens representing unique derivatives

## Technical Specifications

| Specification | Value |
|--------------|-------|
| Blockchain | Stacks |
| Language | Clarity |
| Version | 1.0.0 |
| Minimum Sensor Density | 10 |
| Minimum Integration Score | 50 |
| Base Derivative Value | 1000 |
| Max Sensors per User | 50 |
| Max Sensors per Production System | 20 |
| Max Derivatives per User | 100 |

### Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | ERR-NOT-AUTHORIZED | Caller lacks permission for operation |
| u101 | ERR-INVALID-PARAMS | Invalid input parameters |
| u102 | ERR-SENSOR-NOT-FOUND | Sensor ID does not exist |
| u103 | ERR-DERIVATIVE-NOT-FOUND | Derivative ID does not exist |
| u104 | ERR-INSUFFICIENT-DENSITY | Network density below threshold |
| u105 | ERR-PRODUCTION-SYSTEM-EXISTS | Production system already exists |
| u106 | ERR-PRODUCTION-SYSTEM-NOT-FOUND | Production system ID does not exist |
| u107 | ERR-DERIVATIVE-EXISTS | Derivative already exists |
| u108 | ERR-MINT-FAILED | Token minting operation failed |
| u109 | ERR-TRANSFER-FAILED | Token transfer operation failed |

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- Node.js (for running tests)

### Setup

1. Clone the repository:
```bash
git clone https://github.com/your-org/TwinFlow.git
cd TwinFlow
```

2. Install dependencies:
```bash
cd TwinFlow_contract
npm install
```

3. Verify the installation:
```bash
clarinet check
```

## Usage Examples

### Register a Sensor

```clarity
;; Register a new sensor with location hash, type, and density contribution
(contract-call? .TwinFlow register-sensor
    0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef
    "temperature-sensor"
    u5)
```

### Create a Production System

```clarity
;; Create a production system linked to sensors 1, 2, and 3
(contract-call? .TwinFlow create-production-system
    "Manufacturing Line A"
    u1000
    (list u1 u2 u3))
```

### Update Production Utilization

```clarity
;; Set production system 1 utilization to 75%
(contract-call? .TwinFlow update-utilization u1 u75)
```

### Mint a Derivative

```clarity
;; Mint a derivative tied to production system 1
(contract-call? .TwinFlow mint-derivative u1)
```

### Transfer Tokens

```clarity
;; Transfer 500 TwinFlow tokens to recipient
(contract-call? .TwinFlow transfer-tokens u500 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)

;; Transfer derivative NFT to recipient
(contract-call? .TwinFlow transfer-derivative u1 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

### Query Data

```clarity
;; Get sensor details
(contract-call? .TwinFlow get-sensor u1)

;; Get production system details
(contract-call? .TwinFlow get-production-system u1)

;; Get user's integration metrics
(contract-call? .TwinFlow get-user-metrics tx-sender)

;; Get protocol statistics
(contract-call? .TwinFlow get-protocol-stats)
```

## Contract Functions

### Public Functions

| Function | Parameters | Description |
|----------|------------|-------------|
| `register-sensor` | `location-hash: (buff 32)`, `sensor-type: (string-ascii 64)`, `density-contribution: uint` | Register a new sensor node in the network |
| `create-production-system` | `name: (string-ascii 128)`, `capacity: uint`, `linked-sensors: (list 20 uint)` | Create a virtualized production system |
| `update-utilization` | `system-id: uint`, `new-utilization: uint` | Update production system utilization (0-100) |
| `mint-derivative` | `production-system-id: uint` | Mint derivative NFT and tokens tied to production metrics |
| `transfer-derivative` | `derivative-id: uint`, `recipient: principal` | Transfer derivative NFT ownership |
| `transfer-tokens` | `amount: uint`, `recipient: principal` | Transfer fungible TwinFlow tokens |
| `deactivate-sensor` | `sensor-id: uint` | Deactivate a sensor and reduce network density |
| `set-protocol-paused` | `paused: bool` | Admin function to pause/unpause protocol |

### Read-Only Functions

| Function | Parameters | Returns |
|----------|------------|---------|
| `get-sensor` | `sensor-id: uint` | Sensor details or none |
| `get-production-system` | `system-id: uint` | Production system details or none |
| `get-derivative` | `derivative-id: uint` | Derivative details or none |
| `get-user-metrics` | `user: principal` | User integration metrics or none |
| `get-total-network-density` | - | Total network density |
| `get-user-sensors` | `user: principal` | List of user's sensor IDs |
| `get-user-derivatives` | `user: principal` | List of user's derivative IDs |
| `get-token-balance` | `user: principal` | User's TwinFlow token balance |
| `is-protocol-paused` | - | Protocol pause status |
| `get-derivative-owner` | `derivative-id: uint` | NFT owner principal |
| `get-protocol-stats` | - | Protocol statistics object |

## Deployment Guide

### Local Development

1. Start the Clarinet console:
```bash
cd TwinFlow_contract
clarinet console
```

2. Run tests:
```bash
npm test
```

### Testnet Deployment

1. Configure your deployment settings in `settings/Testnet.toml`

2. Generate deployment plan:
```bash
clarinet deployments generate --testnet
```

3. Apply the deployment:
```bash
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Configure mainnet settings in `settings/Mainnet.toml`

2. Generate deployment plan:
```bash
clarinet deployments generate --mainnet
```

3. Review the deployment plan carefully

4. Apply the deployment:
```bash
clarinet deployments apply --mainnet
```

## Project Structure

```
TwinFlow/
├── README.md
├── TwinFlow_contract/
│   ├── Clarinet.toml
│   ├── contracts/
│   │   └── TwinFlow.clar
│   ├── tests/
│   ├── settings/
│   ├── package.json
│   ├── tsconfig.json
│   └── vitest.config.js
└── .gitignore
```

## Security Notes

### Access Control
- Only sensor owners can deactivate their sensors
- Only production system owners can update utilization
- Only derivative owners can transfer their derivatives
- Protocol pause functionality restricted to contract owner

### Validation
- All sensor density contributions must be greater than zero
- Production system capacity must be greater than zero
- Utilization values are capped at 100%
- Sensor ownership is validated when creating production systems

### Minting Requirements
- Minimum network density of 10 required for derivative minting
- Minimum integration score of 50 required for derivative minting
- Users must own the production system to mint derivatives from it

### Protocol Safety
- Protocol can be paused by owner to halt sensor registration, production system creation, and derivative minting
- Transfers remain functional during protocol pause
- Network density is automatically adjusted when sensors are deactivated

### Audit Recommendations
- Conduct thorough security audit before mainnet deployment
- Test all edge cases for integer overflow/underflow
- Verify access control logic for all privileged operations
- Test integration score and derivative value calculations

## License

This project is licensed under the MIT License - see the LICENSE file for details.
