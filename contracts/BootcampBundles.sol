// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/token/ERC1155/ERC1155.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

/**
 * @title BootcampBundles
 * @dev ERC-1155 multi-module bootcamp packs with discounts
 */
contract BootcampBundles is ERC1155, Ownable {
    struct Bundle {
        uint256 id;
        string name;
        string description;
        uint256[] moduleIds;
        uint256 price;
        uint256 discount; // Percentage discount from individual purchase
        address creator;
        bool isActive;
        uint256 sold;
    }

    uint256 private _bundleIdCounter;
    mapping(uint256 => Bundle) public bundles;
    mapping(address => uint256[]) public creatorBundles;
    mapping(uint256 => mapping(address => bool)) public hasPurchased;

    uint256 public platformFeePercent = 300; // 3%
    address public platformOwner;

    event BundleCreated(uint256 indexed bundleId, address indexed creator, string name, uint256 price);
    event BundlePurchased(uint256 indexed bundleId, address indexed buyer, uint256 price);

    constructor() ERC1155("https://robochain.academy/api/bundle/{id}") Ownable(msg.sender) {
        platformOwner = msg.sender;
    }

    /**
     * @dev Create a new bootcamp bundle
     */
    function createBundle(
        string memory name,
        string memory description,
        uint256[] memory moduleIds,
        uint256 price,
        uint256 discount
    ) external returns (uint256) {
        require(moduleIds.length > 0, "Must include modules");
        require(discount <= 50, "Discount too high"); // Max 50%

        uint256 bundleId = _bundleIdCounter++;

        bundles[bundleId] = Bundle({
            id: bundleId,
            name: name,
            description: description,
            moduleIds: moduleIds,
            price: price,
            discount: discount,
            creator: msg.sender,
            isActive: true,
            sold: 0
        });

        creatorBundles[msg.sender].push(bundleId);

        emit BundleCreated(bundleId, msg.sender, name, price);

        return bundleId;
    }

    /**
     * @dev Purchase a bundle
     */
    function purchaseBundle(uint256 bundleId) external payable {
        Bundle storage bundle = bundles[bundleId];
        require(bundle.isActive, "Bundle not active");
        require(!hasPurchased[bundleId][msg.sender], "Already purchased");
        require(msg.value >= bundle.price, "Insufficient payment");

        // Calculate fees
        uint256 platformFee = (msg.value * platformFeePercent) / 10000;
        uint256 creatorAmount = msg.value - platformFee;

        // Transfer funds
        payable(platformOwner).transfer(platformFee);
        payable(bundle.creator).transfer(creatorAmount);

        // Mint bundle NFT
        _mint(msg.sender, bundleId, 1, "");

        hasPurchased[bundleId][msg.sender] = true;
        bundle.sold++;

        emit BundlePurchased(bundleId, msg.sender, msg.value);
    }

    /**
     * @dev Get bundle modules
     */
    function getBundleModules(uint256 bundleId) external view returns (uint256[] memory) {
        return bundles[bundleId].moduleIds;
    }

    /**
     * @dev Get creator's bundles
     */
    function getCreatorBundles(address creator) external view returns (uint256[] memory) {
        return creatorBundles[creator];
    }

    /**
     * @dev Toggle bundle status
     */
    function toggleBundleStatus(uint256 bundleId) external {
        require(bundles[bundleId].creator == msg.sender, "Not creator");
        bundles[bundleId].isActive = !bundles[bundleId].isActive;
    }

    /**
     * @dev Update bundle URI
     */
    function setURI(string memory newuri) external onlyOwner {
        _setURI(newuri);
    }
}
