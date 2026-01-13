// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.17;
import "./libraries/SafeERC20.sol";
import "@openzeppelin/contracts/security/Pausable.sol";
import {LengthNotMatch, AlreadyRegist, NotInvestor, AlreadyClaimed, WholeClaimed, EmptyTokenClaim, OutofRange, Faild, NotYet, ExceedAmount, NotMatchedAmount, ExceedTime, MoreTimeDelay, NotAirdropUser, TimeNotSet} from "./Errors.sol";

interface IOldTeamAirdrop {
    struct AirdropUser {
        uint256 userTotalClaimableAmount;
        uint256 updateLastClaimTimestamp;
        uint256 userTotalClaimed;
    }

    function userInfo(uint256 month, address user) external view returns (uint256 total, uint256 claimable, uint256 claimed);

    function airdropUserClaimablePlx(uint256 month, address _user) external view returns (uint256);
}

contract NewTeamAirdrop is Pausable {
    using SafeERC20 for IERC20;

    event Claim(address user, uint256 claimAmount, uint256 claimTime);
    event ChangeOwner(address oldOwner, address newOwner);
    event ChangeTGEtime(uint256 oldTime, uint256 newTime);

    IERC20 private immutable PLEXUS;

    address public owner;
    address public oldTeamAirdrop;
    uint256 public plexusTotalAmount;
    uint256 public claimStartTime;

    uint256 public constant PLX_ACC_PRECISION = 1e18;

    address[] internal signerList;
    mapping(address => uint256) confirmTime;
    mapping(uint256 => MonthInfo) public monthInfo;

    struct MonthInfo {
        uint256 airdropStart;
        uint256 releaseTime;
        mapping(address => AirdropUser) airdropUserInfo;
    }

    struct AirdropUser {
        uint256 userTotalClaimableAmount;
        uint256 updateLastClaimTimestamp;
        uint256 userTotalClaimed;
    }

    modifier onlyOwner() {
        require(msg.sender == owner, "No permission");
        _;
    }

    constructor(address _plxAddress, address _oldTeamAirdrop) {
        PLEXUS = IERC20(_plxAddress);
        oldTeamAirdrop = _oldTeamAirdrop;
        owner = msg.sender;
    }

    function setClaimStartTime(uint256 _claimStartTime) external onlyOwner {
        claimStartTime = _claimStartTime;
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

    function callPlxBalance() public view returns (uint256) {
        return PLEXUS.balanceOf(address(this));
    }

    // ========
    // airdrop section

    function init(uint256 month, uint256 _airdropStartTimestamp, uint256 _releaseTime) external onlyOwner {
        monthInfo[month].airdropStart = _airdropStartTimestamp;
        monthInfo[month].releaseTime = _airdropStartTimestamp + _calculmonth(_releaseTime);
    }

    function userInfo(uint256 month, address user) external view returns (uint256 total, uint256 claimable, uint256 claimed) {
        AirdropUser memory airdropUser = monthInfo[month].airdropUserInfo[user];

        if (airdropUser.updateLastClaimTimestamp == 0) {
            (total, claimable, claimed) = IOldTeamAirdrop(oldTeamAirdrop).userInfo(month, user);
        } else {
            total = airdropUser.userTotalClaimableAmount;
            claimable = airdropUserClaimablePlx(month, user);
            claimed = airdropUser.userTotalClaimed;
        }
    }

    function airdropUserClaimablePlx(uint256 month, address _user) public view returns (uint256) {
        AirdropUser memory airdropUser = monthInfo[month].airdropUserInfo[_user];

        uint256 userTotalClaimableAmount;
        uint256 userTotalClaimed;

        if (airdropUser.updateLastClaimTimestamp == 0 && month <= 202403) {
            (airdropUser.userTotalClaimableAmount, , airdropUser.userTotalClaimed) = IOldTeamAirdrop(oldTeamAirdrop).userInfo(month, _user);
            userTotalClaimableAmount = airdropUser.userTotalClaimableAmount;
            userTotalClaimed = airdropUser.userTotalClaimed;
        } else {
            userTotalClaimableAmount = airdropUser.userTotalClaimableAmount;
            userTotalClaimed = airdropUser.userTotalClaimed;
        }

        userTotalClaimableAmount = airdropUser.userTotalClaimableAmount;
        userTotalClaimed = airdropUser.userTotalClaimed;

        uint256 airdropTime = monthInfo[month].releaseTime - monthInfo[month].airdropStart;
        uint256 remainClaimableAmount = userTotalClaimableAmount;

        uint256 perSecondClaimableToken = remainClaimableAmount / airdropTime;
        uint256 claimableAmount;
        if (airdropUser.userTotalClaimed >= airdropUser.userTotalClaimableAmount) {
            claimableAmount = 0;
        } else {
            if (block.timestamp >= monthInfo[month].airdropStart && block.timestamp < monthInfo[month].releaseTime) {
                if (airdropUser.updateLastClaimTimestamp == 0) {
                    claimableAmount = ((block.timestamp - monthInfo[month].airdropStart) * perSecondClaimableToken) - userTotalClaimed;
                } else {
                    claimableAmount = (block.timestamp - airdropUser.updateLastClaimTimestamp) * perSecondClaimableToken;
                }
            } else if (block.timestamp >= monthInfo[month].releaseTime) {
                claimableAmount = userTotalClaimableAmount - userTotalClaimed;
            }
        }

        return claimableAmount;
    }

    function airdropUserClaimPlx(uint256 month) external whenNotPaused {
        if (block.timestamp < claimStartTime) revert NotYet();
        if (block.timestamp < monthInfo[month].airdropStart) revert NotYet();

        AirdropUser storage airdropUser = monthInfo[month].airdropUserInfo[msg.sender];
        if (airdropUser.updateLastClaimTimestamp == 0 && month <= 202403) {
            (airdropUser.userTotalClaimableAmount, , airdropUser.userTotalClaimed) = IOldTeamAirdrop(oldTeamAirdrop).userInfo(month, msg.sender);
        }

        uint256 claimableAmount = airdropUserClaimablePlx(month, msg.sender);

        if (claimableAmount == 0) revert EmptyTokenClaim();
        PLEXUS.safeTransfer(msg.sender, claimableAmount);

        airdropUser.userTotalClaimed += claimableAmount;
        airdropUser.updateLastClaimTimestamp = block.timestamp;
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
