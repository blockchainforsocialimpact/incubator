// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/token/ERC1155/ERC1155.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract CarbonCredit is ERC1155, Ownable {
    uint256 public constant CREDIT_TOKEN_ID = 0;
    
    struct Project {
        string name;
        string location;
        uint256 totalCredits;
        uint256 issuedCredits;
        bool isActive;
    }
    
    mapping(uint256 => Project) public projects;
    uint256 public projectCount;
    
    event ProjectCreated(uint256 indexed projectId, string name, string location, uint256 totalCredits);
    event CreditsIssued(uint256 indexed projectId, address indexed recipient, uint256 amount);
    event CreditsRetired(uint256 indexed projectId, address indexed retiree, uint256 amount);
    
    constructor() ERC1155("") {}
    
    function createProject(string memory _name, string memory _location, uint256 _totalCredits) external onlyOwner {
        projectCount++;
        projects[projectCount] = Project(_name, _location, _totalCredits, 0, true);
        emit ProjectCreated(projectCount, _name, _location, _totalCredits);
    }
    
    function issueCredits(uint256 _projectId, address _recipient, uint256 _amount) external onlyOwner {
        require(projects[_projectId].isActive, "Project not active");
        require(projects[_projectId].issuedCredits + _amount <= projects[_projectId].totalCredits, "Exceeds total credits");
        
        projects[_projectId].issuedCredits += _amount;
        _mint(_recipient, CREDIT_TOKEN_ID, _amount, "");
        
        emit CreditsIssued(_projectId, _recipient, _amount);
    }
    
    function retireCredits(uint256 _projectId, uint256 _amount) external {
        require(balanceOf(msg.sender, CREDIT_TOKEN_ID) >= _amount, "Insufficient credits");
        _burn(msg.sender, CREDIT_TOKEN_ID, _amount);
        emit CreditsRetired(_projectId, msg.sender, _amount);
    }
    
    function uri(uint256) public pure override returns (string memory) {
        return "https://api.carbonfootprint.dapp/token/{id}.json";
    }
}