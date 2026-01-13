// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.17;
import "./libraries/SafeERC20.sol";
import "@openzeppelin/contracts/security/Pausable.sol";
import {LengthNotMatch, AlreadyRegist, NotInvestor, AlreadyClaimed, WholeClaimed, EmptyTokenClaim, OutofRange, Faild, NotYet, ExceedAmount, NotMatchedAmount, ExceedTime, MoreTimeDelay, NotAirdropUser, TimeNotSet} from "./Errors.sol";
import "hardhat/console.sol";

interface IPlexusIDO {
    struct User {
        uint256 userTotalClaimableAmount;
        uint256 updateLastClaimTimestamp;
        uint256 userTotalClaimed;
    }

    function seedInvestorInfo(address _user) external view returns (User memory);
    function privateInvestorInfo(address _user) external view returns (User memory);
    function kolsInvestorInfo(address _user) external view returns (User memory);
    function publicInvestorInfo(address _user) external view returns (User memory);
    function ecoInvestorInfo(address _user) external view returns (User memory);
    function marketingInvestorInfo(address _user) external view returns (User memory);
    function contributorInvestorInfo(address _user) external view returns (User memory);
    function advisorInvestorInfo(address _user) external view returns (User memory);
    function teamInvestorInfo(address _user) external view returns (User memory);
    function TGETimestamp() external view returns (uint256);
}

contract NewPLXTotalAirdrop is Pausable {
    using SafeERC20 for IERC20;

    event Claim(address user, uint256 claimAmount, uint256 claimTime);
    event ChangeOwner(address oldOwner, address newOwner);
    event ChangeTGEtime(uint256 oldTime, uint256 newTime);

    IERC20 private immutable PLEXUS;

    address public owner;
    uint256 public plexusTotalAmount;
    uint256 public TGETimestamp;
    uint256 public claimStartTime;
    address public oldContract;

    uint256 public constant PLX_ACC_PRECISION = 1e18;

    uint256 public defaultReleaseTime;
    uint256 public advisorReleaseTime;
    uint256 public teamReleaseTime;

    uint256 public airdropTotalClaimed;
    uint256 public airdropTotalClaimable;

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
    mapping(address => address) private etcUserMapping;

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

    constructor(address _plxAddress, address _oldContract) {
        PLEXUS = IERC20(_plxAddress);
        oldContract = _oldContract;
        owner = msg.sender;
        TGETimestamp = IPlexusIDO(oldContract).TGETimestamp();
        setLockupTimestamp();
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

    function init(uint256 _plxTotalAmount, uint256 _tgeDate) external onlyOwner {
        plexusTotalAmount = _plxTotalAmount;
        TGETimestamp = _tgeDate;
    }

    function setTGEtime(uint256 _tgeDate) external onlyOwner {
        emit ChangeTGEtime(TGETimestamp, _tgeDate);
        TGETimestamp = _tgeDate;
    }

    function setLockupTimestamp() public onlyOwner {
        if (TGETimestamp == 0) revert TimeNotSet();
        defaultReleaseTime = TGETimestamp + _calculmonth(1);
        advisorReleaseTime = TGETimestamp + _calculmonth(6);
        teamReleaseTime = TGETimestamp + _calculmonth(8);
    }

    function callPlxBalance() public view returns (uint256) {
        return PLEXUS.balanceOf(address(this));
    }

    function compareStrings(string memory a, string memory b) internal pure returns (bool) {
        return (keccak256(abi.encodePacked(a)) == keccak256(abi.encodePacked(b)));
    }

    function setUserInfo(address[] memory baseUser, address[] memory changeUser) external onlyOwner {
        require(baseUser.length == changeUser.length);
        for (uint i; i < baseUser.length; i++) {
            etcUserMapping[changeUser[i]] = baseUser[i];
        }
    }

    function userInfo(string memory name, address _user) external view returns (uint256 total, uint256 claimable, uint256 claimed) {
        if (compareStrings(name, "seed")) {
            User memory user = seedInvestorInfo[_user];
            if (user.updateLastClaimTimestamp == 0) {
                user.userTotalClaimed = IPlexusIDO(oldContract).seedInvestorInfo(_user).userTotalClaimed;
                user.userTotalClaimableAmount = IPlexusIDO(oldContract).seedInvestorInfo(_user).userTotalClaimableAmount;
            }
            total = user.userTotalClaimableAmount;
            claimed = user.userTotalClaimed;
            claimable = seedClaimablePlx(_user);
        } else if (compareStrings(name, "private")) {
            User memory user = privateInvestorInfo[_user];
            if (user.updateLastClaimTimestamp == 0) {
                user.userTotalClaimed = IPlexusIDO(oldContract).privateInvestorInfo(_user).userTotalClaimed;
                user.userTotalClaimableAmount = IPlexusIDO(oldContract).privateInvestorInfo(_user).userTotalClaimableAmount;
            }
            total = user.userTotalClaimableAmount;
            claimed = user.userTotalClaimed;
            claimable = privateClaimablePlx(_user);
        } else if (compareStrings(name, "kols")) {
            User memory user = kolsInvestorInfo[_user];
            if (user.updateLastClaimTimestamp == 0) {
                user.userTotalClaimed = IPlexusIDO(oldContract).kolsInvestorInfo(_user).userTotalClaimed;
                user.userTotalClaimableAmount = IPlexusIDO(oldContract).kolsInvestorInfo(_user).userTotalClaimableAmount;
            }
            total = user.userTotalClaimableAmount;
            claimable = kolsClaimablePlx(_user);
            claimed = user.userTotalClaimed;
        } else if (compareStrings(name, "public")) {
            User memory user = publicInvestorInfo[_user];
            if (user.updateLastClaimTimestamp == 0) {
                user.userTotalClaimed = IPlexusIDO(oldContract).publicInvestorInfo(_user).userTotalClaimed;
                user.userTotalClaimableAmount = IPlexusIDO(oldContract).publicInvestorInfo(_user).userTotalClaimableAmount;
            }
            total = user.userTotalClaimableAmount;
            claimable = publicClaimablePlx(_user);
            claimed = user.userTotalClaimed;
        } else if (compareStrings(name, "eco")) {
            User memory user = ecoInvestorInfo[_user];
            total = user.userTotalClaimableAmount;
            claimable = ecoClaimablePlx(_user);
            claimed = user.userTotalClaimed;
        } else if (compareStrings(name, "marketing")) {
            User memory user = marketingInvestorInfo[_user];
            if (user.updateLastClaimTimestamp == 0) {
                user.userTotalClaimed = IPlexusIDO(oldContract).marketingInvestorInfo(etcUserMapping[_user]).userTotalClaimed;
                user.userTotalClaimableAmount = IPlexusIDO(oldContract).marketingInvestorInfo(etcUserMapping[_user]).userTotalClaimableAmount;
            }
            total = user.userTotalClaimableAmount;
            claimable = marketingClaimablePlx(_user);
            claimed = user.userTotalClaimed;
        } else if (compareStrings(name, "contributor")) {
            User memory user = contributorInvestorInfo[_user];
            if (user.updateLastClaimTimestamp == 0) {
                user.userTotalClaimed = IPlexusIDO(oldContract).contributorInvestorInfo(etcUserMapping[_user]).userTotalClaimed;
                user.userTotalClaimableAmount = IPlexusIDO(oldContract).contributorInvestorInfo(etcUserMapping[_user]).userTotalClaimableAmount;
            }
            total = user.userTotalClaimableAmount;
            claimable = contributorClaimablePlx(_user);
            claimed = user.userTotalClaimed;
        } else if (compareStrings(name, "advisor")) {
            User memory user = advisorInvestorInfo[_user];
            if (user.updateLastClaimTimestamp == 0) {
                user.userTotalClaimed = IPlexusIDO(oldContract).advisorInvestorInfo(etcUserMapping[_user]).userTotalClaimed;
                user.userTotalClaimableAmount = IPlexusIDO(oldContract).advisorInvestorInfo(etcUserMapping[_user]).userTotalClaimableAmount;
            }
            total = user.userTotalClaimableAmount;
            claimable = advisorClaimablePlx(_user);
            claimed = user.userTotalClaimed;
        } else if (compareStrings(name, "team")) {
            User memory user = teamInvestorInfo[_user];
            if (user.updateLastClaimTimestamp == 0) {
                user.userTotalClaimed = IPlexusIDO(oldContract).teamInvestorInfo(etcUserMapping[_user]).userTotalClaimed;
                user.userTotalClaimableAmount = IPlexusIDO(oldContract).teamInvestorInfo(etcUserMapping[_user]).userTotalClaimableAmount;
            }
            total = user.userTotalClaimableAmount;
            claimable = teamClaimablePlx(_user);
            claimed = user.userTotalClaimed;
        } else {
            revert("This is an airdrop that doesn't exist.");
        }
    }

    function seedClaimablePlx(address _user) public view returns (uint256) {
        User memory seedUser = seedInvestorInfo[_user];

        if (seedUser.updateLastClaimTimestamp == 0) {
            seedUser.userTotalClaimableAmount = IPlexusIDO(oldContract).seedInvestorInfo(_user).userTotalClaimableAmount;
            seedUser.userTotalClaimed = IPlexusIDO(oldContract).seedInvestorInfo(_user).userTotalClaimed;
            seedUser.updateLastClaimTimestamp = IPlexusIDO(oldContract).seedInvestorInfo(_user).updateLastClaimTimestamp;
        }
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

    function seedClaimPlx() external whenNotPaused {
        if (block.timestamp < claimStartTime) revert NotYet();
        User storage seedUser = seedInvestorInfo[msg.sender];
        if (seedUser.updateLastClaimTimestamp == 0) {
            seedUser.userTotalClaimableAmount = IPlexusIDO(oldContract).seedInvestorInfo(msg.sender).userTotalClaimableAmount;
            seedUser.userTotalClaimed = IPlexusIDO(oldContract).seedInvestorInfo(msg.sender).userTotalClaimed;
            seedUser.updateLastClaimTimestamp = IPlexusIDO(oldContract).seedInvestorInfo(msg.sender).updateLastClaimTimestamp;
        }
        if (seedUser.userTotalClaimableAmount == 0) revert NotInvestor();
        uint256 claimableAmount = seedClaimablePlx(msg.sender);
        if (claimableAmount == 0) revert EmptyTokenClaim();
        seedUser.userTotalClaimed += claimableAmount;
        seedUser.updateLastClaimTimestamp = block.timestamp;
        PLEXUS.safeTransfer(msg.sender, claimableAmount);
        emit Claim(msg.sender, claimableAmount, block.timestamp);
    }

    function privateClaimablePlx(address _user) public view returns (uint256) {
        User memory privateUser = privateInvestorInfo[_user];
        if (privateUser.updateLastClaimTimestamp == 0) {
            privateUser.userTotalClaimableAmount = IPlexusIDO(oldContract).privateInvestorInfo(_user).userTotalClaimableAmount;
            privateUser.userTotalClaimed = IPlexusIDO(oldContract).privateInvestorInfo(_user).userTotalClaimed;
            privateUser.updateLastClaimTimestamp = IPlexusIDO(oldContract).privateInvestorInfo(_user).updateLastClaimTimestamp;
        }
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

    function privateClaimPlx() external whenNotPaused {
        if (block.timestamp < claimStartTime) revert NotYet();
        User storage privateUser = privateInvestorInfo[msg.sender];
        if (privateUser.updateLastClaimTimestamp == 0) {
            privateUser.userTotalClaimableAmount = IPlexusIDO(oldContract).privateInvestorInfo(msg.sender).userTotalClaimableAmount;
            privateUser.userTotalClaimed = IPlexusIDO(oldContract).privateInvestorInfo(msg.sender).userTotalClaimed;
            privateUser.updateLastClaimTimestamp = IPlexusIDO(oldContract).privateInvestorInfo(msg.sender).updateLastClaimTimestamp;
        }
        if (privateUser.userTotalClaimableAmount == 0) revert NotInvestor();
        uint256 claimableAmount = privateClaimablePlx(msg.sender);
        if (claimableAmount == 0) revert EmptyTokenClaim();
        privateUser.userTotalClaimed += claimableAmount;
        privateUser.updateLastClaimTimestamp = block.timestamp;
        PLEXUS.safeTransfer(msg.sender, claimableAmount);
        emit Claim(msg.sender, claimableAmount, block.timestamp);
    }

    function kolsClaimablePlx(address _user) public view returns (uint256) {
        User memory kolsUser = kolsInvestorInfo[_user];
        if (kolsUser.updateLastClaimTimestamp == 0) {
            kolsUser.userTotalClaimableAmount = IPlexusIDO(oldContract).kolsInvestorInfo(_user).userTotalClaimableAmount;
            kolsUser.userTotalClaimed = IPlexusIDO(oldContract).kolsInvestorInfo(_user).userTotalClaimed;
            kolsUser.updateLastClaimTimestamp = IPlexusIDO(oldContract).kolsInvestorInfo(_user).updateLastClaimTimestamp;
        }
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

    function kolsClaimPlx() external whenNotPaused {
        if (block.timestamp < claimStartTime) revert NotYet();
        User storage kolsUser = kolsInvestorInfo[msg.sender];
        if (kolsUser.updateLastClaimTimestamp == 0) {
            kolsUser.userTotalClaimableAmount = IPlexusIDO(oldContract).kolsInvestorInfo(msg.sender).userTotalClaimableAmount;
            kolsUser.userTotalClaimed = IPlexusIDO(oldContract).kolsInvestorInfo(msg.sender).userTotalClaimed;
            kolsUser.updateLastClaimTimestamp = IPlexusIDO(oldContract).kolsInvestorInfo(msg.sender).updateLastClaimTimestamp;
        }
        if (kolsUser.userTotalClaimableAmount == 0) revert NotInvestor();
        uint256 claimableAmount = kolsClaimablePlx(msg.sender);
        if (claimableAmount == 0) revert EmptyTokenClaim();
        kolsUser.userTotalClaimed += claimableAmount;
        kolsUser.updateLastClaimTimestamp = block.timestamp;
        PLEXUS.safeTransfer(msg.sender, claimableAmount);
        emit Claim(msg.sender, claimableAmount, block.timestamp);
    }

    function publicClaimablePlx(address _user) public view returns (uint256) {
        User memory publicUser = publicInvestorInfo[_user];
        if (publicUser.updateLastClaimTimestamp == 0) {
            publicUser.userTotalClaimableAmount = IPlexusIDO(oldContract).publicInvestorInfo(_user).userTotalClaimableAmount;
            publicUser.userTotalClaimed = IPlexusIDO(oldContract).publicInvestorInfo(_user).userTotalClaimed;
            publicUser.updateLastClaimTimestamp = IPlexusIDO(oldContract).publicInvestorInfo(_user).updateLastClaimTimestamp;
        }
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

    function publicClaimPlx() external whenNotPaused {
        if (block.timestamp < claimStartTime) revert NotYet();
        User storage publicUser = publicInvestorInfo[msg.sender];
        if (publicUser.updateLastClaimTimestamp == 0) {
            publicUser.userTotalClaimableAmount = IPlexusIDO(oldContract).publicInvestorInfo(msg.sender).userTotalClaimableAmount;
            publicUser.userTotalClaimed = IPlexusIDO(oldContract).publicInvestorInfo(msg.sender).userTotalClaimed;
            publicUser.updateLastClaimTimestamp = IPlexusIDO(oldContract).publicInvestorInfo(msg.sender).updateLastClaimTimestamp;
        }
        if (publicUser.userTotalClaimableAmount == 0) revert NotInvestor();
        uint256 claimableAmount = publicClaimablePlx(msg.sender);
        if (claimableAmount == 0) revert EmptyTokenClaim();
        publicUser.userTotalClaimed += claimableAmount;
        publicUser.updateLastClaimTimestamp = block.timestamp;
        PLEXUS.safeTransfer(msg.sender, claimableAmount);
        emit Claim(msg.sender, claimableAmount, block.timestamp);
    }

    function setEcoUser(address[] memory _user, uint256[] memory amount) external onlyOwner {
        for (uint i; i < _user.length; i++) {
            User storage user = ecoInvestorInfo[_user[i]];
            user.userTotalClaimableAmount = amount[i];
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

    function ecoClaimPlx() external whenNotPaused {
        if (block.timestamp < claimStartTime) revert NotYet();
        User storage ecoUser = ecoInvestorInfo[msg.sender];

        uint256 claimableAmount = ecoClaimablePlx(msg.sender);

        if (claimableAmount == 0) revert EmptyTokenClaim();
        PLEXUS.safeTransfer(msg.sender, claimableAmount);
        ecoUser.updateLastClaimTimestamp = block.timestamp;
        ecoUser.userTotalClaimed += claimableAmount;
        emit Claim(msg.sender, claimableAmount, block.timestamp);
    }

    function marketingClaimablePlx(address _user) public view returns (uint256) {
        User memory marketingUser = marketingInvestorInfo[_user];
        if (marketingUser.updateLastClaimTimestamp == 0) {
            marketingUser.userTotalClaimableAmount = IPlexusIDO(oldContract).marketingInvestorInfo(etcUserMapping[_user]).userTotalClaimableAmount;
            marketingUser.userTotalClaimed = IPlexusIDO(oldContract).marketingInvestorInfo(etcUserMapping[_user]).userTotalClaimed;
            marketingUser.updateLastClaimTimestamp = IPlexusIDO(oldContract).marketingInvestorInfo(etcUserMapping[_user]).updateLastClaimTimestamp;
        }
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

    function marketingClaimPlx() external whenNotPaused {
        if (block.timestamp < claimStartTime) revert NotYet();
        User storage marketingUser = marketingInvestorInfo[msg.sender];
        if (marketingUser.updateLastClaimTimestamp == 0) {
            marketingUser.userTotalClaimableAmount = IPlexusIDO(oldContract)
                .marketingInvestorInfo(etcUserMapping[msg.sender])
                .userTotalClaimableAmount;
            marketingUser.userTotalClaimed = IPlexusIDO(oldContract).marketingInvestorInfo(etcUserMapping[msg.sender]).userTotalClaimed;
            marketingUser.updateLastClaimTimestamp = IPlexusIDO(oldContract)
                .marketingInvestorInfo(etcUserMapping[msg.sender])
                .updateLastClaimTimestamp;
        }

        uint256 claimableAmount = marketingClaimablePlx(msg.sender);

        if (claimableAmount == 0) revert EmptyTokenClaim();
        PLEXUS.safeTransfer(msg.sender, claimableAmount);
        marketingUser.updateLastClaimTimestamp = block.timestamp;
        marketingUser.userTotalClaimed += claimableAmount;
        emit Claim(msg.sender, claimableAmount, block.timestamp);
    }

    function contributorClaimablePlx(address _user) public view returns (uint256) {
        User memory contributorUser = contributorInvestorInfo[_user];
        if (contributorUser.updateLastClaimTimestamp == 0) {
            contributorUser.userTotalClaimableAmount = IPlexusIDO(oldContract)
                .contributorInvestorInfo(etcUserMapping[_user])
                .userTotalClaimableAmount;
            contributorUser.userTotalClaimed = IPlexusIDO(oldContract).contributorInvestorInfo(etcUserMapping[_user]).userTotalClaimed;
            contributorUser.updateLastClaimTimestamp = IPlexusIDO(oldContract)
                .contributorInvestorInfo(etcUserMapping[_user])
                .updateLastClaimTimestamp;
        }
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

    function contributorClaimPlx() external whenNotPaused {
        if (block.timestamp < claimStartTime) revert NotYet();
        User storage contributorUser = contributorInvestorInfo[msg.sender];
        if (contributorUser.updateLastClaimTimestamp == 0) {
            contributorUser.userTotalClaimableAmount = IPlexusIDO(oldContract)
                .contributorInvestorInfo(etcUserMapping[msg.sender])
                .userTotalClaimableAmount;
            contributorUser.userTotalClaimed = IPlexusIDO(oldContract).contributorInvestorInfo(etcUserMapping[msg.sender]).userTotalClaimed;
            contributorUser.updateLastClaimTimestamp = IPlexusIDO(oldContract)
                .contributorInvestorInfo(etcUserMapping[msg.sender])
                .updateLastClaimTimestamp;
        }
        uint256 claimableAmount = contributorClaimablePlx(msg.sender);
        if (claimableAmount == 0) revert EmptyTokenClaim();
        contributorUser.updateLastClaimTimestamp = block.timestamp;
        contributorUser.userTotalClaimed += claimableAmount;
        PLEXUS.safeTransfer(msg.sender, claimableAmount);
        emit Claim(msg.sender, claimableAmount, block.timestamp);
    }

    function advisorClaimablePlx(address _user) public view returns (uint256) {
        User memory advisorUser = advisorInvestorInfo[_user];
        if (advisorUser.updateLastClaimTimestamp == 0) {
            advisorUser.userTotalClaimableAmount = IPlexusIDO(oldContract).advisorInvestorInfo(etcUserMapping[_user]).userTotalClaimableAmount;
            advisorUser.userTotalClaimed = IPlexusIDO(oldContract).advisorInvestorInfo(etcUserMapping[_user]).userTotalClaimed;
            advisorUser.updateLastClaimTimestamp = IPlexusIDO(oldContract).advisorInvestorInfo(etcUserMapping[_user]).updateLastClaimTimestamp;
        }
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

    function advisorClaimPlx() external whenNotPaused {
        if (block.timestamp < claimStartTime) revert NotYet();
        if (block.timestamp < advisorReleaseTime) revert NotYet();
        User storage advisorUser = advisorInvestorInfo[msg.sender];
        if (advisorUser.updateLastClaimTimestamp == 0) {
            advisorUser.userTotalClaimableAmount = IPlexusIDO(oldContract).advisorInvestorInfo(etcUserMapping[msg.sender]).userTotalClaimableAmount;
            advisorUser.userTotalClaimed = IPlexusIDO(oldContract).advisorInvestorInfo(etcUserMapping[msg.sender]).userTotalClaimed;
            advisorUser.updateLastClaimTimestamp = IPlexusIDO(oldContract).advisorInvestorInfo(etcUserMapping[msg.sender]).updateLastClaimTimestamp;
        }
        uint256 claimableAmount = advisorClaimablePlx(msg.sender);
        if (claimableAmount == 0) revert EmptyTokenClaim();
        advisorUser.updateLastClaimTimestamp = block.timestamp;
        advisorUser.userTotalClaimed += claimableAmount;
        PLEXUS.safeTransfer(msg.sender, claimableAmount);
        emit Claim(msg.sender, claimableAmount, block.timestamp);
    }

    function teamClaimablePlx(address _user) public view returns (uint256) {
        User memory teamUser = teamInvestorInfo[_user];
        if (teamUser.updateLastClaimTimestamp == 0) {
            teamUser.userTotalClaimableAmount = IPlexusIDO(oldContract).teamInvestorInfo(etcUserMapping[_user]).userTotalClaimableAmount;
            teamUser.userTotalClaimed = IPlexusIDO(oldContract).teamInvestorInfo(etcUserMapping[_user]).userTotalClaimed;
            teamUser.updateLastClaimTimestamp = IPlexusIDO(oldContract).teamInvestorInfo(etcUserMapping[_user]).updateLastClaimTimestamp;
        }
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

    function teamClaimPlx() external whenNotPaused {
        if (block.timestamp < claimStartTime) revert NotYet();
        if (block.timestamp < teamReleaseTime) revert NotYet();
        User storage teamUser = teamInvestorInfo[msg.sender];
        if (teamUser.updateLastClaimTimestamp == 0) {
            teamUser.userTotalClaimableAmount = IPlexusIDO(oldContract).teamInvestorInfo(etcUserMapping[msg.sender]).userTotalClaimableAmount;
            teamUser.userTotalClaimed = IPlexusIDO(oldContract).teamInvestorInfo(etcUserMapping[msg.sender]).userTotalClaimed;
            teamUser.updateLastClaimTimestamp = IPlexusIDO(oldContract).teamInvestorInfo(etcUserMapping[msg.sender]).updateLastClaimTimestamp;
        }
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
