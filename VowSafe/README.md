# VowSafe 💍

**VowSafe** is a decentralized marriage vow registry and verification system built on the Stacks blockchain using Clarity smart contracts. It enables couples to immortalize their marriage vows on-chain, creating a permanent, verifiable, and tamper-proof record of their commitment.

## 🌟 Overview

VowSafe leverages blockchain technology to provide:
- **Immutability**: Vows are permanently recorded on the blockchain
- **Verification**: Anyone can verify the authenticity of registered vows
- **Privacy**: Only essential information is stored on-chain
- **Decentralization**: No central authority controls the registry
- **Witness Support**: Community members can serve as digital witnesses

## ✨ Features

### Core Functionality
- ✅ Create and register marriage vows between two partners
- ✅ Two-party confirmation system (both partners must agree)
- ✅ Add up to 5 witnesses per vow
- ✅ Track up to 10 vows per user
- ✅ Store vow text (up to 500 characters), date, and location
- ✅ Deactivate vows when necessary
- ✅ Query vows by ID or user
- ✅ Admin pause/unpause functionality

### Data Stored
- Partner principals (wallet addresses)
- Vow text (UTF-8, max 500 characters)
- Location (UTF-8, max 100 characters)
- Block height (timestamp equivalent)
- Confirmation status for both partners
- Active/inactive status
- Witness list

## 🏗️ Contract Architecture

### Data Structures

#### Vows Map
```clarity
{
    partner-one: principal,
    partner-two: principal,
    vow-text: (string-utf8 500),
    vow-date: uint,
    location: (string-utf8 100),
    confirmed-by-partner-one: bool,
    confirmed-by-partner-two: bool,
    active: bool
}
```

#### User Vows Map
Links each principal to their list of vow IDs (max 10)

#### Vow Witnesses Map
Stores up to 5 witness principals per vow

### Constants
- `contract-owner`: The deployer's address
- Error codes: u100-u106 for various validation failures

## 🚀 Installation & Deployment

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Stacks wallet (for testnet/mainnet deployment)
- Basic understanding of Clarity and Stacks blockchain

### Local Development Setup

1. **Install Clarinet**
```bash
# macOS
brew install clarinet

# Linux/Windows - see official docs
```

2. **Create New Project**
```bash
clarinet new vowsafe-project
cd vowsafe-project
```

3. **Add Contract**
```bash
clarinet contract new vowsafe
```

4. **Copy Contract Code**
Copy the VowSafe contract code into `contracts/vowsafe.clar`

5. **Configure Clarinet.toml**
```toml
[project]
name = "vowsafe"
description = "Marriage vow registry on Stacks"
authors = []
telemetry = false
boot_contracts = []

[contracts.vowsafe]
path = "contracts/vowsafe.clar"
clarity_version = 2
epoch = 2.5
```

### Deploy to Testnet

```bash
# Check contract syntax
clarinet check

# Test contract
clarinet test

# Deploy to testnet
clarinet deploy --testnet
```

### Deploy to Mainnet

```bash
# Deploy to mainnet (requires STX for deployment fees)
clarinet deploy --mainnet
```

## 📖 Usage Guide

### Creating a Vow

When Partner One wants to create a vow:

```clarity
(contract-call? .vowsafe create-vow
    'ST2PARTNER-TWO-ADDRESS
    u"We promise to love, honor, and cherish each other through all of life's adventures"
    u"New York, USA"
)
```

This returns the new vow ID and automatically confirms for Partner One.

### Confirming a Vow

Partner Two must confirm the vow:

```clarity
(contract-call? .vowsafe confirm-vow u1)
```

### Adding Witnesses

After both partners confirm, they can add witnesses:

```clarity
(contract-call? .vowsafe add-witness u1 'ST2WITNESS-ADDRESS)
```

### Querying Vows

Get vow details:
```clarity
(contract-call? .vowsafe get-vow u1)
```

Get all vows for a user:
```clarity
(contract-call? .vowsafe get-user-vows 'ST2USER-ADDRESS)
```## 📋 Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Contract Architecture](#contract-architecture)
- [Instal

Check if vow is fully confirmed:
```clarity
(contract-call? .vowsafe is-vow-fully-confirmed u1)
```

### Deactivating a Vow

Either partner can deactivate:
```clarity
(contract-call? .vowsafe deactivate-vow u1)
```

## 📚 Function Reference

### Read-Only Functions

#### `get-vow`
```clarity
(get-vow (vow-id uint))
```
Returns vow data for the specified ID or none if not found.

**Returns**: `(optional vow-data)`

---

#### `get-user-vows`
```clarity
(get-user-vows (user principal))
```
Returns list of vow IDs associated with a user.

**Returns**: `(list 10 uint)`

---

#### `get-vow-witnesses`
```clarity
(get-vow-witnesses (vow-id uint))
```
Returns list of witness principals for a vow.

**Returns**: `(list 5 principal)`

---

#### `get-vow-counter`
```clarity
(get-vow-counter)
```
Returns total number of vows created.

**Returns**: `(response uint uint)`

---

#### `is-contract-paused`
```clarity
(is-contract-paused)
```
Returns whether the contract is paused.

**Returns**: `(response bool uint)`

---

#### `is-vow-fully-confirmed`
```clarity
(is-vow-fully-confirmed (vow-id uint))
```
Checks if both partners have confirmed the vow.

**Returns**: `(response bool uint)`

---

### Public Functions

#### `create-vow`
```clarity
(create-vow (partner-two principal) (vow-text (string-utf8 500)) (location (string-utf8 100)))
```
Creates a new vow. Caller becomes partner-one and is auto-confirmed.

**Requirements**:
- Contract not paused
- Partner addresses must be different
- Vow text ≤ 500 characters
- Location ≤ 100 characters

**Returns**: `(response uint uint)` - New vow ID on success

---

#### `confirm-vow`
```clarity
(confirm-vow (vow-id uint))
```
Confirms vow for the calling partner.

**Requirements**:
- Contract not paused
- Caller must be one of the partners
- Caller hasn't already confirmed

**Returns**: `(response bool uint)`

---

#### `add-witness`
```clarity
(add-witness (vow-id uint) (witness principal))
```
Adds a witness to a fully confirmed vow.

**Requirements**:
- Contract not paused
- Caller must be a partner
- Vow must be fully confirmed
- Less than 5 witnesses already added

**Returns**: `(response bool uint)`

---

#### `deactivate-vow`
```clarity
(deactivate-vow (vow-id uint))
```
Deactivates a vow (soft delete).

**Requirements**:
- Caller must be a partner
- Vow must be active

**Returns**: `(response bool uint)`

---

#### `toggle-pause`
```clarity
(toggle-pause)
```
Admin function to pause/unpause the contract.

**Requirements**:
- Caller must be contract owner

**Returns**: `(response bool uint)` - New paused state

---

## ⚠️ Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | `err-owner-only` | Function can only be called by contract owner |
| u101 | `err-not-authorized` | Caller is not authorized for this action |
| u102 | `err-already-registered` | Resource already exists |
| u103 | `err-not-found` | Requested resource does not exist |
| u104 | `err-invalid-partner` | Invalid partner address (e.g., same as caller) |
| u105 | `err-already-confirmed` | Partner already confirmed this vow |
| u106 | `err-not-confirmed` | Vow not fully confirmed yet |

## 🔒 Security Considerations

### Best Practices Implemented

1. **Access Control**: Only partners can confirm their own vows
2. **Input Validation**: All inputs are validated (string lengths, principal addresses)
3. **State Checks**: Functions verify contract state before execution
4. **Immutability**: Core vow data cannot be modified after creation
5. **Emergency Pause**: Owner can pause contract in case of issues

### Security Notes

- **Privacy**: Vow text is stored on-chain and is public. Don't include sensitive personal information.
- **Finality**: Vow creation is permanent. Deactivation marks it inactive but doesn't delete it.
- **Partner Verification**: Verify partner address before creating a vow - transactions are irreversible.
- **Witness Trust**: Witnesses have no on-chain verification. Choose trusted individuals.

### Limitations

- Maximum 10 vows per user (to prevent spam)
- Maximum 5 witnesses per vow
- Vow text limited to 500 UTF-8 characters
- Location limited to 100 UTF-8 characters
- No on-chain identity verification

## 🧪 Testing

### Unit Tests Example

Create `tests/vowsafe_test.ts`:

```typescript
import { Clarinet, Tx, Chain, Account, types } from 'https://deno.land/x/clarinet@v1.0.0/index.ts';
import { assertEquals } from 'https://deno.land/std@0.90.0/testing/asserts.ts';

Clarinet.test({
    name: "Can create and confirm a vow",
    async fn(chain: Chain, accounts: Map<string, Account>) {
        const deployer = accounts.get('deployer')!;
        const wallet1 = accounts.get('wallet_1')!;
        const wallet2 = accounts.get('wallet_2')!;
        
        let block = chain.mineBlock([
            Tx.contractCall(
                'vowsafe',
                'create-vow',
                [
                    types.principal(wallet2.address),
                    types.utf8("We promise to love each other forever"),
                    types.utf8("Paris, France")
                ],
                wallet1.address
            ),
        ]);
        
        block.receipts[0].result.expectOk().expectUint(1);
        
        // Partner 2 confirms
        block = chain.mineBlock([
            Tx.contractCall(
                'vowsafe',
                'confirm-vow',
                [types.uint(1)],
                wallet2.address
            ),
        ]);
        
        block.receipts[0].result.expectOk().expectBool(true);
    },
});
```

Run tests:
```bash
clarinet test
```

## 💡 Use Cases

### Primary Use Cases
1. **Digital Marriage Registry**: Couples create permanent records of their vows
2. **Vow Renewal Ceremonies**: Document vow renewals over time
3. **Legal Evidence**: Provide blockchain-verified proof of commitment dates
4. **Cultural Ceremonies**: Record various cultural union ceremonies

### Extended Use Cases
1. **Anniversary Celebrations**: Reference original vow for anniversaries
2. **Family History**: Create genealogical records for future generations
3. **NFT Integration**: Link vows to commemorative NFTs
4. **DAO Partnerships**: Record organizational partnerships and agreements

## 🤝 Contributing

We welcome contributions to VowSafe! Here's how you can help:

### Development Process

1. **Fork the Repository**
2. **Create a Feature Branch**
   ```bash
   git checkout -b feature/amazing-feature
   ```
3. **Make Your Changes**
4. **Test Thoroughly**
   ```bash
   clarinet check
   clarinet test
   ```
5. **Commit Your Changes**
   ```bash
   git commit -m "Add amazing feature"
   ```
6. **Push to Branch**
   ```bash
   git push origin feature/amazing-feature
   ```
7. **Open a Pull Request**

### Contribution Guidelines

- Follow Clarity best practices
- Add tests for new features
- Update documentation
- Ensure no compiler warnings
- Maintain backward compatibility