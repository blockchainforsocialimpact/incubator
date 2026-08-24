// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/access/AccessControl.sol";
import "@openzeppelin/contracts/utils/Pausable.sol";

contract PlasticCredit is ERC20, AccessControl, Pausable {
    bytes32 public constant VALIDATOR_ROLE = keccak256("VALIDATOR_ROLE");
    
    uint256 public rewardRate = 10;

    event PlasticCollected(address indexed collector, uint256 amountKg, uint256 tokensMinted, uint256 timestamp);
    event CreditRedeemed(address indexed user, uint256 amount, uint256 timestamp);
    event RewardRateUpdated(uint256 newRate);

    constructor() ERC20("PlastiChain Credit", "PCC") {
        _grantRole(DEFAULT_ADMIN_ROLE, msg.sender);
        _grantRole(VALIDATOR_ROLE, msg.sender);
    }

    function setRewardRate(uint256 _newRate) external onlyRole(DEFAULT_ADMIN_ROLE) {
        rewardRate = _newRate;
        emit RewardRateUpdated(_newRate);
    }

    function rewardCollector(address collector, uint256 amountKg) external onlyRole(VALIDATOR_ROLE) whenNotPaused {
        require(collector != address(0), "Invalid collector address");
        require(amountKg > 0, "Amount must be greater than zero");
        
        uint256 tokensToMint = amountKg * rewardRate;
        _mint(collector, tokensToMint);
        
        emit PlasticCollected(collector, amountKg, tokensToMint, block.timestamp);
    }

    function redeemCredit(uint256 amount) external whenNotPaused {
        require(balanceOf(msg.sender) >= amount, "Insufficient balance");
        _burn(msg.sender, amount);
        emit CreditRedeemed(msg.sender, amount, block.timestamp);
    }

    function pause() external onlyRole(DEFAULT_ADMIN_ROLE) {
        _pause();
    }

    function unpause() external onlyRole(DEFAULT_ADMIN_ROLE) {
        _unpause();
    }
}