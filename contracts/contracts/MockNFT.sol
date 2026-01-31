// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/token/common/ERC2981.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/Strings.sol";

contract MockNFT is ERC721, ERC2981, Ownable {
    using Strings for uint256;

    uint256 public tokenIdCounter;
    string private baseTokenURI;

    event NFTMinted(address indexed to, uint256 indexed tokenId);

    constructor() ERC721("MockNFT", "MNFT") Ownable(msg.sender) {
        baseTokenURI = "https://example.com/metadata/";
    }

    // ================= MINT FUNCTION =================

    function mint(address to) external onlyOwner {
        uint256 tokenId = tokenIdCounter;
        tokenIdCounter++;

        _safeMint(to, tokenId);

        // 10% royalty (1000 = 10%)
        _setTokenRoyalty(tokenId, to, 1000);

        emit NFTMinted(to, tokenId);
    }

    // ================= METADATA =================

    function _baseURI() internal view override returns (string memory) {
        return baseTokenURI;
    }

    function setBaseURI(string memory newBaseURI) external onlyOwner {
        baseTokenURI = newBaseURI;
    }

    function tokenURI(uint256 tokenId) public view override returns (string memory) {
        require(_ownerOf(tokenId) != address(0), "URI query for nonexistent token");
        return string(abi.encodePacked(baseTokenURI, tokenId.toString(), ".json"));
    }

    function totalMinted() external view returns (uint256) {
        return tokenIdCounter;
    }

    // ================= INTERFACE SUPPORT =================

    function supportsInterface(bytes4 interfaceId)
        public
        view
        override(ERC721, ERC2981)
        returns (bool)
    {
        return super.supportsInterface(interfaceId);
    }
}
