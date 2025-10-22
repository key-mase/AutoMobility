# AutoMobility

A comprehensive smart contract platform for tracking and managing autonomous mobility metrics on the Stacks blockchain. This contract enables the creation of a decentralized autonomous mobility index covering self-driving technology advancement, ride-hailing evolution, and transportation-as-a-service (TaaS) performance indicators.

## Overview

AutoMobility provides a decentralized infrastructure for registering autonomous vehicles, managing mobility service providers, tracking ride-hailing operations, and monitoring TaaS subscriptions. The platform maintains a comprehensive mobility index that reflects the state of autonomous transportation technology and services.

## Features

- **Autonomous Vehicle Registry**: Register and track autonomous vehicles with SAE autonomy levels (0-5)
- **Mobility Provider Management**: Register and manage ride-hailing and TaaS providers
- **Ride Recording System**: Track individual rides with autonomous mode indicators
- **TaaS Subscription Platform**: Manage transportation-as-a-service subscriptions with tier-based access
- **Mobility Metrics Tracking**: Record and monitor various mobility performance indicators
- **Mobility Index**: Aggregate index tracking overall autonomous mobility advancement
- **Provider Rating System**: Track and update provider performance ratings
- **Platform Statistics**: Real-time statistics on vehicles, providers, and platform activity

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Clarity Version**: 2
- **Epoch**: 2.5
- **Contract Name**: AutoMobility

### Data Structures

The contract utilizes the following key data maps:

- `autonomous-vehicles`: Vehicle registrations with autonomy levels and ownership
- `mobility-providers`: Service provider information including fleet size and ratings
- `taas-subscriptions`: Subscriber information with tier-based access
- `ride-records`: Historical ride data with autonomous mode tracking
- `mobility-metrics`: Performance metrics tracking system-wide indicators

### Platform Variables

- `mobility-index-value`: Current autonomous mobility index value
- `total-vehicles`: Total number of registered autonomous vehicles
- `total-providers`: Total number of registered mobility providers
- `platform-active`: Platform operational status

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity runtime for development and testing
- [Stacks CLI](https://docs.stacks.co/docs/write-smart-contracts/cli-wallet-quickstart) - For deployment and interaction
- Node.js (v14 or higher) - For development tooling

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd AutoMobility
```

2. Navigate to the contract directory:
```bash
cd AutoMobility_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify the contract compiles:
```bash
clarinet check
```

5. Run tests:
```bash
clarinet test
```

## Usage Examples

### Initialize the Contract

Before using the contract, initialize the counters (owner only):

```clarity
(contract-call? .AutoMobility initialize-counters)
```

### Register an Autonomous Vehicle

Register a vehicle with its autonomy level (0-5) and manufacturer:

```clarity
(contract-call? .AutoMobility register-vehicle u4 "Tesla")
;; Returns: (ok u1) - vehicle ID
```

### Register a Mobility Provider

Register as a ride-hailing or TaaS provider:

```clarity
(contract-call? .AutoMobility register-provider "Waymo Services" u50)
;; Returns: (ok u1) - provider ID
```

### Create a TaaS Subscription

Subscribe to transportation-as-a-service:

```clarity
(contract-call? .AutoMobility create-subscription "premium" u1440)
;; Duration in blocks (~1440 blocks ≈ 10 days)
```

### Record a Ride

Log a completed ride with details:

```clarity
(contract-call? .AutoMobility record-ride u1 u1 u5000 u30 true)
;; provider-id: 1, vehicle-id: 1, distance: 5000m, duration: 30min, autonomous: true
```

### Record Mobility Metrics

Track performance indicators:

```clarity
(contract-call? .AutoMobility record-metric "safety-score" u95)
```

### Query Vehicle Information

```clarity
(contract-call? .AutoMobility get-vehicle-info u1)
```

### Query Provider Information

```clarity
(contract-call? .AutoMobility get-provider-info u1)
```

### Check Subscription Status

```clarity
(contract-call? .AutoMobility is-subscription-active 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Get Platform Statistics

```clarity
(contract-call? .AutoMobility get-platform-stats)
;; Returns total vehicles, providers, mobility index, and platform status
```

## Contract Functions Documentation

### Public Functions

#### Administrative Functions

**`initialize-counters`**
- Description: Initialize all ID counters for the platform
- Access: Contract owner only
- Returns: `(ok true)` on success
- Errors: `err-owner-only (u100)`

**`update-mobility-index (new-value uint)`**
- Description: Update the global mobility index value
- Parameters: `new-value` - New index value
- Access: Contract owner only
- Returns: `(ok true)` on success
- Errors: `err-owner-only (u100)`

**`update-provider-rating (provider-id uint) (new-rating uint)`**
- Description: Update a provider's performance rating
- Parameters:
  - `provider-id` - ID of the provider
  - `new-rating` - New rating (0-100)
- Access: Contract owner only
- Returns: `(ok true)` on success
- Errors: `err-owner-only (u100)`, `err-not-found (u101)`, `err-invalid-value (u103)`

**`toggle-platform-status`**
- Description: Enable or disable the entire platform
- Access: Contract owner only
- Returns: `(ok bool)` - New platform status
- Errors: `err-owner-only (u100)`

#### Vehicle Management

**`register-vehicle (autonomy-level uint) (manufacturer string-ascii 50)`**
- Description: Register a new autonomous vehicle
- Parameters:
  - `autonomy-level` - SAE autonomy level (0-5)
  - `manufacturer` - Vehicle manufacturer name
- Returns: `(ok uint)` - Vehicle ID
- Errors: `err-invalid-value (u103)`, `err-already-exists (u102)`

**`update-vehicle-status (vehicle-id uint) (active bool)`**
- Description: Update vehicle active status
- Parameters:
  - `vehicle-id` - ID of the vehicle
  - `active` - New active status
- Access: Vehicle owner only
- Returns: `(ok true)` on success
- Errors: `err-not-found (u101)`, `err-unauthorized (u104)`

#### Provider Management

**`register-provider (provider-name string-ascii 100) (fleet-size uint)`**
- Description: Register as a mobility service provider
- Parameters:
  - `provider-name` - Name of the provider
  - `fleet-size` - Number of autonomous vehicles in fleet
- Returns: `(ok uint)` - Provider ID
- Errors: `err-already-exists (u102)`

#### Subscription Management

**`create-subscription (tier string-ascii 20) (duration-blocks uint)`**
- Description: Create a TaaS subscription
- Parameters:
  - `tier` - Subscription tier name
  - `duration-blocks` - Subscription duration in blocks
- Returns: `(ok true)` on success
- Errors: `err-invalid-value (u103)`

**`cancel-subscription`**
- Description: Cancel the caller's active subscription
- Returns: `(ok true)` on success
- Errors: `err-not-found (u101)`

#### Ride and Metrics Recording

**`record-ride (provider-id uint) (vehicle-id uint) (distance uint) (duration uint) (autonomous-mode bool)`**
- Description: Record a completed ride
- Parameters:
  - `provider-id` - ID of the service provider
  - `vehicle-id` - ID of the vehicle used
  - `distance` - Distance traveled in meters
  - `duration` - Ride duration in minutes
  - `autonomous-mode` - Whether autonomous mode was used
- Returns: `(ok uint)` - Ride ID
- Errors: `err-not-found (u101)`

**`record-metric (metric-type string-ascii 50) (value uint)`**
- Description: Record a mobility performance metric
- Parameters:
  - `metric-type` - Type of metric (e.g., "safety-score", "efficiency-index")
  - `value` - Metric value
- Returns: `(ok uint)` - Metric ID

### Read-Only Functions

**`get-mobility-index`**
- Description: Get current mobility index value
- Returns: `(ok uint)`

**`get-vehicle-info (vehicle-id uint)`**
- Description: Get detailed vehicle information
- Returns: `(ok (optional vehicle-data))`

**`get-provider-info (provider-id uint)`**
- Description: Get detailed provider information
- Returns: `(ok (optional provider-data))`

**`get-subscription-info (subscriber principal)`**
- Description: Get subscription details for an address
- Returns: `(ok (optional subscription-data))`

**`get-ride-info (ride-id uint)`**
- Description: Get ride record details
- Returns: `(ok (optional ride-data))`

**`get-metric-info (metric-id uint)`**
- Description: Get metric record details
- Returns: `(ok (optional metric-data))`

**`get-platform-stats`**
- Description: Get overall platform statistics
- Returns: `(ok { total-vehicles, total-providers, mobility-index, platform-active })`

**`is-subscription-active (subscriber principal)`**
- Description: Check if a subscription is currently active
- Returns: `(ok bool)`

**`get-total-rides`**
- Description: Get total number of rides recorded
- Returns: `(ok uint)`

## Deployment Guide

### Testnet Deployment

1. Configure your Stacks wallet:
```bash
stx make_keychain > wallet.json
```

2. Fund your testnet address at the [Stacks Testnet Faucet](https://explorer.stacks.co/sandbox/faucet?chain=testnet)

3. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply -p deployments/default.testnet-plan.yaml
```

### Mainnet Deployment

1. Ensure sufficient STX tokens for deployment fees

2. Generate mainnet deployment plan:
```bash
clarinet deployments generate --mainnet
```

3. Review the deployment plan in `deployments/default.mainnet-plan.yaml`

4. Deploy to mainnet:
```bash
clarinet deployments apply -p deployments/default.mainnet-plan.yaml
```

5. After deployment, initialize the contract:
```bash
clarinet console
```
```clarity
(contract-call? .AutoMobility initialize-counters)
```

## Security Notes

### Access Control

- **Owner-Only Functions**: Several administrative functions are restricted to the contract owner:
  - `initialize-counters`
  - `update-mobility-index`
  - `update-provider-rating`
  - `toggle-platform-status`

- **Vehicle Owner Authorization**: Only vehicle owners can update their vehicle status

### Input Validation

- Autonomy levels are validated to be within SAE standard range (0-5)
- Provider ratings must be within 0-100 range
- Subscription duration must be greater than zero
- All entity lookups verify existence before operations

### Best Practices

1. **Initialize First**: Always call `initialize-counters` immediately after deployment
2. **Verify Transactions**: Always check transaction responses for success/error codes
3. **ID Management**: Store returned IDs from registration functions for future reference
4. **Subscription Monitoring**: Regularly check subscription status to ensure active access
5. **Data Integrity**: Validate all input data before calling contract functions

### Error Codes

- `u100` - Owner-only function called by non-owner
- `u101` - Requested entity not found
- `u102` - Entity already exists
- `u103` - Invalid value provided
- `u104` - Unauthorized access attempt

### Known Limitations

- IDs are sequential and cannot be reused once assigned
- Vehicle and provider registrations cannot be deleted, only deactivated
- Subscription tiers are not enforced on-chain (application layer responsibility)
- Ride records are immutable once created
- No built-in payment or token transfer functionality

### Audit Recommendations

Before mainnet deployment, consider:
- Third-party security audit of the contract code
- Comprehensive test coverage for all functions and edge cases
- Stress testing with high transaction volumes
- Review of access control mechanisms
- Validation of counter overflow scenarios

## Contributing

Contributions are welcome. Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Add tests for new functionality
4. Ensure all tests pass with `clarinet test`
5. Submit a pull request with detailed description

## License

This project is licensed under the MIT License.

## Support

For issues, questions, or contributions:
- Open an issue in the repository
- Review existing documentation
- Check Clarity language resources at [Clarity Book](https://book.clarity-lang.org/)

## Resources

- [Stacks Documentation](https://docs.stacks.co/)
- [Clarity Language Reference](https://docs.stacks.co/docs/write-smart-contracts/clarity-language/)
- [Clarinet Documentation](https://github.com/hirosystems/clarinet)
- [SAE Levels of Driving Automation](https://www.sae.org/standards/content/j3016_202104/)
