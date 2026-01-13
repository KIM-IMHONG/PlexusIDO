const hre = require("hardhat");

//Dev Test : 0x0Bb989a2593E7513B44ae408F1e3191E0183b20a

async function main() {
  const Lock = await hre.ethers.getContractFactory("NewPlexusIDO_202311");
  const lock = await Lock.deploy(
    "0xFB853ACEa0E76f73F8274B521FE1611C888670Cc",
    "0xD7AdD43b778a344a0a833Edc884033b9918F494e",
    "0x54562474cB502E46f6f1caC9890DD57b0c4ca437",
    "0xCeB025942C52124E4b2bc5A0dfe578515aC016E6"
  );

  await lock.deployed();

  console.log(`deployed to ${lock.address}`);
}

// We recommend this pattern to be able to use async/await everywhere
// and properly handle errors.
main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
