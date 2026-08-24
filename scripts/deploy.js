const { newKit } = require("@celo/contractkit");
const fs = require("fs");

async function main() {
  const kit = newKit("https://alfajores-forno.celo-testnet.org");
  
  kit.addAccount(process.env.PRIVATE_KEY);
  
  const artifact = JSON.parse(fs.readFileSync("./artifacts/contracts/EnergyMarket.sol/EnergyMarket.json"));
  const bytecode = artifact.bytecode;
  const abi = artifact.abi;
  
  const cUSDAddress = "0x874069Fa1Eb16D44d622F2e0Ca25eeA172369bD1";
  
  const contract = new kit.web3.eth.Contract(abi);
  
  const tx = await contract.deploy({
    data: bytecode,
    arguments: [cUSDAddress]
  }).send({
    from: kit.defaultAccount,
    gas: 4000000
  });
  
  console.log("EnergyMarket deployed to:", tx.options.address);
}

main().catch(console.error);
