# Provenance 🔗

A decentralized supply chain tracking platform built on Stacks, securing product authenticity and transparency with Bitcoin's immutability.

## Overview

Provenance enables manufacturers, distributors, and consumers to track products throughout their entire journey from origin to destination. Every checkpoint is recorded on-chain and secured by Bitcoin, creating an immutable record of authenticity and custody.

## Features

- **Product Registration**: Manufacturers can create products with origin and destination details
- **Real-time Tracking**: Update product status and location at each checkpoint
- **Transfer of Custody**: Securely transfer products between parties in the supply chain
- **Immutable History**: Complete audit trail of every product movement
- **Operator Authorization**: Manufacturers can authorize trusted operators to manage products
- **Bitcoin Security**: All records finalized on Bitcoin through Stacks

## Smart Contract Functions

### Public Functions

#### `create-product`
Create a new product in the supply chain.
```clarity
(create-product "Product Name" "Origin Location" "Destination Location")
```

#### `update-status`
Update product status and add a checkpoint.
```clarity
(update-status product-id new-status "Location" "Notes")
```

Status codes:
- `0` - Created
- `1` - In Transit
- `2` - Delivered
- `3` - Verified

#### `transfer-product`
Transfer product custody to another party.
```clarity
(transfer-product product-id new-holder-principal "Location" "Transfer notes")
```

#### `authorize-operator`
Allow trusted operators to manage your products.
```clarity
(authorize-operator operator-principal)
```

#### `revoke-operator`
Revoke operator authorization.
```clarity
(revoke-operator operator-principal)
```

### Read-Only Functions

#### `get-product`
Retrieve product information.
```clarity
(get-product product-id)
```

#### `get-checkpoint`
Get specific checkpoint details.
```clarity
(get-checkpoint product-id checkpoint-number)
```

#### `get-checkpoint-count`
Get total number of checkpoints for a product.
```clarity
(get-checkpoint-count product-id)
```

#### `is-authorized-operator`
Check if an address is an authorized operator.
```clarity
(is-authorized-operator operator-principal manufacturer-principal)
```

## Use Cases

- **Food & Beverage**: Track farm-to-table journey, verify organic certifications
- **Pharmaceuticals**: Ensure drug authenticity, prevent counterfeits
- **Luxury Goods**: Verify authenticity of high-value items
- **Electronics**: Track component sourcing and assembly
- **Fashion**: Verify ethical sourcing and authenticity

## Architecture

```
Manufacturer → Distributor → Retailer → Consumer
     ↓              ↓            ↓          ↓
  [Create]     [Transfer]   [Transfer]  [Verify]
     ↓              ↓            ↓          ↓
        ← Stacks Blockchain (Clarity) ←
                    ↓
          Bitcoin (Finality & Security)
```

## Getting Started

### Prerequisites
- Stacks Wallet (Hiro Wallet, Xverse, or Leather)
- STX tokens for transaction fees
- Clarinet for local development (optional)

### Example Usage

```clarity
;; 1. Manufacturer creates a product
(contract-call? .provenance create-product 
    "Organic Coffee Beans - Ethiopia" 
    "Addis Ababa, Ethiopia" 
    "New York, USA")
;; Returns: (ok u0) - product ID

;; 2. Update status when shipped
(contract-call? .provenance update-status 
    u0 
    u1 
    "Port of Djibouti" 
    "Container loaded on vessel")

;; 3. Transfer to distributor
(contract-call? .provenance transfer-product 
    u0 
    'ST1DISTRIBUTOR... 
    "Port of New York" 
    "Received by distributor")

;; 4. Check product details
(contract-call? .provenance get-product u0)
```

## Roadmap

- [ ] **Phase 1**: Core smart contract deployment
- [ ] **Phase 2**: Web interface for product tracking
- [ ] **Phase 3**: Mobile app for QR code scanning
- [ ] **Phase 4**: Integration with IoT devices for automated updates
- [ ] **Phase 5**: NFT certificates for verified products
- [ ] **Phase 6**: Multi-chain bridge for cross-chain tracking

## Contributing

We welcome contributions! 

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request