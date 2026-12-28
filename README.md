# macOS 小工具

零依赖的 macOS 小工具合集，各自独立源码目录、独立构建、独立产物：

```
macos-tools/
├── FileSeeker/            macOS 本地文件检索（mac版everything）
├── Squash/                macOS 文件压缩解压（mac版7z）
└── ClearFileAttributes/   macOS 一键清除文件属性
```

| 目录 | 工具 | 做什么 | 构建产物 |
|---|---|---|---|
| [`FileSeeker/`](./FileSeeker)（macOS 本地文件检索 · mac版everything） | **FileSeeker** | 按文件名快查 + 图形化筛选（类型 / 扩展名多选 / 修改时间）+ 排序，菜单栏常驻、开机自启 | `FileSeeker/dist/FileSeeker.app` |
| [`Squash/`](./Squash)（macOS 文件压缩解压 · mac版7z） | **Squash** | 全格式解压（7-Zip 引擎）、标准 ZIP 压缩、AES-256 加密、GBK 中文名修复、批量/嵌套解压、Finder 右键 | `Squash/build/Squash.app` |
| [`ClearFileAttributes/`](./ClearFileAttributes)（macOS 一键清除文件属性） | **MacOS 一键清除文件属性** | Finder 右键快速操作：解锁并递归清除文件的全部扩展属性（quarantine / 标签等） | `~/Library/Services/清除文件属性.workflow`（Automator 服务） |

三者都无第三方依赖、无 Electron、无网络请求、无遥测，macOS 13+（Apple Silicon），MIT 许可。

## 快速开始

```bash
# 文件搜索
cd FileSeeker && ./build.sh          # 产物：dist/FileSeeker.app
./dist/FileSeeker.app/Contents/MacOS/FileSeeker --selftest

# 压缩解压
cd Squash && ./build.sh              # 产物：build/Squash.app
./build/Squash.app/Contents/MacOS/Squash --selftest

# 安装到 /Applications（Squash 的 Finder 右键服务需要稳定路径）
cd Squash && INSTALL=1 ./build.sh
```

需要 macOS 13+ 与 Swift 6（Xcode Command Line Tools 即可，无需完整 Xcode）。

## 各目录说明

### FileSeeker/（macOS 本地文件检索 · mac版everything）

详见 [`FileSeeker/README.md`](./FileSeeker/README.md)。核心能力：

- SQLite 本地索引（文件名 / 父目录 / 扩展名 / 类型 / 修改时间），157 万行约 103 MB；
- 图形化筛选：文件类型下拉、扩展名多选面板、修改时间区间；
- 四列表格（名称 / 类型 / 修改时间 / 完整路径），表头排序、双击打开、右键在 Finder 显示 / 复制路径；
- 菜单栏常驻（无 Dock 图标），`SMAppService` 原生开机自启。

### Squash/（macOS 文件压缩解压 · mac版7z）

详见 [`Squash/README.md`](./Squash/README.md)。核心能力：

- 7-Zip 引擎（`vendor/7z-mac.tar.xz` 构建时解出）：7z / zip / rar / tar / gz / bz2 / xz / zst / dmg / iso 等；
- 压缩输出标准 ZIP，可选 `ZipCrypto` 或 `AES-256`；
- 解压前重写 GBK 文件名并补 UTF-8 标志位（GB18030 → Big5 → Shift-JIS 判定），不重压缩、CRC 不变；
- 批量解压、嵌套解压（最深 3 层）、给已有 ZIP 加密码、Finder 右键服务与 `squash://` URL scheme。

### ClearFileAttributes/（macOS 一键清除文件属性）

详见 [`ClearFileAttributes/README.md`](./ClearFileAttributes/README.md)。Finder 快速操作（Automator 服务）：

- 右键选中的文件/文件夹 → 快速操作 → **清除文件属性**；
- 先 `chflags -R nouchg` 解除 `uchg` 锁定，再 `xattr -cr` 递归清除全部扩展属性（`com.apple.quarantine`、颜色标签等），不改权限位与 ACL；
- 跳过 `/`、`/System`、`/usr`、`/bin`、`/sbin`、`/private`、`/Applications`；
- 失败弹窗列出原因（多为 SIP 保护），成功发系统通知。

安装：`cp -R ClearFileAttributes/清除文件属性.workflow ~/Library/Services/`

## 历史

本仓库由两个独立仓库合并而成：

- `FileSeeker-macOS-GUI-File-Search`
- `Squash`

两个工具的代码、构建脚本和文档分别保留在各自的子目录中，互不依赖。
