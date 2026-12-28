# 清除文件属性（macOS Finder 快速操作）

右键文件/文件夹 → 快速操作 → **清除文件属性**：递归解除锁定（`chflags -R nouchg`）并清除全部扩展属性（`xattr -cr`），不改动权限位和 ACL，完成后通过系统通知或对话框汇总结果。

## 安装

```bash
mkdir -p ~/Library/Services
cp -R "清除文件属性.workflow" ~/Library/Services/
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister \
  -f ~/Library/Services/清除文件属性.workflow 2>/dev/null || true
```

安装后在 Finder 中对选中的文件/文件夹右键（或「服务」菜单）即可看到「清除文件属性」。

## 行为说明

- 对每个传入路径执行：
  - `chflags -R nouchg` 解除文件锁定（uchg）
  - `xattr -cr` 递归清除全部扩展属性（`com.apple.quarantine`、颜色标签、自定义属性等）
- 不改动权限位与 ACL。
- 跳过系统关键路径：`/`、`/System`、`/usr`、`/bin`、`/sbin`、`/private`、`/Applications`。
- 出现失败（多为 SIP 保护）时弹出对话框列出前 800 字符的失败项；否则发送系统通知。
- 仅依赖系统自带工具（`/usr/bin/xattr`、`/usr/bin/chflags`、`/usr/bin/osascript`），无第三方依赖、不联网。

## 目录

- `清除文件属性.workflow/Contents/Info.plist` — Service 声明（Finder 上下文）
- `清除文件属性.workflow/Contents/run.sh` — 独立可运行的脚本副本
- `清除文件属性.workflow/Contents/document.wflow` — Automator 工作流（内嵌同一段脚本）
