// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;
//该脚本用于铸造NFT

import {Script} from "forge-std/Script.sol";
import {DevOpsTools} from "lib/foundry-devops/src/DevOpsTools.sol";
import {BasicNft} from "../src/BasicNft.sol";

contract MintBasicNft is Script {
    //nft元数据存储位置
    //  ipfs://QmfTMvaG5FGZDesTu2LNYHPU9z9nsH7ZhfFrwG77GYLNUH/16240772.json
    //  ipfs://QmfTMvaG5FGZDesTu2LNYHPU9z9nsH7ZhfFrwG77GYLNUH/26700718.json
    //  ipfs://QmfTMvaG5FGZDesTu2LNYHPU9z9nsH7ZhfFrwG77GYLNUH/38511382.json
    //  ipfs://QmfTMvaG5FGZDesTu2LNYHPU9z9nsH7ZhfFrwG77GYLNUH/72270339.json
    //  ipfs://QmfTMvaG5FGZDesTu2LNYHPU9z9nsH7ZhfFrwG77GYLNUH/80845034.json
    //  ipfs://QmfTMvaG5FGZDesTu2LNYHPU9z9nsH7ZhfFrwG77GYLNUH/84815190.json
    //  ipfs://QmfTMvaG5FGZDesTu2LNYHPU9z9nsH7ZhfFrwG77GYLNUH/88695895.json
    //  ipfs://QmfTMvaG5FGZDesTu2LNYHPU9z9nsH7ZhfFrwG77GYLNUH/89023486.json

    string public constant PUG_URI =
        "ipfs://QmfTMvaG5FGZDesTu2LNYHPU9z9nsH7ZhfFrwG77GYLNUH/84815190.json";

    function run() external {
        //DevOpsTools小工具，合约部署到链上后，从broadcast中获取合约地址
        address mostRecentlyDeployedBasicNft = DevOpsTools.get_most_recent_deployment("BasicNft", block.chainid);
        mintNftOnContract(mostRecentlyDeployedBasicNft);
    }

    //传入铸造nft的合约地址（就是BasicNft在链上的地址），调用mintNft函数铸造nft
    function mintNftOnContract(address basicNftAddress) public {
        vm.startBroadcast();
        BasicNft(basicNftAddress).mintNft(PUG_URI);
        vm.stopBroadcast();
    }
}