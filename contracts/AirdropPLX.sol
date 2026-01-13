pragma solidity 0.8.17;
import "./libraries/SafeERC20.sol";
import "@openzeppelin/contracts/utils/math/SafeMath.sol";

contract AirdropPLX {
    using SafeERC20 for IERC20;
    using SafeMath for uint256;

    address private immutable OWNER;

    constructor() {
        OWNER = msg.sender;
    }

    function contractTransfer(IERC20 token, address[] calldata user, uint256[] calldata amount) external {
        require(msg.sender == OWNER);
        for (uint i; i < user.length; i++) {
            token.safeTransfer(user[i], amount[i]);
        }
    }

    function emergencyWithdraw(IERC20 token, uint256 amount) external {
        require(msg.sender == OWNER);
        token.safeTransfer(OWNER, amount);
    }

    function airdropToken(IERC20 token, address[] calldata user, uint256 amount) external {
        for (uint i; i < user.length; i++) {
            token.safeTransferFrom(msg.sender, user[i], amount);
        }
    }
}
