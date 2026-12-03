# Macintosh Retro Savers (macOS 原生复古屏保套件)

致敬 macOS Sequoia 内置 **Macintosh** 屏保与 1984 初代 Macintosh 1-bit 像素美学的 4 款原生 macOS 屏保合集。纯 Swift + CoreGraphics 编写，极低 CPU/内存占用，支持 **Apple Silicon (M 系列) 与 Intel Mac 通用二进制**，并自带系统设置「选项…」配色面板与 GitHub Actions 自动编译流水线。

## 包含 4 款屏保

| 屏保文件 | 风格说明 | 特色功能 |
| :--- | :--- | :--- |
| **`MacintoshIcons.saver`** | 致敬 macOS Sequoia「Macintosh」超大 1-bit 像素图标画廊 | Happy Mac、软盘、问号盘、炸弹、⌘、废纸篓、画笔、像素小狗等图标滑入 + 经典箭头光标点击切换 |
| **`ClassicDesktop1984.saver`** | 1984 System 1 复古桌面剧场 | 50% 灰网点桌面、顶部菜单栏实时时钟、经典横条纹标题栏窗口、Welcome / System 1.0 / MacPaint 自动素描轮播 |
| **`HelloPixelScript.saver`** | 复古 `hello.` 像素打字机与格言 | 经典 `HELLO.` / `THINK DIFFERENT.` 像素字逐字显现 + 闪烁块状光标 + 经典六色彩条 |
| **`MacintoshCRTClock.saver`** | 复古 CRT 像素闹钟仪表 | Classic Alarm Clock 窗口化大号像素时钟、可选秒数、CRT 扫描线与磷光辉光 + 漂浮复古微图标 |

所有 4 款屏保均支持在 **系统设置 → 屏幕保护程序 → 选项…** 中切换 7 套配色（`Spectrum 自动轮播`、`Classic Platinum`、`Sequoia Cobalt`、`Bondi Tangerine`、`Macintosh Mint`、`Phosphor Green CRT`、`Amber Terminal CRT`、`Midnight Dark`）。

## 安装方式

### 方式一：一条命令免编译一键安装（推荐）
无需安装 Xcode，直接从 GitHub Releases 下载预编译好的 Universal Binary `.saver`、自动校验 SHA256 并完成安装与去隔离标记：

- **安装全部 10 款屏保（Retro 4 款 + Atelier 6 款）**：
  ```bash
  curl -fsSL --proto '=https' --tlsv1.2 https://raw.githubusercontent.com/seaskyx2/macintosh-retro-savers/main/quick-install.sh | bash
  ```
- **仅安装 Retro 4 款** 或 **仅安装 Atelier 6 款**：
  ```bash
  curl -fsSL --proto '=https' --tlsv1.2 https://raw.githubusercontent.com/seaskyx2/macintosh-retro-savers/main/quick-install.sh | bash -s -- retro
  curl -fsSL --proto '=https' --tlsv1.2 https://raw.githubusercontent.com/seaskyx2/macintosh-retro-savers/main/quick-install.sh | bash -s -- atelier
  ```
- 如需锁定特定版本（或先下载脚本审阅后再运行），可指定 `VERSION=v1.0.0`。

安装完成后打开 **系统设置 → 屏幕保护程序 → 其他** 即可选择启用。

### 方式二：通过 GitHub Releases / Actions 手动下载编好的 `.saver`
1. 打开本仓库的 **Releases** 页面（或 **Actions** 页面最新一次成功的构建记录）。
2. 下载对应压缩包（如 `MacintoshRetroSavers-All-macOS-Universal.zip` 或 `AtelierSavers-All-6-macOS-Universal.zip`）。
3. 解压后将 `.saver` 文件复制到 `~/Library/Screen Savers/`，并在终端移除本套件的下载隔离标记（因为是 ad-hoc 签名）：
   ```bash
   xattr -dr com.apple.quarantine ~/Library/Screen\ Savers/{MacintoshIcons,ClassicDesktop1984,HelloPixelScript,MacintoshCRTClock}.saver 2>/dev/null || true
   killall legacyScreenSaver 2>/dev/null || true
   ```
4. 打开 **系统设置 → 屏幕保护程序 → 其他** 即可选择启用。

### 方式三：在 Mac 上一键本地编译并安装（无需打开 Xcode）
只需安装过 Xcode Command Line Tools（`xcode-select --install`）：
```bash
./install.sh
```
脚本会自动把 4 款屏保编译为 Universal Binary（arm64 + x86_64），安装到 `~/Library/Screen Savers/` 并刷新 `legacyScreenSaver` 进程。

## 在线预览

打开 `preview/index.html` 可直接在浏览器中实时预览全部 4 款屏保的像素动画与配色切换效果。

## 扩展套件：Atelier macOS Savers

本仓库的 [`atelier-macos-savers/`](atelier-macos-savers/) 子目录还收录了另外 6 款原生 macOS 屏保（`BraunHorology`、`ChronoFlip`、`LuminTypo`、`MacintoshAtelier`、`PoeticMatrix`、`SilkAurora`）。

- 详细说明与本地安装方式请见：[atelier-macos-savers/README.md](atelier-macos-savers/README.md)
- 浏览器在线预览请见：[atelier-macos-savers/preview/index.html](atelier-macos-savers/preview/index.html)
- GitHub Actions 会在每次构建时同步自动编译并上传产物 `atelier-macos-savers-universal`（位于 **Actions → Artifacts**）。
