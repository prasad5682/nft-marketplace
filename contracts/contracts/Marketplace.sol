// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC721/IERC721.sol";
import "@openzeppelin/contracts/token/ERC721/IERC721Receiver.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

interface IERC2981 {
    function royaltyInfo(uint256 tokenId, uint256 salePrice)
        external
        view
        returns (address receiver, uint256 royaltyAmount);
}

contract Marketplace is IERC721Receiver, ReentrancyGuard, Ownable {
    constructor() Ownable(msg.sender) {}

    uint256 private feePercentage = 250; // 2.5%

    struct Listing {
        address seller;
        address nftAddress;
        uint256 tokenId;
        uint256 price;
        bool active;
    }

    struct Auction {
        address seller;
        address nftAddress;
        uint256 tokenId;
        uint256 startingPrice;
        uint256 endTime;
        address highestBidder;
        uint256 highestBid;
        bool active;
    }

    mapping(address => mapping(uint256 => Listing)) public listings;
    mapping(address => mapping(uint256 => Auction)) public auctions;

    Listing[] public allListings;
    Auction[] public allAuctions;

    event ItemListed(address indexed seller, address indexed nftAddress, uint256 indexed tokenId, uint256 price);
    event ItemSold(address indexed buyer, address indexed seller, address indexed nftAddress, uint256 tokenId, uint256 price);
    event AuctionStarted(address indexed seller, address indexed nftAddress, uint256 indexed tokenId, uint256 startingPrice, uint256 endTime);
    event NewBid(address indexed bidder, address indexed nftAddress, uint256 indexed tokenId, uint256 amount);
    event AuctionFinalized(address indexed winner, address indexed seller, address indexed nftAddress, uint256 tokenId, uint256 finalPrice);
    event ListingCancelled(address indexed seller, address indexed nftAddress, uint256 indexed tokenId);

    // ================= FIXED PRICE =================

    function listFixedPriceItem(address nftAddress, uint256 tokenId, uint256 price) external {
        require(price > 0, "Price must be > 0");

        IERC721 nft = IERC721(nftAddress);
        require(nft.ownerOf(tokenId) == msg.sender, "Not NFT owner");

        nft.safeTransferFrom(msg.sender, address(this), tokenId);

        Listing memory listing = Listing(msg.sender, nftAddress, tokenId, price, true);
        listings[nftAddress][tokenId] = listing;
        allListings.push(listing);

        emit ItemListed(msg.sender, nftAddress, tokenId, price);
    }

    function buyFixedPriceItem(address nftAddress, uint256 tokenId) external payable nonReentrant {
        Listing storage item = listings[nftAddress][tokenId];
        require(item.active, "Not listed");
        require(msg.value == item.price, "Wrong price");

        uint256 salePrice = msg.value;

        address royaltyReceiver;
        uint256 royaltyAmount;

        try IERC2981(nftAddress).royaltyInfo(tokenId, salePrice) returns (address r, uint256 a) {
            royaltyReceiver = r;
            royaltyAmount = a;
        } catch {}

        uint256 fee = (salePrice * feePercentage) / 10000;
        uint256 sellerAmount = salePrice - fee - royaltyAmount;

        if (royaltyAmount > 0) payable(royaltyReceiver).transfer(royaltyAmount);
        payable(owner()).transfer(fee);
        payable(item.seller).transfer(sellerAmount);

        IERC721(nftAddress).safeTransferFrom(address(this), msg.sender, tokenId);

        item.active = false;

        emit ItemSold(msg.sender, item.seller, nftAddress, tokenId, salePrice);
    }

    // ================= AUCTION =================

    function startAuction(address nftAddress, uint256 tokenId, uint256 startingPrice, uint256 duration) external {
        require(startingPrice > 0, "Invalid price");
        require(duration > 0, "Invalid duration");

        IERC721 nft = IERC721(nftAddress);
        require(nft.ownerOf(tokenId) == msg.sender, "Not owner");

        nft.safeTransferFrom(msg.sender, address(this), tokenId);

        Auction memory auction = Auction(
            msg.sender,
            nftAddress,
            tokenId,
            startingPrice,
            block.timestamp + duration,
            address(0),
            0,
            true
        );

        auctions[nftAddress][tokenId] = auction;
        allAuctions.push(auction);

        emit AuctionStarted(msg.sender, nftAddress, tokenId, startingPrice, block.timestamp + duration);
    }

    function placeBid(address nftAddress, uint256 tokenId) external payable nonReentrant {
        Auction storage auction = auctions[nftAddress][tokenId];

        require(auction.active, "Not active");
        require(block.timestamp < auction.endTime, "Ended");
        require(msg.value > auction.highestBid && msg.value >= auction.startingPrice, "Low bid");

        if (auction.highestBidder != address(0)) {
            payable(auction.highestBidder).transfer(auction.highestBid);
        }

        auction.highestBidder = msg.sender;
        auction.highestBid = msg.value;

        emit NewBid(msg.sender, nftAddress, tokenId, msg.value);
    }

    function finalizeAuction(address nftAddress, uint256 tokenId) external nonReentrant {
        Auction storage auction = auctions[nftAddress][tokenId];

        require(auction.active, "Not active");
        require(block.timestamp >= auction.endTime, "Not ended");
        require(auction.highestBidder != address(0), "No bids");

        uint256 salePrice = auction.highestBid;

        address royaltyReceiver;
        uint256 royaltyAmount;

        try IERC2981(nftAddress).royaltyInfo(tokenId, salePrice) returns (address r, uint256 a) {
            royaltyReceiver = r;
            royaltyAmount = a;
        } catch {}

        uint256 fee = (salePrice * feePercentage) / 10000;
        uint256 sellerAmount = salePrice - fee - royaltyAmount;

        if (royaltyAmount > 0) payable(royaltyReceiver).transfer(royaltyAmount);
        payable(owner()).transfer(fee);
        payable(auction.seller).transfer(sellerAmount);

        IERC721(nftAddress).safeTransferFrom(address(this), auction.highestBidder, tokenId);

        auction.active = false;

        emit AuctionFinalized(auction.highestBidder, auction.seller, nftAddress, tokenId, salePrice);
    }

    // ================= VIEW FUNCTIONS =================

    function getAllListings() external view returns (Listing[] memory) {
        return allListings;
    }

    function getAllAuctions() external view returns (Auction[] memory) {
        return allAuctions;
    }

    function setFeePercentage(uint256 _feePercentage) external onlyOwner {
        require(_feePercentage <= 1000, "Too high");
        feePercentage = _feePercentage;
    }

    function getFeePercentage() external view returns (uint256) {
        return feePercentage;
    }

    function onERC721Received(address, address, uint256, bytes calldata) external pure override returns (bytes4) {
        return this.onERC721Received.selector;
    }
}
