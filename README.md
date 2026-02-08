# ⛓️ StakingApp

![Ethereum](https://img.shields.io/badge/Ethereum-Blockchain-3C3C3D?logo=ethereum&logoColor=white)
![Solidity](https://img.shields.io/badge/Solidity-%5E0.8.x-363636?logo=solidity)
![Foundry](https://img.shields.io/badge/Built%20with-Foundry-black)
![License](https://img.shields.io/badge/License-Unlicensed-lightgrey)

StakingApp is a decentralized **staking protocol** where users stake the platform's native token and earn **Ether (ETH) rewards over time**.

The protocol is designed to be simple, flexible, and educational, focusing on how staking, reward accrual, and time-based locking mechanisms work in Solidity.

---

## 🧠 What Does This Application Do?

This application allows users to:

- Stake **only the platform’s native ERC‑20 token**
- Earn **rewards denominated in Ether (ETH)** over time
- Claim rewards **only after a lock period has passed**
- Unstake their tokens **at any moment**
- Lose pending rewards if they unstake before claiming

There is **no minimum staking period**, but rewards are only generated while tokens remain staked and can only be claimed after the lock period.

---

## 🏗️ How the Protocol Works

### 1️⃣ Staking
- Users stake the platform token into the staking contract.
- Once staked, the protocol starts accounting time for reward generation.

### 2️⃣ Reward Generation
- Rewards are generated progressively over time.
- Rewards are paid **in Ether**, not in the staked token.
- The longer tokens remain staked, the more rewards accumulate.

### 3️⃣ Lock Period
- Even if rewards are generated, they **cannot be claimed immediately**.
- A predefined **lock period** must pass before rewards become claimable.
- This incentivizes longer-term staking behavior.

### 4️⃣ Unstaking
- Users may unstake **at any time**.
- If a user unstakes **before claiming rewards**, all pending rewards are forfeited.
- Unstaking stops reward generation immediately.

---

## 🛣️ Roadmap & Next Releases

### ✅ Phase 1 — Current Version
- Single-token staking (platform token only)
- Time-based reward generation
- Rewards paid in **Ether (ETH)**
- Reward claim lock period
- No minimum staking duration
- Unstake available at any time (pending rewards are forfeited)

---

### 🚀 Phase 2 — Planned Enhancements
- Support for **multiple staking tokens**
- Different **ROI rates per token**
- Rewards paid in the **platform native token**
- Improved reward calculation logic

---

### 🌐 Phase 3 — Future Vision
- Integration with **oracles**
- Connection with **external DeFi platforms**
- Generation of **real yield / real ROI**
- More advanced and sustainable reward mechanisms

---

## 📦 Project Structure

```text
.
├── lib/
├── script/
├── src/
└── test/
```

- `src/` — Staking smart contracts  
- `test/` — Unit and integration tests  
- `script/` — Deployment scripts  
- `lib/` — Dependencies  

---

## 🛠 Tech Stack

- **Solidity** — Smart contract implementation  
- **Foundry** — Development and testing framework  
- **Forge** — Compilation and test runner  
- **Ethereum** — Blockchain for execution and settlement  

---

## 🚀 Getting Started

### Prerequisites

- **Foundry**

---

## 🧪 Build and Test

### Compile contracts

```bash
forge build
```

### Run tests

```bash
forge test
```

---

## 🧪 Example User Flow

1. User stakes platform tokens.
2. Rewards start accumulating over time.
3. Lock period passes.
4. User claims ETH rewards.
5. User can unstake tokens at any time.

If the user unstakes before claiming, rewards are lost.

---

## ⚠️ Important Notes

- Only the platform token can be staked.
- Rewards are paid in ETH, not in tokens.
- Unstaking cancels reward accrual immediately.
- Claiming is blocked until the lock period expires.

---

## 🤝 Contributing

Contributions are welcome, including:

- Improving reward calculation logic
- Additional security checks
- Expanding test coverage
- Frontend integration

---

## 👤 Author

Developed by **jherrador** as an educational Ethereum staking protocol.
