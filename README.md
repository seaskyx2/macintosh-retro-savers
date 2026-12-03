# Macintosh Retro & Atelier Savers（macOS 原生屏保美学合集 · 共 10 款）

致敬 1984 初代 Macintosh 1-bit 像素美学与 macOS 历史上极具代表性的经典屏保设计，收录 **10 款**纯原生 Swift + CoreGraphics 零依赖屏保作品。全系列采用低功耗渲染引擎，原生支持 **Apple Silicon (M 系列) 与 Intel Mac 通用二进制（Universal Binary）**，每款均内置「**系统设置 → 屏幕保护程序 → 选项…**」主题配色与细节面板，并通过 GitHub Releases 提供免编译一键安装。

---

## 全部 10 款作品一览

### 复古像素系列（4 款）
致敬 macOS Sequoia 内置「Macintosh」屏保与 1984 System 1 1-bit 像素美学，均支持在「选项…」中切换 7 套配色（`Spectrum 自动轮播`、`Classic Platinum`、`Sequoia Cobalt`、`Bondi Tangerine`、`Macintosh Mint`、`Phosphor Green CRT`、`Amber Terminal CRT`、`Midnight Dark`）。

| 屏保文件 | 风格说明 | 特色功能 |
| :--- | :--- | :--- |
| **`MacintoshIcons.saver`** | 致敬 macOS Sequoia「Macintosh」超大 1-bit 像素图标画廊 | Happy Mac、软盘、问号盘、炸弹、⌘、废纸篓、画笔、像素小狗等图标滑入 + 经典箭头光标点击切换 |
| **`ClassicDesktop1984.saver`** | 1984 System 1 复古桌面剧场 | 50% 灰网点桌面、顶部菜单栏实时时钟、经典横条纹标题栏窗口、Welcome / System 1.0 / MacPaint 自动素描轮播 |
| **`HelloPixelScript.saver`** | 复古 `hello.` 像素打字机与格言 | 经典 `HELLO.` / `THINK DIFFERENT.` 像素字逐字显现 + 闪烁块状光标 + 经典六色彩条 |
| **`MacintoshCRTClock.saver`** | 复古 CRT 像素闹钟仪表 | Classic Alarm Clock 窗口化大号像素时钟、可选秒数、CRT 扫描线与磷光辉光 + 漂浮复古微图标 |

| | |
| :---: | :---: |
| ![Macintosh Icons](assets/previews/macintosh-icons.png)<br>**Macintosh Icons**（超大 1-bit 图标画廊） | ![Classic Desktop 1984](assets/previews/classic-desktop-1984.png)<br>**Classic Desktop 1984**（System 1 桌面剧场） |
| ![Hello Pixel Script](assets/previews/hello-pixel-script.png)<br>**Hello Pixel Script**（`HELLO.` 打字机与彩虹条） | ![Macintosh CRT Clock](assets/previews/macintosh-crt-clock.png)<br>**Macintosh CRT Clock**（磷光绿 CRT 闹钟） |

### 经典美学系列（6 款）
以 60fps 物理动效与现代工业设计语言重制 6 款经典桌面屏保，均支持在「选项…」中自由切换材质主题与显示细节。

| 屏保文件 | 致敬经典 | 设计亮点 |
| :--- | :--- | :--- |
| **`ChronoFlip.saver`** | Fliqlo 翻页时钟 | 3D 透视机械翻页物理、动态高光与投射阴影、金属转轴铆钉、可选秒数卡片及 5 套工业材质配色 |
| **`LuminTypo.saver`** | Padbury Clock | 昼夜色温自适应呼吸环境光晕、60fps 正弦呼吸冒号、底部极细秒级光带进度条与防烧屏亚像素微漂移 |
| **`BraunHorology.saver`** | Clock.saver / Braun 腕表 | 包豪斯精密 60 分度表盘、60fps 高频机械扫秒（标志性亮黄/国际橙秒针）、3 点位日历窗与 4 套制表材质 |
| **`PoeticMatrix.saver`** | Word Clock | 中/英双语雅致文字矩阵（支持「现在时刻·傍晚·八点四十五分」墨玉暖金与宣纸青黛主题）+ 四角分钟微光点 |
| **`MacintoshAtelier.saver`** | macOS Sequoia Macintosh | 1984 Susan Kare 风格 1-bit 像素图标画廊 + System 1 菜单栏时钟 + Finder 窗口与 `hello.` 打字机，支持 CRT 扫描线 |
| **`SilkAurora.saver`** | Flurry / Drift | 16 层多谐波流体极光丝绸光带（`.plusLighter` 混合光学层次）、4 套高定色板 + 可选玻璃态时钟水印 |

| | |
| :---: | :---: |
| ![ChronoFlip](assets/previews/chrono-flip.png)<br>**ChronoFlip**（3D 透视机械翻页时钟） | ![LuminTypo](assets/previews/lumin-typo.png)<br>**LuminTypo**（昼夜呼吸光晕极简时钟） |
| ![BraunHorology](assets/previews/braun-horology.png)<br>**BraunHorology**（包豪斯精密机械表盘） | ![PoeticMatrix](assets/previews/poetic-matrix.png)<br>**PoeticMatrix**（中文墨玉暖金文字矩阵） |
| ![MacintoshAtelier](assets/previews/macintosh-atelier.png)<br>**MacintoshAtelier**（1984 菜单栏 + 像素画廊） | ![SilkAurora](assets/previews/silk-aurora.png)<br>**SilkAurora**（16 层流体极光丝绸） |

---

## 安装方式

### 方式一：一条命令免编译一键安装（推荐）
无需安装 Xcode，脚本会自动从 GitHub Releases 下载预编译好的 Universal Binary `.saver`、校验 `SHA256SUMS.txt`、原子安装并自动移除隔离标记：

- **安装全部 10 款屏保**：
  ```bash
  curl -fsSL --proto '=https' --tlsv1.2 https://raw.githubusercontent.com/seaskyx2/macintosh-retro-savers/main/quick-install.sh | bash
  ```
- **按系列单独安装**（仅复古像素 4 款，或仅经典美学 6 款）：
  ```bash
  curl -fsSL --proto '=https' --tlsv1.2 https://raw.githubusercontent.com/seaskyx2/macintosh-retro-savers/main/quick-install.sh | bash -s -- retro
  curl -fsSL --proto '=https' --tlsv1.2 https://raw.githubusercontent.com/seaskyx2/macintosh-retro-savers/main/quick-install.sh | bash -s -- atelier
  ```
- 如需锁定特定发布版本（或先下载脚本审阅后再运行），可指定环境变量 `VERSION=v1.0.0`。

安装完成后打开 **系统设置 → 屏幕保护程序 → 其他** 即可选择启用。

### 方式二：通过 GitHub Releases 手动下载
1. 打开本仓库的 **Releases** 页面下载预编译压缩包：
   - 复古像素系列（4 款）：`MacintoshRetroSavers-All-macOS-Universal.zip`
   - 经典美学系列（6 款）：`AtelierSavers-All-6-macOS-Universal.zip`
2. 解压后将 `.saver` 文件复制到 `~/Library/Screen Savers/`，并在终端移除本合集的下载隔离标记（因采用 ad-hoc 签名）：
   ```bash
   xattr -dr com.apple.quarantine ~/Library/Screen\ Savers/{MacintoshIcons,ClassicDesktop1984,HelloPixelScript,MacintoshCRTClock,ChronoFlip,LuminTypo,BraunHorology,PoeticMatrix,MacintoshAtelier,SilkAurora}.saver 2>/dev/null || true
   killall legacyScreenSaver 2>/dev/null || true
   ```
3. 打开 **系统设置 → 屏幕保护程序 → 其他** 即可选择启用。

### 方式三：本地源码一键编译安装
只需安装过 Xcode Command Line Tools（`xcode-select --install`），在仓库根目录执行即可一次编译并安装全部 10 款屏保（Universal Binary：arm64 + x86_64）：
```bash
./install.sh && ./atelier-macos-savers/install.sh
```

---

## 在线预览

直接用浏览器打开以下本地 HTML 文件，无需编译即可实时预览全部 10 款屏保的动画与配色效果：

- **复古像素系列（4 款）**：[preview/index.html](preview/index.html)
- **经典美学系列（6 款）**：[atelier-macos-savers/preview/index.html](atelier-macos-savers/preview/index.html)
