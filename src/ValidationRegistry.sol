// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Ownable} from "openzeppelin-contracts/contracts/access/Ownable.sol";

contract ValidationRegistry is Ownable {
    enum ValidationStatus { Pending, Validated, Rejected }

    struct Validation {
        uint256 agentId;
        address validator;
        uint8 score;
        string attestationURI;
        ValidationStatus status;
        uint256 requestTimestamp;
        uint256 responseTimestamp;
        bytes validationProof;
    }

    uint256 private _requestIdCounter;
    mapping(uint256 => Validation) private _validations;
    mapping(address => bool) private _authorizedValidators;

    event ValidationRequested(uint256 indexed requestId, uint256 indexed agentId, address requester);
    event ValidationResponded(uint256 indexed requestId, uint8 score, string attestationURI, address validator);

    error UnauthorizedValidator();
    error InvalidScore();
    error ValidationNotPending();
    error RequestNotFound();

    constructor() Ownable(msg.sender) {}

    function validationRequest(uint256 agentId, bytes calldata proof) external returns (uint256) {
        uint256 requestId = _requestIdCounter++;
        _validations[requestId] = Validation({
            agentId: agentId,
            validator: address(0),
            score: 0,
            attestationURI: "",
            status: ValidationStatus.Pending,
            requestTimestamp: block.timestamp,
            responseTimestamp: 0,
            validationProof: proof
        });
        emit ValidationRequested(requestId, agentId, msg.sender);
        return requestId;
    }

    function validationResponse(
        uint256 requestId,
        uint8 score,
        string calldata attestationURI,
        bytes calldata validationProof
    ) external {
        if (!_authorizedValidators[msg.sender] && msg.sender != owner()) revert UnauthorizedValidator();
        if (score > 100) revert InvalidScore();
        if (requestId >= _requestIdCounter) revert RequestNotFound();

        Validation storage validation = _validations[requestId];
        if (validation.status != ValidationStatus.Pending) revert ValidationNotPending();

        validation.validator = msg.sender;
        validation.score = score;
        validation.attestationURI = attestationURI;
        validation.status = ValidationStatus.Validated;
        validation.responseTimestamp = block.timestamp;
        validation.validationProof = validationProof;

        emit ValidationResponded(requestId, score, attestationURI, msg.sender);
    }

    function getValidation(uint256 requestId) external view returns (Validation memory) {
        if (requestId >= _requestIdCounter) revert RequestNotFound();
        return _validations[requestId];
    }

    function setAuthorizedValidator(address validator, bool authorized) external onlyOwner {
        _authorizedValidators[validator] = authorized;
    }

    function isAuthorizedValidator(address validator) external view returns (bool) {
        return _authorizedValidators[validator];
    }

    function getRequestCount() external view returns (uint256) {
        return _requestIdCounter;
    }
}