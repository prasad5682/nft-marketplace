"use client";

import { ethers } from "ethers";

export default function NFTCard({ item, onBuy }: any) {
  return (
    <div style={{
      border: "1px solid #444",
      padding: "15px",
      borderRadius: "10px",
      width: "280px",
      background: "#111",
      color: "white"
    }}>
      <h3>🖼 NFT</h3>
      <p><b>Token ID:</b> {item.tokenId.toString()}</p>
      <p><b>Price:</b> {ethers.formatEther(item.price)} ETH</p>
      <p><b>Seller:</b> {item.seller.slice(0, 6)}...{item.seller.slice(-4)}</p>

      <button 
        onClick={() => onBuy(item)}
        style={{
          marginTop: "10px",
          padding: "8px 15px",
          background: "orange",
          border: "none",
          cursor: "pointer",
          borderRadius: "5px"
        }}
      >
        Buy NFT 💰
      </button>
    </div>
  );
}
