# Austin Decentralized ID & Service Network (ADISN)

## 1. Problem Area & User
**Problem:** The homeless population in Austin struggles with fragmented service access, lost physical IDs, and lack of coordinated care tracking among NGOs and city services.
**User:** Unhoused individuals in Austin, TX, and the social workers/NGOs serving them.

## 2. Unique Insights
Secondary research shows that 30% of unhoused individuals lose their physical IDs, blocking access to housing programs and healthcare. A decentralized, self-sovereign identity (SSI) anchored on Celo allows users to prove their identity and service history without relying on physical documents or centralized databases that are prone to silos.

## 3. Blockchain Value over Centralized Alternatives
- **Privacy & Security:** Zero-knowledge proofs or hashed IDs protect sensitive data.
- **Interoperability:** NGOs, shelters, and the City of Austin can read/write to a single source of truth without building expensive, centralized API integrations.
- **Incentives:** Celo's low fees and mobile-first approach allow micro-incentives (service points) for individuals engaging with health and housing programs.

## 4. High-Level Architecture
- **Smart Contracts (Celo):** Manages identity hashes, authorized NGO providers, and service point tracking.
- **The Graph:** Indexes ServiceProvided and CitizenRegistered events to provide a fast, queryable API for the frontend dashboard used by social workers.
- **Frontend (React Native):** Mobile-first app for citizens to view their QR code ID, and a web dashboard for NGOs.

## 5. Impact Metrics
- **Adoption Rate:** Number of NGOs onboarded in Austin (Target: 15 in 6 months).
- **Service Coverage:** Number of unhoused individuals registered (Target: 1,000 in Year 1).
- **Efficiency:** Reduction in duplicate intake forms (Target: 40% reduction).

## 6. Business Model & Viability
Initial funding via municipal grants (City of Austin Innovation Fund) and NGO consortium fees. The system is open-source, allowing other cities to fork and deploy their own instances, creating a sustainable ecosystem.

## 7. Roadmap
- **Month 1-2:** Pilot with 2 Austin NGOs. Validate intake flow.
- **Month 3-4:** Integrate ZK-proofs for ID verification. Launch The Graph subgraph.
- **Month 5-6:** Expand to 5 more NGOs and present impact report to Austin City Council.