
"use client";
const NFT_ADDRESS = "0xe7f1725E7734CE288F8367e1Bb143E90bb3F0512";


import { useEffect, useState } from "react";
import { ethers } from "ethers";
import { getContract } from "../lib/contract";

export default function Home() {
  const [account, setAccount] = useState("");
  const [listings, setListings] = useState([]);

  async function connectWallet() {
    if (!window.ethereum) {
      alert("MetaMask not found");
      return;
    }

    const accounts = await window.ethereum.request({
      method: "eth_requestAccounts",
    });

    setAccount(accounts[0]);
  }

  async function loadListings() {
  try {
    const contract = await getContract();
    const items = await contract.getAllListings();
    console.log("Listings:", items);
    setListings(items);
  } catch (err) {
    console.error("Error loading listings:", err);
  }
}


  async function buyNFT(nftAddress: string, tokenId: bigint, price: bigint) {
    const contract = await getContract();
    const tx = await contract.buyFixedPriceItem(nftAddress, tokenId, {
      value: price,
    });
    await tx.wait();
    loadListings();
  }

  useEffect(() => {
    connectWallet();
    loadListings();
  }, []);

  return (
    <div
      style={{
        padding: "30px",
        background: "#0f172a",
        color: "white",
        minHeight: "100vh",
      }}
    >
      <h1>🚀 NFT Marketplace</h1>
      <p>Wallet: {account || "Not connected"}</p>

      <h2>📦 Listings</h2>

      {listings.length === 0 && <p>No NFTs listed...</p>}

      {listings.map((item: any, index: number) => (
        <div
          key={index}
          style={{
            border: "1px solid gray",
            padding: "10px",
            margin: "10px",
            borderRadius: "8px",
          }}
        >
          <p>NFT: {item.nftAddress}</p>
          <p>Token ID: {item.tokenId.toString()}</p>
          <p>Price: {ethers.formatEther(item.price)} ETH</p>

          <button
            onClick={() => buyNFT(item.nftAddress, item.tokenId, item.price)}
            style={{
              padding: "6px 12px",
              background: "green",
              border: "none",
              color: "white",
              borderRadius: "5px",
              cursor: "pointer",
            }}
          >
            Buy NFT
          </button>
        </div>
      ))}
    </div>
  );
}
