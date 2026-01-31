const hre = require("hardhat");

async function main() {
    const [owner, user1, user2] = await hre.ethers.getSigners();

    console.log("Owner:", owner.address);
    console.log("User1:", user1.address);
    console.log("User2:", user2.address);

    // Deploy Marketplace
    const Marketplace = await hre.ethers.getContractFactory("Marketplace");
    const marketplace = await Marketplace.deploy();
    await marketplace.deployed();

    console.log("Marketplace deployed at:", marketplace.address);

    // Deploy MockNFT
    const MockNFT = await hre.ethers.getContractFactory("MockNFT");
    const nft = await MockNFT.deploy();
    await nft.deployed();

    console.log("MockNFT deployed at:", nft.address);

    // Mint NFTs
    await nft.mint(owner.address);
    await nft.mint(user1.address);
    await nft.mint(user2.address);

    console.log("NFTs minted!");

    // Approve & list fixed-price NFT
    await nft.approve(marketplace.address, 0);
    await marketplace.listFixedPriceItem(
        nft.address,
        0,
        hre.ethers.utils.parseEther("1")
    );

    console.log("Fixed price NFT listed!");

    // Approve & start auction
    await nft.connect(user1).approve(marketplace.address, 1);
    await marketplace.connect(user1).startAuction(
        nft.address,
        1,
        hre.ethers.utils.parseEther("0.5"),
        3600 // 1 hour
    );

    console.log("Auction started!");
}

main().catch((error) => {
    console.error(error);
    process.exitCode = 1;
});