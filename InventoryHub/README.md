# InventoryHub Smart Contract

A decentralized supply chain asset management system built on Stacks blockchain, secured by Bitcoin's consensus mechanism.

## Overview

InventoryHub provides a transparent, immutable inventory tracking solution that enables warehouses, distributors, and logistics providers to manage assets with complete visibility. Every status update and custody transfer is permanently recorded on the blockchain, ensuring authenticity and preventing inventory fraud throughout the supply chain lifecycle.

## Features

- **Item Reception**: Register incoming inventory with SKU numbers and warehouse locations
- **Status Management**: Track items through multiple supply chain stages (Received, In Stock, Allocated, Shipped)
- **Custody Transfer**: Securely transfer item custody between handlers with complete audit trails
- **Handler Approval**: Initial custodians can authorize trusted handlers to manage their inventory
- **Complete Movement History**: Every item maintains a full chronological log of all movements
- **Decentralized Trust**: All data is stored immutably on the Stacks blockchain

## Item Status Flow

```
STATUS-RECEIVED (0) → STATUS-IN-STOCK (1) → STATUS-ALLOCATED (2) → STATUS-SHIPPED (3)
```

## Core Functions

### Receive Item
```clarity
(receive-item (sku-number (string-ascii 100)) 
              (warehouse-location (string-ascii 100)) 
              (category (string-ascii 100)))
```
Creates a new inventory item entry and returns the unique item ID.

### Update Status
```clarity
(update-item-status (item-id uint) 
                    (new-status uint) 
                    (location (string-ascii 100)) 
                    (comment (string-ascii 256)))
```
Updates an item's supply chain status. Only the current custodian or approved handlers can perform this action.

### Transfer Custody
```clarity
(transfer-custody (item-id uint) 
                  (new-custodian principal) 
                  (location (string-ascii 100)) 
                  (comment (string-ascii 256)))
```
Transfers item custody to a new handler and automatically sets status to ALLOCATED for processing.

### Handler Management
```clarity
(approve-handler (handler principal))
(revoke-handler (handler principal))
```
Initial custodians can approve or revoke handler permissions for managing their inventory items.

## Read-Only Functions

- `get-inventory-item`: Retrieve complete item information
- `get-movement`: Fetch specific movement log details
- `get-movement-count`: Get total number of movements for an item
- `is-handler-approved`: Check if a handler is approved by an initial custodian

## Data Structure

### Inventory Item
- `sku-number`: Stock Keeping Unit identifier
- `initial-custodian`: Principal who received the item initially
- `current-custodian`: Principal currently responsible for the item
- `status`: Current supply chain status (0-3)
- `received-at`: Block height when item was received
- `updated-at`: Block height of last update
- `warehouse-location`: Current warehouse or facility location
- `category`: Item category or classification

### Movement Log
- `handler`: Principal who performed the movement
- `status`: Status at time of movement
- `location`: Physical location of the item
- `logged-at`: Block height when movement was recorded
- `comment`: Additional details or notes about the movement

## Use Cases

- **Warehouse Management**: Track inventory from receiving to shipping
- **Supply Chain Visibility**: Monitor item movements across multiple facilities
- **Distributor Networks**: Coordinate inventory transfers between distribution centers
- **Retail Operations**: Manage stock allocation and fulfillment
- **Manufacturing**: Track raw materials and finished goods
- **Quality Control**: Maintain audit trails for batch tracking and recalls

## Error Codes

- `u100`: Owner-only operation attempted by non-owner
- `u101`: Inventory item not found
- `u102`: Unauthorized access - user lacks permission
- `u103`: Item already exists
- `u104`: Invalid status code provided

## Security Features

- SKU verification for item authenticity
- Permission verification for all state-changing operations
- Approval system for multi-party supply chain coordination
- Immutable audit trail of all item movements
- Blockchain-secured inventory records

## Integration Examples

### For Warehouse Managers
1. Receive items into inventory system with SKU and location
2. Approve logistics handlers for item management
3. Track item status changes through supply chain
4. Transfer custody to distribution centers or retailers

### For Logistics Providers
1. Request handler approval from warehouse managers
2. Update item statuses as they move through facilities
3. Transfer custody to downstream partners
4. Maintain transparent movement records for clients

### For Retailers
1. Receive custody transfers from distributors
2. Allocate inventory to store locations
3. Update statuses for customer fulfillment
4. Verify item authenticity and movement history

### For Auditors & Compliance
1. Verify complete item movement history on blockchain
2. Track custody chain for regulatory compliance
3. Investigate discrepancies with immutable records
4. Generate audit reports from blockchain data

## Benefits

- **Transparency**: All parties can verify item movements and custody chain
- **Security**: Bitcoin-secured records prevent fraud and tampering
- **Efficiency**: Streamlined inventory management with automated record-keeping
- **Traceability**: Complete visibility from receiving to final delivery
- **Trust**: Decentralized system eliminates need for intermediary verification

## Use Cases by Industry

### E-Commerce
- Track inventory across multiple fulfillment centers
- Manage returns and reverse logistics
- Coordinate drop-shipping with third-party vendors

### Pharmaceuticals
- Ensure cold chain compliance
- Track batch numbers for recall management
- Verify authenticity to combat counterfeiting

### Electronics
- Track high-value items through distribution
- Manage serial numbers and warranties
- Prevent gray market diversion

### Food & Beverage
- Monitor expiration dates and freshness
- Track farm-to-table supply chain
- Ensure food safety compliance
