const hre = require("hardhat");

async function main() {
  console.log("🚀 Starting deployment to Celo...\n");

  // Get deployer account
  const [deployer] = await hre.ethers.getSigners();
  console.log("📝 Deploying contracts with account:", deployer.address);

  // Get balance
  const balance = await deployer.getBalance();
  console.log("💰 Account balance:", hre.ethers.utils.formatEther(balance), "CELO\n");

  // Get cUSD address on the target network
  let cUSDAddress;

  if (hre.network.name === "alfajores") {
    // Celo Alfajores Testnet
    cUSDAddress = "0x874069Fa1Eb16D44d622F2e0Ca25eeAa369978c7";
    console.log("🌐 Network: Celo Alfajores Testnet");
  } else if (hre.network.name === "celo") {
    // Celo Mainnet
    cUSDAddress = "0x765DE816845861e75A25fCA122bb6898B8E1284a2";
    console.log("🌐 Network: Celo Mainnet");
  } else {
    console.log("⚠️  Unknown network, using local deployment");
    cUSDAddress = deployer.address; // For local testing
  }

  console.log("💵 cUSD Address:", cUSDAddress, "\n");

  // Deploy GreenEnergyToken
  console.log("⏳ Deploying GreenEnergyToken...");
  const GreenEnergyToken = await hre.ethers.getContractFactory("GreenEnergyToken");
  const token = await GreenEnergyToken.deploy(cUSDAddress);

  await token.deployed();

  console.log("✅ GreenEnergyToken deployed to:", token.address, "\n");

  // Wait for a few block confirmations
  if (hre.network.name !== "hardhat" && hre.network.name !== "localhost") {
    console.log("⏳ Waiting for block confirmations...");
    await token.deployTransaction.wait(5);
    console.log("✅ Deployment confirmed!\n");
  }

  // Log deployment summary
  console.log("=".repeat(60));
  console.log("📊 Deployment Summary");
  console.log("=".repeat(60));
  console.log("Network:", hre.network.name);
  console.log("Contract Address:", token.address);
  console.log("cUSD Address:", cUSDAddress);
  console.log("Deployer Address:", deployer.address);
  console.log("=".repeat(60));
  console.log("\n✨ Deployment completed successfully!\n");

  // Verify contract on Etherscan (if mainnet)
  if (hre.network.name === "celo") {
    console.log("📝 To verify on Celo Explorer, run:");
    console.log(`npx hardhat verify --network celo ${token.address} "${cUSDAddress}"\n`);
  }

  return token.address;
}

// Execute deployment
main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error("❌ Deployment failed:", error);
    process.exit(1);
  });
