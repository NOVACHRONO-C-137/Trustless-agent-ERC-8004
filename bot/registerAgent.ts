import { createPublicClient, http, parseEther } from 'viem';
import { privateKeyToAccount } from 'viem/accounts';
import { readFileSync } from 'fs';

const agentProfile = JSON.parse(readFileSync('./agent/agent-profile.json', 'utf8'));

const IPFS_GATEWAY = 'https://ipfs.io/ipfs/';
const MOCK_IPFS_CID = 'QmXyZ1234567890abcdef1234567890abcdef1234567890abcdef';

const tokenURI = `ipfs://${MOCK_IPFS_CID}`;

const RPC_URL = process.env.RPC_URL || 'http://localhost:8545';
const PRIVATE_KEY = process.env.PRIVATE_KEY || '0x0000000000000000000000000000000000000000000000000000000000000001';

const IDENTITY_REGISTRY_ADDRESS = process.env.IDENTITY_REGISTRY_ADDRESS || '0x5FbDB2315678afecb367f032d93F642f64180aa3';

const publicClient = createPublicClient({
  transport: http(RPC_URL),
});

const account = privateKeyToAccount(PRIVATE_KEY);

const registerFunction: string = 'register(string)';
const functionSignature = '0x' + 
  'register(string)'.replace('register(string)', '').padStart(8, '0');

const iface = {
  functionName: 'register',
  args: [tokenURI],
};

async function main() {
  console.log('=== ERC-8004 Agent Registration ===');
  console.log('Agent:', agentProfile.name);
  console.log('Capabilities:', agentProfile.capabilities.join(', '));
  console.log('Token URI:', tokenURI);
  console.log('');

  const { data } = await publicClient.simulateContract({
    address: IDENTITY_REGISTRY_ADDRESS,
    abi: [
      {
        name: 'register',
        type: 'function',
        inputs: [{ name: 'tokenURI_', type: 'string' }],
        outputs: [{ name: '', type: 'uint256' }],
        stateMutability: 'nonpayable',
      },
    ],
    functionName: 'register',
    args: [tokenURI],
    account,
  });

  console.log('Simulated tx data:', data);

  const txHash = await publicClient.writeContract({
    address: IDENTITY_REGISTRY_ADDRESS,
    abi: [
      {
        name: 'register',
        type: 'function',
        inputs: [{ name: 'tokenURI_', type: 'string' }],
        outputs: [{ name: '', type: 'uint256' }],
        stateMutability: 'nonpayable',
      },
    ],
    functionName: 'register',
    args: [tokenURI],
    account,
  });

  console.log('');
  console.log('Transaction submitted!');
  console.log('Tx Hash:', txHash);

  const receipt = await publicClient.waitForTransactionReceipt({ hash: txHash });
  
  console.log('');
  console.log('Transaction confirmed!');
  console.log('Block number:', receipt.blockNumber);
  console.log('Gas used:', receipt.gasUsed.toString());
}

main().catch((error) => {
  console.error('Registration failed:', error);
  process.exit(1);
});