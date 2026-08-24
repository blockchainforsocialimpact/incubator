// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract EnergyMarket {
    IERC20 public cUSD;
    
    struct Listing {
        address seller;
        uint256 energyKwh;
        uint256 pricePerKwh;
        bool active;
    }

    uint256 public nextListingId;
    mapping(uint256 => Listing) public listings;

    event EnergyListed(uint256 indexed listingId, address seller, uint256 energyKwh, uint256 pricePerKwh);
    event EnergyPurchased(uint256 indexed listingId, address buyer, uint256 energyKwh, uint256 totalPrice);

    constructor(address _cUSD) {
        cUSD = IERC20(_cUSD);
    }

    function listEnergy(uint256 _energyKwh, uint256 _pricePerKwh) external {
        require(_energyKwh > 0, "Energy must be > 0");
        require(_pricePerKwh > 0, "Price must be > 0");
        
        listings[nextListingId] = Listing(msg.sender, _energyKwh, _pricePerKwh, true);
        emit EnergyListed(nextListingId, msg.sender, _energyKwh, _pricePerKwh);
        nextListingId++;
    }

    function buyEnergy(uint256 _listingId, uint256 _amountKwh) external {
        Listing storage listing = listings[_listingId];
        require(listing.active, "Listing not active");
        require(_amountKwh <= listing.energyKwh, "Not enough energy");
        
        uint256 totalCost = _amountKwh * listing.pricePerKwh;
        require(cUSD.transferFrom(msg.sender, listing.seller, totalCost), "Payment failed");
        
        listing.energyKwh -= _amountKwh;
        if (listing.energyKwh == 0) {
            listing.active = false;
        }
        
        emit EnergyPurchased(_listingId, msg.sender, _amountKwh, totalCost);
    }
}
