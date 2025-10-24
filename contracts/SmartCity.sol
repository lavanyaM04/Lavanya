// SPDX-License-Identifier: MIT
pragma solidity ^0.8.17;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/security/ReentrancyGuard.sol";

contract SmartCity is Ownable, ReentrancyGuard {
    struct Infrastructure {
        uint256 id;
        string name;
        string location;
        string infrastructureType;
        address owner;
        uint256 capacity;
        uint256 currentUsage;
        bool isActive;
        uint256 maintenanceCost;
        uint256 lastMaintenance;
        uint256 creationTime;
    }

    struct Citizen {
        address citizenAddress;
        string name;
        string email;
        uint256 citizenId;
        bool isRegistered;
        uint256 registrationTime;
        uint256 reputation;
    }

    struct ServiceRequest {
        uint256 id;
        address requester;
        string serviceType;
        string description;
        string location;
        uint256 priority;
        bool isResolved;
        uint256 requestTime;
        uint256 resolutionTime;
        address assignedTo;
    }

    mapping(uint256 => Infrastructure) public infrastructures;
    mapping(address => Citizen) public citizens;
    mapping(uint256 => ServiceRequest) public serviceRequests;
    mapping(string => uint256[]) public infrastructureByType;
    
    uint256 public totalInfrastructures;
    uint256 public totalCitizens;
    uint256 public totalServiceRequests;
    uint256 public cityBudget;
    uint256 public maintenanceThreshold;
    
    address[] public citizenList;
    uint256[] public infrastructureList;
    uint256[] public activeRequests;
    
    event InfrastructureAdded(uint256 indexed id, string name, address owner);
    event InfrastructureUpdated(uint256 indexed id, uint256 newCapacity);
    event CitizenRegistered(address indexed citizen, string name);
    event ServiceRequestCreated(uint256 indexed id, address requester, string serviceType);
    event ServiceRequestResolved(uint256 indexed id, address resolver);
    event MaintenancePerformed(uint256 indexed infrastructureId, uint256 cost);
    event BudgetAllocated(uint256 amount, string purpose);

    constructor(uint256 _initialBudget, uint256 _maintenanceThreshold) {
        cityBudget = _initialBudget;
        maintenanceThreshold = _maintenanceThreshold;
    }

    function registerCitizen(
        string memory _name,
        string memory _email
    ) external {
        require(!citizens[msg.sender].isRegistered, "Already registered");
        require(bytes(_name).length > 0, "Name required");

        citizens[msg.sender] = Citizen({
            citizenAddress: msg.sender,
            name: _name,
            email: _email,
            citizenId: totalCitizens,
            isRegistered: true,
            registrationTime: block.timestamp,
            reputation: 100
        });

        citizenList.push(msg.sender);
        totalCitizens++;
        
        emit CitizenRegistered(msg.sender, _name);
    }

    function addInfrastructure(
        string memory _name,
        string memory _location,
        string memory _infrastructureType,
        uint256 _capacity,
        uint256 _maintenanceCost
    ) external {
        require(citizens[msg.sender].isRegistered, "Must be registered citizen");
        require(_capacity > 0, "Invalid capacity");
        require(_maintenanceCost > 0, "Invalid maintenance cost");

        uint256 id = totalInfrastructures;
        infrastructures[id] = Infrastructure({
            id: id,
            name: _name,
            location: _location,
            infrastructureType: _infrastructureType,
            owner: msg.sender,
            capacity: _capacity,
            currentUsage: 0,
            isActive: true,
            maintenanceCost: _maintenanceCost,
            lastMaintenance: block.timestamp,
            creationTime: block.timestamp
        });

        infrastructureByType[_infrastructureType].push(id);
        infrastructureList.push(id);
        totalInfrastructures++;

        emit InfrastructureAdded(id, _name, msg.sender);
    }

    function createServiceRequest(
        string memory _serviceType,
        string memory _description,
        string memory _location,
        uint256 _priority
    ) external {
        require(citizens[msg.sender].isRegistered, "Must be registered citizen");
        require(_priority >= 1 && _priority <= 5, "Priority must be 1-5");

        uint256 id = totalServiceRequests;
        serviceRequests[id] = ServiceRequest({
            id: id,
            requester: msg.sender,
            serviceType: _serviceType,
            description: _description,
            location: _location,
            priority: _priority,
            isResolved: false,
            requestTime: block.timestamp,
            resolutionTime: 0,
            assignedTo: address(0)
        });

        activeRequests.push(id);
        totalServiceRequests++;

        emit ServiceRequestCreated(id, msg.sender, _serviceType);
    }

    function resolveServiceRequest(uint256 _requestId) external {
        require(_requestId < totalServiceRequests, "Invalid request ID");
        require(!serviceRequests[_requestId].isResolved, "Already resolved");
        require(
            msg.sender == owner() || 
            citizens[msg.sender].isRegistered,
            "Not authorized"
        );

        serviceRequests[_requestId].isResolved = true;
        serviceRequests[_requestId].resolutionTime = block.timestamp;
        serviceRequests[_requestId].assignedTo = msg.sender;

        // Remove from active requests
        removeFromActiveRequests(_requestId);

        emit ServiceRequestResolved(_requestId, msg.sender);
    }

    function performMaintenance(uint256 _infrastructureId) external payable {
        require(_infrastructureId < totalInfrastructures, "Invalid infrastructure ID");
        require(infrastructures[_infrastructureId].isActive, "Infrastructure not active");
        require(
            msg.sender == infrastructures[_infrastructureId].owner ||
            msg.sender == owner(),
            "Not authorized"
        );

        Infrastructure storage infra = infrastructures[_infrastructureId];
        require(msg.value >= infra.maintenanceCost, "Insufficient maintenance payment");

        infra.lastMaintenance = block.timestamp;
        infra.currentUsage = 0; // Reset usage after maintenance

        emit MaintenancePerformed(_infrastructureId, msg.value);
    }

    function updateInfrastructureCapacity(
        uint256 _infrastructureId,
        uint256 _newCapacity
    ) external {
        require(_infrastructureId < totalInfrastructures, "Invalid infrastructure ID");
        require(
            msg.sender == infrastructures[_infrastructureId].owner ||
            msg.sender == owner(),
            "Not authorized"
        );
        require(_newCapacity > 0, "Invalid capacity");

        infrastructures[_infrastructureId].capacity = _newCapacity;
        emit InfrastructureUpdated(_infrastructureId, _newCapacity);
    }

    function useInfrastructure(uint256 _infrastructureId, uint256 _usage) external {
        require(_infrastructureId < totalInfrastructures, "Invalid infrastructure ID");
        require(infrastructures[_infrastructureId].isActive, "Infrastructure not active");
        require(citizens[msg.sender].isRegistered, "Must be registered citizen");

        Infrastructure storage infra = infrastructures[_infrastructureId];
        require(infra.currentUsage + _usage <= infra.capacity, "Exceeds capacity");

        infra.currentUsage += _usage;
    }

    function allocateBudget(uint256 _amount, string memory _purpose) external onlyOwner {
        require(_amount <= cityBudget, "Insufficient budget");
        require(_amount > 0, "Invalid amount");

        cityBudget -= _amount;
        emit BudgetAllocated(_amount, _purpose);
    }

    function updateCitizenReputation(address _citizen, uint256 _newReputation) external onlyOwner {
        require(citizens[_citizen].isRegistered, "Citizen not registered");
        require(_newReputation <= 1000, "Invalid reputation value");

        citizens[_citizen].reputation = _newReputation;
    }

    function getInfrastructureByType(string memory _type) external view returns (uint256[] memory) {
        return infrastructureByType[_type];
    }

    function getActiveRequests() external view returns (uint256[] memory) {
        return activeRequests;
    }

    function getCitizenCount() external view returns (uint256) {
        return totalCitizens;
    }

    function getInfrastructureCount() external view returns (uint256) {
        return totalInfrastructures;
    }

    function getServiceRequestCount() external view returns (uint256) {
        return totalServiceRequests;
    }

    function getCityBudget() external view returns (uint256) {
        return cityBudget;
    }

    function addToBudget() external payable onlyOwner {
        cityBudget += msg.value;
    }

    function removeFromActiveRequests(uint256 _requestId) internal {
        for (uint256 i = 0; i < activeRequests.length; i++) {
            if (activeRequests[i] == _requestId) {
                activeRequests[i] = activeRequests[activeRequests.length - 1];
                activeRequests.pop();
                break;
            }
        }
    }
}