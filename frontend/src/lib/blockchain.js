import { ethers } from "ethers";
import MarketplaceABI from "../abis/Marketplace.json";

export async function getContract() {
    if (!window.ethereum) throw new Error("MetaMask not installed");

    const provider = new ethers.BrowserProvider(window.ethereum);
    const signer = await provider.getSigner();

    const address = process.env.NEXT_PUBLIC_MARKETPLACE_ADDRESS;

    return new ethers.Contract(address, MarketplaceABI.abi, signer);
}