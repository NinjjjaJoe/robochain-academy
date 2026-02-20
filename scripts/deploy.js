const hre = require("hardhat");

async function main() {
  console.log("🤖 Deploying Robo-Chain Academy contracts...\n");

  // Deploy CompetencyCertificate
  console.log("📜 Deploying CompetencyCertificate...");
  const CompetencyCertificate = await hre.ethers.getContractFactory("CompetencyCertificate");
  const certificate = await CompetencyCertificate.deploy();
  await certificate.waitForDeployment();
  const certificateAddress = await certificate.getAddress();
  console.log("✅ CompetencyCertificate:", certificateAddress);

  // Deploy ModuleMarketplace
  console.log("\n📦 Deploying ModuleMarketplace...");
  const ModuleMarketplace = await hre.ethers.getContractFactory("ModuleMarketplace");
  const marketplace = await ModuleMarketplace.deploy();
  await marketplace.waitForDeployment();
  const marketplaceAddress = await marketplace.getAddress();
  console.log("✅ ModuleMarketplace:", marketplaceAddress);

  // Deploy BootcampBundles
  console.log("\n🎒 Deploying BootcampBundles...");
  const BootcampBundles = await hre.ethers.getContractFactory("BootcampBundles");
  const bundles = await BootcampBundles.deploy();
  await bundles.waitForDeployment();
  const bundlesAddress = await bundles.getAddress();
  console.log("✅ BootcampBundles:", bundlesAddress);

  // Deploy InstructorRegistry
  console.log("\n👨‍🏫 Deploying InstructorRegistry...");
  const InstructorRegistry = await hre.ethers.getContractFactory("InstructorRegistry");
  const instructors = await InstructorRegistry.deploy();
  await instructors.waitForDeployment();
  const instructorsAddress = await instructors.getAddress();
  console.log("✅ InstructorRegistry:", instructorsAddress);

  console.log("\n🎉 Deployment complete!\n");
  console.log("📝 Contract Addresses:");
  console.log("  CompetencyCertificate:", certificateAddress);
  console.log("  ModuleMarketplace:", marketplaceAddress);
  console.log("  BootcampBundles:", bundlesAddress);
  console.log("  InstructorRegistry:", instructorsAddress);

  // Save deployment
  const fs = require("fs");
  const deployment = {
    certificate: certificateAddress,
    marketplace: marketplaceAddress,
    bundles: bundlesAddress,
    instructors: instructorsAddress,
    network: hre.network.name,
    timestamp: new Date().toISOString()
  };

  fs.writeFileSync("./deployment.json", JSON.stringify(deployment, null, 2));
  console.log("\n✅ Saved to deployment.json");
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
