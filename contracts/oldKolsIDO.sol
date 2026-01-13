// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.17;
import "./libraries/SafeERC20.sol";
import "@openzeppelin/contracts/utils/math/SafeMath.sol";
import "@openzeppelin/contracts/security/ReentrancyGuard.sol";
import "@openzeppelin/contracts/security/Pausable.sol";
import {LengthNotMatch, AlreadyRegist, NotInvestor, AlreadyClaimed, WholeClaimed, EmptyTokenClaim, OutofRange, Faild, NotYet, ExceedAmount, NotMatchedAmount, ExceedTime, MoreTimeDelay, NotAirdropUser, TimeNotSet} from "./Errors.sol";
import "hardhat/console.sol";

contract KolsIDO is ReentrancyGuard, Pausable {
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

    uint256 public defaultReleaseTime;

    uint256 public kolsTotalClaimableAmount;

    address[] internal signerList;
    mapping(address => uint256) confirmTime;

    mapping(address => User) public kolsInvestorInfo;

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

    function init(uint256 _plxTotalAmount, uint256 _tgeDate) external onlyOwner {
        plexusTotalAmount = _plxTotalAmount;
        TGETimestamp = _tgeDate;
    }

    function setTGEtime(uint256 _tgeDate) external onlyOwner {
        emit ChangeTGEtime(TGETimestamp, _tgeDate);
        TGETimestamp = _tgeDate;
    }

    function setLockupTimestamp() external onlyOwner {
        if (TGETimestamp == 0) revert TimeNotSet();
        defaultReleaseTime = TGETimestamp.add(_calculmonth(1));
    }

    function callPlxBalance() public view returns (uint256) {
        return PLEXUS.balanceOf(address(this));
    }

    // ==== KOLs Investor
    function setKolsInvest(address[] calldata _address, uint256[] calldata _claimableAmount) external onlyOwner {
        if (_address.length != _claimableAmount.length) revert LengthNotMatch();
        for (uint256 i; i < _address.length; i++) {
            User storage kolsUser = kolsInvestorInfo[_address[i]];
            kolsUser.userTotalClaimableAmount = _claimableAmount[i];
            kolsTotalClaimableAmount += _claimableAmount[i];
        }
    }

    function kolsClaimablePlx(address _user) public view returns (uint256) {
        User memory kolsUser = kolsInvestorInfo[_user];
        uint256 remainClaimableAmount = kolsUser.userTotalClaimableAmount;
        uint256 claimableAmount;

        if (block.timestamp >= defaultReleaseTime && block.timestamp < defaultReleaseTime + _calculmonth(5)) {
            // after 3month
            if (kolsUser.userTotalClaimed >= kolsUser.userTotalClaimableAmount) revert WholeClaimed();
            uint256 perSecondClaimableAmount = remainClaimableAmount / _calculmonth(5);

            if (kolsUser.updateLastClaimTimestamp <= defaultReleaseTime) {
                claimableAmount = (block.timestamp - defaultReleaseTime) * perSecondClaimableAmount;
            } else {
                claimableAmount = (block.timestamp - kolsUser.updateLastClaimTimestamp) * perSecondClaimableAmount;
            }
        } else if (block.timestamp >= defaultReleaseTime + _calculmonth(5)) {
            if (kolsUser.updateLastClaimTimestamp == 0) {
                claimableAmount = kolsUser.userTotalClaimableAmount;
            } else {
                if (kolsUser.userTotalClaimed >= kolsUser.userTotalClaimableAmount) revert WholeClaimed();
                claimableAmount = kolsUser.userTotalClaimableAmount - kolsUser.userTotalClaimed;
            }
        } else {
            revert OutofRange();
        }
        return claimableAmount;
    }

    function kolsClaimPlx() external nonReentrant whenNotPaused {
        User storage kolsUser = kolsInvestorInfo[msg.sender];
        if (kolsUser.userTotalClaimableAmount == 0) revert NotInvestor();
        uint256 claimableAmount = kolsClaimablePlx(msg.sender);
        if (claimableAmount == 0) revert EmptyTokenClaim();
        kolsUser.userTotalClaimed += claimableAmount;
        kolsUser.updateLastClaimTimestamp = block.timestamp;
        PLEXUS.safeTransfer(msg.sender, claimableAmount);
        emit Claim(msg.sender, claimableAmount, block.timestamp);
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
