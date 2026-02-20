// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/access/Ownable.sol";

/**
 * @title InstructorRegistry
 * @dev Verified instructor system with premium subscriptions
 */
contract InstructorRegistry is Ownable {
    struct Instructor {
        address wallet;
        string name;
        string bio;
        string expertise; // e.g., "ROS2, Computer Vision, Motion Planning"
        bool isVerified;
        bool isPremium;
        uint256 premiumExpiresAt;
        uint256 moduleCount;
        uint256 studentCount;
        uint256 totalRevenue;
        uint256 registeredAt;
    }

    uint256 public constant PREMIUM_FEE = 0.01 ether; // $30 equivalent (adjust for network)
    uint256 public constant PREMIUM_DURATION = 30 days;

    mapping(address => Instructor) public instructors;
    address[] public instructorList;

    event InstructorRegistered(address indexed instructor, string name);
    event InstructorVerified(address indexed instructor);
    event PremiumSubscribed(address indexed instructor, uint256 expiresAt);

    constructor() Ownable(msg.sender) {}

    /**
     * @dev Register as an instructor
     */
    function registerInstructor(
        string memory name,
        string memory bio,
        string memory expertise
    ) external {
        require(instructors[msg.sender].registeredAt == 0, "Already registered");

        instructors[msg.sender] = Instructor({
            wallet: msg.sender,
            name: name,
            bio: bio,
            expertise: expertise,
            isVerified: false,
            isPremium: false,
            premiumExpiresAt: 0,
            moduleCount: 0,
            studentCount: 0,
            totalRevenue: 0,
            registeredAt: block.timestamp
        });

        instructorList.push(msg.sender);

        emit InstructorRegistered(msg.sender, name);
    }

    /**
     * @dev Verify instructor (admin only)
     */
    function verifyInstructor(address instructor) external onlyOwner {
        require(instructors[instructor].registeredAt > 0, "Not registered");
        instructors[instructor].isVerified = true;

        emit InstructorVerified(instructor);
    }

    /**
     * @dev Subscribe to premium ($30/month)
     */
    function subscribePremium() external payable {
        require(instructors[msg.sender].isVerified, "Must be verified");
        require(msg.value >= PREMIUM_FEE, "Insufficient payment");

        Instructor storage instructor = instructors[msg.sender];
        
        uint256 expiresAt;
        if (instructor.isPremium && instructor.premiumExpiresAt > block.timestamp) {
            // Extend existing subscription
            expiresAt = instructor.premiumExpiresAt + PREMIUM_DURATION;
        } else {
            // New subscription
            expiresAt = block.timestamp + PREMIUM_DURATION;
        }

        instructor.isPremium = true;
        instructor.premiumExpiresAt = expiresAt;

        // Transfer to platform
        payable(owner()).transfer(msg.value);

        emit PremiumSubscribed(msg.sender, expiresAt);
    }

    /**
     * @dev Check if instructor is premium (and not expired)
     */
    function isPremiumActive(address instructor) external view returns (bool) {
        Instructor memory inst = instructors[instructor];
        return inst.isPremium && inst.premiumExpiresAt > block.timestamp;
    }

    /**
     * @dev Get all instructors
     */
    function getAllInstructors() external view returns (address[] memory) {
        return instructorList;
    }

    /**
     * @dev Update instructor stats (called by marketplace)
     */
    function updateStats(
        address instructor,
        uint256 revenue,
        bool newStudent
    ) external {
        // In production, only marketplace contract should call this
        Instructor storage inst = instructors[instructor];
        inst.totalRevenue += revenue;
        if (newStudent) {
            inst.studentCount++;
        }
    }

    /**
     * @dev Increment module count
     */
    function incrementModuleCount(address instructor) external {
        instructors[instructor].moduleCount++;
    }
}
