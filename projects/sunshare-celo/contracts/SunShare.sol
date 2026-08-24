// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@celo/contracts/common/IERC20.sol";

contract SunShare {
    address public cUSDTokenAddress;
    address public owner;

    struct EnergyListing {
        address producer;
        uint256 amountKwh;
        uint256 pricePerKwh; // in cUSD (scaled by 10^18)
        bool isActive;
    }

    uint256 public nextListingId;
    mapping(uint256 => EnergyListing) public listings;

    event EnergyListed(uint256 indexed listingId, address indexed producer, uint256 amountKwh, uint256 pricePerKwh);
    event EnergyPurchased(uint256 indexed listingId, address indexed consumer, uint256 amountKwh, uint256 totalPrice);

    constructor(address _cUSDTokenAddress) {
        cUSDTokenAddress = _cUSDTokenAddress;
        owner = msg.sender;
    }

    function listEnergy(uint256 _amountKwh, uint256 _pricePerKwh) external {
        require(_amountKwh > 0, "Amount must be greater than 0");
        require(_pricePerKwh > 0, "Price must be greater than 0");

        listings[nextListingId] = EnergyListing({
            producer: msg.sender,
            amountKwh: _amountKwh,
            pricePerKwh: _pricePerKwh,
            isActive: true
        });

        emit EnergyListed(nextListingId, msg.sender, _amountKwh, _pricePerKwh);
        nextListingId++;
    }

    function purchaseEnergy(uint256 _listingId, uint256 _amountToBuy) external {
        EnergyListing storage listing = listings[_listingId];
        
        require(listing.isActive, "Listing is not active");
        require(listing.amountKwh >= _amountToBuy, "Not enough energy available");
        require(_amountToBuy > 0, "Must buy at least 1 kWh");

        uint256 totalCost = listing.pricePerKwh * _amountToBuy;

        IERC20 cUSD = IERC20(cUSDTokenAddress);
        require(cUSD.transferFrom(msg.sender, listing.producer, totalCost), "Payment failed");

        listing.amountKwh -= _amountToBuy;
        if (listing.amountKwh == 0) {
            listing.isActive = false;
        }

        emit EnergyPurchased(_listingId, msg.sender, _amountToBuy, totalCost);
    }
}