# SmartCity: Smart City Infrastructure Management

A blockchain-based smart city infrastructure management system that enables citizens to register, manage infrastructure, create service requests, and track city resources transparently.

## Features

- **Citizen Registration**: Register citizens with profiles and reputation tracking
- **Infrastructure Management**: Add and manage city infrastructure (roads, utilities, facilities)
- **Service Requests**: Create and resolve service requests with priority levels
- **Maintenance Tracking**: Track infrastructure maintenance and usage
- **Budget Management**: Transparent city budget allocation and tracking
- **Reputation System**: Track citizen reputation based on contributions

## Smart Contract Functions

### Citizen Management
- `registerCitizen()` - Register as a city citizen
- `updateCitizenReputation()` - Update citizen reputation (admin only)
- `getCitizenCount()` - Get total number of registered citizens

### Infrastructure Operations
- `addInfrastructure()` - Add new infrastructure to the city
- `updateInfrastructureCapacity()` - Update infrastructure capacity
- `useInfrastructure()` - Record infrastructure usage
- `performMaintenance()` - Perform maintenance on infrastructure
- `getInfrastructureByType()` - Get infrastructure by type

### Service Request Management
- `createServiceRequest()` - Create a new service request
- `resolveServiceRequest()` - Resolve a service request
- `getActiveRequests()` - Get all active service requests

### Budget Operations
- `allocateBudget()` - Allocate city budget (admin only)
- `addToBudget()` - Add funds to city budget (admin only)
- `getCityBudget()` - Get current city budget

## Installation

```bash
npm install
```

## Usage

### Compile Contracts
```bash
npm run compile
```

### Run Tests
```bash
npm run test
```

### Deploy to Core Testnet
```bash
npm run deploy
```

## Contract Address
Deploy the contract to get the address for interaction.

## Network
- **Network**: Core Testnet
- **RPC URL**: https://rpc.test2.btcs.network
- **Chain ID**: 1114

## Use Cases

- **Smart City Management**: Manage city infrastructure and services
- **Citizen Engagement**: Enable citizens to participate in city governance
- **Service Request Tracking**: Track and resolve citizen service requests
- **Resource Management**: Monitor and optimize city resource usage
- **Transparent Governance**: Transparent budget and decision tracking

## License

MIT License
