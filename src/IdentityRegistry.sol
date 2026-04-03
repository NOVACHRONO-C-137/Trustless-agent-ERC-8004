// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ERC721, ERC721URIStorage} from "openzeppelin-contracts/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import {Ownable} from "openzeppelin-contracts/contracts/access/Ownable.sol";

contract IdentityRegistry is ERC721URIStorage, Ownable {
    uint256 private _nextTokenId;
    mapping(uint256 => mapping(string => string)) private _metadata;

    error MetadataKeyNotSet(string key);
    error ZeroAddress();

    event AgentRegistered(uint256 indexed tokenId, address indexed owner, string tokenURI);

    constructor() ERC721("Trustless Agent Identity", "TAI") Ownable(msg.sender) {}

    function register(string calldata tokenURI_) external returns (uint256) {
        uint256 tokenId = _nextTokenId++;
        _safeMint(msg.sender, tokenId);
        _setTokenURI(tokenId, tokenURI_);
        emit AgentRegistered(tokenId, msg.sender, tokenURI_);
        return tokenId;
    }

    function setMetadata(uint256 tokenId, string calldata key, string calldata value) external {
        require(ownerOf(tokenId) == msg.sender || msg.sender == owner(), "Not authorized");
        _metadata[tokenId][key] = value;
    }

    function getMetadata(uint256 tokenId, string calldata key) external view returns (string memory) {
        string memory value = _metadata[tokenId][key];
        if (bytes(value).length == 0) revert MetadataKeyNotSet(key);
        return value;
    }

    function tokenExists(uint256 tokenId) external view returns (bool) {
        return _ownerOf(tokenId) != address(0);
    }

    function totalSupply() external view returns (uint256) {
        return _nextTokenId;
    }
}