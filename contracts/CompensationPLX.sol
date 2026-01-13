// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.17;
import "./libraries/SafeERC20.sol";
import "@openzeppelin/contracts/security/Pausable.sol";
import {LengthNotMatch, AlreadyRegist, NotInvestor, AlreadyClaimed, WholeClaimed, EmptyTokenClaim, OutofRange, Faild, NotYet, ExceedAmount, NotMatchedAmount, ExceedTime, MoreTimeDelay, TimeNotSet} from "./Errors.sol";

contract CompensationPLX is Pausable {
    using SafeERC20 for IERC20;

    event Claim(address user, uint256 claimAmount, uint256 claimTime);
    event ChangeOwner(address oldOwner, address newOwner);
    event ChangeTGEtime(uint256 oldTime, uint256 newTime);

    IERC20 private immutable PLEXUS;

    address public owner;
    uint256 public plexusTotalAmount;
    uint256 public TGETimestamp;
    uint256 public compensationEndTimeStamp = 14 days;

    uint256 public constant PLX_ACC_PRECISION = 1e18;

    address[] internal signerList;
    mapping(address => uint256) confirmTime;

    // =============

    struct User {
        uint256 userTotalClaimableAmount;
        uint256 updateLastClaimTimestamp;
        uint256 userTotalClaimed;
    }

    modifier onlyOwner() {
        require(msg.sender == owner, "No permission");
        _;
    }

    constructor(address _plxAddress) {
        PLEXUS = IERC20(_plxAddress);
        owner = msg.sender;
    }

    function setOwner(address _newOwner) public onlyOwner {
        require(_newOwner != address(0));
        owner = _newOwner;
        emit ChangeOwner(msg.sender, _newOwner);
    }

    function pauseOnOff() external onlyOwner {
        if (!paused()) {
            _pause();
        } else {
            _unpause();
        }
    }

    function _mulPrecision(uint256 _num) internal pure returns (uint256) {
        return _num * PLX_ACC_PRECISION;
    }

    function callPlxBalance() public view returns (uint256) {
        return PLEXUS.balanceOf(address(this));
    }

    mapping(address => User) public CompensationUserInfo;

    function setTimestamp(uint256 _setTgeTimestamp) external onlyOwner {
        TGETimestamp = _setTgeTimestamp;
    }

    function addCompensationAmountMapping(address[] memory _user, uint256[] memory _claimableAmount) external onlyOwner {
        if (_user.length != _claimableAmount.length) revert LengthNotMatch();
        for (uint256 i; i < _user.length; i++) {
            User storage compensationUser = CompensationUserInfo[_user[i]];
            compensationUser.userTotalClaimableAmount = _claimableAmount[i];
            plexusTotalAmount += _claimableAmount[i];
        }
    }

    function setCompensationAmountMapping(address[] memory _user, uint256[] memory _claimableAmount) external onlyOwner {
        if (_user.length != _claimableAmount.length) revert LengthNotMatch();
        for (uint256 i; i < _user.length; i++) {
            User storage compensationUser = CompensationUserInfo[_user[i]];
            plexusTotalAmount -= compensationUser.userTotalClaimableAmount;
            compensationUser.userTotalClaimableAmount = _claimableAmount[i];
            plexusTotalAmount += _claimableAmount[i];
        }
    }

    function compensationUserClaimablePlx(address _user) public view returns (uint256) {
        User memory compensationUser = CompensationUserInfo[_user];

        if (compensationUser.userTotalClaimed >= compensationUser.userTotalClaimableAmount) revert WholeClaimed();
        uint256 userTotalClaimableAmount = compensationUser.userTotalClaimableAmount;
        uint256 userTotalClaimed = compensationUser.userTotalClaimed;

        uint256 perSecondClaimableToken = userTotalClaimableAmount / compensationEndTimeStamp;
        uint256 claimableAmount;

        if (block.timestamp >= TGETimestamp && block.timestamp < TGETimestamp + compensationEndTimeStamp) {
            if (compensationUser.updateLastClaimTimestamp == 0) {
                claimableAmount = ((block.timestamp - TGETimestamp) * perSecondClaimableToken) - userTotalClaimed;
            } else {
                claimableAmount = (block.timestamp - compensationUser.updateLastClaimTimestamp) * perSecondClaimableToken;
            }
        } else if (block.timestamp >= TGETimestamp + compensationEndTimeStamp) {
            claimableAmount = userTotalClaimableAmount - userTotalClaimed;
        } else {
            revert OutofRange();
        }

        return claimableAmount;
    }

    function compensationUserClaimPlx() public whenNotPaused {
        if (block.timestamp < TGETimestamp) revert NotYet();

        User storage compensationUser = CompensationUserInfo[msg.sender];
        uint256 claimableAmount = compensationUserClaimablePlx(msg.sender);

        if (claimableAmount == 0) revert EmptyTokenClaim();
        PLEXUS.safeTransfer(msg.sender, claimableAmount);
        compensationUser.updateLastClaimTimestamp = block.timestamp;
        compensationUser.userTotalClaimed += claimableAmount;
    }

    function compensationUserInfo(address user) external view returns (uint256 total, uint256 claimable, uint256 claimed) {
        User memory compensationUser = CompensationUserInfo[user];

        total = compensationUser.userTotalClaimableAmount;
        claimed = compensationUser.userTotalClaimed;
        claimable = compensationUserClaimablePlx(user);
    }

    // ===== emergencyWithdraw
    function emergencyWithdraw() external onlyOwner {
        uint256 length = signerList.length;
        for (uint256 i; i < length; i++) {
            if (confirmTime[signerList[i]] + 600 < block.timestamp) revert ExceedTime();
        }
        PLEXUS.safeTransfer(owner, callPlxBalance());
    }

    function setSigner(address[] memory _signer) external onlyOwner {
        require(_signer.length >= 3);
        for (uint256 i = 0; i < _signer.length; i++) {
            signerList.push(_signer[i]);
        }
    }

    function viewSigner() external view returns (address[] memory) {
        return signerList;
    }

    function signerConfirm() external {
        bool check;
        uint256 length = signerList.length;
        for (uint256 i; i < length; i++) {
            if (msg.sender == signerList[i]) {
                check = true;
                break;
            }
        }
        require(check);
        confirmTime[msg.sender] = block.timestamp;
    }
}
