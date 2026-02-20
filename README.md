# 🤖 Robo-Chain Academy

**Decentralized Robotics Learning & IP Marketplace**

---

## 🎯 **Overview**

Robo-Chain Academy is a global, peer-to-peer platform where robotics engineers, hobbyists, and students can buy, sell, and certify robot software modules. Powered by blockchain and smart contracts.

---

## 🚀 **Features**

### **For Students:**
- 📚 Browse robotics modules (motion planning, computer vision, ROS2, simulation)
- 💰 Flexible licensing (one-time, subscription, royalty)
- 🏆 Earn NFT certificates of competency
- 🎒 Purchase bootcamp bundles (ERC-1155) with discounts
- 🔐 Secure escrow-based transactions

### **For Instructors:**
- 📦 List software modules with IPFS storage
- 💸 Keep 97% of revenue (only 3% platform fee)
- ⭐ Verified instructor program ($30/month)
- 📊 Track sales and student engagement
- 🎓 Issue soulbound NFT certificates

---

## 📜 **Smart Contracts**

1. **CompetencyCertificate.sol** - ERC-721 soulbound certificates
2. **ModuleMarketplace.sol** - Buy/sell modules with escrow
3. **BootcampBundles.sol** - ERC-1155 multi-module packs
4. **InstructorRegistry.sol** - Verified instructor system

---

## 🛠️ **Tech Stack**

- **Blockchain:** Ethereum L2 (Optimism/Arbitrum ready)
- **Contracts:** Solidity 0.8.24, Hardhat, OpenZeppelin
- **Frontend:** Vite, Ethers.js, Stripe-inspired UI
- **Storage:** IPFS/Filecoin for large binaries
- **Future:** Chainlink VRF for contests

---

## 💰 **Revenue Model**

- 3% platform fee on all transactions
- Premium "Verified Instructor" subscription ($30/month)
- Bootcamp bundle sales (ERC-1155 NFTs)

---

## 🎯 **Target Market**

- University robotics labs
- Hobbyist robotics clubs (FIRST, VEX)
- Startups needing proven perception stacks
- Individual learners seeking certification

---

## 🚀 **Getting Started**

### **Install Dependencies:**
```bash
npm install
```

### **Compile Contracts:**
```bash
npx hardhat compile
```

### **Deploy Contracts:**
```bash
npx hardhat run scripts/deploy.js --network optimismGoerli
```

### **Run Frontend:**
```bash
cd frontend
npm install
npm run dev
```

---

## 📦 **Deployment**

### **Testnet Deployment:**
Configured for:
- Optimism Goerli
- Polygon Mumbai
- Local Hardhat network

Set environment variables:
```bash
OPTIMISM_GOERLI_URL=your_rpc_url
PRIVATE_KEY=your_private_key
```

---

## 🏗️ **Roadmap**

- ✅ Smart contract skeleton (ERC-721/1155, escrow)
- ✅ Minimal frontend (login, create job, browse modules)
- 🔄 IPFS integration for module storage
- 🔄 Chainlink VRF for "challenge of the week"
- 🔄 ROS2 integration (Raspberry Pi test robot)
- 🔄 WebRTC simulation sandbox

---

## 🤝 **Contributing**

Join our community:
- GitHub: Issues & PRs welcome
- Discord: Coming soon
- Bounty program: Token-incentivized contributors

---

## 📄 **License**

MIT License

---

## 🌟 **Why Robo-Chain?**

- **IP Protection:** Smart contract licensing with clear terms
- **Global Access:** Anyone can learn and teach robotics
- **Fair Pricing:** Direct creator-to-learner marketplace
- **Verifiable Skills:** Blockchain-backed certificates
- **Large File Support:** IPFS for simulation assets

---

**Built with ❤️ for the robotics community**
