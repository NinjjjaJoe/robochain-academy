// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

/**
 * @title CompetencyCertificate
 * @dev NFT-backed certificates of competency for completed courses
 */
contract CompetencyCertificate is ERC721URIStorage, Ownable {
    uint256 private _tokenIdCounter;

    struct Certificate {
        string courseName;
        address student;
        address instructor;
        uint256 completionDate;
        string ipfsMetadata; // JSON with skills, score, etc.
        bool isVerified;
    }

    mapping(uint256 => Certificate) public certificates;
    mapping(address => uint256[]) public studentCertificates;
    mapping(string => mapping(address => bool)) public hasCompletedCourse;

    event CertificateIssued(
        uint256 indexed tokenId,
        address indexed student,
        string courseName,
        address instructor
    );

    constructor() ERC721("RoboChain Competency Certificate", "ROBO-CERT") Ownable(msg.sender) {}

    /**
     * @dev Issue a certificate to a student
     */
    function issueCertificate(
        address student,
        string memory courseName,
        string memory ipfsMetadata
    ) external returns (uint256) {
        require(!hasCompletedCourse[courseName][student], "Already has certificate");

        uint256 tokenId = _tokenIdCounter++;

        _safeMint(student, tokenId);
        _setTokenURI(tokenId, ipfsMetadata);

        certificates[tokenId] = Certificate({
            courseName: courseName,
            student: student,
            instructor: msg.sender,
            completionDate: block.timestamp,
            ipfsMetadata: ipfsMetadata,
            isVerified: false
        });

        studentCertificates[student].push(tokenId);
        hasCompletedCourse[courseName][student] = true;

        emit CertificateIssued(tokenId, student, courseName, msg.sender);

        return tokenId;
    }

    /**
     * @dev Verify a certificate (admin only)
     */
    function verifyCertificate(uint256 tokenId) external onlyOwner {
        require(certificates[tokenId].student != address(0), "Certificate does not exist");
        certificates[tokenId].isVerified = true;
    }

    /**
     * @dev Get student's certificates
     */
    function getStudentCertificates(address student) external view returns (uint256[] memory) {
        return studentCertificates[student];
    }

    /**
     * @dev Check if student has completed a course
     */
    function hasCertificate(string memory courseName, address student) external view returns (bool) {
        return hasCompletedCourse[courseName][student];
    }

    /**
     * @dev Get certificate details
     */
    function getCertificate(uint256 tokenId) external view returns (
        string memory courseName,
        address student,
        address instructor,
        uint256 completionDate,
        bool isVerified
    ) {
        Certificate memory cert = certificates[tokenId];
        return (
            cert.courseName,
            cert.student,
            cert.instructor,
            cert.completionDate,
            cert.isVerified
        );
    }

    /**
     * @dev Soulbound: Cannot transfer certificates
     */
    function _update(
        address to,
        uint256 tokenId,
        address auth
    ) internal virtual override returns (address) {
        address from = _ownerOf(tokenId);
        if (from != address(0) && to != address(0)) {
            revert("Certificates are soulbound and cannot be transferred");
        }
        return super._update(to, tokenId, auth);
    }
}
