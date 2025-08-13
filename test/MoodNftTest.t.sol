// SPDX-License-Identifier: MIT

pragma solidity ^0.8.24;

import {DeployMoodNft} from "../script/DeployMoodNft.s.sol";
import {MoodNft} from "../src/MoodNft.sol";
import {Test, console} from "forge-std/Test.sol";
import {Vm} from "forge-std/Vm.sol";
import {MintBasicNft} from "../script/Interactions.s.sol";
import {ZkSyncChainChecker} from "lib/foundry-devops/src/ZkSyncChainChecker.sol";
import {FoundryZkSyncChecker} from "lib/foundry-devops/src/FoundryZkSyncChecker.sol";

contract MoodNftTest is Test, ZkSyncChainChecker, FoundryZkSyncChecker {
    
    MoodNft public moodNft;
    DeployMoodNft public deployer;
    address public deployerAddress;

    //这两个是tokenURI,而不是svg图片本身
    string public constant ANGRY_MOOD_URI =
        "data:application/json;base64,eyJuYW1lIjoiTW9vZCBORlQiLCAiZGVzY3JpcHRpb24iOiJBbiBORlQgdGhhdCByZWZsZWN0cyB0aGUgbW9vZCBvZiB0aGUgb3duZXIsIDEwMCUgb24gQ2hhaW4hIiwgImF0dHJpYnV0ZXMiOiBbeyJ0cmFpdF90eXBlIjogIm1vb2RpbmVzcyIsICJ2YWx1ZSI6IDEwMH1dLCAiaW1hZ2UiOiJkYXRhOmltYWdlL3N2Zyt4bWw7YmFzZTY0LFBITjJaeUI0Yld4dWN6MGlhSFIwY0RvdkwzZDNkeTUzTXk1dmNtY3ZNakF3TUM5emRtY2lJSFpwWlhkQ2IzZzlJakFnTUNBeE1EQWdNVEF3SWlCM2FXUjBhRDBpTVRBd0lpQm9aV2xuYUhROUlqRXdNQ0krQ2lBZ1BHTnBjbU5zWlNCamVEMGlOVEFpSUdONVBTSTFNQ0lnY2owaU5EQWlJR1pwYkd3OUlpTkdSams1T1RraUlITjBjbTlyWlQwaUl6QXdNQ0lnYzNSeWIydGxMWGRwWkhSb1BTSXlJaTgrQ2lBZ1BHTnBjbU5zWlNCamVEMGlNelVpSUdONVBTSTBNQ0lnY2owaU5TSWdabWxzYkQwaUl6QXdNQ0l2UGdvZ0lEeGphWEpqYkdVZ1kzZzlJalkxSWlCamVUMGlOREFpSUhJOUlqVWlJR1pwYkd3OUlpTXdNREFpTHo0S0lDQThjR0YwYUNCa1BTSk5NekFnTnpVZ1VUVXdJRFl3SURjd0lEYzFJaUJ6ZEhKdmEyVTlJaU13TURBaUlITjBjbTlyWlMxM2FXUjBhRDBpTXlJZ1ptbHNiRDBpYm05dVpTSXZQZ284TDNOMlp6ND0ifQ==";

    string public constant SAD_MOOD_URI =
        "data:application/json;base64,eyJuYW1lIjoiTW9vZCBORlQiLCAiZGVzY3JpcHRpb24iOiJBbiBORlQgdGhhdCByZWZsZWN0cyB0aGUgbW9vZCBvZiB0aGUgb3duZXIsIDEwMCUgb24gQ2hhaW4hIiwgImF0dHJpYnV0ZXMiOiBbeyJ0cmFpdF90eXBlIjogIm1vb2RpbmVzcyIsICJ2YWx1ZSI6IDEwMH1dLCAiaW1hZ2UiOiJkYXRhOmltYWdlL3N2Zyt4bWw7YmFzZTY0LFBITjJaeUI0Yld4dWN6MGlhSFIwY0RvdkwzZDNkeTUzTXk1dmNtY3ZNakF3TUM5emRtY2lJSFpwWlhkQ2IzZzlJakFnTUNBeE1EQWdNVEF3SWlCM2FXUjBhRDBpTVRBd0lpQm9aV2xuYUhROUlqRXdNQ0krQ2lBZ1BHTnBjbU5zWlNCamVEMGlOVEFpSUdONVBTSTFNQ0lnY2owaU5EQWlJR1pwYkd3OUlpTkdSalUxTlRVaUlITjBjbTlyWlQwaUl6QXdNQ0lnYzNSeWIydGxMWGRwWkhSb1BTSXlJaTgrQ2lBZ1BHTnBjbU5zWlNCamVEMGlNelVpSUdONVBTSTBNQ0lnY2owaU5TSWdabWxzYkQwaUl6QXdNQ0l2UGdvZ0lEeGphWEpqYkdVZ1kzZzlJalkxSWlCamVUMGlOREFpSUhJOUlqVWlJR1pwYkd3OUlpTXdNREFpTHo0S0lDQThjR0YwYUNCa1BTSk5NekFnTmpVZ1REY3dJRFkxSWlCemRISnZhMlU5SWlNd01EQWlJSE4wY205clpTMTNhV1IwYUQwaU15SWdabWxzYkQwaWJtOXVaU0l2UGdvZ0lEeHdZWFJvSUdROUlrMHlOU0F6TUNCTU5EVWdNalVpSUhOMGNtOXJaVDBpSXpBd01DSWdjM1J5YjJ0bExYZHBaSFJvUFNJeklpQm1hV3hzUFNKdWIyNWxJaTgrQ2lBZ1BIQmhkR2dnWkQwaVRUYzFJRE13SUV3MU5TQXlOU0lnYzNSeWIydGxQU0lqTURBd0lpQnpkSEp2YTJVdGQybGtkR2c5SWpNaUlHWnBiR3c5SW01dmJtVWlMejRLUEM5emRtYysifQ==";

    address public constant USER = address(1);

    function setUp() public {
        deployer = new DeployMoodNft();
        moodNft = deployer.run();
    }

    //测试构造的NFT名称和符号是否正确
    function testInitializedCorrectly() public view {
        string memory NFT_NAME = "Mood NFT";
        string memory NFT_SYMBOL = "MN";

        assert(keccak256(abi.encodePacked(moodNft.name())) == keccak256(abi.encodePacked((NFT_NAME))));
        assert(keccak256(abi.encodePacked(moodNft.symbol())) == keccak256(abi.encodePacked((NFT_SYMBOL))));
    }

    //测试铸造NFT功能
    function testCanMintAndHaveABalance() public {
        vm.prank(USER);
        moodNft.mintNft();

        assert(moodNft.balanceOf(USER) == 1);
        assert(keccak256(abi.encodePacked(moodNft.tokenURI(0))) == keccak256(abi.encodePacked(ANGRY_MOOD_URI)));
    }

    //测试修改NFT图片
    function testFlipTokenToSad() public {
        vm.prank(USER);
        moodNft.mintNft();
        //console.log(moodNft.tokenURI(0));

        vm.prank(USER);
        moodNft.flipMood(0);
        //console.log(moodNft.tokenURI(0));

        assert(keccak256(abi.encodePacked(moodNft.tokenURI(0))) == keccak256(abi.encodePacked(SAD_MOOD_URI)));
    }

    // logging events doesn't work great in foundry-zksync
    function testEventRecordsCorrectTokenIdOnMinting() public  { // Removed `onlyVanillaFoundry` to allow compatibility with custom Foundry setups and zkSync chains.

        uint256 currentAvailableTokenId = moodNft.getTokenCounter();

        vm.prank(USER);
        vm.recordLogs();
        moodNft.mintNft();
        Vm.Log[] memory entries = vm.getRecordedLogs();

        bytes32 tokenId_proto = entries[1].topics[1];
        uint256 tokenId = uint256(tokenId_proto);

        assertEq(tokenId, currentAvailableTokenId);
    }
}