# 🖼️ Decentralized NFT Marketplace with Royalties & Auctions

## 📌 Overview

This project is a decentralized NFT Marketplace built on an Ethereum-based blockchain.  
It allows users to list ERC-721 NFTs for fixed-price sales or English auctions while supporting ERC-2981 royalties so creators automatically earn a percentage on secondary sales.

The application consists of:
- A Solidity smart contract for marketplace logic
- A Next.js frontend for user interaction
- A fully containerized Docker setup using Docker Compose

The project runs entirely locally using a Hardhat node.

---

## ✨ Features

- Fixed-price NFT listings
- English-style auctions with bidding
- Automatic royalty distribution (ERC-2981)
- Platform fee management by contract owner
- Secure fund transfers using ReentrancyGuard
- Wallet connection via MetaMask
- Fully containerized setup using Docker Compose

---

## 🛠 Tech Stack

### Blockchain & Smart Contracts
- Solidity ^0.8.9
- Hardhat
- OpenZeppelin Contracts
- ERC-721
- ERC-2981

### Frontend
- Next.js (App Router)
- TypeScript
- ethers.js
- MetaMask

### DevOps
- Docker
- Docker Compose

---

## 📁 Project Structure

nft-marketplace/
├── contracts/
│ ├── contracts/
│ │ ├── Marketplace.sol
│ │ └── MockNFT.sol
│ ├── scripts/
│ │ └── deploy.js
│ ├── test/
│ └── hardhat.config.js
│
├── frontend/
│ ├── src/
│ │ ├── app/
│ │ │ └── page.tsx
│ │ └── lib/
│ │ └── contract.ts
│ └── package.json
│
├── docker-compose.yml
├── README.md
└── .env.example


---

## 📜 Smart Contracts Explanation

### Marketplace.sol
Handles all marketplace logic:
- Listing NFTs for fixed price
- Buying NFTs
- Starting auctions
- Placing bids
- Finalizing auctions
- Cancelling listings
- Platform fee management
- Royalty distribution via ERC-2981

Security features:
- Uses `ReentrancyGuard` for ETH transfers
- Uses `Ownable` for admin-only functions
- Uses `safeTransferFrom` for NFT custody

### MockNFT.sol
A simple ERC-721 contract used for testing:
- Allows minting NFTs
- Implements ERC-2981 royalties (10%)
- Used to seed test NFTs during deployment

---

## 🖥 Frontend Explanation

The frontend is built using Next.js and connects to the blockchain using ethers.js.

Main functionality:
- Connect wallet (MetaMask)
- Fetch active listings from the marketplace contract
- Buy fixed-price NFTs
- Display NFT data from blockchain

The contract address and RPC URL are loaded from environment variables.

---

## 🐳 Docker & Local Setup

### Prerequisites
- Docker Desktop
- MetaMask browser extension

### Run the Project

From the project root:

```bash
docker compose up --build


This will:

Start a Hardhat node on port 8545

Deploy Marketplace and MockNFT contracts

Mint NFTs automatically

Create one fixed-price listing and one auction

Start the Next.js frontend on port 3000

Frontend URL:

http://localhost:3000

🧪 How to Use the Marketplace

Open http://localhost:3000

Connect MetaMask wallet

Import Hardhat test accounts into MetaMask

View seeded NFT listings

Buy a fixed-price NFT

Place bids on auctions

Finalize auction after time expires