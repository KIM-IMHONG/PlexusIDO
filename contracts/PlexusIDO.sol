// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.17;
import "./libraries/SafeERC20.sol";
import "@openzeppelin/contracts/utils/math/SafeMath.sol";
import "@openzeppelin/contracts/security/ReentrancyGuard.sol";
import "@openzeppelin/contracts/security/Pausable.sol";
import {LengthNotMatch, AlreadyRegist, NotInvestor, AlreadyClaimed, WholeClaimed, EmptyTokenClaim, OutofRange, Faild, NotYet, ExceedAmount, NotMatchedAmount, ExceedTime, MoreTimeDelay, NotAirdropUser, TimeNotSet} from "./Errors.sol";
import "hardhat/console.sol";

contract PlexusIDO is ReentrancyGuard, Pausable {
    using SafeERC20 for IERC20;
    using SafeMath for uint256;

    event Claim(address user, uint256 claimAmount, uint256 claimTime);
    event ChangeOwner(address oldOwner, address newOwner);
    event ChangeTGEtime(uint256 oldTime, uint256 newTime);

    IERC20 private immutable PLEXUS;

    address public owner;
    address public oldAddress;
    uint256 public plexusTotalAmount;
    uint256 public TGETimestamp;

    uint256 public constant PLX_ACC_PRECISION = 1e18;

    uint256 public constant AIRDROP_TOTAL_SUPPLY = 444_966;

    uint256 public defaultReleaseTime;

    uint256 public airdropTotalClaimed;
    uint256 public airdropTotalClaimable;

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

    function _calculmonth(uint256 _num) internal pure returns (uint256) {
        return _num * 30 days;
    }

    function _mulPrecision(uint256 _num) internal pure returns (uint256) {
        return _num * PLX_ACC_PRECISION;
    }

    function init(uint256 _tgeDate) external onlyOwner {
        TGETimestamp = _tgeDate;
        defaultReleaseTime = _tgeDate.add(_calculmonth(4));
    }

    function setTGEtime(uint256 _tgeDate) external onlyOwner {
        emit ChangeTGEtime(TGETimestamp, _tgeDate);
        TGETimestamp = _tgeDate;
        defaultReleaseTime = _tgeDate.add(_calculmonth(4));
    }

    function callPlxBalance() public view returns (uint256) {
        return PLEXUS.balanceOf(address(this));
    }

    // ========
    // airdrop section

    mapping(address => User) public AirdropUserInfo;

    /**
    @param _claimableAmount full decimal(18) input 
     */
    function setAirdropAmountMapping(address[] memory _user, uint256[] memory _claimableAmount) external onlyOwner {
        if (_user.length != _claimableAmount.length) revert LengthNotMatch();
        for (uint256 i; i < _user.length; i++) {
            User storage airdropUser = AirdropUserInfo[_user[i]];
            airdropUser.userTotalClaimableAmount = _claimableAmount[i];
            airdropTotalClaimable += airdropUser.userTotalClaimableAmount;
        }
    }

    function airdropUserClaimablePlx(address _user) public view returns (uint256) {
        User memory airdropUser = AirdropUserInfo[_user];

        uint256 userTotalClaimableAmount;
        uint256 userTotalClaimed;
        if (airdropUser.userTotalClaimed >= airdropUser.userTotalClaimableAmount) revert WholeClaimed();
        userTotalClaimableAmount = airdropUser.userTotalClaimableAmount;
        userTotalClaimed = airdropUser.userTotalClaimed;

        uint256 tgeDateClaimbleAmount = (userTotalClaimableAmount * 150) / 1000; // TGE 15% release

        uint256 remainClaimableAmount = userTotalClaimableAmount - tgeDateClaimbleAmount;

        uint256 perSecondClaimableToken = remainClaimableAmount / defaultReleaseTime;
        uint256 claimableAmount;

        if (block.timestamp >= TGETimestamp && block.timestamp < defaultReleaseTime) {
            if (airdropUser.updateLastClaimTimestamp == 0) {
                claimableAmount = tgeDateClaimbleAmount + ((block.timestamp - TGETimestamp) * perSecondClaimableToken);
            } else {
                claimableAmount = (block.timestamp - airdropUser.updateLastClaimTimestamp) * perSecondClaimableToken;
            }
        } else if (block.timestamp >= defaultReleaseTime) {
            claimableAmount = userTotalClaimableAmount - userTotalClaimed;
        } else {
            revert OutofRange();
        }

        return claimableAmount;
    }

    function airdropUserClaimPlx() external nonReentrant whenNotPaused {
        if (block.timestamp < TGETimestamp) revert NotYet();

        User storage airdropUser = AirdropUserInfo[msg.sender];

        uint256 claimableAmount = airdropUserClaimablePlx(msg.sender);

        if (claimableAmount == 0) revert EmptyTokenClaim();
        PLEXUS.safeTransfer(msg.sender, claimableAmount);
        airdropUser.updateLastClaimTimestamp = block.timestamp;
        airdropUser.userTotalClaimed += claimableAmount;
        airdropTotalClaimed += claimableAmount;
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
