# 个人 Patch 总状态

本文件是 AzerothCore 个人研发 patch 的唯一总状态记录。以后新增、修改、验证或废弃个人 patch，都在本文件中维护。

## 项目范围

| 项目 | 当前值 |
|---|---|
| 服务端源码 | `D:\Developer\Workspace\azerothcore-wotlk` |
| 当前分支 | `develop` |
| 构建目录 | `build` |
| 安装目录 | `out\install` |
| 运行时目录 | `var` |
| 客户端 | `D:\Game\World of Warcraft 3.3.5 - Gaming` |
| 客户端数据 | `out\install\Data` |
| CodeGraph | 已同步，CLI 1.6.7 |

## 总体状态

当前没有已安装到客户端的个人资源 patch。P-001 已完成源码实现，尚未启动服务器做运行验证。

已完成的准备工作包括：

- AzerothCore 已同步到官方最新代码
- `develop` 分支已推送到个人远程仓库
- 项目已完成 RelWithDebInfo 构建
- Gaming 客户端的 DBC、Maps、VMAPS 和 MMAPS 已抽取到 `out\install\Data`
- 已建立反和谐资料目录 `反和谐`
- 后续小范围源码修改可以使用增量编译

## Patch 清单

| 编号 | Patch 名称 | 类型 | 状态 | 当前版本 | 目标 | 备注 |
|---|---|---|---|---|---|---|
| P-001 | 玩家及玩家控制单位必中 | AzerothCore 服务端源码 | 已编译，待运行验证 | 1 | 让玩家、宠物和召唤物的攻击跳过指定防御结果 | 配置项默认关闭 |
| P-002 | 反和谐客户端资源 | WoW 客户端 MPQ | 资料准备 | 0 | 管理图标、模型、纹理和法术视觉资源 | 尚未生成最终 MPQ |
| P-003 | 统一天赋点规则 | AzerothCore 服务端源码 | 已编译，待运行验证 | 1 | 10级获得21点，之后每级增加3点，统一适用于所有职业 | 80级基础天赋点为231，保留额外奖励点和倍率 |
| P-004 | 宠物基础天赋点 | AzerothCore 服务端源码 | 已编译，待运行验证 | 1 | 宠物获取后拥有至少50点天赋点 | 保留宠物天赋加成、脚本钩子和倍率 |
| P-005 | 宠物永久快乐 | AzerothCore 服务端源码 | 已编译，待运行验证 | 1 | 让原有快乐度机制中的猎人宠物始终保持 Happy | 保留原有快乐度字段和客户端状态同步 |
| P-006 | 宠物仇恨倍率 | AzerothCore 服务端源码 | 已编译，待运行验证 | 1 | 将玩家控制宠物原有仇恨来源乘以1000 | 配置项默认1000，限制范围为0到1000 |
| P-007 | 满级武器技能与双倍暴击 | AzerothCore 服务端源码和配置 | 已编译，待运行验证 | 1 | 玩家等级型技能自动满级，物理和法术暴击率翻倍 | 法术暴击同时覆盖治疗暴击 |
| P-008 | 玩家与宠物三倍躲闪 | AzerothCore 服务端源码和配置 | 已编译，待运行验证 | 1 | 玩家和玩家控制宠物的躲闪概率乘以3 | 配置项默认3 |
| P-009 | 移除碾压伤害 | AzerothCore 服务端源码 | 已编译，待运行验证 | 1 | 游戏中不再产生 `MELEE_HIT_CRUSHING` | 仅移除近战结果中的碾压判定 |

## P-001 玩家及玩家控制单位必中

### 已确定目标

玩家本人、宠物和玩家控制的召唤物获得统一规则：

- 普通攻击不受 Miss、Dodge、Parry、Block 和 Glancing 影响
- 近战型和远程型技能不受命中失败、躲闪、招架和格挡影响
- 魔法法术不受 Miss、Resist 和 Deflect 影响
- 暴击逻辑是否保留，需要在实现时单独确认

### 计划修改位置

```text
src/server/game/Entities/Unit/Unit.cpp
  Unit::RollMeleeOutcomeAgainst
  Unit::MeleeSpellHitResult

src/server/game/Entities/Object/Object.cpp
  WorldObject::MagicSpellHitResult
```

### 玩家控制者识别

优先复用现有函数：

```cpp
GetCharmerOrOwnerPlayerOrPlayerItself()
```

这样可以覆盖玩家本人、宠物、召唤物和图腾，避免重复实现所有权判断。

### 已实现内容

- `Unit::RollMeleeOutcomeAgainst` 对玩家控制单位返回普通命中
- `Unit::MeleeSpellHitResult` 对玩家控制单位返回法术命中
- `WorldObject::MagicSpellHitResult` 对玩家控制单位返回法术命中
- 新增配置项 `Player.GuaranteedHit.Enabled`
- 配置默认关闭，启用后才改变战斗结果
- 已完成 RelWithDebInfo 增量编译和安装
- CodeGraph 已同步

### 当前明确保留的机制

只修改上述三个命中函数时，以下逻辑仍然保留：

- 目标有效性
- 距离和视野检查
- Boss Evade
- 法术免疫
- 伤害免疫
- 法术反射

如果后续需要让免疫和反射也失效，必须单独扩大范围并更新本节记录。

### 编译和验证计划

源码修改后使用增量编译：

```powershell
cmake --build build --config RelWithDebInfo --parallel 12
cmake --install build --config RelWithDebInfo --prefix out/install
```

至少验证：

- 主手、双手和副手攻击
- 普通远程攻击
- 近战型技能
- 普通魔法伤害
- 玩家宠物和召唤物
- 玩家对玩家
- 玩家对生物
- Boss Evade 没有被破坏

## P-002 反和谐客户端资源

### 资料位置

```text
反和谐\wow-335-censorship-comparison.md
反和谐\wow-gaming-icons-mpq-compare.md
反和谐\docs_wow_censorship_manifest.csv
反和谐\docs_wow_gaming_icons_mpq_compare.csv
```

### 当前结果

- 已确认 Gaming 客户端的散装 ICON 与 MPQ 存在 3 个内容差异
- 已抽取 Gaming 客户端完整服务器数据
- 尚未生成最终个人 MPQ
- 尚未将 enUS 资源写入 Gaming 客户端

### 资源 patch 原则

- 保留原始客户端备份
- 每个主题单独生成 patch
- 不直接修改 `common.MPQ`、`patch.MPQ` 或 `patch-zhCN.MPQ`
- 每个 patch 记录来源文件、目标路径、哈希和验证结果
- 生成的 MPQ 放入独立测试目录后再复制到客户端

## P-003 统一天赋点规则

### 已实现内容

- 修改 `src/server/game/Entities/Player/Player.cpp` 中的 `Player::CalculateTalentsPoints`
- 10级及以上使用 `21 + (等级 - 10) * 3` 计算基础天赋点
- 9级及以下基础天赋点为 0
- 移除死亡骑士在 `MAP_EBON_HOLD` 的特殊计算分支，死亡骑士与其他职业使用同一规则
- 保留现有额外奖励点和 `RATE_TALENT` 倍率机制

### 计算结果

| 等级 | 基础天赋点 |
|---:|---:|
| 9 | 0 |
| 10 | 21 |
| 55 | 156 |
| 58 | 165 |
| 80 | 231 |

### 构建状态

- C++ codestyle 检查已通过
- `cmake --build build --config RelWithDebInfo --parallel 12` 已通过
- 已完成增量编译，重新编译了 `Player.cpp` 并重新链接 `worldserver.exe`
- 尚未完成服务器运行验证

## P-004 宠物基础天赋点

### 已实现内容

- 修改 `src/server/game/Entities/Pet/Pet.cpp` 中的 `Pet::GetMaxTalentPointsForLevel`
- 宠物基础天赋点固定为50点，不再随宠物等级按原版公式增长
- 保留宠物天赋加成光环、脚本钩子和 `RATE_TALENT_PET` 倍率，因此最终点数可以大于50
- 未修改宠物天赋树选择规则，单只宠物仍只能学习所属的一棵树

### 构建状态

- C++ codestyle 检查已通过
- 已完成增量编译，重新编译了 `Pet.cpp` 并重新链接 `worldserver.exe`
- 尚未完成服务器运行验证

## P-005 宠物永久快乐

### 已实现内容

- 修改 `src/server/game/Entities/Pet/Pet.cpp`
- 猎人宠物加载和驯服创建时设置为最大快乐度
- 取消死亡导致的快乐度下降
- 保留原有定时快乐度更新路径，但每次保持最大快乐度
- `Pet::GetHappinessState()` 固定返回现有的 `HAPPY` 状态
- 其他宠物类型不新增快乐度机制

### 构建状态

- C++ codestyle 检查已通过
- 已完成增量编译，重新编译了 `Pet.cpp` 并重新链接 `worldserver.exe`
- 尚未完成服务器运行验证

## P-006 宠物仇恨倍率

### 已实现内容

- 修改 `src/server/game/Combat/ThreatManager.cpp`
- 玩家控制宠物的原有仇恨在正常修正后乘以 `Pet.Threat.Multiplier`
- 默认配置为 `1000`
- 覆盖宠物伤害、技能和其他原有仇恨来源
- 未修改嘲讽、Boss 固定目标和其他特殊目标机制
- 客户端仇恨更新包的显示值超过 `uint32` 范围时限制为最大值，避免数据包转换溢出

### 溢出分析

- 服务端内部仇恨使用 `float`，常规伤害乘以1000后远低于 `float` 上限
- 客户端仇恨更新字段是 `uint32`，并且发送前还会乘以100，因此增加了饱和处理
- 配置值验证范围为 `0` 到 `1000`

### 构建状态

- C++ codestyle 检查已通过
- 已完成增量编译，重新编译了受配置头影响的服务端目标并重新链接 `worldserver.exe`
- 尚未完成服务器运行验证

## P-007 满级武器技能与双倍暴击

### 已实现内容

- `AlwaysMaxSkillForLevel` 的源码默认值和分发配置均设为 `1`
- 玩家登录和升级时，等级型技能自动设置为当前等级上限
- 修改 `Player::UpdateCritPercentage`
- 主手、副手和远程暴击率统一乘以2
- 修改 `Player::UpdateSpellCritChance`
- 各法术学校的法术暴击率统一乘以2，覆盖治疗暴击
- 保留现有 `Stats.Limits.Crit` 上限逻辑

### 构建状态

- C++ codestyle 检查已通过
- 已完成增量编译，重新编译了 `StatSystem.cpp`、`WorldConfig.cpp` 并重新链接 `worldserver.exe`
- 尚未完成服务器运行验证

## P-008 玩家与宠物三倍躲闪

### 已实现内容

- 新增 `Player.Dodge.Multiplier` 配置项，默认值为 `3`
- 玩家躲闪面板值和实际战斗判定均使用该倍率
- 玩家控制宠物的基础躲闪和躲闪光环修正均使用该倍率
- 其他普通生物、Boss 和图腾不受该倍率影响

### 构建状态

- C++ codestyle 检查已通过
- 已完成增量编译，重新编译了受配置头影响的服务端目标并重新链接 `worldserver.exe`
- 尚未完成服务器运行验证

## P-009 移除碾压伤害

### 已实现内容

- 从 `Unit::RollMeleeOutcomeAgainst()` 移除碾压判定分支
- 游戏近战结果不再返回 `MELEE_HIT_CRUSHING`
- 未修改普通伤害、命中、擦过、暴击或仇恨逻辑

### 构建状态

- C++ codestyle 检查已通过
- 已完成增量编译，重新编译了 `Unit.cpp` 并重新链接 `worldserver.exe`
- 尚未完成服务器运行验证

## P-010 玩家重置全部副本锁定

### 已实现内容

- 复用现有 `CMSG_RESET_INSTANCES` 请求
- 新增 `Player.ResetAllInstances.Enabled` 配置项
- 遍历玩家所有副本难度下的保存绑定
- 同时处理普通地下城、英雄地下城和团队副本
- 仅解除发起玩家与共享实例的绑定
- 仍被其他玩家使用的共享实例保留原有进度
- 发起玩家是最后一个绑定者时，由现有清理流程删除实例进度数据
- 有玩家正在副本内时保留该实例绑定，避免强制破坏运行中的副本
- 仅修改服务端逻辑和分发配置，不修改客户端

### 构建状态

- C++ codestyle 检查已通过
- 已完成增量编译并重新链接 `worldserver.exe`
- 已安装到 `out/install`
- 尚未完成服务器运行验证

## 版本记录

| 日期 | 变更 | 结果 |
|---|---|---|
| 2026-12-19 | 建立个人 Patch 总状态文件 | 初始状态，P-001 处于设计中，P-002 处于资料准备 |
| 2026-12-19 | 实现 P-001 服务端必中逻辑 | 已完成源码修改、增量编译和安装，等待运行验证 |
| 2026-12-19 | 实现 P-003 统一天赋点规则 | 已完成源码修改和增量编译，等待运行验证 |
| 2026-12-19 | 实现 P-004 宠物基础天赋点 | 已完成源码修改和增量编译，等待运行验证 |
| 2026-12-19 | 实现 P-005 宠物永久快乐 | 已完成源码修改和增量编译，等待运行验证 |
| 2026-12-19 | 实现 P-006 宠物仇恨倍率 | 已完成源码修改、溢出保护和增量编译，等待运行验证 |
| 2026-12-19 | 实现 P-007 满级武器技能与双倍暴击 | 已完成源码修改、配置更新和增量编译，等待运行验证 |
| 2026-12-19 | 实现 P-008 玩家与宠物三倍躲闪 | 已完成源码修改、配置更新和增量编译，等待运行验证 |
| 2026-12-19 | 实现 P-009 移除碾压伤害 | 已完成源码修改和增量编译，等待运行验证 |
| 2026-12-19 | 实现 P-010 玩家重置全部副本锁定 | 已完成源码修改、增量编译和安装，等待运行验证 |

## 维护规则

1. 新增 patch 先在“Patch 清单”登记。
2. 修改前记录目标、范围和预期结果。
3. 修改后记录实际文件、构建结果和测试结果。
4. 未完成项目必须保持“设计中”或“验证中”状态。
5. 废弃项目保留历史记录，并标记废弃原因。
6. 每次 patch 变更都更新“版本记录”。
