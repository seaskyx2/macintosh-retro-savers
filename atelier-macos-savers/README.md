# Atelier macOS Savers — 6 款殿堂级经典屏保美学重制套件

致敬并超越 macOS 历史上最具代表性的 6 款经典与热门屏保（Fliqlo、Padbury Clock、Braun/Clock.saver、Word Clock、macOS Sequoia Macintosh、Flurry/Drift）。全部采用**纯原生 Swift + CoreGraphics** 零依赖编写，支持 **Apple Silicon (M1–M4) 与 Intel Mac 通用二进制**、60fps 丝滑物理动效与原生系统设置配色面板。

## 6 款作品一览与「青出于蓝」设计升华

| 屏保文件 | 致敬经典 | 青出于蓝的设计与体验升华 |
| :--- | :--- | :--- |
| **`ChronoFlip.saver`** | Fliqlo 翻页时钟 | 真实 3D 透视机械翻页物理与实时动态高光/投射阴影、金属转轴铆钉、可选独立秒数卡片、5 套工业级材质配色（曜石黑/博朗象牙白/徕卡钛灰/午夜蓝/OLED 纯黑），回归原生 `.saver` |
| **`LuminTypo.saver`** | Padbury Clock | 昼夜色温自适应呼吸环境光晕（晨金/晴蓝/暮霞/夜靛）、60fps 正弦呼吸冒号、底部极细秒级光带进度条、防烧屏亚像素微漂移 |
| **`BraunHorology.saver`** | Clock.saver / Braun 腕表 | 包豪斯精密 60 分度表盘、60fps 高频机械扫秒（标志性亮黄/国际橙秒针 + 立体微投影）、3 点位立体切角日历窗、4 套高端制表材质 |
| **`PoeticMatrix.saver`** | Word Clock | **中/英双语雅致文字矩阵**（中文支持「现在时刻·傍晚·八点四十五分」墨玉暖金与宣纸青黛主题）、柔和背光辉光 + 四角精确分钟微光点 |
| **`MacintoshAtelier.saver`** | macOS Sequoia Macintosh | 融合 1984 Susan Kare 风格超大 1-bit 像素图标画廊 + 经典 System 1 菜单栏实时时钟 + 横条纹 Finder 窗口与 `hello.` 打字机动画，支持 CRT 扫描线 |
| **`SilkAurora.saver`** | Flurry / Drift | 16 层多谐波流体极光丝绸光带（`.plusLighter` 混合光学层次），4 套高定色板（北欧极光/京都暮霞/液态钴蓝/水墨银丝）+ 可选玻璃态时钟水印 |

| | |
| :---: | :---: |
| ![ChronoFlip](../assets/previews/chrono-flip.png)<br>**ChronoFlip**（3D 透视机械翻页时钟） | ![LuminTypo](../assets/previews/lumin-typo.png)<br>**LuminTypo**（昼夜呼吸光晕极简时钟） |
| ![BraunHorology](../assets/previews/braun-horology.png)<br>**BraunHorology**（包豪斯精密机械表盘） | ![PoeticMatrix](../assets/previews/poetic-matrix.png)<br>**PoeticMatrix**（中文墨玉暖金文字矩阵） |
| ![MacintoshAtelier](../assets/previews/macintosh-atelier.png)<br>**MacintoshAtelier**（1984 菜单栏 + 像素画廊） | ![SilkAurora](../assets/previews/silk-aurora.png)<br>**SilkAurora**（16 层流体极光丝绸） |

## 安装与卸载

### 方式一：免编译一键安装（推荐）
无需本地编译，请返回主仓库 [README.md](../README.md) 使用一条命令从 GitHub Releases 直接下载安装（支持同时安装全部 10 款，或通过 `atelier` 参数单独安装本系列 6 款）。

### 方式二：Mac 本地一键编译安装（无需打开 Xcode）
只需确保安装了命令行工具（`xcode-select --install`），在本目录执行：
```bash
./install.sh
```
运行完成后，打开 **系统设置 → 屏幕保护程序 → 其他** 即可选用全部 6 款屏保，点击「选项…」可切换主题与开关细节。

如需卸载本系列 6 款屏保，可在本目录执行：
```bash
./uninstall.sh
```

### 方式三：从 GitHub Releases 手动下载
1. 前往主仓库 **Releases** 页面下载 `AtelierSavers-All-6-macOS-Universal.zip`。
2. 解压后将 `.saver` 拖入 `~/Library/Screen Savers/`，并执行一次去隔离命令（因采用 ad-hoc 本地签名）：
   ```bash
   xattr -dr com.apple.quarantine ~/Library/Screen\ Savers/{ChronoFlip,LuminTypo,BraunHorology,PoeticMatrix,MacintoshAtelier,SilkAurora}.saver 2>/dev/null || true
   killall legacyScreenSaver 2>/dev/null || true
   ```

## 在线预览

直接用浏览器打开 `preview/index.html`，即可 60fps 实时体验全部 6 款屏保与全套主题切换。
