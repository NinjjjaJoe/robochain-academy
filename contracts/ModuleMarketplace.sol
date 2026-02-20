// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

/**
 * @title ModuleMarketplace
 * @dev Buy/sell robotics software modules with escrow
 */
contract ModuleMarketplace is ReentrancyGuard {
    enum LicenseType { OneTime, Subscription, Royalty }
    enum ModuleStatus { Active, Paused, Removed }

    struct Module {
        uint256 id;
        string name;
        string description;
        address creator;
        string ipfsHash; // Code & assets
        LicenseType licenseType;
        uint256 price; // In wei
        uint256 monthlyFee; // For subscriptions
        uint256 royaltyPercent; // For royalty (basis points, e.g., 500 = 5%)
        ModuleStatus status;
        uint256 sales;
        uint256 rating; // Average rating * 100
        uint256 reviews;
    }

    struct Purchase {
        uint256 moduleId;
        address buyer;
        uint256 timestamp;
        uint256 expiresAt; // For subscriptions
        bool isActive;
    }

    uint256 private _moduleIdCounter;
    uint256 private _purchaseIdCounter;
    uint256 public platformFeePercent = 300; // 3% = 300 basis points

    mapping(uint256 => Module) public modules;
    mapping(uint256 => Purchase) public purchases;
    mapping(address => uint256[]) public creatorModules;
    mapping(address => uint256[]) public buyerPurchases;
    mapping(uint256 => mapping(address => bool)) public hasAccess;

    address public platformOwner;

    event ModuleListed(uint256 indexed moduleId, address indexed creator, string name, uint256 price);
    event ModulePurchased(uint256 indexed moduleId, address indexed buyer, uint256 price);
    event SubscriptionRenewed(uint256 indexed moduleId, address indexed buyer);
    event ModuleReviewed(uint256 indexed moduleId, address indexed reviewer, uint256 rating);

    constructor() {
        platformOwner = msg.sender;
    }

    /**
     * @dev List a new module
     */
    function listModule(
        string memory name,
        string memory description,
        string memory ipfsHash,
        LicenseType licenseType,
        uint256 price,
        uint256 monthlyFee,
        uint256 royaltyPercent
    ) external returns (uint256) {
        uint256 moduleId = _moduleIdCounter++;

        modules[moduleId] = Module({
            id: moduleId,
            name: name,
            description: description,
            creator: msg.sender,
            ipfsHash: ipfsHash,
            licenseType: licenseType,
            price: price,
            monthlyFee: monthlyFee,
            royaltyPercent: royaltyPercent,
            status: ModuleStatus.Active,
            sales: 0,
            rating: 0,
            reviews: 0
        });

        creatorModules[msg.sender].push(moduleId);

        emit ModuleListed(moduleId, msg.sender, name, price);

        return moduleId;
    }

    /**
     * @dev Purchase a module
     */
    function purchaseModule(uint256 moduleId) external payable nonReentrant {
        Module storage module = modules[moduleId];
        require(module.status == ModuleStatus.Active, "Module not available");
        require(msg.value >= module.price, "Insufficient payment");
        require(!hasAccess[moduleId][msg.sender], "Already purchased");

        // Calculate fees
        uint256 platformFee = (msg.value * platformFeePercent) / 10000;
        uint256 creatorAmount = msg.value - platformFee;

        // Transfer funds
        payable(platformOwner).transfer(platformFee);
        payable(module.creator).transfer(creatorAmount);

        // Record purchase
        uint256 purchaseId = _purchaseIdCounter++;
        uint256 expiresAt = module.licenseType == LicenseType.Subscription 
            ? block.timestamp + 30 days 
            : 0;

        purchases[purchaseId] = Purchase({
            moduleId: moduleId,
            buyer: msg.sender,
            timestamp: block.timestamp,
            expiresAt: expiresAt,
            isActive: true
        });

        hasAccess[moduleId][msg.sender] = true;
        buyerPurchases[msg.sender].push(purchaseId);
        module.sales++;

        emit ModulePurchased(moduleId, msg.sender, msg.value);
    }

    /**
     * @dev Renew subscription
     */
    function renewSubscription(uint256 moduleId) external payable nonReentrant {
        Module storage module = modules[moduleId];
        require(module.licenseType == LicenseType.Subscription, "Not a subscription");
        require(msg.value >= module.monthlyFee, "Insufficient payment");
        require(hasAccess[moduleId][msg.sender], "No active subscription");

        // Calculate fees
        uint256 platformFee = (msg.value * platformFeePercent) / 10000;
        uint256 creatorAmount = msg.value - platformFee;

        // Transfer funds
        payable(platformOwner).transfer(platformFee);
        payable(module.creator).transfer(creatorAmount);

        emit SubscriptionRenewed(moduleId, msg.sender);
    }

    /**
     * @dev Rate a module
     */
    function rateModule(uint256 moduleId, uint256 rating) external {
        require(hasAccess[moduleId][msg.sender], "Must purchase to review");
        require(rating >= 1 && rating <= 5, "Rating must be 1-5");

        Module storage module = modules[moduleId];
        
        // Update rolling average
        uint256 totalRating = (module.rating * module.reviews) + (rating * 100);
        module.reviews++;
        module.rating = totalRating / module.reviews;

        emit ModuleReviewed(moduleId, msg.sender, rating);
    }

    /**
     * @dev Get creator's modules
     */
    function getCreatorModules(address creator) external view returns (uint256[] memory) {
        return creatorModules[creator];
    }

    /**
     * @dev Get buyer's purchases
     */
    function getBuyerPurchases(address buyer) external view returns (uint256[] memory) {
        return buyerPurchases[buyer];
    }

    /**
     * @dev Check module access
     */
    function checkAccess(uint256 moduleId, address user) external view returns (bool) {
        return hasAccess[moduleId][user];
    }

    /**
     * @dev Update platform fee
     */
    function updatePlatformFee(uint256 newFee) external {
        require(msg.sender == platformOwner, "Not authorized");
        require(newFee <= 1000, "Fee too high"); // Max 10%
        platformFeePercent = newFee;
    }

    /**
     * @dev Pause/resume module
     */
    function updateModuleStatus(uint256 moduleId, ModuleStatus status) external {
        require(modules[moduleId].creator == msg.sender, "Not creator");
        modules[moduleId].status = status;
    }
}
