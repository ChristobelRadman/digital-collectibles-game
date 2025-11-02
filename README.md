# Digital Collectibles Game

A blockchain-based collectible card game with player-owned assets. Features card trading, competitive gameplay, tournament rewards, and cross-game interoperability for true digital ownership of game assets.

## Overview

This project implements a decentralized collectible card game system built on the Stacks blockchain using Clarity smart contracts. Players have true ownership of their digital cards, enabling peer-to-peer trading, cross-platform usage, and participation in competitive tournaments.

## Features

### Card Registry Contract
- **Minting System**: Create unique collectible cards with distinct attributes and rarity tiers
- **Metadata Management**: Store and manage card artwork references, descriptions, and statistics
- **Card Evolution**: Upgrade and evolve cards through gameplay progression
- **Balance System**: Maintain competitive card balance for fair gameplay
- **Trading Mechanism**: Enable peer-to-peer card trading with secure ownership transfer
- **Rarity Tiers**: Support multiple rarity levels (Common, Rare, Epic, Legendary)

## Smart Contracts

### card-registry.clar
The core contract that powers the collectible card ecosystem:
- Mints new cards with unique identifiers
- Tracks card ownership and transfer history
- Manages card attributes (attack, defense, special abilities)
- Handles card upgrades and evolution mechanics
- Maintains card rarity distribution
- Supports marketplace integration

## Technical Stack

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Testing**: Clarinet Test Framework

## Getting Started

### Prerequisites
- Clarinet installed ([Installation Guide](https://docs.hiro.so/clarinet))
- Node.js and npm

### Installation

```bash
# Clone the repository
git clone <repository-url>
cd digital-collectibles-game

# Install dependencies
npm install

# Check contracts
clarinet check

# Run tests
clarinet test
```

## Contract Architecture

### Data Structures
- **Cards NFT**: Non-fungible tokens representing individual cards
- **Card Metadata**: Attributes, stats, and rarity information
- **Ownership Registry**: Tracks current card owners
- **Evolution Paths**: Defines upgrade possibilities for each card

### Key Functions
- `mint-card`: Create new collectible cards
- `transfer-card`: Transfer card ownership between players
- `upgrade-card`: Evolve cards to higher tiers
- `get-card-info`: Retrieve card details and statistics
- `check-ownership`: Verify card ownership

## Security

- All ownership transfers are validated on-chain
- Card stats are immutable once minted
- Upgrades require proper authorization
- No centralized control over player assets

## Roadmap

- [ ] Implement advanced card abilities
- [ ] Add tournament smart contract
- [ ] Integrate with marketplace protocols
- [ ] Cross-chain interoperability
- [ ] Mobile wallet support

## Contributing

Contributions are welcome! Please read our contributing guidelines before submitting pull requests.

## License

MIT License - see LICENSE file for details

## Support

For questions and support, please open an issue in the GitHub repository.
