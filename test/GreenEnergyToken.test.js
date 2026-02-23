const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("GreenEnergyToken", function () {
  let greenEnergyToken;
  let owner;
  let addr1;
  let addr2;
  let cUSD;

  beforeEach(async function () {
    [owner, addr1, addr2] = await ethers.getSigners();

    // Deploy mock cUSD for testing
    const MockERC20 = await ethers.getContractFactory("MockERC20");
    cUSD = await MockERC20.deploy("Celo Dollar", "cUSD", 1000000);
    await cUSD.deployed();

    // Deploy GreenEnergyToken
    const GreenEnergyToken = await ethers.getContractFactory("GreenEnergyToken");
    greenEnergyToken = await GreenEnergyToken.deploy(cUSD.address);
    await greenEnergyToken.deployed();
  });

  describe("Deployment", function () {
    it("Should set the correct name and symbol", async function () {
      expect(await greenEnergyToken.name()).to.equal("GreenEnergyToken");
      expect(await greenEnergyToken.symbol()).to.equal("GET");
    });

    it("Should set the correct cUSD address", async function () {
      expect(await greenEnergyToken.cUSD()).to.equal(cUSD.address);
    });

    it("Should set the owner correctly", async function () {
      expect(await greenEnergyToken.owner()).to.equal(owner.address);
    });
  });

  describe("Minting", function () {
    it("Should mint a new certificate", async function () {
      await greenEnergyToken.mintCertificate(
        addr1.address,
        "solar",
        1000, // 1000 kg CO2 offset
        "California, USA",
        "ipfs://QmTest123"
      );

      const tokenId = 1;
      expect(await greenEnergyToken.ownerOf(tokenId)).to.equal(addr1.address);
    });

    it("Should set certificate data correctly", async function () {
      await greenEnergyToken.mintCertificate(
        addr1.address,
        "wind",
        2000,
        "Texas, USA",
        "ipfs://QmTest456"
      );

      const cert = await greenEnergyToken.getCertificate(1);
      expect(cert.energyType).to.equal("wind");
      expect(cert.carbonOffset).to.equal(2000);
      expect(cert.location).to.equal("Texas, USA");
      expect(cert.verified).to.equal(true);
    });

    it("Should fail if non-owner tries to mint", async function () {
      await expect(
        greenEnergyToken.connect(addr1).mintCertificate(
          addr2.address,
          "solar",
          1000,
          "Location",
          "Data"
        )
      ).to.be.revertedWith("Ownable: caller is not the owner");
    });

    it("Should increment token ID counter", async function () {
      await greenEnergyToken.mintCertificate(addr1.address, "solar", 1000, "L1", "D1");
      await greenEnergyToken.mintCertificate(addr2.address, "wind", 2000, "L2", "D2");

      expect(await greenEnergyToken.ownerOf(1)).to.equal(addr1.address);
      expect(await greenEnergyToken.ownerOf(2)).to.equal(addr2.address);
    });
  });

  describe("Trading", function () {
    beforeEach(async function () {
      // Mint certificate to addr1
      await greenEnergyToken.mintCertificate(
        addr1.address,
        "solar",
        1000,
        "California",
        "ipfs://QmTest"
      );

      // Mint cUSD to addr2 for trading
      await cUSD.transfer(addr2.address, 10000);
    });

    it("Should trade certificate using cUSD", async function () {
      const tokenId = 1;
      const price = 500; // 500 cUSD

      // Approve the trade
      await greenEnergyToken.connect(addr1).approve(owner.address, tokenId);

      // Approve cUSD transfer
      await cUSD.connect(addr2).approve(greenEnergyToken.address, price);

      // Execute trade
      await greenEnergyToken.tradeCertificate(tokenId, addr1.address, addr2.address, price);

      // Check new owner
      expect(await greenEnergyToken.ownerOf(tokenId)).to.equal(addr2.address);

      // Check cUSD transfer
      expect(await cUSD.balanceOf(addr2.address)).to.equal(10000 - price);
      expect(await cUSD.balanceOf(addr1.address)).to.equal(price);
    });

    it("Should fail if buyer has insufficient cUSD", async function () {
      const tokenId = 1;
      const price = 1000000; // More than addr2 has

      await greenEnergyToken.connect(addr1).approve(owner.address, tokenId);
      await cUSD.connect(addr2).approve(greenEnergyToken.address, price);

      await expect(
        greenEnergyToken.tradeCertificate(tokenId, addr1.address, addr2.address, price)
      ).to.be.revertedWith("cUSD transfer failed");
    });

    it("Should emit CertificateTraded event", async function () {
      const tokenId = 1;
      const price = 500;

      await greenEnergyToken.connect(addr1).approve(owner.address, tokenId);
      await cUSD.connect(addr2).approve(greenEnergyToken.address, price);

      await expect(
        greenEnergyToken.tradeCertificate(tokenId, addr1.address, addr2.address, price)
      )
        .to.emit(greenEnergyToken, "CertificateTraded")
        .withArgs(tokenId, addr1.address, addr2.address, price);
    });
  });

  describe("Carbon Offset Tracking", function () {
    beforeEach(async function () {
      await greenEnergyToken.mintCertificate(addr1.address, "solar", 1000, "L1", "D1");
      await greenEnergyToken.mintCertificate(addr1.address, "wind", 2000, "L2", "D2");
      await greenEnergyToken.mintCertificate(addr2.address, "hydro", 1500, "L3", "D3");
    });

    it("Should calculate total carbon offset for an address", async function () {
      const offset1 = await greenEnergyToken.getTotalCarbonOffset(addr1.address);
      const offset2 = await greenEnergyToken.getTotalCarbonOffset(addr2.address);

      expect(offset1.toNumber()).to.equal(3000); // 1000 + 2000
      expect(offset2.toNumber()).to.equal(1500);
    });

    it("Should return statistics", async function () {
      const stats = await greenEnergyToken.getStatistics();

      expect(stats.totalCertificates.toNumber()).to.equal(3);
      expect(stats.totalCarbonOffset.toNumber()).to.equal(4500); // 1000 + 2000 + 1500
    });
  });

  describe("Query Functions", function () {
    beforeEach(async function () {
      await greenEnergyToken.mintCertificate(addr1.address, "solar", 1000, "L1", "D1");
      await greenEnergyToken.mintCertificate(addr1.address, "wind", 2000, "L2", "D2");
      await greenEnergyToken.mintCertificate(addr1.address, "solar", 500, "L3", "D3");
    });

    it("Should get certificates by owner", async function () {
      const certIds = await greenEnergyToken.getCertificatesByOwner(addr1.address);

      expect(certIds.length).to.equal(3);
      expect(certIds[0].toNumber()).to.equal(1);
      expect(certIds[1].toNumber()).to.equal(2);
      expect(certIds[2].toNumber()).to.equal(3);
    });

    it("Should get certificates by energy type", async function () {
      const solarCerts = await greenEnergyToken.getCertificatesByEnergyType("solar");

      expect(solarCerts.length).to.equal(2);
      expect(solarCerts[0].toNumber()).to.equal(1);
      expect(solarCerts[1].toNumber()).to.equal(3);
    });
  });

  describe("Verification", function () {
    it("Should allow owner to verify certificate", async function () {
      await greenEnergyToken.mintCertificate(addr1.address, "solar", 1000, "L", "D");

      await greenEnergyToken.verifyCertificate(1, false);

      const cert = await greenEnergyToken.getCertificate(1);
      expect(cert.verified).to.equal(false);
    });

    it("Should emit CertificateVerified event", async function () {
      await greenEnergyToken.mintCertificate(addr1.address, "solar", 1000, "L", "D");

      await expect(greenEnergyToken.verifyCertificate(1, false))
        .to.emit(greenEnergyToken, "CertificateVerified")
        .withArgs(1, false);
    });

    it("Should fail if non-owner tries to verify", async function () {
      await greenEnergyToken.mintCertificate(addr1.address, "solar", 1000, "L", "D");

      await expect(
        greenEnergyToken.connect(addr1).verifyCertificate(1, false)
      ).to.be.revertedWith("Ownable: caller is not the owner");
    });
  });
});
