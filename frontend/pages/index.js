import React from 'react';

export default function Home() {
  return (
    <div style={{ fontFamily: 'sans-serif', padding: '2rem', maxWidth: '800px', margin: '0 auto', color: '#2D3748' }}>
      <header style={{ textAlign: 'center', marginBottom: '3rem' }}>
        <h1 style={{ color: '#2F855A' }}>PlastiChain</h1>
        <p style={{ fontSize: '1.25rem', color: '#4A5568' }}>
          Decentralized Plastic Waste Tracking & Incentive Protocol on Celo
        </p>
      </header>

      <section style={{ marginBottom: '2rem' }}>
        <h2 style={{ borderBottom: '2px solid #E2E8F0', paddingBottom: '0.5rem' }}>The Problem</h2>
        <p>8 million tons of plastic waste enter our oceans annually. Informal waste collectors lack transparent, verifiable incentives to scale their impact.</p>
      </section>

      <section style={{ marginBottom: '2rem' }}>
        <h2 style={{ borderBottom: '2px solid #E2E8F0', paddingBottom: '0.5rem' }}>The Solution</h2>
        <p>PlastiChain uses Celo smart contracts to issue verifiable digital credits for every kilogram of plastic collected. Indexed by The Graph, corporate sponsors can transparently purchase offsets, directly funding the informal workers via mobile money.</p>
      </section>

      <section style={{ marginBottom: '2rem', background: '#F7FAFC', padding: '1.5rem', borderRadius: '8px' }}>
        <h2 style={{ color: '#2F855A' }}>Tech Stack & Bonuses</h2>
        <ul>
          <li><strong>Blockchain:</strong> Celo (Mobile-first, low fees)</li>
          <li><strong>Indexing:</strong> The Graph (Subgraphs for transparent querying)</li>
          <li><strong>Verification:</strong> Pepo App (Video cameos for proof-of-collection)</li>
        </ul>
      </section>

      <footer style={{ textAlign: 'center', marginTop: '3rem', color: '#A0AEC0' }}>
        <p>Submission for BSIC Plastics & Pollution Bounty | SDG #12</p>
      </footer>
    </div>
  );
}