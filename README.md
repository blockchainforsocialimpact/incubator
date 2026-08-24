# PlastiChain: Decentralized Plastic Waste Tracking & Incentive Protocol

## 1. Problem Area, User, and Use Case
**Problem:** 8 million tons of plastic waste enter oceans annually. Informal waste pickers in developing nations lack transparent, verifiable incentives and market access to scale their efforts.
**User:** Informal waste pickers, local recycling facilities, and eco-conscious consumers.
**Use Case:** A waste picker collects 50kg of PET plastic. A verified local aggregator weighs and scans the batch, logging it on-chain via a mobile dApp. The waste picker instantly receives PlastiChain Credits (PCC), which can be redeemed for mobile money, groceries, or sold to brands needing verified plastic offset credits.

## 2. Unique Insights & Research
- Secondary research shows informal sectors handle up to 80% of municipal solid waste in emerging economies but remain invisible to corporate ESG reporting.
- Centralized systems suffer from double-counting and lack of transparent audit trails for plastic offsets.

## 3. Why Blockchain Adds Significant Value
- **Immutability & Double-Spend Prevention:** Ensures 1kg of collected plastic cannot be claimed twice by different corporate buyers.
- **Transparent Incentives:** Smart contracts execute instant, trustless micro-payments to unbanked waste pickers.
- **The Graph Integration:** Enables dApps to query complex aggregation data (e.g., total plastic collected by region) without relying on centralized, opaque databases.
- **Celo Mobile-First:** Celo's phone-number mapping allows unbanked collectors to receive tokens using just a smartphone.
- **Pepo App Integration:** Video cameos of waste pickers verifying their collections, creating a transparent, human-centric audit trail for corporate sponsors.

## 4. Business Model & Viability
- **B2B Plastic Credits:** Corporations purchase PCC tokens to offset their plastic footprint. A 5% protocol fee is charged on corporate purchases to sustain operations.
- **Data Monetization:** Anonymized, aggregated supply-chain data sold to NGOs and municipalities for urban planning.

## 5. Impact Metrics
- **Environmental:** Kg of plastic diverted from oceans/waterways.
- **Economic:** Total USD equivalent distributed to informal waste workers.
- **Adoption:** Number of active verified aggregators and corporate off-takers.

## 6. High-Level Architecture
- **Smart Contracts (Celo):** Core ERC20 logic, role-based minting, and redemption.
- **Indexing (The Graph):** Subgraphs index `PlasticCollected` and `CreditRedeemed` events for fast frontend querying.
- **Frontend (React/Next.js):** Mobile-optimized web app for aggregators to log collections and for collectors to view balances.