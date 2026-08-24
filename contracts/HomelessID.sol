// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/access/Ownable.sol";

contract HomelessID is Ownable {
    struct Citizen {
        bytes32 idHash;
        bool registered;
        uint256 servicePoints;
    }

    mapping(address => Citizen) public citizens;
    mapping(address => bool) public authorizedProviders;

    event CitizenRegistered(address indexed citizen, bytes32 idHash);
    event ServiceProvided(address indexed citizen, address indexed provider, uint256 points);

    modifier onlyAuthorized() {
        require(authorizedProviders[msg.sender] || msg.sender == owner(), "Not authorized");
        _;
    }

    function registerCitizen(address citizen, bytes32 idHash) external onlyAuthorized {
        require(!citizens[citizen].registered, "Already registered");
        citizens[citizen] = Citizen(idHash, true, 0);
        emit CitizenRegistered(citizen, idHash);
    }

    function addProvider(address provider) external onlyOwner {
        authorizedProviders[provider] = true;
    }

    function recordService(address citizen, uint256 points) external onlyAuthorized {
        require(citizens[citizen].registered, "Citizen not registered");
        citizens[citizen].servicePoints += points;
        emit ServiceProvided(citizen, msg.sender, points);
    }
}