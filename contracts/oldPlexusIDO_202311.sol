// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.17;
import "./libraries/SafeERC20.sol";
import "@openzeppelin/contracts/utils/math/SafeMath.sol";
import "@openzeppelin/contracts/security/ReentrancyGuard.sol";
import "@openzeppelin/contracts/security/Pausable.sol";
import {LengthNotMatch, AlreadyRegist, NotInvestor, AlreadyClaimed, WholeClaimed, EmptyTokenClaim, OutofRange, Faild, NotYet, ExceedAmount, NotMatchedAmount, ExceedTime, MoreTimeDelay, NotAirdropUser, TimeNotSet} from "./Errors.sol";
import "hardhat/console.sol";

interface OldAirdrop {
    struct AirdropUser {
        uint256 airdropUserTotalClaimable;
        uint256 airdropUserTotalClaimed;
        uint256 airdropUpdateLastClaimTime;
    }

    function AirdropUserInfo(address) external view returns (AirdropUser memory);
}

contract PlexusIDO_202311 is ReentrancyGuard, Pausable {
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

    uint256 public constant SEED_TOTAL_SUPPLY = 26_750_000;
    uint256 public constant PRIVATE_TOTAL_SUPPLY = 19_250_000;
    uint256 public constant PUBLIC_TOTAL_SUPPLY = 5_101_440;
    uint256 public constant KOLS_TOTAL_SUPPLY = 2_293_319;
    uint256 public constant AIRDROP_TOTAL_SUPPLY = 9_750_500;
    uint256 public constant ECOSYSTEM_TOTAL_SUPPLY = 70_950_000;
    uint256 public constant MARKETING_TOTAL_SUPPLY = 43_250_000;
    uint256 public constant CONTRIBUTOR_STANDARD_SUPPLY = 120_000_000;
    uint256 public constant ADVISOR_TOTAL_SUPPLY = 19_000_000;
    uint256 public constant TEAM_TOTAL_SUPPLY = 90_650_000;

    uint256 public defaultReleaseTime;
    uint256 public advisorReleaseTime;
    uint256 public teamReleaseTime;

    uint256 public airdropTotalClaimed;
    uint256 public airdropTotalClaimable;

    uint256 public seedTotalClaimableAmount;
    uint256 public privateTotalClaimableAmount;
    uint256 public kolsTotalClaimableAmount;
    uint256 public publicTotalClaimableAmount;
    uint256 public ecoTotalClaimableAmount;
    uint256 public marketingTotalClaimableAmount;
    uint256 public contributorTotalClaimableAmount;
    uint256 public advisorTotalClaimableAmount;
    uint256 public teamTotalClaimableAmount;

    address[] internal signerList;
    mapping(address => uint256) confirmTime;

    mapping(address => User) public seedInvestorInfo;
    mapping(address => User) public privateInvestorInfo;
    mapping(address => User) public kolsInvestorInfo;
    mapping(address => User) public publicInvestorInfo;
    mapping(address => User) public ecoInvestorInfo;
    mapping(address => User) public marketingInvestorInfo;
    mapping(address => User) public contributorInvestorInfo;
    mapping(address => User) public advisorInvestorInfo;
    mapping(address => User) public teamInvestorInfo;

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

    constructor(address _plxAddress, address _oldAddress) {
        PLEXUS = IERC20(_plxAddress);
        oldAddress = _oldAddress;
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
        advisorReleaseTime = TGETimestamp.add(_calculmonth(6));
        teamReleaseTime = TGETimestamp.add(_calculmonth(8));
    }

    function callPlxBalance() public view returns (uint256) {
        return PLEXUS.balanceOf(address(this));
    }

    // ==== seed Investor
    function setSeedInvest(address[] calldata _address, uint256[] calldata _claimableAmount) external onlyOwner {
        if (_address.length != _claimableAmount.length) revert LengthNotMatch();
        for (uint256 i; i < _address.length; i++) {
            User storage seedUser = seedInvestorInfo[_address[i]];
            seedUser.userTotalClaimableAmount = _claimableAmount[i];
            seedTotalClaimableAmount += _claimableAmount[i];
        }
    }

    function seedClaimablePlx(address _user) public view returns (uint256) {
        User memory seedUser = seedInvestorInfo[_user];
        uint256 tgeDateClaimbleAmount = (seedUser.userTotalClaimableAmount * 100) / 1000; // nonLockup amount 10%
        uint256 remainClaimableAmount = seedUser.userTotalClaimableAmount - tgeDateClaimbleAmount;
        uint256 claimableAmount;

        if (block.timestamp >= TGETimestamp && block.timestamp < defaultReleaseTime) {
            // at TGE day claim
            if (seedUser.updateLastClaimTimestamp != 0) revert AlreadyClaimed();
            claimableAmount = tgeDateClaimbleAmount; // seed user total claimable amount of 10%
        } else if (block.timestamp >= defaultReleaseTime && block.timestamp < defaultReleaseTime + _calculmonth(8)) {
            // after 1month
            if (seedUser.userTotalClaimed >= seedUser.userTotalClaimableAmount) revert WholeClaimed();
            uint256 perSecondClaimableAmount = remainClaimableAmount / _calculmonth(8);

            if (seedUser.updateLastClaimTimestamp == 0) {
                // if TGE amount not claim after defaultReleaseTime
                claimableAmount = ((block.timestamp - defaultReleaseTime) * perSecondClaimableAmount) + tgeDateClaimbleAmount;
            } else {
                if (seedUser.updateLastClaimTimestamp <= defaultReleaseTime) {
                    claimableAmount = (block.timestamp - defaultReleaseTime) * perSecondClaimableAmount;
                } else {
                    claimableAmount = (block.timestamp - seedUser.updateLastClaimTimestamp) * perSecondClaimableAmount;
                }
            }
        } else if (block.timestamp >= defaultReleaseTime + _calculmonth(8)) {
            if (seedUser.updateLastClaimTimestamp == 0) {
                claimableAmount = seedUser.userTotalClaimableAmount;
            } else {
                if (seedUser.userTotalClaimed >= seedUser.userTotalClaimableAmount) revert WholeClaimed();
                claimableAmount = seedUser.userTotalClaimableAmount - seedUser.userTotalClaimed;
            }
        } else {
            revert OutofRange();
        }

        return claimableAmount;
    }

    function seedClaimPlx() external nonReentrant whenNotPaused {
        User storage seedUser = seedInvestorInfo[msg.sender];
        if (seedUser.userTotalClaimableAmount == 0) revert NotInvestor();
        uint256 claimableAmount = seedClaimablePlx(msg.sender);
        if (claimableAmount == 0) revert EmptyTokenClaim();
        seedUser.userTotalClaimed += claimableAmount;
        seedUser.updateLastClaimTimestamp = block.timestamp;
        PLEXUS.safeTransfer(msg.sender, claimableAmount);
        emit Claim(msg.sender, claimableAmount, block.timestamp);
    }

    // ==== Private Investor
    function setPrivateInvest(address[] calldata _address, uint256[] calldata _claimableAmount) external onlyOwner {
        if (_address.length != _claimableAmount.length) revert LengthNotMatch();
        for (uint256 i; i < _address.length; i++) {
            User storage privateUser = privateInvestorInfo[_address[i]];
            privateUser.userTotalClaimableAmount = _claimableAmount[i];
            privateTotalClaimableAmount += _claimableAmount[i];
        }
    }

    function privateClaimablePlx(address _user) public view returns (uint256) {
        User memory privateUser = privateInvestorInfo[_user];
        uint256 tgeDateClaimbleAmount = (privateUser.userTotalClaimableAmount * 15) / 100; // nonLockup amount 15%
        uint256 remainClaimableAmount = privateUser.userTotalClaimableAmount - tgeDateClaimbleAmount;
        uint256 claimableAmount;

        if (block.timestamp >= TGETimestamp && block.timestamp < defaultReleaseTime) {
            // at TGE day claim
            if (privateUser.updateLastClaimTimestamp != 0) revert AlreadyClaimed();
            claimableAmount = tgeDateClaimbleAmount; // private user total claimable amount of 5%
        } else if (block.timestamp >= defaultReleaseTime && block.timestamp < defaultReleaseTime + _calculmonth(6)) {
            // after 3month
            if (privateUser.userTotalClaimed >= privateUser.userTotalClaimableAmount) revert WholeClaimed();
            uint256 perSecondClaimableAmount = remainClaimableAmount / _calculmonth(6);

            if (privateUser.updateLastClaimTimestamp == 0) {
                // if TGE amount not claim after threeMonthAfter
                claimableAmount = ((block.timestamp - defaultReleaseTime) * perSecondClaimableAmount) + tgeDateClaimbleAmount;
            } else {
                if (privateUser.updateLastClaimTimestamp <= defaultReleaseTime) {
                    claimableAmount = (block.timestamp - defaultReleaseTime) * perSecondClaimableAmount;
                } else {
                    claimableAmount = (block.timestamp - privateUser.updateLastClaimTimestamp) * perSecondClaimableAmount;
                }
            }
        } else if (block.timestamp >= defaultReleaseTime + _calculmonth(6)) {
            if (privateUser.updateLastClaimTimestamp == 0) {
                claimableAmount = privateUser.userTotalClaimableAmount;
            } else {
                if (privateUser.userTotalClaimed >= privateUser.userTotalClaimableAmount) revert WholeClaimed();
                claimableAmount = privateUser.userTotalClaimableAmount - privateUser.userTotalClaimed;
            }
        } else {
            revert OutofRange();
        }

        return claimableAmount;
    }

    function privateClaimPlx() external nonReentrant whenNotPaused {
        User storage privateUser = privateInvestorInfo[msg.sender];
        if (privateUser.userTotalClaimableAmount == 0) revert NotInvestor();
        uint256 claimableAmount = privateClaimablePlx(msg.sender);
        if (claimableAmount == 0) revert EmptyTokenClaim();
        privateUser.userTotalClaimed += claimableAmount;
        privateUser.updateLastClaimTimestamp = block.timestamp;
        PLEXUS.safeTransfer(msg.sender, claimableAmount);
        emit Claim(msg.sender, claimableAmount, block.timestamp);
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
        uint256 tgeDateClaimbleAmount = (kolsUser.userTotalClaimableAmount * 15) / 100; // nonLockup amount 15%
        uint256 remainClaimableAmount = kolsUser.userTotalClaimableAmount - tgeDateClaimbleAmount;
        uint256 claimableAmount;

        if (block.timestamp >= TGETimestamp && block.timestamp < defaultReleaseTime) {
            // at TGE day claim
            if (kolsUser.updateLastClaimTimestamp != 0) revert AlreadyClaimed();
            claimableAmount = tgeDateClaimbleAmount; // kols user total claimable amount of 15%
        } else if (block.timestamp >= defaultReleaseTime && block.timestamp < defaultReleaseTime + _calculmonth(5)) {
            // after 3month
            if (kolsUser.userTotalClaimed >= kolsUser.userTotalClaimableAmount) revert WholeClaimed();
            uint256 perSecondClaimableAmount = remainClaimableAmount / _calculmonth(5);

            if (kolsUser.updateLastClaimTimestamp == 0) {
                // if TGE amount not claim after defaultReleaseTime
                claimableAmount = ((block.timestamp - defaultReleaseTime) * perSecondClaimableAmount) + tgeDateClaimbleAmount;
            } else {
                if (kolsUser.updateLastClaimTimestamp <= defaultReleaseTime) {
                    claimableAmount = (block.timestamp - defaultReleaseTime) * perSecondClaimableAmount;
                } else {
                    claimableAmount = (block.timestamp - kolsUser.updateLastClaimTimestamp) * perSecondClaimableAmount;
                }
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

    function setPublicInvest(address[] calldata _address, uint256[] calldata _claimableAmount) external onlyOwner {
        if (_address.length != _claimableAmount.length) revert LengthNotMatch();
        for (uint256 i; i < _address.length; i++) {
            User storage publicUser = publicInvestorInfo[_address[i]];
            publicUser.userTotalClaimableAmount = _claimableAmount[i];
            publicTotalClaimableAmount += _claimableAmount[i];
        }
    }

    function publicClaimablePlx(address _user) public view returns (uint256) {
        User memory publicUser = publicInvestorInfo[_user];
        uint256 tgeDateClaimbleAmount = (publicUser.userTotalClaimableAmount * 20) / 100; // nonLockup amount 15%
        uint256 remainClaimableAmount = publicUser.userTotalClaimableAmount - tgeDateClaimbleAmount;
        uint256 claimableAmount;

        if (block.timestamp >= TGETimestamp && block.timestamp < defaultReleaseTime) {
            // at TGE day claim
            if (publicUser.updateLastClaimTimestamp != 0) revert AlreadyClaimed();
            claimableAmount = tgeDateClaimbleAmount; // kols user total claimable amount of 15%
        } else if (block.timestamp >= defaultReleaseTime && block.timestamp < defaultReleaseTime + _calculmonth(5)) {
            // after 5month
            if (publicUser.userTotalClaimed >= publicUser.userTotalClaimableAmount) revert WholeClaimed();
            uint256 perSecondClaimableAmount = remainClaimableAmount / _calculmonth(5);

            if (publicUser.updateLastClaimTimestamp == 0) {
                // if TGE amount not claim after defaultReleaseTime
                claimableAmount = ((block.timestamp - defaultReleaseTime) * perSecondClaimableAmount) + tgeDateClaimbleAmount;
            } else {
                if (publicUser.updateLastClaimTimestamp <= defaultReleaseTime) {
                    claimableAmount = (block.timestamp - defaultReleaseTime) * perSecondClaimableAmount;
                } else {
                    claimableAmount = (block.timestamp - publicUser.updateLastClaimTimestamp) * perSecondClaimableAmount;
                }
            }
        } else if (block.timestamp >= defaultReleaseTime + _calculmonth(5)) {
            if (publicUser.updateLastClaimTimestamp == 0) {
                claimableAmount = publicUser.userTotalClaimableAmount;
            } else {
                if (publicUser.userTotalClaimed >= publicUser.userTotalClaimableAmount) revert WholeClaimed();
                claimableAmount = publicUser.userTotalClaimableAmount - publicUser.userTotalClaimed;
            }
        } else {
            revert OutofRange();
        }
        return claimableAmount;
    }

    function publicClaimPlx() external nonReentrant whenNotPaused {
        User storage publicUser = publicInvestorInfo[msg.sender];
        if (publicUser.userTotalClaimableAmount == 0) revert NotInvestor();
        uint256 claimableAmount = publicClaimablePlx(msg.sender);
        if (claimableAmount == 0) revert EmptyTokenClaim();
        publicUser.userTotalClaimed += claimableAmount;
        publicUser.updateLastClaimTimestamp = block.timestamp;
        PLEXUS.safeTransfer(msg.sender, claimableAmount);
        emit Claim(msg.sender, claimableAmount, block.timestamp);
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
            if (airdropTotalClaimable > AIRDROP_TOTAL_SUPPLY * PLX_ACC_PRECISION) revert ExceedAmount();
        }
    }

    function airdropUserClaimablePlx(address _user) public view returns (uint256) {
        User memory airdropUser = AirdropUserInfo[_user];

        uint256 userTotalClaimableAmount;
        uint256 userTotalClaimed;
        if (airdropUser.updateLastClaimTimestamp == 0) {
            userTotalClaimed = OldAirdrop(oldAddress).AirdropUserInfo(_user).airdropUserTotalClaimed;
            userTotalClaimableAmount = OldAirdrop(oldAddress).AirdropUserInfo(_user).airdropUserTotalClaimable;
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

    function oldAirdropInfo(address user) public view returns (OldAirdrop.AirdropUser memory) {
        return OldAirdrop(oldAddress).AirdropUserInfo(user);
    }

    function airdropUserClaimPlx() external nonReentrant whenNotPaused {
        if (block.timestamp < TGETimestamp) revert NotYet();

        User storage airdropUser = AirdropUserInfo[msg.sender];
        if (airdropUser.updateLastClaimTimestamp == 0) {
            airdropUser.userTotalClaimableAmount = OldAirdrop(oldAddress).AirdropUserInfo(msg.sender).airdropUserTotalClaimable;
            airdropUser.userTotalClaimed = OldAirdrop(oldAddress).AirdropUserInfo(msg.sender).airdropUserTotalClaimed;
        }
        uint256 claimableAmount = airdropUserClaimablePlx(msg.sender);

        if (claimableAmount == 0) revert EmptyTokenClaim();
        PLEXUS.safeTransfer(msg.sender, claimableAmount);
        airdropUser.updateLastClaimTimestamp = block.timestamp;
        airdropUser.userTotalClaimed += claimableAmount;
        airdropTotalClaimed += claimableAmount;
    }

    // ========

    function setEcoInvest(address[] calldata _address, uint256[] calldata _claimableAmount) external onlyOwner {
        if (_address.length != _claimableAmount.length) revert LengthNotMatch();
        for (uint256 i; i < _address.length; i++) {
            User storage ecoUser = ecoInvestorInfo[_address[i]];
            ecoUser.userTotalClaimableAmount = _claimableAmount[i];
            ecoTotalClaimableAmount += _claimableAmount[i];
        }
    }

    function ecoClaimablePlx(address _user) public view returns (uint256) {
        User memory ecoUser = ecoInvestorInfo[_user];
        if (ecoUser.userTotalClaimed >= ecoUser.userTotalClaimableAmount) revert WholeClaimed();
        uint256 claimableAmount;
        uint256 perSecondClaimableAmount = ecoUser.userTotalClaimableAmount / _calculmonth(36);
        if (block.timestamp >= TGETimestamp && block.timestamp < TGETimestamp + _calculmonth(36)) {
            if (ecoUser.updateLastClaimTimestamp == 0) {
                claimableAmount = (block.timestamp - TGETimestamp) * perSecondClaimableAmount;
            } else {
                claimableAmount = (block.timestamp - ecoUser.updateLastClaimTimestamp) * perSecondClaimableAmount;
            }
        } else if (block.timestamp >= TGETimestamp + _calculmonth(36)) {
            claimableAmount = ecoUser.userTotalClaimableAmount - ecoUser.userTotalClaimed;
        } else {
            revert OutofRange();
        }

        return claimableAmount;
    }

    function ecoClaimPlx() external nonReentrant whenNotPaused {
        if (block.timestamp < TGETimestamp) revert NotYet();
        User storage ecoUser = ecoInvestorInfo[msg.sender];

        uint256 claimableAmount = ecoClaimablePlx(msg.sender);

        if (claimableAmount == 0) revert EmptyTokenClaim();
        PLEXUS.safeTransfer(msg.sender, claimableAmount);
        ecoUser.updateLastClaimTimestamp = block.timestamp;
        ecoUser.userTotalClaimed += claimableAmount;
        emit Claim(msg.sender, claimableAmount, block.timestamp);
    }

    function setMarketingInvest(address[] calldata _address, uint256[] calldata _claimableAmount) external onlyOwner {
        if (_address.length != _claimableAmount.length) revert LengthNotMatch();
        for (uint256 i; i < _address.length; i++) {
            User storage marketingUser = marketingInvestorInfo[_address[i]];
            marketingUser.userTotalClaimableAmount = _claimableAmount[i];
            marketingTotalClaimableAmount += _claimableAmount[i];
        }
    }

    function marketingClaimablePlx(address _user) public view returns (uint256) {
        User memory marketingUser = marketingInvestorInfo[_user];
        if (marketingUser.userTotalClaimed >= marketingUser.userTotalClaimableAmount) revert WholeClaimed();
        uint256 claimableAmount;
        uint256 perSecondClaimableAmount = marketingUser.userTotalClaimableAmount / _calculmonth(48);
        if (block.timestamp >= TGETimestamp && block.timestamp < TGETimestamp + _calculmonth(48)) {
            if (marketingUser.updateLastClaimTimestamp == 0) {
                claimableAmount = (block.timestamp - TGETimestamp) * perSecondClaimableAmount;
            } else {
                claimableAmount = (block.timestamp - marketingUser.updateLastClaimTimestamp) * perSecondClaimableAmount;
            }
        } else if (block.timestamp >= TGETimestamp + _calculmonth(48)) {
            claimableAmount = marketingUser.userTotalClaimableAmount - marketingUser.userTotalClaimed;
        } else {
            revert OutofRange();
        }

        return claimableAmount;
    }

    function marketingClaimPlx() external nonReentrant whenNotPaused {
        if (block.timestamp < TGETimestamp) revert NotYet();
        User storage marketingUser = marketingInvestorInfo[msg.sender];

        uint256 claimableAmount = marketingClaimablePlx(msg.sender);

        if (claimableAmount == 0) revert EmptyTokenClaim();
        PLEXUS.safeTransfer(msg.sender, claimableAmount);
        marketingUser.updateLastClaimTimestamp = block.timestamp;
        marketingUser.userTotalClaimed += claimableAmount;
        emit Claim(msg.sender, claimableAmount, block.timestamp);
    }

    function setContributorInvest(address[] calldata _address, uint256[] calldata _claimableAmount) external onlyOwner {
        if (_address.length != _claimableAmount.length) revert LengthNotMatch();
        for (uint256 i; i < _address.length; i++) {
            User storage contributorUser = contributorInvestorInfo[_address[i]];
            contributorUser.userTotalClaimableAmount = _claimableAmount[i];
            contributorTotalClaimableAmount += _claimableAmount[i];
        }
    }

    function contributorClaimablePlx(address _user) public view returns (uint256) {
        User memory contributorUser = contributorInvestorInfo[_user];
        if (contributorUser.userTotalClaimed >= contributorUser.userTotalClaimableAmount) revert WholeClaimed();
        uint256 claimableAmount;
        uint256 perSecondClaimableAmount = contributorUser.userTotalClaimableAmount / _calculmonth(48);
        if (block.timestamp >= TGETimestamp && block.timestamp < TGETimestamp + _calculmonth(48)) {
            if (contributorUser.updateLastClaimTimestamp == 0) {
                claimableAmount = (block.timestamp - TGETimestamp) * perSecondClaimableAmount;
            } else {
                claimableAmount = (block.timestamp - contributorUser.updateLastClaimTimestamp) * perSecondClaimableAmount;
            }
        } else if (block.timestamp >= TGETimestamp + _calculmonth(48)) {
            claimableAmount = contributorUser.userTotalClaimableAmount - contributorUser.userTotalClaimed;
        } else {
            revert OutofRange();
        }

        return claimableAmount;
    }

    function contributorClaimPlx() external nonReentrant whenNotPaused {
        if (block.timestamp < TGETimestamp) revert NotYet();
        User storage contriutorUser = contributorInvestorInfo[msg.sender];
        uint256 claimableAmount = contributorClaimablePlx(msg.sender);
        if (claimableAmount == 0) revert EmptyTokenClaim();
        contriutorUser.updateLastClaimTimestamp = block.timestamp;
        contriutorUser.userTotalClaimed += claimableAmount;
        PLEXUS.safeTransfer(msg.sender, claimableAmount);
        emit Claim(msg.sender, claimableAmount, block.timestamp);
    }

    function setAdvisorInvest(address[] calldata _address, uint256[] calldata _claimableAmount) external onlyOwner {
        if (_address.length != _claimableAmount.length) revert LengthNotMatch();
        for (uint256 i; i < _address.length; i++) {
            User storage advisorUser = advisorInvestorInfo[_address[i]];
            advisorUser.userTotalClaimableAmount = _claimableAmount[i];
            advisorTotalClaimableAmount += _claimableAmount[i];
        }
    }

    function advisorClaimablePlx(address _user) public view returns (uint256) {
        User memory advisorUser = advisorInvestorInfo[_user];
        if (advisorUser.userTotalClaimed >= advisorUser.userTotalClaimableAmount) revert WholeClaimed();
        uint256 claimableAmount;
        uint256 perSecondClaimableAmount = advisorUser.userTotalClaimableAmount / _calculmonth(18);

        if (block.timestamp > advisorReleaseTime && block.timestamp < advisorReleaseTime + _calculmonth(18)) {
            if (advisorUser.updateLastClaimTimestamp == 0) {
                claimableAmount = (block.timestamp - advisorReleaseTime) * perSecondClaimableAmount;
            } else {
                claimableAmount = (block.timestamp - advisorUser.updateLastClaimTimestamp) * perSecondClaimableAmount;
            }
        } else if (block.timestamp > advisorReleaseTime + _calculmonth(18)) {
            claimableAmount = advisorUser.userTotalClaimableAmount - advisorUser.userTotalClaimed;
        } else {
            revert OutofRange();
        }

        return claimableAmount;
    }

    function advisorClaimPlx() external nonReentrant whenNotPaused {
        if (block.timestamp < advisorReleaseTime) revert NotYet();
        User storage advisorUser = advisorInvestorInfo[msg.sender];
        uint256 claimableAmount = advisorClaimablePlx(msg.sender);
        if (claimableAmount == 0) revert EmptyTokenClaim();
        advisorUser.updateLastClaimTimestamp = block.timestamp;
        advisorUser.userTotalClaimed += claimableAmount;
        PLEXUS.safeTransfer(msg.sender, claimableAmount);
        emit Claim(msg.sender, claimableAmount, block.timestamp);
    }

    function setTeamInvest(address[] calldata _address, uint256[] calldata _claimableAmount) external onlyOwner {
        if (_address.length != _claimableAmount.length) revert LengthNotMatch();
        for (uint256 i; i < _address.length; i++) {
            User storage teamUser = teamInvestorInfo[_address[i]];
            teamUser.userTotalClaimableAmount = _claimableAmount[i];
            teamTotalClaimableAmount += _claimableAmount[i];
        }
    }

    function teamClaimablePlx(address _user) public view returns (uint256) {
        User memory teamUser = advisorInvestorInfo[_user];
        if (teamUser.userTotalClaimed >= teamUser.userTotalClaimableAmount) revert WholeClaimed();
        uint256 claimableAmount;
        uint256 perSecondClaimableAmount = teamUser.userTotalClaimableAmount / _calculmonth(26);

        if (block.timestamp > teamReleaseTime && block.timestamp < teamReleaseTime + _calculmonth(26)) {
            if (teamUser.updateLastClaimTimestamp == 0) {
                claimableAmount = (block.timestamp - teamReleaseTime) * perSecondClaimableAmount;
            } else {
                claimableAmount = (block.timestamp - teamUser.updateLastClaimTimestamp) * perSecondClaimableAmount;
            }
        } else if (block.timestamp > teamReleaseTime + _calculmonth(26)) {
            claimableAmount = teamUser.userTotalClaimableAmount - teamUser.userTotalClaimed;
        } else {
            revert OutofRange();
        }

        return claimableAmount;
    }

    function teamClaimPlx() external nonReentrant whenNotPaused {
        if (block.timestamp < teamReleaseTime) revert NotYet();
        User storage teamUser = teamInvestorInfo[msg.sender];
        uint256 claimableAmount = teamClaimablePlx(msg.sender);
        if (claimableAmount == 0) revert EmptyTokenClaim();
        teamUser.updateLastClaimTimestamp = block.timestamp;
        teamUser.userTotalClaimed += claimableAmount;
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
