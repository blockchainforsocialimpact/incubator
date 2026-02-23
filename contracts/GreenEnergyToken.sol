// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/Counters.sol";

/**
 * @title GreenEnergyToken
 * @dev ERC721 NFT representing Renewable Energy Certificates (RECs) on Celo
 * @notice Each token represents 1 MWh of clean energy
 * @custom:security-level high
 */
contract GreenEnergyToken is ERC721, Ownable {
    using Counters for Counters.Counter;

    /// @dev Energy certificate structure
    struct EnergyCertificate {
        uint256 id;                    // Unique certificate ID
        string energyType;             // Type: solar, wind, hydro, geothermal, biomass
        uint256 mintDate;              // Timestamp when minted
        address producer;              // Energy producer address
        uint256 carbonOffset;          // kg of CO2 offset
        bool verified;                 // Verification status
        string location;               // Geographic location
        string certificateData;        // Additional certificate data (IPFS hash, etc.)
    }

    // State variables
    Counters.Counter private _tokenIdCounter;
    mapping(uint256 => EnergyCertificate) public certificates;

    IERC20 public cUSD;  // Celo Dollar token

    // Events
    event CertificateMinted(
        uint256 indexed tokenId,
        address indexed producer,
        string energyType,
        uint256 carbonOffset,
        string location
    );

    event CertificateTraded(
        uint256 indexed tokenId,
        address indexed from,
        address indexed to,
        uint256 price
    );

    event CertificateVerified(
        uint256 indexed tokenId,
        bool verified
    );

    /**
     * @dev Constructor
     * @param _cUSD Address of the cUSD token on Celo
     */
    constructor(address _cUSD) ERC721("GreenEnergyToken", "GET") {
        require(_cUSD != address(0), "Invalid cUSD address");
        cUSD = IERC20(_cUSD);
    }

    /**
     * @dev Mint a new energy certificate (only owner)
     * @param producer Address of the energy producer
     * @param energyType Type of renewable energy (solar, wind, hydro, etc.)
     * @param carbonOffset kg of CO2 offset by this certificate
     * @param location Geographic location of energy production
     * @param certificateData Additional data (IPFS hash, etc.)
     */
    function mintCertificate(
        address producer,
        string memory energyType,
        uint256 carbonOffset,
        string memory location,
        string memory certificateData
    ) public onlyOwner returns (uint256) {
        require(producer != address(0), "Invalid producer address");
        require(bytes(energyType).length > 0, "Energy type required");
        require(carbonOffset > 0, "Carbon offset must be positive");

        _tokenIdCounter.increment();
        uint256 tokenId = _tokenIdCounter.current();

        _safeMint(producer, tokenId);

        certificates[tokenId] = EnergyCertificate({
            id: tokenId,
            energyType: energyType,
            mintDate: block.timestamp,
            producer: producer,
            carbonOffset: carbonOffset,
            verified: true,
            location: location,
            certificateData: certificateData
        });

        emit CertificateMinted(tokenId, producer, energyType, carbonOffset, location);

        return tokenId;
    }

    /**
     * @dev Trade certificate using cUSD
     * @param tokenId ID of the certificate to trade
     * @param seller Current owner of the certificate
     * @param buyer New owner of the certificate
     * @param price Price in cUSD (smallest unit)
     */
    function tradeCertificate(
        uint256 tokenId,
        address seller,
        address buyer,
        uint256 price
    ) public {
        require(ownerOf(tokenId) == seller, "Not the owner");
        require(_isApprovedOrOwner(msg.sender, tokenId), "Not approved");
        require(buyer != address(0), "Invalid buyer address");
        require(price > 0, "Price must be positive");

        // Transfer cUSD from buyer to seller
        require(
            cUSD.transferFrom(buyer, seller, price),
            "cUSD transfer failed"
        );

        // Transfer NFT from seller to buyer
        _transfer(seller, buyer, tokenId);

        emit CertificateTraded(tokenId, seller, buyer, price);
    }

    /**
     * @dev Get certificate details
     * @param tokenId ID of the certificate
     */
    function getCertificate(uint256 tokenId)
        public
        view
        returns (EnergyCertificate memory)
    {
        require(_exists(tokenId), "Certificate does not exist");
        return certificates[tokenId];
    }

    /**
     * @dev Get total carbon offset for an address
     * @param account Address to query
     */
    function getTotalCarbonOffset(address account)
        public
        view
        returns (uint256)
    {
        require(account != address(0), "Invalid address");

        uint256 totalOffset = 0;
        uint256 currentCount = _tokenIdCounter.current();

        for (uint256 i = 1; i <= currentCount; i++) {
            if (_exists(i) && ownerOf(i) == account) {
                totalOffset += certificates[i].carbonOffset;
            }
        }

        return totalOffset;
    }

    /**
     * @dev Get certificates by energy type
     * @param energyType Type of energy to filter
     */
    function getCertificatesByEnergyType(string memory energyType)
        public
        view
        returns (uint256[] memory)
    {
        uint256 currentCount = _tokenIdCounter.current();
        uint256[] memory result = new uint256[](currentCount);
        uint256 count = 0;

        for (uint256 i = 1; i <= currentCount; i++) {
            if (_exists(i) &&
                keccak256(bytes(certificates[i].energyType)) == keccak256(bytes(energyType))) {
                result[count] = i;
                count++;
            }
        }

        // Trim array
        uint256[] memory trimmed = new uint256[](count);
        for (uint256 i = 0; i < count; i++) {
            trimmed[i] = result[i];
        }

        return trimmed;
    }

    /**
     * @dev Get all certificates owned by an address
     * @param owner Address to query
     */
    function getCertificatesByOwner(address owner)
        public
        view
        returns (uint256[] memory)
    {
        require(owner != address(0), "Invalid address");

        uint256 currentCount = _tokenIdCounter.current();
        uint256[] memory result = new uint256[](currentCount);
        uint256 count = 0;

        for (uint256 i = 1; i <= currentCount; i++) {
            if (_exists(i) && ownerOf(i) == owner) {
                result[count] = i;
                count++;
            }
        }

        // Trim array
        uint256[] memory trimmed = new uint256[](count);
        for (uint256 i = 0; i < count; i++) {
            trimmed[i] = result[i];
        }

        return trimmed;
    }

    /**
     * @dev Get statistics
     */
    function getStatistics()
        public
        view
        returns (
            uint256 totalCertificates,
            uint256 totalCarbonOffset,
            uint256 totalOwners
        )
    {
        totalCertificates = _tokenIdCounter.current();

        // Calculate total carbon offset
        for (uint256 i = 1; i <= totalCertificates; i++) {
            if (_exists(i)) {
                totalCarbonOffset += certificates[i].carbonOffset;
            }
        }

        // Count unique owners (simplified)
        totalOwners = 0; // This would require a more complex implementation

        return (totalCertificates, totalCarbonOffset, totalOwners);
    }

    /**
     * @dev Verify certificate (only owner)
     * @param tokenId ID of the certificate
     * @param verified Verification status
     */
    function verifyCertificate(uint256 tokenId, bool verified)
        public
        onlyOwner
    {
        require(_exists(tokenId), "Certificate does not exist");
        certificates[tokenId].verified = verified;

        emit CertificateVerified(tokenId, verified);
    }

    /**
     * @dev Check if certificate exists
     */
    function _exists(uint256 tokenId) internal view returns (bool) {
        return _ownerOf(tokenId) != address(0);
    }

    /**
     * @dev Override required by Solidity
     */
    function _ownerOf(uint256 tokenId) internal view override returns (address) {
        return super.ownerOf(tokenId);
    }
}
