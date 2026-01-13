const { assert, expect } = require("chai");
const { ethers } = require("hardhat");
const helpers = require("@nomicfoundation/hardhat-network-helpers");
const {
  latestBlock,
} = require("@nomicfoundation/hardhat-network-helpers/dist/src/helpers/time");

const IERC20_SOURCE = "contracts/interfaces/IERC20.sol:IERC20";
const ONE_MONTH = 60 * 60 * 24 * 30 * 1;
const THREE_MONTH = 60 * 60 * 24 * 30 * 3;
const EIGHTEEN_MONTH = 60 * 60 * 24 * 30 * 18;
const SIXTY_MONTH = 60 * 60 * 24 * 30 * 60;
const oneAmount = ethers.BigNumber.from("1000000000000000000");
const nineteenAmount = ethers.BigNumber.from("19000000000000000000");
const eightteenAmount = ethers.BigNumber.from("18000000000000000000");

describe("IDO Test", async function () {
  before("IDO setting", async function () {
    [
      contractOwner,
      goon_seed,
      daniel_seed,
      oli_seed,
      kevin_seed,
      tony_private,
      frank_private,
      bruno_kols,
      marco_kols,
      blank_kols,
      joshep_kols,
      airdrop_user1,
      airdrop_user2,
      airdrop_user3,
      airdrop_user4,
      airdrop_user5,
      airdrop_user6,
      airdrop_user7,
      airdrop_user8,
      airdrop_user9,
    ] = await ethers.getSigners();

    TestToken = await ethers.getContractFactory("TEST");
    testToken = await TestToken.connect(contractOwner).deploy();
    await testToken.deployed();

    PlexusIDO = await ethers.getContractFactory("PlexusIDO");
    plexusIDO = await PlexusIDO.connect(contractOwner).deploy(
      testToken.address
    );
    await plexusIDO.deployed();

    now = await helpers.time.latest();

    //500,000,000 - ( Public amount + liquidity 40% ) => 500,000,000 - (17,500,000 + 6,000,000) = 476,500,000
    initAmount = ethers.utils.parseUnits("476500000", 18);

    await testToken
      .connect(contractOwner)
      .approve(plexusIDO.address, initAmount);

    console.log("TGE date at Jun 13 2023 02:14:05", now + 1000);
    await plexusIDO.init(initAmount, now + 1000);
    contractTokenBalance = await plexusIDO.callPlxBalance();

    await plexusIDO.connect(contractOwner).setLockupTimestamp();

    goonAmount = ethers.utils.parseUnits("400000", 18);
    danielAmount = ethers.utils.parseUnits("1600000", 18);
    oliAmount = ethers.utils.parseUnits("4000000", 18);
    kevinAmount = ethers.utils.parseUnits("4000000", 18);

    await plexusIDO.connect(contractOwner).setSeedInvest(
      [
        goon_seed.address,
        daniel_seed.address,
        oli_seed.address,
        kevin_seed.address,
      ],
      [goonAmount, danielAmount, oliAmount, kevinAmount] // => 400_000, 1_600_000, 4_000_000, 4_000_000 => total 10_000_000
    );
    console.log(
      "seedTotalClaimableAmount",
      await plexusIDO.seedTotalClaimableAmount()
    );

    tonyAmount = ethers.utils.parseUnits("3000000", 18);
    frankAmount = ethers.utils.parseUnits("7000000", 18);

    await plexusIDO.connect(contractOwner).setPrivateInvest(
      [tony_private.address, frank_private.address],
      [tonyAmount, frankAmount] // => 3_000_000, 7_000_000 => total 10_000_000
    );
    console.log(
      "privateTotalClaimableAmount",
      await plexusIDO.privateTotalClaimableAmount()
    );

    brunoAmount = ethers.utils.parseUnits("400000", 18);
    marcoAmount = ethers.utils.parseUnits("600000", 18);
    blankAmount = ethers.utils.parseUnits("1000000", 18);
    joshepAmount = ethers.utils.parseUnits("3000000", 18);

    await plexusIDO.connect(contractOwner).setKolsInvest(
      [
        bruno_kols.address,
        marco_kols.address,
        blank_kols.address,
        joshep_kols.address,
      ],
      [brunoAmount, marcoAmount, blankAmount, joshepAmount] // => 400_000, 600_000, 1_000_000 ,3_000_000 => total 5_000_000
    );

    console.log(
      "kolsTotalClaimableAmount",
      await plexusIDO.kolsTotalClaimableAmount()
    );

    console.log("goon_seed.address", goon_seed.address);
  });

  beforeEach(async function () {});

  it("[CLEAR] airTestRegist", async () => {
    await plexusIDO
      .connect(contractOwner)
      .airTestRegist(
        [
          goon_seed.address,
          daniel_seed.address,
          oli_seed.address,
          kevin_seed.address,
          tony_private.address,
          frank_private.address,
          bruno_kols.address,
          marco_kols.address,
          blank_kols.address,
          joshep_kols.address,
          airdrop_user1.address,
          airdrop_user2.address,
          airdrop_user3.address,
          airdrop_user4.address,
          airdrop_user5.address,
          airdrop_user6.address,
          airdrop_user7.address,
          airdrop_user8.address,
          airdrop_user9.address,
          "0x0000000000000000000000000000000000000001",
          "0x0000000000000000000000000000000000000002",
          "0x0000000000000000000000000000000000000003",
          "0x0000000000000000000000000000000000000004",
          "0x0000000000000000000000000000000000000005",
          "0x0000000000000000000000000000000000000006",
          "0x0000000000000000000000000000000000000007",
          "0x0000000000000000000000000000000000000008",
          "0x0000000000000000000000000000000000000009",
          "0x0000000000000000000000000000000000000010",
          "0x0000000000000000000000000000000000000011",
          "0x0000000000000000000000000000000000000012",
          "0x0000000000000000000000000000000000000013",
          "0x0000000000000000000000000000000000000014",
          "0x0000000000000000000000000000000000000015",
          "0x0000000000000000000000000000000000000016",
          "0x0000000000000000000000000000000000000017",
          "0x0000000000000000000000000000000000000018",
          "0x0000000000000000000000000000000000000019",
        ],
        [
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
        ]
      );
  });
  it("[CLEAR]] airTestTransfer ", async () => {
    await plexusIDO
      .connect(contractOwner)
      .airTestTransfer(
        [
          goon_seed.address,
          daniel_seed.address,
          oli_seed.address,
          kevin_seed.address,
          tony_private.address,
          frank_private.address,
          bruno_kols.address,
          marco_kols.address,
          blank_kols.address,
          joshep_kols.address,
          airdrop_user1.address,
          airdrop_user2.address,
          airdrop_user3.address,
          airdrop_user4.address,
          airdrop_user5.address,
          airdrop_user6.address,
          airdrop_user7.address,
          airdrop_user8.address,
          airdrop_user9.address,
          goon_seed.address,
          daniel_seed.address,
          oli_seed.address,
          kevin_seed.address,
          tony_private.address,
          frank_private.address,
          bruno_kols.address,
          marco_kols.address,
          blank_kols.address,
          joshep_kols.address,
          airdrop_user1.address,
          airdrop_user2.address,
          airdrop_user3.address,
          airdrop_user4.address,
          airdrop_user5.address,
          airdrop_user6.address,
          airdrop_user7.address,
          airdrop_user8.address,
          airdrop_user9.address,
        ],
        [
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
          oneAmount,
        ]
      );
  });
});
