// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {Base64} from "@openzeppelin/contracts/utils/Base64.sol";

contract MoodNft is ERC721, Ownable {
    error ERC721Metadata__URI_QueryFor_NonExistentToken();
    error MoodNft__CantFlipMoodIfNotOwner();

    enum NFTState {
        ANGRY,
        SAD,
        SMILE  
    }

    uint256 private s_tokenCounter;
    string private s_angrySvgUri;
    string private s_sadSvgUri;
    string private s_smileSvgUri;

    mapping(uint256 => NFTState) private s_tokenIdToState;

    event CreatedNFT(uint256 indexed tokenId);

    //传入三个svg字符串，分别对应三个不同的NFT图片，NFT初始为0个
    constructor(string memory angrySvgUri, string memory sadSvgUri, string memory smileSvgUri) ERC721("Mood NFT", "MN") Ownable(msg.sender) {
        s_tokenCounter = 0;
        s_angrySvgUri = angrySvgUri;
        s_sadSvgUri = sadSvgUri;
        s_smileSvgUri = smileSvgUri;
    }

    //铸造NFT的函数
    function mintNft() public {
        // how would you require payment for this NFT?
        uint256 tokenCounter = s_tokenCounter;
        _safeMint(msg.sender, tokenCounter);
        s_tokenCounter = s_tokenCounter + 1;
        emit CreatedNFT(tokenCounter);
    }

    //修改NFT图片的函数
    function flipMood(uint256 tokenId) public {
        //只有nft的所有者或者授权用户可以修改NFT图片
        if (getApproved(tokenId) != msg.sender && ownerOf(tokenId) != msg.sender) {
            revert MoodNft__CantFlipMoodIfNotOwner();
        }

        //angry -> sad -> smile -> angry... 循环
        if (s_tokenIdToState[tokenId] == NFTState.ANGRY) {
            s_tokenIdToState[tokenId] = NFTState.SAD;
        }else if (s_tokenIdToState[tokenId] == NFTState.SAD){
            s_tokenIdToState[tokenId] = NFTState.SMILE;
        }else {
            s_tokenIdToState[tokenId] = NFTState.ANGRY;
        }
    }

    function _baseURI() internal pure override returns (string memory) {
        return "data:application/json;base64,";
    }

    //tokenURI函数用于获取指定tokenId对应的tokenURI，这里会得到一个大的base64编码的json字符串，包含NFT的图片、名称、描述等信息
    //这个函数是ERC-721合约中定义的(需要开发者重写)，返回NFT的元数据。钱包市场之类的Dapp都会调用这个函数来获取NFT的详细信息
    function tokenURI(uint256 tokenId) public view virtual override returns (string memory) {
        if (ownerOf(tokenId) == address(0)) {
            revert ERC721Metadata__URI_QueryFor_NonExistentToken();
        }

        //根据不同的tonId获取NFT图片
        string memory imageURI;
        if (s_tokenIdToState[tokenId] == NFTState.SAD) {
            imageURI = s_sadSvgUri;
        }else if (s_tokenIdToState[tokenId] == NFTState.ANGRY) {
            imageURI = s_angrySvgUri;
        }else {
            imageURI = s_smileSvgUri;
        }

        return string(
            //abi.encodePacked 将多个参数打包为紧凑的字节数组
            abi.encodePacked(
                _baseURI(),
                Base64.encode(
                    bytes( // bytes casting actually unnecessary as 'abi.encodePacked()' returns a bytes
                        abi.encodePacked(
                            '{"name":"',
                            name(), // You can add whatever name here
                            '", "description":"An NFT that reflects the mood of the owner, 100% on Chain!", ',
                            '"attributes": [{"trait_type": "moodiness", "value": 100}], "image":"',
                            imageURI,
                            '"}'
                        )
                    )
                )
            )
        );
    }

    function getSmileSVG() public view returns (string memory) {
        return s_smileSvgUri;
    }

    function getSadSVG() public view returns (string memory) {
        return s_sadSvgUri;
    }

    function getAngrySVG() public view returns (string memory) {
        return s_angrySvgUri;
    }

    function getTokenCounter() public view returns (uint256) {
        return s_tokenCounter;
    }
}