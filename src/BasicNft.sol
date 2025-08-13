// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";

contract BasicNft is ERC721 {
    error BasicNft__TokenUriNotFound();

    //tokenId到tokenURI的映射
    //tokenURI可以是一个外部URL，可以是一个ipfs地址，也可以是一个base64编码的JSON字符串(直接存储在链上,非常贵)
    mapping(uint256 tokenId => string tokenUri) private s_tokenIdToUri;
    uint256 private s_tokenCounter;

    //构造函数时命名NFT合约的名称和符号，NFT初始为0个
    constructor() ERC721("Diabellstar", "DBS") {
        s_tokenCounter = 0;
    }

    //mintNft函数用于铸造新的NFT，参数为tokenURI(json元数据)
    function mintNft(string memory tokenUri) public {
        s_tokenIdToUri[s_tokenCounter] = tokenUri;
        // _safeMint 是 OpenZeppelin 的 ERC-721 合约中定义的一种函数，用于安全地铸造NFT
        //为指定的tokenID添加一个新所有者，并返回一个布尔值，表示铸造是否成功
        _safeMint(msg.sender, s_tokenCounter);
        s_tokenCounter = s_tokenCounter + 1;
    }

    //tokenURI函数用于获取指定tokenId对应的tokenURI，
    //这个函数是ERC-721合约中定义的(需要开发者重写)，返回NFT的元数据。钱包市场之类的Dapp都会调用这个函数来获取NFT的详细信息
    function tokenURI(uint256 tokenId) public view override returns (string memory) {
        if (ownerOf(tokenId) == address(0)) {
            revert BasicNft__TokenUriNotFound();
        }
        return s_tokenIdToUri[tokenId];
    }

    //查询已铸造NTF的个数
    function getTokenCounter() public view returns (uint256) {
        return s_tokenCounter;
    }
}