import { ethers } from 'ethers';

let provider, signer, userAddress;

// Tab system
document.querySelectorAll('.tab').forEach(tab => {
    tab.addEventListener('click', () => {
        const tabName = tab.dataset.tab;
        document.querySelectorAll('.tab').forEach(t => t.classList.remove('active'));
        tab.classList.add('active');
        document.querySelectorAll('.tab-content').forEach(content => {
            content.classList.remove('active');
        });
        document.getElementById(`${tabName}-tab`).classList.add('active');
    });
});

// Connect wallet
document.getElementById('connectBtn').addEventListener('click', async () => {
    if (!window.ethereum) {
        alert('Please install MetaMask!');
        return;
    }

    try {
        provider = new ethers.BrowserProvider(window.ethereum);
        await provider.send("eth_requestAccounts", []);
        signer = await provider.getSigner();
        userAddress = await signer.getAddress();

        document.getElementById('connectBtn').textContent = 
            `${userAddress.slice(0, 6)}...${userAddress.slice(-4)}`;

        console.log('🤖 Wallet connected:', userAddress);
        alert('Wallet connected! Robo-Chain Academy ready.');
    } catch (error) {
        console.error(error);
        alert('Failed to connect wallet');
    }
});

console.log('🤖 Robo-Chain Academy loaded');
