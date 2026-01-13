# Plexus IDO Platform

<p align="center">
  <img src="https://img.shields.io/badge/Solidity-0.8.17-blue" alt="Solidity"/>
  <img src="https://img.shields.io/badge/Security-MultiSig-green" alt="Security"/>
  <img src="https://img.shields.io/badge/License-MIT-green" alt="License"/>
</p>

## 📖 Overview

토큰 에어드랍 및 베스팅 기능을 제공하는 IDO 플랫폼입니다. TGE(Token Generation Event) 이후 선형 베스팅으로 토큰을 배포합니다.

---

## 🎯 Features

- **TGE 즉시 해제**: 15% 즉시 클레임 가능
- **선형 베스팅**: 나머지 85%는 4개월간 선형 해제
- **실시간 클레임**: 초 단위 클레임 가능 수량 계산
- **멀티시그 보안**: 긴급 출금 시 3인 이상 서명 필요

---

## 📊 Vesting Schedule

```
100% ─────────────────────────────────────────────
                                              ╱
                                           ╱
                                        ╱
                                     ╱
                                  ╱
                               ╱   Linear Vesting (85%)
                            ╱
                         ╱
                      ╱
                   ╱
 15% ───────────╱
     │         │                              │
   TGE    Start Vesting                 End (4 months)
```

---

## 🏗️ Architecture

```
┌──────────────────────────────────────────────────────────┐
│                    PlexusIDO.sol                         │
├──────────────────────────────────────────────────────────┤
│                                                          │
│  ┌─────────────────┐     ┌─────────────────────────┐    │
│  │   TGE Release   │     │   Linear Vesting        │    │
│  │      15%        │────▶│   85% over 4 months     │    │
│  └─────────────────┘     └─────────────────────────┘    │
│                                                          │
│  ┌─────────────────────────────────────────────────┐    │
│  │              Security Features                   │    │
│  │  • Multi-sig Emergency Withdraw (3+ signers)    │    │
│  │  • Time Lock (10 min after signing)             │    │
│  │  • Pausable                                      │    │
│  └─────────────────────────────────────────────────┘    │
│                                                          │
└──────────────────────────────────────────────────────────┘
```

---

## 🔧 Core Implementation

### Claimable Amount Calculation

```solidity
function airdropUserClaimablePlx(address _user) public view returns (uint256) {
    User memory airdropUser = AirdropUserInfo[_user];
    
    // TGE 15% immediate release
    uint256 tgeDateClaimbleAmount = (userTotalClaimableAmount * 150) / 1000;
    uint256 remainClaimableAmount = userTotalClaimableAmount - tgeDateClaimbleAmount;
    
    // Per-second claimable calculation
    uint256 perSecondClaimableToken = remainClaimableAmount / defaultReleaseTime;
    
    if (block.timestamp >= TGETimestamp && block.timestamp < defaultReleaseTime) {
        if (airdropUser.updateLastClaimTimestamp == 0) {
            // First claim: TGE + elapsed time
            claimableAmount = tgeDateClaimbleAmount + 
                ((block.timestamp - TGETimestamp) * perSecondClaimableToken);
        } else {
            // Subsequent claims: since last claim
            claimableAmount = (block.timestamp - airdropUser.updateLastClaimTimestamp) 
                * perSecondClaimableToken;
        }
    } else if (block.timestamp >= defaultReleaseTime) {
        // Vesting complete: remaining balance
        claimableAmount = userTotalClaimableAmount - userTotalClaimed;
    }
    
    return claimableAmount;
}
```

### Multi-Sig Emergency Withdraw

```solidity
function emergencyWithdraw() external onlyOwner {
    uint256 length = signerList.length;
    
    // Verify all signers confirmed within 10 minutes
    for (uint256 i; i < length; i++) {
        if (confirmTime[signerList[i]] + 600 < block.timestamp) 
            revert ExceedTime();
    }
    
    PLEXUS.safeTransfer(owner, callPlxBalance());
}

function signerConfirm() external {
    // Only registered signers can confirm
    bool check;
    for (uint256 i; i < signerList.length; i++) {
        if (msg.sender == signerList[i]) {
            check = true;
            break;
        }
    }
    require(check);
    confirmTime[msg.sender] = block.timestamp;
}
```

---

## 📁 Project Structure

```
contracts/
├── PlexusIDO.sol           # Main IDO contract
├── NewPlexusIDO_202311.sol # Updated version
├── AirdropPLX.sol          # Airdrop distribution
├── NewKolsIDO.sol          # KOL allocation
├── NewTeamAirdrop.sol      # Team allocation
├── Token.sol               # Test token
└── libraries/
    └── SafeERC20.sol
```

---

## 🔒 Security Features

| Feature | Description |
|---------|-------------|
| Multi-Sig | 3+ signers required for emergency withdraw |
| Time Lock | 10 minute window after signing |
| Pausable | Contract can be paused in emergencies |
| ReentrancyGuard | Protection against reentrancy attacks |

---

## 🚀 Getting Started

```bash
# Install
yarn install

# Compile
npx hardhat compile

# Test
npx hardhat test

# Deploy
npx hardhat run scripts/deploy.js --network <network>
```

---

## 📝 License

MIT License

---

## 👤 Author

**Daniel Kim (김임홍)**
- Email: daniel.kiming@gmail.com
- GitHub: [@KIM-IMHONG](https://github.com/KIM-IMHONG)
