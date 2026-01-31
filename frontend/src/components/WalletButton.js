"use client";

import { useEffect, useState } from "react";
import { ethers } from "ethers";

export default function WalletButton() {
    const [account, setAccount] = useState("");

    async function connectWallet() {
        if (!window.ethereum) return alert("Install MetaMask");

        const accounts = await window.ethereum.request({
            method: "eth_requestAccounts",
        });

        setAccount(accounts[0]);
    }

    useEffect(() => {
        if (window.ethereum) {
            window.ethereum.request({ method: "eth_accounts" }).then((accounts) => {
                if (accounts.length > 0) setAccount(accounts[0]);
            });
        }
    }, []);

    return ( <
        button onClick = { connectWallet }
        style = {
            {
                padding: "10px 16px",
                background: "black",
                color: "white",
                borderRadius: "8px",
            }
        } >
        {
            account ?
            account.slice(0, 6) + "..." + account.slice(-4) :
                "Connect Wallet"
        } 
</button>
    );
}