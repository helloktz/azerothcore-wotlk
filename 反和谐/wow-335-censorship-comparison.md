# WoW 3.3.5 和谐内容与客户端对照记录

## 范围

- 目标客户端：`D:\Game\World of Warcraft 3.3.5 - Gaming`
- 国服基准：`D:\Game\World of Warcraft 3.3.5.12340 zhCN`
- enUS 基准：`D:\Game\World of Warcraft 3.3.5a (12340) enUS`
- 对照范围暂时排除 `Interface`、`WTF`、`Logs` 等散装文件。客户端版本均按 3.3.5 / 12340 处理。

## 网上已知的和谐项目

| 项目 | 公开资料中的描述 | 当前结论 |
|---|---|---|
| 血液颜色 | 红血改为绿色，早期补丁报道也出现过黑血描述 | **待二进制资源确认**。不能仅凭资料判断当前 3.3.5 目录采用哪一版效果 |
| 玩家死亡效果 | 玩家尸体转为墓碑，地面不出现玩家骷髅 | **待运行时确认**。它可能由客户端模型、服务器死亡状态或两者共同决定 |
| 亡灵角色 | 骨骼外露部分覆盖为肉，腐烂、露肠效果减少 | **候选的模型与纹理替换** |
| 缝合怪、憎恶等 | 伤口和内脏被覆盖，部分资料描述为布袋、稻草或平滑肉体 | **候选的模型与纹理替换** |
| 骷髅、头骨装饰 | 场景、模型、物品和图标中的骷髅或头骨被移除、覆盖或替换 | **候选的模型、WMO、BLP、图标替换** |
| DK 相关图标 | 尸爆等涉及骨头或尸体的图标被箱子、包或其他图案替换 | **待定位具体图标路径** |
| 巫妖王及冰冠内容 | 骷髅龙、死亡骑士坐骑等被替换为非骨骼外观，部分场景装饰被改动 | **候选的模型与场景资源替换** |
| 任务文字 | 涉及啃食头颅、肢解和残酷描述的文字被弱化 | **待 dbc 与本地化文本对照** |

## 公开资料

- [The Mary Sue 对巫妖王国服和谐的整理](https://www.themarysue.com/wrath-of-the-lich-king-china-censorship/)
- [Engadget 对中国版 WoW 的历史整理](https://www.engadget.com/2014-01-17-wow-archivist-wow-in-china-an-uncensored-history.html)
- [ZOL 2009 年图标和谐报道](https://game.zol.com.cn/143/1430359.html)
- [Vortex Gaming 的版本差异汇总](https://vortexgaming.io/en/postdetail/671234)
- [Reddit 图像对照汇总](https://www.reddit.com/r/wow/comments/49x7m0/chinese_wow_censorship_comparisonlots_of/)

这些资料包含不同年代和不同资料片内容，不能直接当作 3.3.5 的文件清单。它们只用于建立候选项目。

## 本地初步结果

### MPQ 文件层面

三个目录均含 `common.MPQ`、`common-2.MPQ`、`expansion.MPQ`、`lichking.MPQ`、`patch.MPQ` 和 `patch-2.MPQ`。国服目录额外有 `patch-3.MPQ`、`patch-6.MPQ`、`patch-9.MPQ`、`patch-T.MPQ`。enUS 目录有 `patch-3.MPQ`，Gaming 目录目前没有这些额外国服小补丁。

`common.MPQ`、`lichking.MPQ` 和 `patch.MPQ` 的文件大小在国服、Gaming、enUS 之间均有差异。这证明三套客户端的归档内容不完全相同，但不能单凭归档大小断定每个差异都是和谐资源。

### 文件名清单扫描

已对 MPQ 内部文件名使用 `MPQEditor-cli` 扫描，关键词包括 `skull`、`skeleton`、`blood`、`undead`、`zombie`、`ghoul`、`abomination`、`deathknight` 和 `icon`。原始结果保存在 [`docs_wow_censorship_manifest.csv`](docs_wow_censorship_manifest.csv)。

关键词扫描只能说明文件存在与否。绝大多数资源文件名在三个客户端都相同，真正的和谐通常表现为同路径文件内容不同，不能通过文件名扫描确认。

## 当前确认等级

1. **已确认存在版本差异**：三个客户端 MPQ 归档大小不同，国服还有额外小补丁。
2. **已确认的和谐主题**：骷髅、头骨、血液、亡灵腐烂效果、玩家死亡表现、DK 图标和部分任务文本。这一层来自多份历史公开资料。
3. **尚未确认的具体替换文件**：当前没有把每个候选资源从三个 MPQ 中提取后做字节或图像级对照，因此不能把某个具体 `.m2`、`.blp` 或 `.dbc` 路径标记为已替换。
4. **Gaming 客户端身份**：本记录暂按目标客户端处理，尚未证明它与国服完全相同。后续应以 Gaming 对国服和 enUS 的逐文件内容比较为准。

## 下一步建议

按优先级进行逐文件比较：

1. 从三个客户端建立完整 MPQ 文件路径清单，并按最终加载顺序解析同名覆盖关系。
2. 对候选目录 `Interface\Icons`、`Creature`、`Character`、`World\wmo`、`World\Expansion02`、`Spells`、`Textures` 做内容哈希比较。
3. 对不同的 `.blp` 生成缩略图联系对照，对不同的 `.m2` 记录模型路径和引用纹理。
4. 再比较本地化 `DBFilesClient` 中任务和物品文本，区分文本和谐与资源和谐。
