const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("SmartCity", function () {
  let smartCity;
  let owner;
  let citizen1;
  let citizen2;

  beforeEach(async function () {
    [owner, citizen1, citizen2] = await ethers.getSigners();

    const SmartCity = await ethers.getContractFactory("SmartCity");
    const initialBudget = ethers.utils.parseEther("100");
    const maintenanceThreshold = 7 * 24 * 60 * 60;
    
    smartCity = await SmartCity.deploy(initialBudget, maintenanceThreshold);
    await smartCity.deployed();
  });

  describe("Citizen Registration", function () {
    it("Should register a citizen", async function () {
      await expect(
        smartCity.connect(citizen1).registerCitizen("John Doe", "john@example.com")
      )
        .to.emit(smartCity, "CitizenRegistered")
        .withArgs(citizen1.address, "John Doe");

      const citizen = await smartCity.citizens(citizen1.address);
      expect(citizen.name).to.equal("John Doe");
      expect(citizen.isRegistered).to.be.true;
    });

    it("Should fail to register twice", async function () {
      await smartCity.connect(citizen1).registerCitizen("John Doe", "john@example.com");
      
      await expect(
        smartCity.connect(citizen1).registerCitizen("John Doe", "john@example.com")
      ).to.be.revertedWith("Already registered");
    });
  });

  describe("Infrastructure Management", function () {
    beforeEach(async function () {
      await smartCity.connect(citizen1).registerCitizen("John Doe", "john@example.com");
    });

    it("Should add infrastructure", async function () {
      await expect(
        smartCity.connect(citizen1).addInfrastructure(
          "City Hall",
          "Downtown",
          "Government",
          1000,
          ethers.utils.parseEther("1")
        )
      )
        .to.emit(smartCity, "InfrastructureAdded")
        .withArgs(0, "City Hall", citizen1.address);

      const infrastructure = await smartCity.infrastructures(0);
      expect(infrastructure.name).to.equal("City Hall");
      expect(infrastructure.owner).to.equal(citizen1.address);
    });

    it("Should fail to add infrastructure without registration", async function () {
      await expect(
        smartCity.connect(citizen2).addInfrastructure(
          "City Hall",
          "Downtown",
          "Government",
          1000,
          ethers.utils.parseEther("1")
        )
      ).to.be.revertedWith("Must be registered citizen");
    });
  });

  describe("Service Requests", function () {
    beforeEach(async function () {
      await smartCity.connect(citizen1).registerCitizen("John Doe", "john@example.com");
    });

    it("Should create service request", async function () {
      await expect(
        smartCity.connect(citizen1).createServiceRequest(
          "Road Repair",
          "Fix potholes on Main Street",
          "Main Street",
          3
        )
      )
        .to.emit(smartCity, "ServiceRequestCreated")
        .withArgs(0, citizen1.address, "Road Repair");

      const request = await smartCity.serviceRequests(0);
      expect(request.requester).to.equal(citizen1.address);
      expect(request.serviceType).to.equal("Road Repair");
    });

    it("Should resolve service request", async function () {
      await smartCity.connect(citizen1).createServiceRequest(
        "Road Repair",
        "Fix potholes on Main Street",
        "Main Street",
        3
      );

      await expect(
        smartCity.connect(owner).resolveServiceRequest(0)
      )
        .to.emit(smartCity, "ServiceRequestResolved")
        .withArgs(0, owner.address);

      const request = await smartCity.serviceRequests(0);
      expect(request.isResolved).to.be.true;
    });
  });
});
