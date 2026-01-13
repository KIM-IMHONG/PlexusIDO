// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.17;
import "./libraries/SafeERC20.sol";
import "@openzeppelin/contracts/security/Pausable.sol";
import {LengthNotMatch, AlreadyRegist, NotInvestor, AlreadyClaimed, WholeClaimed, EmptyTokenClaim, OutofRange, Faild, NotYet, ExceedAmount, NotMatchedAmount, ExceedTime, MoreTimeDelay, NotAirdropUser, TimeNotSet} from "./Errors.sol";

interface OldAirdrop {
    struct AirdropUser {
        uint256 airdropUserTotalClaimable;
        uint256 airdropUserTotalClaimed;
        uint256 airdropUpdateLastClaimTime;
    }
}

interface IPlexusIDO_202311 {
    struct User {
        uint256 userTotalClaimableAmount;
        uint256 updateLastClaimTimestamp;
        uint256 userTotalClaimed;
    }

    function AirdropUserInfo(address user) external view returns (User memory);

    function oldAirdropInfo(address user) external view returns (OldAirdrop.AirdropUser memory);

    function TGETimestamp() external view returns (uint256);
}

contract NewPlexusIDO_202311 is Pausable {
    using SafeERC20 for IERC20;

    event Claim(address user, uint256 claimAmount, uint256 claimTime);
    event ChangeOwner(address oldOwner, address newOwner);
    event ChangeTGEtime(uint256 oldTime, uint256 newTime);

    IERC20 private immutable PLEXUS;

    address public owner;
    address public plexusIDO;
    address public plexusIDO_202311;
    address public plexusIDO_202311_old;
    uint256 public plexusTotalAmount;
    uint256 public TGETimestamp;
    uint256 public claimStartTime;

    uint256 public constant PLX_ACC_PRECISION = 1e18;
    uint256 public constant AIRDROP_TOTAL_SUPPLY = 9_750_500;

    uint256 public airdropTotalClaimed;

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

    constructor(address _plxAddress, address _plexusIDO, address _plexusIDO_202311, address _plexusIDO_202311_old) {
        PLEXUS = IERC20(_plxAddress);
        plexusIDO = _plexusIDO;
        plexusIDO_202311 = _plexusIDO_202311;
        plexusIDO_202311_old = _plexusIDO_202311_old;
        owner = msg.sender;
        TGETimestamp = IPlexusIDO_202311(plexusIDO_202311).TGETimestamp();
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

    mapping(address => User) public AirdropUserInfo;

    function airdropUserClaimablePlx(address _user) public view returns (uint256) {
        User memory airdropUser = AirdropUserInfo[_user];

        uint256 userTotalClaimableAmount;
        uint256 userTotalClaimed;

        if (airdropUser.updateLastClaimTimestamp == 0) {
            userTotalClaimableAmount = IPlexusIDO_202311(plexusIDO).AirdropUserInfo(_user).userTotalClaimableAmount;
            userTotalClaimed = IPlexusIDO_202311(plexusIDO).AirdropUserInfo(_user).userTotalClaimed;

            if (userTotalClaimableAmount == 0) {
                userTotalClaimableAmount = IPlexusIDO_202311(plexusIDO_202311).AirdropUserInfo(_user).userTotalClaimableAmount;
                userTotalClaimed = IPlexusIDO_202311(plexusIDO_202311).AirdropUserInfo(_user).userTotalClaimed;

                if (userTotalClaimableAmount == 0) {
                    userTotalClaimableAmount = IPlexusIDO_202311(plexusIDO_202311_old).AirdropUserInfo(_user).userTotalClaimableAmount;
                    userTotalClaimed = IPlexusIDO_202311(plexusIDO_202311_old).AirdropUserInfo(_user).userTotalClaimed;
                }
            }
        } else {
            if (airdropUser.userTotalClaimed >= airdropUser.userTotalClaimableAmount) revert WholeClaimed();
            userTotalClaimableAmount = airdropUser.userTotalClaimableAmount;
            userTotalClaimed = airdropUser.userTotalClaimed;
        }

        uint256 tgeDateClaimbleAmount;
        uint256 airdropEndTime;
        if (userTotalClaimableAmount <= (5000 * PLX_ACC_PRECISION)) {
            tgeDateClaimbleAmount = (userTotalClaimableAmount * 125) / 1000; // TGE 12.5% release
            airdropEndTime = _calculmonth(8);
        } else if (userTotalClaimableAmount > (5000 * PLX_ACC_PRECISION) && userTotalClaimableAmount <= (50000 * PLX_ACC_PRECISION)) {
            tgeDateClaimbleAmount = (userTotalClaimableAmount * 100) / 1000; // TGE 10% release
            airdropEndTime = _calculmonth(10);
        } else if (userTotalClaimableAmount > (50000 * PLX_ACC_PRECISION)) {
            tgeDateClaimbleAmount = (userTotalClaimableAmount * 75) / 1000; // TGE 7.5% release
            airdropEndTime = _calculmonth(12);
        }

        uint256 remainClaimableAmount = userTotalClaimableAmount - tgeDateClaimbleAmount;

        uint256 perSecondClaimableToken = remainClaimableAmount / airdropEndTime;
        uint256 claimableAmount;

        if (block.timestamp >= TGETimestamp && block.timestamp < TGETimestamp + airdropEndTime) {
            if (airdropUser.updateLastClaimTimestamp == 0) {
                claimableAmount = tgeDateClaimbleAmount + ((block.timestamp - TGETimestamp) * perSecondClaimableToken) - userTotalClaimed;
            } else {
                claimableAmount = (block.timestamp - airdropUser.updateLastClaimTimestamp) * perSecondClaimableToken;
            }
        } else if (block.timestamp >= TGETimestamp + airdropEndTime) {
            claimableAmount = userTotalClaimableAmount - userTotalClaimed;
        } else {
            revert OutofRange();
        }

        return claimableAmount;
    }

    function airdropUserClaimPlx() public whenNotPaused {
        if (block.timestamp < claimStartTime) revert NotYet();
        if (block.timestamp < TGETimestamp) revert NotYet();

        User storage airdropUser = AirdropUserInfo[msg.sender];
        if (airdropUser.updateLastClaimTimestamp == 0) {
            airdropUser.userTotalClaimableAmount = IPlexusIDO_202311(plexusIDO).AirdropUserInfo(msg.sender).userTotalClaimableAmount;
            airdropUser.userTotalClaimed = IPlexusIDO_202311(plexusIDO).AirdropUserInfo(msg.sender).userTotalClaimed;

            if (airdropUser.userTotalClaimableAmount == 0) {
                airdropUser.userTotalClaimableAmount = IPlexusIDO_202311(plexusIDO_202311).AirdropUserInfo(msg.sender).userTotalClaimableAmount;
                airdropUser.userTotalClaimed = IPlexusIDO_202311(plexusIDO_202311).AirdropUserInfo(msg.sender).userTotalClaimed;
                if (airdropUser.userTotalClaimableAmount == 0) {
                    airdropUser.userTotalClaimableAmount = IPlexusIDO_202311(plexusIDO_202311_old)
                        .AirdropUserInfo(msg.sender)
                        .userTotalClaimableAmount;
                    airdropUser.userTotalClaimed = IPlexusIDO_202311(plexusIDO_202311_old).AirdropUserInfo(msg.sender).userTotalClaimed;
                }
            }
        }
        uint256 claimableAmount = airdropUserClaimablePlx(msg.sender);

        if (claimableAmount == 0) revert EmptyTokenClaim();
        PLEXUS.safeTransfer(msg.sender, claimableAmount);
        airdropUser.updateLastClaimTimestamp = block.timestamp;
        airdropUser.userTotalClaimed += claimableAmount;
        airdropTotalClaimed += claimableAmount;
    }

    function oldAirdropInfo(address user) public view returns (OldAirdrop.AirdropUser memory) {
        return IPlexusIDO_202311(plexusIDO_202311).oldAirdropInfo(user);
    }

    function airdropUserInfo(address user) external view returns (uint256 total, uint256 claimable, uint256 claimed) {
        User memory airdropUser = AirdropUserInfo[user];

        if (airdropUser.updateLastClaimTimestamp == 0) {
            claimed = IPlexusIDO_202311(plexusIDO).AirdropUserInfo(user).userTotalClaimed;
            total = IPlexusIDO_202311(plexusIDO).AirdropUserInfo(user).userTotalClaimableAmount;

            if (total == 0) {
                claimed = IPlexusIDO_202311(plexusIDO_202311).AirdropUserInfo(user).userTotalClaimed;
                total = IPlexusIDO_202311(plexusIDO_202311).AirdropUserInfo(user).userTotalClaimableAmount;
                if (total == 0) {
                    claimed = IPlexusIDO_202311(plexusIDO_202311_old).AirdropUserInfo(user).userTotalClaimed;
                    total = IPlexusIDO_202311(plexusIDO_202311_old).AirdropUserInfo(user).userTotalClaimableAmount;
                }
            }
        } else {
            total = airdropUser.userTotalClaimableAmount;
            claimed = airdropUser.userTotalClaimed;
        }
        claimable = airdropUserClaimablePlx(user);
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
