# Carbon Footprint Tracker dApp

## Overview
A decentralized application built on Celo and indexed by The Graph to track, issue, and retire carbon credits transparently. This solution addresses SDG #13 (Climate Action) by providing an immutable ledger for carbon offset projects.

## Problem Area & Use Case
Target User: Corporate sustainability officers and eco-conscious consumers.
Problem: The voluntary carbon market suffers from a lack of transparency, double-counting of credits, and high verification costs.
Solution: A blockchain-based registry where carbon credits are tokenized (ERC-1155) upon project verification.

## Why Blockchain?
1. Immutability: Once a credit is retired, it cannot be double-spent.
2. Transparency: Anyone can audit the supply and retirement of credits via The Graph subgraph.
3. Disintermediation: Reduces the need for expensive centralized brokers.

## Architecture
- Smart Contracts (Celo): CarbonCredit.sol manages project creation, credit issuance, and retirement.
- Indexing (The Graph): schema.graphql defines entities for Projects and Transactions.

## Impact Metrics
- Environmental: Tons of CO2e retired.
- Adoption: Number of active projects and unique wallets retiring credits.