# Gaming 客户端散装 ICON 与 MPQ 对照

对照目录 `D:\Game\World of Warcraft 3.3.5 - Gaming\Interface\ICONS`，共 48 个 `.blp` 文件。查询 Gaming 客户端全部 MPQ，并对找到的同路径资源提取后计算 SHA-256。

## 结果

| 分类 | 数量 | 含义 |
|---|---:|---|
| 与 MPQ 内容相同 | 36 | 散装文件是 MPQ 中同名资源的相同副本 |
| 与 MPQ 内容不同 | 3 | 散装文件覆盖了 MPQ 中的同名资源，已发生实际内容差异 |
| MPQ 中没有同名文件 | 9 | 这些散装文件不是当前 Gaming MPQ 的同路径副本，可能是额外文件、路径大小写差异或来自其他版本 |

## 已确认的实际差异

- `INV_MISC_BONE_HUMANSKULL_02.BLP`
  - MPQ 中存在于 `locale-zhCN.MPQ` 和 `patch-zhCN-2.MPQ`
  - 散装文件与两个 MPQ 版本的 SHA-256 均不同
- `Quest_12252_Icon.blp`
  - MPQ 中存在于 `patch-zhCN.MPQ`
  - 散装文件与 MPQ 内容不同
- `SPELL_DEATHKNIGHT_BLOODBOIL.BLP`
  - MPQ 中存在于 `locale-zhCN.MPQ` 和 `patch-zhCN.MPQ`
  - 散装文件与两个 MPQ 版本的 SHA-256 均不同

这 3 个文件可以确认是“散装 ICON 覆盖 MPQ 同路径内容”的实际差异。它们是否属于和谐替换，还需要将 BLP 解码后与 enUS 对应图像做视觉或像素对照。

36 个相同文件不能作为和谐资源的证据，因为它们只是散装复制品。9 个在 MPQ 中找不到的文件也不能直接判定为和谐文件。

完整逐文件结果见 [`docs_wow_gaming_icons_mpq_compare.csv`](docs_wow_gaming_icons_mpq_compare.csv)。
