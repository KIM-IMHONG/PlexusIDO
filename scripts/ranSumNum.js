const { ethers } = require("hardhat");

// 목표로 하는 합계 (15,000,000)
const targetSum = 15000000;
// 각 숫자의 최대치
const maxNumber = 1000000;

// 100개의 양수 숫자 생성하여 배열에 담기

const amountArray = [
  [
    589310, 973390, 263702, 603032, 440231, 962073, 260848, 947691, 484990,
    167172, 75304, 428898, 784231, 125713, 387818, 255199, 242440, 37193,
    324220, 887860, 107080, 368615, 976795, 885974, 491092, 777223, 68026,
    522584, 444740, 440392, 307008, 80861, 98262, 41302, 143648, 1364, 2438,
    264, 489, 360, 95, 3, 8, 6, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1,
    1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1,
    1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2,
  ],
];

//amountArray[0].map(amount => ethers.utils.parseUnits(amount.toString(), 18))
const parsedAmountArray = amountArray[0].map((amount) =>
  ethers.utils.parseUnits(amount.toString(), 18)
);
module.exports = parsedAmountArray;
