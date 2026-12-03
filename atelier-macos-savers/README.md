# Atelier macOS Savers — 8 款创意与工业美学原生屏保套件

涵盖 **我的世界昼夜生态、苏联 IN-18 辉光管、Solari 机场翻牌大屏、像素雨夜窗景、十二时辰星盘、After Dark 飞翔烤面包机、包豪斯机械表盘与中英诗意文字矩阵**。全部采用 **纯原生 Swift + CoreGraphics** 零依赖编写，支持 **Apple Silicon (M1–M4) 与 Intel Mac 通用二进制** 与系统设置原生「选项…」配色面板。

## 8 款作品一览

| 屏保文件 | 灵感来源 | 设计亮点 |
| :--- | :--- | :--- |
| **`VoxelDaylight.saver`** | 我的世界 · 昼夜方块生态 | 16-bit 方块草原与暖灯木屋、按真实时间升落的方块日月、漫步像素羊与红石像素时间（主世界 / 樱花林 / 雪原 / 下界） |
| **`NixieTube.saver`** | 苏联 IN-18 辉光管时钟 | 玻璃管高光、六角金属网、叠层阴极丝、暖橙氖气柔光、每 10 分钟防阴极中毒轮播与世界线彩蛋 |
| **`SplitFlapBoard.saver`** | 复古机场 Solari 翻牌墙 | 整屏机械字符翻牌矩阵、中缝阴影与波浪式翻动过渡，每隔 16 秒切换航班/城市/格言 |
| **`LoFiPixelWindow.saver`** | 像素雨夜窗景 | 室内暖灯与摇尾像素猫、窗台数字钟、窗外霓虹天际线、高架桥电车与斜落细雨 |
| **`ChineseHorology.saver`** | 十二时辰 × 二十四节气星盘 | 中国传统色同心圆星盘（玄墨暖金 / 宣纸青黛 / 汝窑天青 / 宫墙朱砂）、24 节气、12 时辰与实时月相 |
| **`FlyingToasters.saver`** | After Dark 传奇屏保致敬 | 镀铬像素烤面包机振翅与飞翔吐司斜穿星空，带闪烁星海、可选角落时钟与 CRT 扫描线 |
| **`BraunHorology.saver`** | Braun / 包豪斯腕表 | 精密 60 分度表盘、60fps 高频机械扫秒、3 点位立体日历窗与 4 套制表材质 |
| **`PoeticMatrix.saver`** | Word Clock | 中/英双语诗意文字矩阵（墨玉暖金 / 宣纸青黛等）+ 四角精确分钟微光点 |

| | |
| :---: | :---: |
| ![VoxelDaylight](../assets/previews/voxel-daylight.png)<br>**VoxelDaylight**（我的世界昼夜方块生态） | ![NixieTube](../assets/previews/nixie-tube.png)<br>**NixieTube**（苏联 IN-18 辉光管时钟） |
| ![SplitFlapBoard](../assets/previews/split-flap-board.png)<br>**SplitFlapBoard**（复古机场 Solari 翻牌大屏） | ![LoFiPixelWindow](../assets/previews/lofi-pixel-window.png)<br>**LoFiPixelWindow**（像素雨夜窗景与小猫） |
| ![ChineseHorology](../assets/previews/chinese-horology.png)<br>**ChineseHorology**（十二时辰 × 二十四节气星盘） | ![FlyingToasters](../assets/previews/flying-toasters.png)<br>**FlyingToasters**（飞翔的烤面包机致敬） |
| ![BraunHorology](../assets/previews/braun-horology.png)<br>**BraunHorology**（包豪斯精密机械表盘） | ![PoeticMatrix](../assets/previews/poetic-matrix.png)<br>**PoeticMatrix**（中文墨玉暖金文字矩阵） |

## 安装与卸载

### 方式一：免编译一键安装（推荐）
无需本地编译，请返回主仓库 [README.md](../README.md) 使用一条命令从 GitHub Releases 直接下载安装（支持安装全部 12 款，或通过 `atelier` 参数单独安装本系列 8 款）。

### 方式二：Mac 本地一键编译安装（无需打开 Xcode）
只需确保安装了命令行工具（`xcode-select --install`），在本目录执行：
```bash
./install.sh
```
运行完成后，打开 **系统设置 → 屏幕保护程序 → 其他** 即可选用全部 8 款屏保，点击「选项…」可切换主题与开关细节。

如需卸载本系列屏保（包含旧版清理），可在本目录执行：
```bash
./uninstall.sh
```

### 方式三：从 GitHub Releases 手动下载
1. 前往主仓库 **Releases** 页面下载 `AtelierSavers-All-macOS-Universal.zip`。
2. 解压后将 `.saver` 拖入 `~/Library/Screen Savers/`，并执行一次去隔离命令（因采用 ad-hoc 本地签名）：
   ```bash
   xattr -dr com.apple.quarantine ~/Library/Screen\ Savers/{VoxelDaylight,NixieTube,SplitFlapBoard,LoFiPixelWindow,ChineseHorology,FlyingToasters,BraunHorology,PoeticMatrix}.saver 2>/dev/null || true
   killall legacyScreenSaver 2>/dev/null || true
   ```

## 在线预览

直接用浏览器打开 [preview/index.html](preview/index.html)，即可实时体验全部 8 款屏保与全套主题切换。
