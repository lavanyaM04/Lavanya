const hre = require("hardhat");

async function main() {
  console.log("Deploying SmartCity contract...");

  const SmartCity = await hre.ethers.getContractFactory("SmartCity");
  
  // Deploy with initial budget and maintenance threshold
  const initialBudget = hre.ethers.utils.parseEther("100"); // 100 ETH
  const maintenanceThreshold = 7 * 24 * 60 * 60; // 7 days in seconds
  
  const smartCity = await SmartCity.deploy(
    initialBudget,
    maintenanceThreshold
  );

  await smartCity.deployed();

  console.log("SmartCity deployed to:", smartCity.address);
  console.log("Initial Budget:", hre.ethers.utils.formatEther(initialBudget), "ETH");
  console.log("Maintenance Threshold:", maintenanceThreshold, "seconds");
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });
