const SunShare = artifacts.require("SunShare");

// Celo Alfajores Testnet cUSD Address
const CUSD_ADDRESS_ALFAJORES = "0x874069Fa1Eb16D45d460072064D61B8c1b511f4E";

module.exports = function (deployer) {
  deployer.deploy(SunShare, CUSD_ADDRESS_ALFAJORES);
};