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

    PlexusMonthIdo = await ethers.getContractFactory("PLXAirdropMonth");
    plxusMonth = await PlexusMonthIdo.connect(contractOwner).deploy(
      testToken.address
    );
    now = await helpers.time.latest();

    //500,000,000 - ( Public amount + liquidity 40% ) => 500,000,000 - (17,500,000 + 6,000,000) = 476,500,000
    initAmount = ethers.utils.parseUnits("476500000", 18);

    await testToken
      .connect(contractOwner)
      .approve(plexusIDO.address, initAmount);

    console.log("TGE date at Jun 13 2023 02:14:05", now + 1000);
    await plexusIDO.init(initAmount, now + 1000);
    await testToken.transfer(plexusIDO.address, initAmount);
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
    // console.log(
    //   "seedTotalClaimableAmount",
    //   await plexusIDO.seedTotalClaimableAmount()
    // );

    tonyAmount = ethers.utils.parseUnits("3000000", 18);
    frankAmount = ethers.utils.parseUnits("7000000", 18);

    await plexusIDO.connect(contractOwner).setPrivateInvest(
      [tony_private.address, frank_private.address],
      [tonyAmount, frankAmount] // => 3_000_000, 7_000_000 => total 10_000_000
    );
    // console.log(
    //   "privateTotalClaimableAmount",
    //   await plexusIDO.privateTotalClaimableAmount()
    // );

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

    // console.log(
    //   "kolsTotalClaimableAmount",
    //   await plexusIDO.kolsTotalClaimableAmount()
    // );

    await plexusIDO.connect(contractOwner).setAirdropAmountMapping(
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
      ],
      // total airdrop supply 15_000_000;
      /**
       brunoAmount = ethers.utils.parseUnits("400_000", 18);
      marcoAmount = ethers.utils.parseUnits("600_000", 18);
      blankAmount = ethers.utils.parseUnits("1_000_000", 18);
      joshepAmount = ethers.utils.parseUnits("3_000_000", 18);
       */
      [
        ethers.utils.parseUnits("1000000", 18),
        ethers.utils.parseUnits("1000000", 18),
        ethers.utils.parseUnits("1000000", 18),
        ethers.utils.parseUnits("1000000", 18),
        ethers.utils.parseUnits("1000000", 18),
        ethers.utils.parseUnits("1000000", 18),
        ethers.utils.parseUnits("1000000", 18),
        ethers.utils.parseUnits("2000000", 18),
        ethers.utils.parseUnits("400000", 18),
        ethers.utils.parseUnits("600000", 18),
        ethers.utils.parseUnits("500000", 18),
        ethers.utils.parseUnits("500000", 18),
        ethers.utils.parseUnits("800000", 18),
        ethers.utils.parseUnits("200000", 18),
        ethers.utils.parseUnits("600000", 18),
        ethers.utils.parseUnits("600000", 18),
        ethers.utils.parseUnits("600000", 18),
        ethers.utils.parseUnits("600000", 18),
        ethers.utils.parseUnits("600000", 18),
      ]
    );
  });

  beforeEach(async function () {});

  it("[REVERT] before TGE day claim ", async () => {
    // console.log("TGE Timestamp", await plexusIDO.TGETimestamp());
    // console.log("NOW timestamp;", await helpers.time.latest());
    await expect(plexusIDO.connect(goon_seed).seedClaimPlx()).to.be.reverted;
    await expect(plexusIDO.connect(kevin_seed).seedClaimPlx()).to.be.reverted;
    await expect(plexusIDO.connect(tony_private).privateClaimPlx()).to.be
      .reverted;
    await expect(plexusIDO.connect(bruno_kols).kolsClaimPlx()).to.be.reverted;

    await expect(plexusIDO.connect(goon_seed).airdropUserClaimPlx()).to.be
      .reverted;
  });
  it("[CLEAR] TGE  claim => contractOwner airdropUserClaimPlx at TGE timestamp", async () => {
    // await plexusIDO.connect(contractOwner).liquidityClaimPlx();
    await helpers.time.increase(988);
    await plexusIDO.connect(goon_seed).airdropUserClaimPlx();

    expect(await plexusIDO.airdropTotalClaimable()).to.equal(
      ethers.BigNumber.from("15000000000000000000000000")
    );

    expect(await plexusIDO.airdropTotalClaimed()).to.equal(
      ethers.BigNumber.from("25000010448816872427983")
    );
  });
  it("[CLEAR] TGE claim => contractOwner ecosystemClaimPlx  reward", async () => {
    await plexusIDO.connect(contractOwner).ecosystemClaimPlx();
    expect(await plexusIDO.ecosystemTotalClaimed()).to.equal(
      ethers.BigNumber.from("1071673525377229080")
    );
  });
  it("[CLEAR] TGE claim => contractOwner marketingClaimPlx  reward", async () => {
    await plexusIDO.connect(contractOwner).marketingClaimPlx();
    expect(await plexusIDO.marketingTotalClaimed()).to.equal(
      ethers.BigNumber.from("1386477623456790123")
    );
  });
  it("[CLEAR] TGE claim => contractOwner contributorClaimPlx 3block reward", async () => {
    await plexusIDO.connect(contractOwner).contributorClaimPlx();
    expect(await plexusIDO.contributorTotalClaimed()).to.equal(
      ethers.BigNumber.from("5272633744855967076")
    );
  });
  it("[REVERT] TGE claim => contractOwner advisorClaimPlx,teamClaimPlx NOT YET claim time  ", async () => {
    await expect(plexusIDO.connect(contractOwner).advisorClaimPlx()).to.be
      .reverted;
    await expect(plexusIDO.connect(contractOwner).teamClaimPlx()).to.be
      .reverted;
  });
  it("[CLEAR] TGE claim => bruno_kols  TGE claim ", async () => {
    await plexusIDO.connect(bruno_kols).kolsClaimPlx();
    const claimAmount = ethers.BigNumber.from("60000000000000000000000");
    bruno_total_kols_claimed = (
      await plexusIDO.checkKolsStruct(bruno_kols.address)
    ).kolsUserTotalClaimed;
    expect(bruno_total_kols_claimed).to.equal(claimAmount);
  });
  it("[REVERT] TGE claim => bruno_kols  TGE double claim reverted", async () => {
    await expect(plexusIDO.connect(bruno_kols).kolsClaimPlx()).to.be.reverted;
  });
  it("[CLEAR] TGE claim =>  goon_seed TGE claim", async () => {
    await plexusIDO.connect(goon_seed).seedClaimPlx();
    const claimAmount = ethers.BigNumber.from("10000000000000000000000");

    goon_total_seed_claimed = (
      await plexusIDO.checkSeedStruct(goon_seed.address)
    ).seedUserTotalClaimed;
    expect(goon_total_seed_claimed).to.equal(claimAmount);
  });
  it("[CLEAR] TGE claim => private investor ", async () => {
    await plexusIDO.connect(tony_private).privateClaimPlx();
  });
  // ==== AFTER 3 MONTH ====
  it("[CLEAR] After 3month  6block claim => contractOwner liquidity 30% claim ", async () => {
    await helpers.time.increase(THREE_MONTH);
    console.log(
      "After 3month at Sep 11 2023 02:14:05",
      now + 1000 + THREE_MONTH
    );
    // console.log(await helpers.time.latest());

    await plexusIDO.connect(contractOwner).liquidityClaimPlx();
    const expectAmount = ethers.BigNumber.from("4500000000000000000000000");
    expect(await plexusIDO.liquidityTotalClaimed()).to.equal(expectAmount);
  });
  it("[REVERT] After 3month  7block claim => contractOwner liquidity double claim reverted ", async () => {
    await expect(plexusIDO.connect(contractOwner).liquidityClaimPlx()).to.be
      .reverted;
  });
  it("[CLEAR] After 3month claim => burno, blank, marco kols kolsClaimPlx claim ", async () => {
    // console.log("bruno_kols", await testToken.balanceOf(bruno_kols.address));
    // console.log("blank_kols", await testToken.balanceOf(blank_kols.address));
    // console.log("marco_kols", await testToken.balanceOf(marco_kols.address));
    await plexusIDO.connect(bruno_kols).kolsClaimPlx();
    await plexusIDO.connect(marco_kols).kolsClaimPlx(); // tge + perblockrewards => 90_000.196759259259259248
    await plexusIDO.connect(blank_kols).kolsClaimPlx(); // tge + perblockrewards => 150_000.300604423868312751
    // console.log("bruno_kols", await testToken.balanceOf(bruno_kols.address));
    // console.log("blank_kols", await testToken.balanceOf(blank_kols.address));
    // console.log("marco_kols", await testToken.balanceOf(marco_kols.address));
  });
  it("[CLEAR] After 3month claim => goon_seed,oli_seed seedClaimPlx claim ", async () => {
    // await plexusIDO.connect(contractOwner).pauseOnOff();
    await plexusIDO.connect(goon_seed).seedClaimPlx();
    await plexusIDO.connect(oli_seed).seedClaimPlx();
  });

  // ==== AFTER 6 MONTH ====
  it("[FINISH-1] After 6month claim => contractOwner liquidity remain 30% ", async () => {
    await helpers.time.increase(THREE_MONTH);
    console.log(
      "After 6month at Dec 10 2023 02:14:05",
      now + 1000 + THREE_MONTH + THREE_MONTH
    );

    await plexusIDO.connect(contractOwner).liquidityClaimPlx();
    const expectAmount = ethers.BigNumber.from("9000000000000000000000000");
    expect(await plexusIDO.liquidityTotalClaimed()).to.equal(expectAmount);
  });
  it("[REVERT] After 6month claim => contractOwner liquidity double claim reverted ", async () => {
    await expect(plexusIDO.connect(contractOwner).liquidityClaimPlx()).to.be
      .reverted;
  });

  // ==== AFTER 7 MONTH ====
  it("[CLEAR] After 7month claim => advisor claim", async () => {
    await helpers.time.increase(ONE_MONTH);
    console.log(
      "After 7month at Jan 09 2024 02:14:05",
      now + 1000 + ONE_MONTH * 7
    );
    await plexusIDO.connect(contractOwner).advisorClaimPlx();

    expect(await plexusIDO.advisorTotalClaimed()).to.equal(
      ethers.BigNumber.from("4286694101508916320")
    );
  });
  it("[REVERT] After 7month claim => team NOT YET claimable time ", async () => {
    await expect(plexusIDO.connect(contractOwner).teamClaimPlx()).to.be
      .reverted;
  });
  it("[CLEAR] After 7month claim => seed investor ", async () => {
    await plexusIDO.connect(goon_seed).seedClaimPlx();
    await plexusIDO.connect(daniel_seed).seedClaimPlx();
    await plexusIDO.connect(oli_seed).seedClaimPlx();
    await plexusIDO.connect(oli_seed).seedClaimPlx();

    // await plexusIDO.connect(kevin_seed).seedClaimPlx();
  });
  it("[CLEAR] After 7month claim => private investor ", async () => {
    await plexusIDO.connect(tony_private).privateClaimPlx();
    await plexusIDO.connect(tony_private).privateClaimPlx();

    // await plexusIDO.connect(frank_private).privateClaimPlx();
  });
  it("[CLEAR] After 7month claim => kols investor ", async () => {
    await plexusIDO.connect(bruno_kols).kolsClaimPlx();
    await plexusIDO.connect(marco_kols).kolsClaimPlx();
    await plexusIDO.connect(blank_kols).kolsClaimPlx();
    await plexusIDO.connect(blank_kols).kolsClaimPlx();

    // await plexusIDO.connect(joshep_kols).kolsClaimPlx();
  });
  it("[CLEAR] After 7month claim => airdropUserClaimPlx ", async () => {
    await plexusIDO.connect(airdrop_user1).airdropUserClaimPlx();
    await plexusIDO.connect(airdrop_user9).airdropUserClaimPlx();
    expect(await plexusIDO.airdropTotalClaimed()).to.equal(
      ethers.BigNumber.from("261042051183127555813765")
    );
  });
  it("[CLEAR] After 7month claim => ecosystem ", async () => {
    await plexusIDO.connect(contractOwner).ecosystemClaimPlx();
  });
  it("[CLEAR] After 7month claim => marketing ", async () => {
    await plexusIDO.connect(contractOwner).marketingClaimPlx();
  });
  it("[CLEAR] After 7month claim => contributor ", async () => {
    await plexusIDO.connect(contractOwner).contributorClaimPlx();
  });

  // ==== AFTER 10 MONTH ====
  it("[CLEAR] After 10month claim => teamClaimPlx() claimable time", async () => {
    await helpers.time.increase(THREE_MONTH);
    console.log(
      "After 10month at Apr 08 2024 02:14:05",
      now + 1000 + ONE_MONTH * 10
    );
    await plexusIDO.connect(contractOwner).teamClaimPlx();
  });
  it("[CLEAR] After 10month claim => seed investor ", async () => {
    await plexusIDO.connect(goon_seed).seedClaimPlx();
    await plexusIDO.connect(daniel_seed).seedClaimPlx();
    await plexusIDO.connect(oli_seed).seedClaimPlx();
    await plexusIDO.connect(oli_seed).seedClaimPlx();

    // await plexusIDO.connect(kevin_seed).seedClaimPlx();
  });
  it("[CLEAR] After 10month claim => private investor ", async () => {
    await plexusIDO.connect(tony_private).privateClaimPlx();
    await plexusIDO.connect(tony_private).privateClaimPlx();

    // await plexusIDO.connect(frank_private).privateClaimPlx();
  });
  it("[CLEAR] After 10month claim => kols investor ", async () => {
    await plexusIDO.connect(bruno_kols).kolsClaimPlx();
    await plexusIDO.connect(marco_kols).kolsClaimPlx();
    await plexusIDO.connect(blank_kols).kolsClaimPlx();
    await plexusIDO.connect(blank_kols).kolsClaimPlx();

    // await plexusIDO.connect(joshep_kols).kolsClaimPlx();
  });
  it("[REVERT] After 10month claim => liquidity claim finished, liquidityTotalClaimed is 9_000_000", async () => {
    await expect(plexusIDO.connect(contractOwner).liquidityClaimPlx()).to
      .reverted;
    const expectedValue = ethers.BigNumber.from("9000000000000000000000000");
    expect(await plexusIDO.liquidityTotalClaimed()).to.equal(expectedValue);
  });
  it("[CLEAR] After 10month claim => airdrop claim ", async () => {
    await plexusIDO.connect(airdrop_user2).airdropUserClaimPlx();
    await plexusIDO.connect(airdrop_user7).airdropUserClaimPlx();
    await plexusIDO.connect(blank_kols).airdropUserClaimPlx();
    await plexusIDO.connect(tony_private).airdropUserClaimPlx();

    expect(await plexusIDO.airdropTotalClaimed()).to.equal(
      ethers.BigNumber.from("1000626710471321952364783")
    );
  });
  it("[CLEAR] After 10month claim => ecosystem ", async () => {
    await plexusIDO.connect(contractOwner).ecosystemClaimPlx();
  });
  it("[CLEAR] After 10month claim => marketing ", async () => {
    await plexusIDO.connect(contractOwner).marketingClaimPlx();
  });
  it("[CLEAR] After 10month claim => contributor ", async () => {
    await plexusIDO.connect(contractOwner).contributorClaimPlx();
  });

  // ==== AFTER 15 MONTH ( lockup 3month + 12 month vesting ) ====
  it("[FINISH-2] AFTER 15month claim => kols claim finished, kols users total claim sum is 5_000_000", async () => {
    await helpers.time.increase(ONE_MONTH * 2 + ONE_MONTH * 3);
    console.log(
      "After 15month at Sep 05 2024 02:14:05",
      now + 1000 + ONE_MONTH * 15
    );
    await plexusIDO.connect(bruno_kols).kolsClaimPlx();
    await plexusIDO.connect(marco_kols).kolsClaimPlx();
    await plexusIDO.connect(blank_kols).kolsClaimPlx();
    await plexusIDO.connect(joshep_kols).kolsClaimPlx();

    bruno_total_kols_claimed = (
      await plexusIDO.checkKolsStruct(bruno_kols.address)
    ).kolsUserTotalClaimed;
    marco_total_kols_claimed = (
      await plexusIDO.checkKolsStruct(marco_kols.address)
    ).kolsUserTotalClaimed;
    blank_total_kols_claimed = (
      await plexusIDO.checkKolsStruct(blank_kols.address)
    ).kolsUserTotalClaimed;
    joshep_total_kols_claimed = (
      await plexusIDO.checkKolsStruct(joshep_kols.address)
    ).kolsUserTotalClaimed;

    kolsUserTotalClaimed = ethers.BigNumber.from(bruno_total_kols_claimed)
      .add(marco_total_kols_claimed)
      .add(blank_total_kols_claimed)
      .add(joshep_total_kols_claimed);
    const KolsClaimedAmount = ethers.BigNumber.from(
      "5000000000000000000000000"
    );
    expect(kolsUserTotalClaimed).to.equal(KolsClaimedAmount);
  });
  it("[CLEAR] AFTER 15month claim => seed investor claim", async () => {
    await plexusIDO.connect(goon_seed).seedClaimPlx();
    await plexusIDO.connect(daniel_seed).seedClaimPlx();
    await plexusIDO.connect(oli_seed).seedClaimPlx();
    await plexusIDO.connect(oli_seed).seedClaimPlx();

    // await plexusIDO.connect(kevin_seed).seedClaimPlx();
  });
  it("[CLAER] AFTER 15month claim => private investor claim ", async () => {
    await plexusIDO.connect(tony_private).privateClaimPlx();
    await plexusIDO.connect(tony_private).privateClaimPlx();

    // await plexusIDO.connect(frank_private).privateClaimPlx();
  });

  // ==== AFTER 21 MONTH =====
  it("[FINISH-3] AFTER 21month claim => seed claim finished, seed users total claim sum is 10_000_000", async () => {
    await helpers.time.increase(THREE_MONTH * 2);
    console.log(
      "After 21month at Mar 04 2025 02:14:05",
      now + 1000 + ONE_MONTH * 21
    );

    await plexusIDO.connect(goon_seed).seedClaimPlx();
    await plexusIDO.connect(daniel_seed).seedClaimPlx();
    await plexusIDO.connect(oli_seed).seedClaimPlx();
    await plexusIDO.connect(kevin_seed).seedClaimPlx();

    goon_seed_total_claimed = (
      await plexusIDO.checkSeedStruct(goon_seed.address)
    ).seedUserTotalClaimed;
    daniel_seed_total_claimed = (
      await plexusIDO.checkSeedStruct(daniel_seed.address)
    ).seedUserTotalClaimed;
    oli_seed_total_claimed = (await plexusIDO.checkSeedStruct(oli_seed.address))
      .seedUserTotalClaimed;
    kevin_seed_total_claimed = (
      await plexusIDO.checkSeedStruct(kevin_seed.address)
    ).seedUserTotalClaimed;

    seedUserTotalClaimed = ethers.BigNumber.from(goon_seed_total_claimed)
      .add(daniel_seed_total_claimed)
      .add(oli_seed_total_claimed)
      .add(kevin_seed_total_claimed);
    const KolsClaimedAmount = ethers.BigNumber.from(
      "10000000000000000000000000"
    );
    expect(seedUserTotalClaimed).to.equal(KolsClaimedAmount);
  });
  it("[FINISH-4] AFTER 21month cliam => private claim finished, private users total claim sum is 10_000_000", async () => {
    //tony_private.address, frank_private.address
    await plexusIDO.connect(tony_private).privateClaimPlx();
    // await plexusIDO.connect(tony_private).privateClaimPlx();

    await plexusIDO.connect(frank_private).privateClaimPlx();

    tony_private_total_claimed = (
      await plexusIDO.checkPrivateStruct(tony_private.address)
    ).privateUserTotalClaimed;
    frank_private_total_claimed = (
      await plexusIDO.checkPrivateStruct(frank_private.address)
    ).privateUserTotalClaimed;

    privateUserTotalClaimed = ethers.BigNumber.from(
      tony_private_total_claimed
    ).add(frank_private_total_claimed);

    const PrivateClaimedAmount = ethers.BigNumber.from(
      "10000000000000000000000000"
    );
    expect(privateUserTotalClaimed).to.equal(PrivateClaimedAmount);
  });
  it("[CLEAR] ATFER 21month claim => team claim", async () => {
    await plexusIDO.connect(contractOwner).teamClaimPlx();
  });
  it("[CLEAR] ATFER 21month claim => ecosystem claim", async () => {
    await plexusIDO.connect(contractOwner).ecosystemClaimPlx();
  });
  it("[CLEAR] ATFER 21month claim => marketing claim", async () => {
    await plexusIDO.connect(contractOwner).marketingClaimPlx();
  });
  it("[CLEAR] ATFER 21month claim => advisor claim", async () => {
    await plexusIDO.connect(contractOwner).advisorClaimPlx();
  });
  it("[CLEAR] ATFER 21month claim => team claim", async () => {
    await plexusIDO.connect(contractOwner).teamClaimPlx();
  });

  // ==== AFTER 25 MONTH =====
  it("[FINISH-5] AFTER 25month claim => advisor claim finished, total advisor claim sum is 10_000_000", async () => {
    await helpers.time.increase(ONE_MONTH * 4);
    console.log(
      "After 25month at Jul 02 2025 02:14:05",
      now + 1000 + ONE_MONTH * 25
    );
    await plexusIDO.connect(contractOwner).advisorClaimPlx();

    const expectAmount = ethers.BigNumber.from("10000000000000000000000000");
    const ClaimedAmount = await plexusIDO.advisorTotalClaimed();
    expect(expectAmount).to.equal(ClaimedAmount);
  });
  it("[CLEAR] ATFER 25month claim => team claim", async () => {
    await plexusIDO.connect(contractOwner).teamClaimPlx();
  });
  it("[CLEAR] ATFER 25month claim => ecosystem claim", async () => {
    await plexusIDO.connect(contractOwner).ecosystemClaimPlx();
  });
  it("[CLEAR] ATFER 25month claim => marketing claim", async () => {
    await plexusIDO.connect(contractOwner).marketingClaimPlx();
  });
  it("[CLEAR] ATFER 25month claim => team claim", async () => {
    await plexusIDO.connect(contractOwner).teamClaimPlx();
  });
  it("[CLEAR] After 25month claim => airdrop claim ", async () => {
    await plexusIDO.connect(airdrop_user3).airdropUserClaimPlx();
    await plexusIDO.connect(airdrop_user2).airdropUserClaimPlx();
    await plexusIDO.connect(airdrop_user6).airdropUserClaimPlx();
    await plexusIDO.connect(daniel_seed).airdropUserClaimPlx();
    await plexusIDO.connect(kevin_seed).airdropUserClaimPlx();
    await plexusIDO.connect(goon_seed).airdropUserClaimPlx();

    expect(await plexusIDO.airdropTotalClaimed()).to.equal(
      ethers.BigNumber.from("4440839385288065562991662")
    );
  });

  // ==== AFTER 36 MONTH ====
  it("[FINISH-6] AFTER 36month claim => airdrop claim finished, total airdrop claim sum is 15_000_000", async () => {
    await helpers.time.increase(ONE_MONTH * 11);
    console.log(
      "After 36month at May 28 2026 02:14:05",
      now + 1000 + ONE_MONTH * 36
    );
    //remainClaimableAmount 975000.000000000000000000

    await plexusIDO.connect(goon_seed).airdropUserClaimPlx();
    await plexusIDO.connect(daniel_seed).airdropUserClaimPlx();
    await plexusIDO.connect(oli_seed).airdropUserClaimPlx();
    await plexusIDO.connect(kevin_seed).airdropUserClaimPlx();
    await plexusIDO.connect(tony_private).airdropUserClaimPlx();
    await plexusIDO.connect(frank_private).airdropUserClaimPlx();
    await plexusIDO.connect(bruno_kols).airdropUserClaimPlx();
    await plexusIDO.connect(frank_private).airdropUserClaimPlx();
    await plexusIDO.connect(marco_kols).airdropUserClaimPlx();
    await plexusIDO.connect(blank_kols).airdropUserClaimPlx();
    await plexusIDO.connect(joshep_kols).airdropUserClaimPlx();

    await plexusIDO.connect(airdrop_user1).airdropUserClaimPlx();
    await plexusIDO.connect(airdrop_user2).airdropUserClaimPlx();
    await plexusIDO.connect(airdrop_user3).airdropUserClaimPlx();
    await plexusIDO.connect(airdrop_user4).airdropUserClaimPlx();
    await plexusIDO.connect(airdrop_user5).airdropUserClaimPlx();
    await plexusIDO.connect(airdrop_user6).airdropUserClaimPlx();
    await plexusIDO.connect(airdrop_user7).airdropUserClaimPlx();
    await plexusIDO.connect(airdrop_user8).airdropUserClaimPlx();
    await plexusIDO.connect(airdrop_user9).airdropUserClaimPlx();

    expect(await plexusIDO.airdropTotalClaimed()).to.equal(
      ethers.BigNumber.from("15000000000000000000000000")
    );
  });
  it("[FINISH-7] AFTER 36month claim => ecosystem claim finished, total ecosystem claim sum is 50_000_000", async () => {
    await plexusIDO.connect(contractOwner).ecosystemClaimPlx();
    const claimedAmount = await plexusIDO.ecosystemTotalClaimed();
    const expectAmount = ethers.BigNumber.from("50000000000000000000000000");
    expect(expectAmount).to.equal(claimedAmount);
  });
  it("[FINISH-8] AFTER 36month claim => team claim finished, total airdrop claim sum is 105_000_000", async () => {
    await plexusIDO.connect(contractOwner).teamClaimPlx();
    const claimedAmount = await plexusIDO.teamTotalClaimed();
    const expectAmount = ethers.BigNumber.from("105000000000000000000000000");
    expect(expectAmount).to.equal(claimedAmount);
  });
  it("[CLEAR] AFTER 36month claim => contributor claim ", async () => {
    await plexusIDO.connect(contractOwner).contributorClaimPlx();
  });

  // ==== AFTER 48 MONTH =====
  it("[FINISH-9] AFTER 48month claim => marketing claim finished, total marketing claim sum is 57_500_000", async () => {
    await helpers.time.increase(ONE_MONTH * 12);
    console.log(
      "After 48month at May 23 2027 02:14:05",
      now + 1000 + ONE_MONTH * 48
    );
    await plexusIDO.connect(contractOwner).marketingClaimPlx();
    const ClaimedAmount = await plexusIDO.marketingTotalClaimed();
    const expectAmount = ethers.BigNumber.from("57500000000000000000000000");
    expect(expectAmount).to.equal(ClaimedAmount);
  });
  it("[CLEAR] AFTER 48month claim => contributor claim ", async () => {
    await plexusIDO.connect(contractOwner).contributorClaimPlx();
  });

  // ==== AFTER 60 MONTH =====
  it("[FINISH-10] AFTER 60month  claim => contributor claim finished, total contributor claim sum is 175_000_000 + seed, private, kols remain amount", async () => {
    await helpers.time.increase(ONE_MONTH * 12);
    console.log(
      "After 60month at May 17 2028 02:14:05",
      now + 1000 + ONE_MONTH * 60
    );
    await plexusIDO.connect(contractOwner).contributorClaimPlx();
    const ClaimedAmount = await plexusIDO.contributorTotalClaimed();
    const expectAmount = ethers.BigNumber.from("205000000000000000000000000");
    expect(expectAmount).to.equal(ClaimedAmount);
  });
  it("[CLEAR] contract remain tokens == 0", async () => {
    airdroptotalclaimend = await plexusIDO.airdropTotalClaimed();
    aitdropWholeAmount = await plexusIDO.AIRDROP_TOTAL_SUPPLY();
    endmount = ethers.BigNumber.from("1000000000000000000")
      .mul(aitdropWholeAmount)
      .sub(airdroptotalclaimend);

    const contractBalance = await testToken.balanceOf(plexusIDO.address);

    expect(endmount).to.equal(contractBalance);
  });

  it("[CLEAR] function claimed ALL SUM == 476_500_000", async () => {
    team = await plexusIDO.teamTotalClaimed();
    advisor = await plexusIDO.advisorTotalClaimed();
    contributor = await plexusIDO.contributorTotalClaimed();
    marketing = await plexusIDO.marketingTotalClaimed();
    eco = await plexusIDO.ecosystemTotalClaimed();
    airdrop = await plexusIDO.airdropTotalClaimed();
    liquidity = await plexusIDO.liquidityTotalClaimed();

    const goon_seed_amount = (
      await plexusIDO.checkSeedStruct(goon_seed.address)
    ).seedUserTotalClaimed;
    const oli_seed_amount = (await plexusIDO.checkSeedStruct(oli_seed.address))
      .seedUserTotalClaimed;
    const kevin_seed_amount = (
      await plexusIDO.checkSeedStruct(kevin_seed.address)
    ).seedUserTotalClaimed;
    const daniel_seed_amount = (
      await plexusIDO.checkSeedStruct(daniel_seed.address)
    ).seedUserTotalClaimed;

    const tony_private_amount = (
      await plexusIDO.checkPrivateStruct(tony_private.address)
    ).privateUserTotalClaimed;
    const frank_private_amount = (
      await plexusIDO.checkPrivateStruct(frank_private.address)
    ).privateUserTotalClaimed;

    const bruno_kols_amount = (
      await plexusIDO.checkKolsStruct(bruno_kols.address)
    ).kolsUserTotalClaimed;
    const marco_kols_amount = (
      await plexusIDO.checkKolsStruct(marco_kols.address)
    ).kolsUserTotalClaimed;
    const blank_kols_amount = (
      await plexusIDO.checkKolsStruct(blank_kols.address)
    ).kolsUserTotalClaimed;
    const joshep_kols_amount = (
      await plexusIDO.checkKolsStruct(joshep_kols.address)
    ).kolsUserTotalClaimed;

    totalSUM = ethers.BigNumber.from(team)
      .add(advisor)
      .add(contributor)
      .add(marketing)
      .add(eco)
      .add(airdrop)
      .add(liquidity)
      .add(goon_seed_amount)
      .add(oli_seed_amount)
      .add(kevin_seed_amount)
      .add(daniel_seed_amount)
      .add(tony_private_amount)
      .add(frank_private_amount)
      .add(bruno_kols_amount)
      .add(marco_kols_amount)
      .add(blank_kols_amount)
      .add(joshep_kols_amount)
      .add(endmount);
    const expectAmount = ethers.BigNumber.from("476500000000000000000000000");

    expect(expectAmount).to.equal(totalSUM);
  });
  it("[CLEAR] emergencyWithdraw", async () => {
    contractBalance = await testToken.balanceOf(plexusIDO.address);
    await plexusIDO
      .connect(contractOwner)
      .setSigner([goon_seed.address, bruno_kols.address, joshep_kols.address]);

    await plexusIDO.connect(goon_seed).signerConfirm();
    await plexusIDO.connect(bruno_kols).signerConfirm();
    await plexusIDO.connect(joshep_kols).signerConfirm();

    await plexusIDO.connect(contractOwner).emergencyWithdraw();
    contractBalance = await testToken.balanceOf(plexusIDO.address);
  });
});
