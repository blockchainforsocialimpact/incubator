// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract PlasticRecycling is ERC20, Ownable {
    event PlasticRecycled(address indexed user, uint256 kgPlastic, uint256 rewardAmount);

    constructor() ERC20("PlasticReward", "PRWD") Ownable(msg.sender) {}

    function reportRecycling(address user, uint256 kgPlastic) external onlyOwner {
        require(user != address(0), "Invalid user address");
        require(kgPlastic > 0, "Amount must be greater than zero");
        
        uint256 reward = kgPlastic * 10 * 10**18;
        _mint(user, reward);
        emit PlasticRecycled(user, kgPlastic, reward);
    }
}