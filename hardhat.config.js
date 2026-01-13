require("@nomiclabs/hardhat-waffle");
require("@nomiclabs/hardhat-etherscan");
require("hardhat-gas-reporter");
require("solidity-coverage");
require("dotenv").config();

const networkName = "ARBI";

module.exports = {
  defaultNetwork: networkName,
  networks: {
    hardhat: {
      allowUnlimitedContractSize: true,

      forking: {
        url: process.env.MAIN_ARBI_URL,
        blockNumber: 180566200,
        // arbi 124078707
        // ether 17467958
        // bnb 31095695
      },
    },
    ETH: {
      url: process.env.MAIN_ETH_URL,
      accounts: [process.env.MAIN_PKEY],
    },
    POLYGON: {
      allowUnlimitedContractSize: true,
      url: process.env.MAIN_POLYGON_URL,
      accounts: [process.env.MAIN_PKEY],
    },
    BNB: {
      url: process.env.MAIN_BNB_URL,
      accounts: [process.env.MAIN_PKEY],
    },
    ARBI: {
      url: process.env.MAIN_ARBI_URL,
      accounts: [process.env.MAIN_PKEY],
    },
  },
  solidity: {
    compilers: [
      {
        version: "0.8.17",
        settings: {
          optimizer: {
            enabled: true,
            runs: 200,
          },
        },
      },
    ],
  },
  paths: {
    sources: "./contracts",
    tests: "./test",
    cache: "./cache",
    artifacts: "./artifacts",
  },
  mocha: {
    timeout: 20000,
  },

  gasReporter: {
    enabled: true,
    currency: "USD",
    gasPrice: 1,
    token: "ETH",
    coinmarketcap: process.env.COIN_MARKET_CAP_API,
  },
  etherscan: {
    apiKey: process.env[networkName + "_APIKEY"],
  },
};
