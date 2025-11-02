## Overview

This PR introduces the complete smart contract system for a blockchain-based collectible card game. The implementation enables true ownership of digital cards through NFTs, with features for card minting, trading, upgrading, and evolution.

## Changes

### Card Registry Contract

Implemented a comprehensive card management system with the following capabilities:

**Core Features:**
- NFT-based card ownership using SIP-009 standard
- Card minting with customizable attributes (name, rarity, attack, defense, ability)
- Secure card transfer mechanism between players
- Card upgrade system with level progression (max level 10)
- Card evolution mechanics to increase rarity tiers
- User card collection tracking

**Data Structures:**
- `collectible-card` NFT token definition
- Cards map storing complete card metadata including artwork URI
- Card owners map for ownership verification
- User card count tracking for collection management
- Evolution requirements map for upgrade paths

**Rarity System:**
- Common (Tier 1)
- Rare (Tier 2)
- Epic (Tier 3)
- Legendary (Tier 4)

**Game Mechanics:**
- Cards start at level 1 when minted
- Upgrading increases level and boosts stats (+5 attack/defense per level)
- Evolution requires minimum level 5 and doubles card stats
- Evolution resets card level to 1 but increases rarity tier
- Stats capped at 100 for balance

**Security:**
- Owner-only operations for transfers and upgrades
- Validation for rarity tiers and stat values
- Prevention of self-transfers
- Proper authorization checks on all mutations

## Public Functions

- `mint-card` - Create new collectible cards with custom attributes
- `transfer-card` - Transfer card ownership to another player
- `upgrade-card` - Increase card level and enhance stats
- `evolve-card` - Transform card to higher rarity tier

## Read-Only Functions

- `get-card-info` - Retrieve complete card details
- `get-card-owner` - Check card ownership
- `get-user-card-count` - Get total cards owned by user
- `get-total-cards-minted` - View global card supply
- `is-owner` - Verify ownership of specific card
- `get-card-stats` - Retrieve card battle statistics
- `get-card-rarity` - Check card rarity tier
- `can-upgrade` - Check if card can level up
- `can-evolve` - Check if card meets evolution requirements

## Testing

Contract passes Clarinet syntax validation with minor warnings about unchecked string inputs (expected behavior for user-generated content).

## Technical Notes

- Contract uses 266 lines of clean Clarity code
- No cross-contract calls or trait dependencies
- Implements private helper functions for validation and counting
- Uses proper error codes for all failure cases
- Leverages Clarity best practices for data structure design
