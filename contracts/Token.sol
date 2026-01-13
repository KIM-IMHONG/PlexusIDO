// SPDX-License-Identifier: MIT

pragma solidity 0.8.17;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract TEST is ERC20("TestToken", "TT"), Ownable {
    /**
     * @notice Mint new tokens
     * @param to The address of the destination account
     * @param amount The number of tokens to be minted
     */
    function mint(address to, uint256 amount) external onlyOwner {
        _mint(to, amount);
    }

    function burn(uint256 amount) public {
        _burn(msg.sender, amount);
    }

    constructor() public {
        uint256 initSupply = 5 * (10 ** 8) * (10 ** 18);
        _mint(owner(), initSupply);
    }
}
