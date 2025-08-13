// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;
//部署MoodNft合约的脚本

import {Script} from "forge-std/Script.sol";
import {MoodNft} from "../src/MoodNft.sol";
import {Base64} from "@openzeppelin/contracts/utils/Base64.sol";
import {console} from "forge-std/console.sol";

contract DeployMoodNft is Script {
    uint256 public DEFAULT_ANVIL_PRIVATE_KEY = 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80;

    function run() external returns (MoodNft) {
        //三个图片的矢量代码字符串
        string memory angrySvg = vm.readFile("./img_svg/angry.svg");
        string memory sadSvg = vm.readFile("./img_svg/sad.svg");
        string memory smileSvg = vm.readFile("./img_svg/smile.svg");

        vm.startBroadcast();
        //部署时，按顺序传入 angry sad smile 三个svg字符串的uri，base64编码的字符串
        MoodNft moodNft = new MoodNft(svgToImageURI(angrySvg), svgToImageURI(sadSvg), svgToImageURI(smileSvg));
        vm.stopBroadcast();
        return moodNft;
    }

    // You could also just upload the raw SVG and have solildity convert it!
    // 将svg矢量代码的字符串转换为base64编码的字符串
    function svgToImageURI(string memory svg) public pure returns (string memory) {
        // example:
        // '<svg width="500" height="500" viewBox="0 0 285 350" fill="none" xmlns="http://www.w3.org/2000/svg"><path fill="black" d="M150,0,L75,200,L225,200,Z"></path></svg>'
        // would return ""
        string memory baseURI = "data:image/svg+xml;base64,";
        string memory svgBase64Encoded = Base64.encode(
            bytes(string(abi.encodePacked(svg))) // Removing unnecessary type castings, this line can be resumed as follows : 'abi.encodePacked(svg)'
        );
        return string(abi.encodePacked(baseURI, svgBase64Encoded));
    }
}