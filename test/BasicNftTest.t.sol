// SPDX-License-Identifier: MIT

pragma solidity ^0.8.24;

import {DeployBasicNft} from "../script/DeployBasicNft.s.sol";
import {BasicNft} from "../src/BasicNft.sol";
import {Test, console2} from "forge-std/Test.sol";

contract BasicNftTest is Test {
    

    BasicNft public basicNft;
    DeployBasicNft public deployer;
    address public deployerAddress;

    //模拟测试环境，模拟tokenURI
    address public USER = makeAddr("user");
    string public constant PUG_URI =
        "ipfs://bafybeig37ioir76s7mg5oobetncojcm3c3hxasyd4rvid4jqhy4gkaheg4/?filename=0-PUG.json";
    

    function setUp() public {
        
            deployer = new DeployBasicNft();
            basicNft = deployer.run();
            //basicNft = new BasicNft();
    }

    //测试构造的NFT名称和符号是否正确
    function testInitializedCorrectly() public view {
        string memory NFT_NAME = "Diabellstar";
        string memory NFT_SYMBOL = "DBS";

        //solidity中的 keccak256 函数，用于计算字符串的哈希值，比较hash来对比字符串是否一样
        assert(keccak256(abi.encodePacked(basicNft.name())) == keccak256(abi.encodePacked((NFT_NAME))));
        assert(keccak256(abi.encodePacked(basicNft.symbol())) == keccak256(abi.encodePacked((NFT_SYMBOL))));
    }

    //测试铸造NFT功能
    function testCanMintAndHaveABalance() public {
        //模拟用户铸造nft,输入tokenURI(json元数据)
        vm.prank(USER);
        basicNft.mintNft(PUG_URI);

        //断言用户的NFT数量为1，对比输入的tokenURI和basicNft存的是否一致
        assert(basicNft.balanceOf(USER) == 1);
        assert(keccak256(abi.encodePacked(basicNft.tokenURI(0))) == keccak256(abi.encodePacked(PUG_URI)));
    }


    // Remember, scripting doesn't work with zksync as of today!
    // function testMintWithScript() public {
    //     uint256 startingTokenCount = basicNft.getTokenCounter();
    //     MintBasicNft mintBasicNft = new MintBasicNft();
    //     mintBasicNft.mintNftOnContract(address(basicNft));
    //     assert(basicNft.getTokenCounter() == startingTokenCount + 1);
    // }

    // can you get the coverage up?
}