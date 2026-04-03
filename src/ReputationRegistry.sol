// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Ownable} from "openzeppelin-contracts/contracts/access/Ownable.sol";

contract ReputationRegistry is Ownable {
    struct Feedback {
        uint8 score;
        bytes32 tag1;
        bytes32 tag2;
        string fileURI;
        bytes32 fileHash;
        bytes feedbackAuth;
        uint256 timestamp;
        address reviewer;
    }

    mapping(uint256 => Feedback[]) private _feedbacks;
    mapping(address => bool) private _authorizedReviewers;

    event NewFeedback(uint256 indexed agentId, uint8 score, bytes32 tag1, bytes32 tag2, address indexed reviewer);

    error UnauthorizedReviewer();
    error InvalidScore();

    constructor() Ownable(msg.sender) {}

    function giveFeedback(
        uint256 agentId,
        uint8 score,
        bytes32 tag1,
        bytes32 tag2,
        string calldata fileURI,
        bytes32 fileHash,
        bytes calldata feedbackAuth
    ) external {
        if (!_authorizedReviewers[msg.sender] && msg.sender != owner()) revert UnauthorizedReviewer();
        if (score > 100) revert InvalidScore();

        _feedbacks[agentId].push(Feedback({
            score: score,
            tag1: tag1,
            tag2: tag2,
            fileURI: fileURI,
            fileHash: fileHash,
            feedbackAuth: feedbackAuth,
            timestamp: block.timestamp,
            reviewer: msg.sender
        }));

        emit NewFeedback(agentId, score, tag1, tag2, msg.sender);
    }

    function getFeedbackCount(uint256 agentId) external view returns (uint256) {
        return _feedbacks[agentId].length;
    }

    function getFeedback(uint256 agentId, uint256 index) external view returns (Feedback memory) {
        require(index < _feedbacks[agentId].length, "Index out of bounds");
        return _feedbacks[agentId][index];
    }

    function getAverageScore(uint256 agentId) external view returns (uint256) {
        uint256 length = _feedbacks[agentId].length;
        if (length == 0) return 0;
        uint256 total;
        for (uint256 i = 0; i < length; i++) {
            total += _feedbacks[agentId][i].score;
        }
        return total / length;
    }

    function setAuthorizedReviewer(address reviewer, bool authorized) external onlyOwner {
        _authorizedReviewers[reviewer] = authorized;
    }

    function isAuthorizedReviewer(address reviewer) external view returns (bool) {
        return _authorizedReviewers[reviewer];
    }
}