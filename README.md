## foundry-erc721部署NFT的智能合约

# 智能合约功能总结（AI生成）

------------------------------------------------------------------------------------------------------------------

## 📄 BasicNft 智能合约功能说明
`BasicNft` 是一个基于 OpenZeppelin ERC-721 标准实现的基础 NFT 合约，允许用户铸造带有自定义元数据的 NFT，并查询其信息。合约设计简洁，适合教学、原型开发或作为更复杂 NFT 项目的基础。
![nft展示效果](ipfs_example.png)
---

### 1. 🏷️ 合约初始化

```solidity
constructor() ERC721("Diabellstar", "DBS")
```
- 设置 NFT 名称为 `Diabellstar`，符号为 `DBS`
- 初始化 token 计数器为 0

---

### 2. 🧪 NFT 铸造函数
```solidity
function mintNft(string memory tokenUri) public
```
- 用户调用该函数可铸造一个新的 NFT
- 将传入的 `tokenUri` 存储在映射 `s_tokenIdToUri` 中
- 使用 `_safeMint` 安全地将 NFT 分配给调用者地址
- 自动递增 `s_tokenCounter`，确保每个 tokenId 唯一

---

### 3. 🔍 元数据查询函数
```solidity
function tokenURI(uint256 tokenId) public view override returns (string memory)
```
- 重写 ERC-721 的 `tokenURI` 函数
- 返回指定 `tokenId` 的元数据 URI
- 如果该 `tokenId` 没有所有者，则抛出自定义错误 `BasicNft__TokenUriNotFound`

---

### 4. 📊 铸造数量查询
```solidity
function getTokenCounter() public view returns (uint256)
```
- 返回当前已铸造的 NFT 数量（即下一个 tokenId）

---

## 🧩 数据结构与变量说明
| 变量名             | 类型                       | 说明                                               |
|--------------------|----------------------------|----------------------------------------------------|
| `s_tokenIdToUri`   | `mapping(uint256 => string)` | 存储每个 tokenId 对应的元数据 URI                 |
| `s_tokenCounter`   | `uint256`                  | 记录已铸造 NFT 的数量，用作下一个 tokenId         |

---

## ⚠️ 安全与设计考量
- 使用 `_safeMint` 确保 NFT 不会被锁死在不支持 ERC-721 的合约地址中
- 自定义错误 `BasicNft__TokenUriNotFound` 提高 gas 效率与可读性
- 当前合约允许任何人铸造 NFT，适合开放式 mint；如需限制权限或收费，请添加访问控制与支付逻辑

---

## 🚀 可扩展建议
- 添加 `setTokenUri` 函数以支持 URI 更新（建议加权限控制）
- 集成 `mintFee` 机制，实现付费铸造
- 使用 `Ownable` 或 `AccessControl` 模块限制 mint 权限
- 支持 `baseURI` 自动拼接，提升存储效率
- 集成 IPFS 或 Arweave，实现元数据去中心化存储

------------------------------------------------------------------------------------------------------------------

## 🛠️ interactions.s.sol 铸造合约脚本简要说明

该脚本用于在已部署的 `BasicNft` 合约上铸造一个 NFT，使用 Foundry 的 `Script` 工具自动获取合约地址并调用 `mintNft` 函数。

### 🔧 核心逻辑

- 引入 `DevOpsTools` 获取最近部署的 `BasicNft` 地址  
- 使用 `vm.startBroadcast()` 发起交易  
- 调用 `mintNft(PUG_URI)` 铸造 NFT，元数据存储于 IPFS

### 🖼️ 示例 URI

```solidity
string public constant PUG_URI = "ipfs://.../84815190.json";
```
- 这里我用的是ipfs存储元数据，可替换为其他 IPFS URI 实现不同 NFT 铸造。

------------------------------------------------------------------------------------------------------------------


## 📄 MoodNft 智能合约功能说明
这份智能合约 `MoodNft` 是一个基于 ERC-721 标准的可变情绪 NFT 合约，具备以下核心功能和设计特点：

---

### 🧠 合约概述
- **名称与符号**：NFT 名称为 `"Mood NFT"`，符号为 `"MN"`
- **继承结构**：
  - `ERC721`：实现 NFT 标准功能
  - `Ownable`：合约部署者拥有所有权，可用于权限控制
  - 使用 `Base64` 工具库对元数据进行编码

---

### 🎨 核心功能

#### 1. **铸造 NFT（mintNft）**
- 任何用户都可以调用 `mintNft()` 来铸造一个新的 NFT
- 每个 NFT 初始状态为 `ANGRY`
- 自动递增 `tokenId`，并触发 `CreatedNFT` 事件
![nft展示效果](svg_example1.png)

#### 2. **情绪切换（flipMood）**
- NFT 拥有者或被授权者可以调用 `flipMood(tokenId)` 来切换 NFT 的情绪状态
- 状态循环顺序为：`ANGRY → SAD → SMILE → ANGRY`
- 使用 `enum NFTState` 枚举来表示三种情绪状态
![nft情绪切换效果](svg_example2.png)

#### 3. **动态元数据（tokenURI）**
- 根据 NFT 当前情绪状态返回不同的 SVG 图片
- 元数据完全链上生成，使用 Base64 编码嵌入 JSON
- 包含字段：
  - `name`: NFT 名称
  - `description`: 描述
  - `attributes`: 固定属性（如 `"moodiness": 100`）
  - `image`: 当前状态对应的 SVG 图片

---

### 🧩 状态与数据管理
- `s_tokenCounter`：记录已铸造的 NFT 数量
- `s_tokenIdToState`：映射每个 `tokenId` 到其当前情绪状态
- `s_angrySvgUri` / `s_sadSvgUri` / `s_smileSvgUri`：三种情绪对应的 SVG 图片字符串

---

### 🔐 权限与安全性
- 只有 NFT 拥有者或被授权者可以切换情绪（通过 `getApproved` 和 `ownerOf` 检查）
- 查询不存在的 `tokenId` 会触发自定义错误 `ERC721Metadata__URI_QueryFor_NonExistentToken`

---

### 🛠️ 辅助函数
- `getSmileSVG()` / `getSadSVG()` / `getAngrySVG()`：返回对应情绪的 SVG 字符串
- `getTokenCounter()`：返回当前已铸造的 NFT 数量

---

### 📌 总结一句话

这是一个**完全链上、可变情绪的 NFT 合约**，允许用户铸造 NFT 并根据拥有者的操作动态切换其情绪状态，所有图像和元数据都以 SVG 和 Base64 格式存储在链上，体现了链上表达与互动的创意设计。

如果你想扩展它，比如加入付费铸造、限量发行、或根据链上事件自动切换情绪，我可以帮你设计下一步。你有想过让它和现实世界的情绪数据联动吗？

------------------------------------------------------------------------------------------------------------------

**从Cyfrin处学习**

- [原课程github](https://github.com/Cyfrin/foundry-fund-me-cu)

- [Cyfrin Updraft](https://updraft.cyfrin.io/courses)

## 常用命令行指令

### 文件夹操作

```shell
$ cd ..                            //退回上个文件夹
$ ls                               //查看文件夹下的所有文件
$ code foundry-smart-contract-lottery     //跳转并打开文件夹下的项目
$ code /foundry-f23/foundry-smart-contract-lottery
```

### 加载env资源

```shell
$ source .env
$ echo $SEPOLIA_PRIVATE_KEY $SEPOLIA_RPC_URL
```

### foundry编译脚本

```shell
$ forge build
$ forge compile
$ forge init foundry-smart-contract-lottery     //创建一个新文件夹，里面是新的foundry项目
```

### 执行测试命令，根据v的个数提高日志级别，详见foundry文档

```shell
$ forge test -vv
$ forge test --match-test testFlipTokenToSad -vv
$ forge test --fork-url $SEPOLIA_RPC_URL  //在分叉环境中测试，不会对主网产生任何影响，分叉环境只能用于测试合约
$ forge test --match-test testPerformUpkeepRevertsIfCheckUpkeepIsFalse --fork-url $SEPOLIA_RPC_URL -vvvv
```

### 查看测试代码对合约代码的覆盖率

```shell
$ forge coverage
$ forge coverage --report debug > coverage.txt
```

### Anvil

```shell
$ anvil
```

### 执行部署合约脚本 deploy 

```shell
$ forge script script/DeployMoodNft.s.sol --rpc-url http://127.0.0.1:8545 --private-key 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80 --broadcast 
$ forge script script/DeployBasicNft.s.sol --rpc-url $SEPOLIA_RPC_URL --private-key $SEPOLIA_PRIVATE_KEY --broadcast --verify --etherscan-api-key $ETHERSCAN_API_KEY -vvvv
```

### 验证合约，铸造链上nft
```shell
$ forge verify-contract 0x8EF5B1224EC2b49D7Bdb0855a80aE7F9312eab57 src/BasicNft.sol:BasicNft --rpc-url $SEPOLIA_RPC_URL --show-standard-json-input > json.json
$ forge script script/Interactions.s.sol:MintBasicNft --rpc-url $SEPOLIA_RPC_URL --private-key $SEPOLIA_PRIVATE_KEY --broadcast
```

### Anvil 执行已部署合约内的函数

```shell
$ cast send 0x5FbDB2315678afecb367f032d93F642f64180aa3 "mintNft()" --rpc-url http://127.0.0.1:8545 --private-key 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80
$ cast send 0x5FbDB2315678afecb367f032d93F642f64180aa3 "flipMood(uint256)" 0 --rpc-url http://127.0.0.1:8545 --private-key 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80 
```

### 查看测试的gas费用

```shell
$ forge snapshot --match-test testWithdrawWithMultipleFunder
```

### git相关操作

```shell
$ git add .
$ git commit -m "描述你的更改"
$ git remote add origin https://github.com/Harold-Zero/foundry-erc721.git 
$ git push -u origin master 
$ git remote -v 
$ git log 
```

### 安装openzeppelin-contracts，更快构建项目的框架

```shell
$ forge install OpenZeppelin/openzeppelin-contracts --no-commit
```
