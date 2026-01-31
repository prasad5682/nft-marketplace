"use client";

import { useEffect, useState } from "react";
import { getContract } from "./lib/contract";
import { ethers } from "ethers";

export default function Home() {
  const [account, setAccount] = useState("");
  const [listings, setListings] = useState([]);

  async function connectWallet() {
    const accounts = await window.ethereum.request({
      method: "eth_requestAccounts",
    });
    setAccount(accounts[0]);
  }

  async function loadListings() {
    const contract = await getContract();

    // we know tokenIds are small (0–10)
    const nftAddress = "0xe7f1725E7734CE288F8367e1Bb143E90bb3F0512";
    const items = [];

    for (let i = 0; i < 10; i++) {
      try {
        const listing = await contract.getListing(nftAddress, i);
        if (listing.active) {
          items.push(listing);
        }
      } catch (e) {}
    }

    setListings(items);
  }

  async function buyNFT(nftAddress, tokenId, price) {
    const contract = await getContract();

    const tx = await contract.buyFixedPriceItem(nftAddress, tokenId, {
      value: price,
    });

    await tx.wait();
    alert("NFT Purchased!");
    loadListings();
  }

  useEffect(() => {
    connectWallet();
    loadListings();
  }, []);

  return (
    <div style={{ padding: "20px", background: "#0f172a", minHeight: "100vh", color: "white" }}>
      <h1>🔥 NFT Marketplace (Next.js)</h1>

      <p>Wallet: {account || "Not connected"}</p>

      <h2>📦 Active Listings</h2>

      {listings.length === 0 && <p>No NFTs listed yet...</p>}

      {listings.map((item, index) => (
        <div key={index} style={{ border: "1px solid gray", padding: "10px", margin: "10px", borderRadius: "10px" }}>
          <p><b>NFT Address:</b> {item.nftAddress}</p>
          <p><b>Token ID:</b> {item.tokenId.toString()}</p>
          <p><b>Price:</b> {ethers.formatEther(item.price)} ETH</p>

          <button
            style={{ padding: "8px 16px", background: "green", border: "none", color: "white", cursor: "pointer" }}
            onClick={() => buyNFT(item.nftAddress, item.tokenId, item.price)}
          >
            Buy NFT
          </button>
        </div>
      ))}
    </div>
  );
}
