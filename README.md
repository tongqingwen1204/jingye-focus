# 静叶 · 专注入口

把系统自带的「专注模式」，做成桌面上的一块组件、控制中心里的一个磁贴、长按图标的一个快捷方式。

再加一个「打开自动任务」的按钮：想连点都不用点，就让系统的自动任务按时开。

> **免责声明**：本项目为非官方工具，与小米公司无任何关联，未经小米授权或认可。
> 「小米」「红米」「澎湃 OS」「MIUI」为其权利人商标，此处仅用于说明适配环境。
> 本项目不绕过任何系统限制：专注模式该多久还是多久，无法中途退出，这是系统行为。
> 系统后续版本若修改内部 Activity 名，本工具会退化为「打开系统设置」，属预期内的失效方式，不承诺永久可用。

> 本应用不申请任何权限、不联网、不含第三方 SDK，只做一件事：拉起系统自带的专注模式页面。

- 安装包：见 [Releases](../../releases) 中的 `jingye-focus-1.1.1.apk`（192 KB，Android 10+，无需 root、不联网）
- 效果预览：`docs/preview.html`（按 DP 还原的视觉稿，非实机截图）
- 设计/规范说明：`docs/spec-compliance.md`

## 为什么需要它

澎湃 OS 的专注模式（开启后只能用相机和紧急呼叫，到点才退出）藏在
`设置 → 健康使用手机 → 今日屏幕使用时长 → 右上角树叶图标`，或者只能在设置里搜「专注模式」。
它没有桌面图标，也没有官方桌面组件——系统里连一个可以直接点的入口都没有。

但系统设置里其实存在一个**对外导出**的 Activity：

```
com.xiaomi.misettings/com.xiaomi.misettings.usagestats.FocusSettingsMainActivity
```

任何应用都可以直接拉起它（这也是「创建快捷方式」这类 App 能在桌面做出专注模式图标的原因）。
这个工程就是把这一行 Intent 包装成一个合规的桌面组件。

## 四种组件 + 两个系统入口

| 入口 | 名称 | 视觉 | 交互 |
| --- | --- | --- | --- |
| 桌面组件 1×1 | 专注小格 | 淡蓝底 + 人像，**不带文字** | 点整格 → 专注模式 |
| 桌面组件 1×1 | 屏幕用时 | 淡蓝底 + 时钟，**不带文字** | 点整格 → 屏幕使用时间 |
| 桌面组件 2×2 | 专注入口 | 淡蓝渐变卡 + 撑满的人像，**不带文字** | 点整块卡片 → 系统专注模式页面 |
| 桌面组件 4×2 | 专注与屏幕时间 | 左：人像横排文案；右：时钟 | 左热区 → 专注模式，右侧 → 屏幕时间 |
| 控制中心磁贴 | 专注模式 | 人像剪影 | 下拉控制中心点一下（锁屏时先解锁） |
| 长按桌面图标 | 进入专注 | — | 静态快捷方式，一步直达 |

两个 1×1 是同一套逻辑的两个实例（`CompactWidgetProvider` 抽象基类 + 两个子类），
差别只有布局和跳转目标，改一处不影响另一处。

组件本身不显示任何用户数据，不做网络请求，点击即跳转，属于「功能直达」型小部件。

### 定时进入：借用系统自带的「自动任务」

不用这个小工具也能定时专注——系统的「自动任务」本来就能按时开专注模式：
手机管家 →「自动任务」→ 右下角「+」→「添加条件」选定时 →「添加结果」选「专注模式」→ 设定时长保存。
到点自动进入，比手点更省事。只是这个入口在手机管家里埋得比较深，每次新建要翻好几层。

所以首页第二颗按钮「打开自动任务」直接跳到那张列表页，把那几层省掉：

```
com.miui.securitycenter/com.miui.autotask.activity.TaskManagerActivity   ← 实测 exported=true
com.miui.autotask.AUTO_TASK_MANAGER_ACTIVITY                              ← 隐式 action，类名被改时兜底
```

**只能到列表页，不能到「新建任务」页**。同包的 `com.miui.autotask.activity.NewTaskActivity` 在清单里
`exported=false`，是包内私有的，第三方拉不起（试了会被 `Permission Denial` 挡回来）。
所以最后一屏——右下角那个「+」、选条件、选结果——得你自己点，这一步没有捷径；
不是本工具偷懒，是系统确实没开这个口子。跳转失败时退到手机管家首页并提示，不会点了没反应。

### 那为什么不用「创建快捷方式」这类 App？

说得直接点：**功能上确实重叠**。市面上现成的快捷方式工具也能在桌面放一个专注模式图标，
如果你已经装了、并且够用，那这个项目对你没有价值。差别只有三点：

1. **组件是照小米小部件规范做的**：四种尺寸各自设计过，圆角 18dp（2K 下 21dp）、安全区 16dp、
   深浅两套预览图，不是把一个图标塞进默认模板；
2. **跳转链有 `exported` 校验 + 多级回退**（专注四级、自动任务两级），系统改类名也不会变成死键，会退到屏幕时间页、手机管家或系统设置；
3. **零权限、不联网、无第三方库、无 AndroidX**，192 KB，全部源码 396 行就在这个仓库里，可以自己读完。

就这些，没有更玄的东西。

## 安装

从 [Releases](../../releases) 下载 `jingye-focus-1.1.1.apk`，然后：

```bash
adb install -r jingye-focus-1.1.1.apk
```

或者把 APK 传到手机点开安装（首次需要在「安装未知应用」里允许文件管理器/浏览器）。
校验值请照 Release 附件旁边显示的那串 SHA-256（点一下即可复制）——云端每次重新构建，zip 里的时间戳不同，
**字节级哈希会变**，但资源条目、dex 类列表与签名证书是稳定的（见下文「验证情况」）。

> 仓库里不存放 APK（二进制不进版本库），只放在 Release 附件。
> 1.0 → 1.1.1 用的是**同一把签名证书**，直接装就是覆盖：桌面图标、小组件、下拉开关全部保留，不用卸载。

装完会看到一个叫「静叶」的应用，界面是两颗按钮：上面「进入专注模式」直达系统页面，
下面「打开自动任务」去手机管家的自动任务列表（见上文「定时进入」）。下面还列着四种用法。
组件和磁贴按下一节的方式添加。

## 添加组件

正确路径（侧载应用的组件不在小米小部件中心的索引里，只能从「安卓小部件」列表里找）：

1. 长按桌面空白处 → 「添加小组件」
2. 选「全部应用」→ 切到「安卓小部件」
3. 拉到列表最下方，看到「静叶」的四个组件
4. 长按想要的拖到桌面：1×1 有「专注小格」「屏幕用时」，2×2 是「专注入口」，4×2 是「专注与屏幕时间」

控制中心磁贴：下拉控制中心 → 编辑按钮 → 找到「专注模式」拖到常用区域。

## 图标怎么来的

组件与图标里的人像来自一张自制抠图（源图 1232×1343），**源图不随仓库分发**：
`tools/prepare_art.py` 需要自备同规格的 PNG 底图才能重跑，仓库里只保留它的产物
（`res/drawable-nodpi/mark_figure.png`、`ic_mono.png` 与各密度磁贴图）。
原始抠图有两个问题要处理，处理链是围绕它们写的：

```
底图（看起来是透明 PNG，其实 alpha 全是 255，背景是纯白）
  ├─ 近白判背景：阈值 6，取最大连通域 → 左上角的工具栏残片、右下角的水印
  │  因为是孤立小块，直接出局，不用手工擦
  ├─ 颜色去污：抠图软件留了一圈半透明白边，先把「实心内部」的颜色按最近邻向外扩散，
  │  边缘像素改用扩散色 —— 否则放在蓝底上会泛出一圈白毛
  ├─ 软 alpha：与白色的距离当覆盖率，边缘 2px 内平滑过渡
  └─ 收边 1px + 单像素羽化                        → assets/figure-cutout.png（925 见方）
       ├─ mark_figure.png          组件与图标共用一张（512）
       │    └─ 自适应图标前景/主题单色层 = <inset 18%> 复用，不再单独出 432 的图
       └─ ic_tile_focus.png        控制中心剪影（5 档密度 × 浅深两套）
```

**这一版踩到的两个坑**（都写进脚本注释了）：

1. **量化方式**。上一版用 `FASTOCTREE` 直接压 RGBA，调色板被大片透明区吃光，
   胸口出现一条横向色带；改成「RGB 中位切分 256 色 + 保留原始 alpha」后消失，代价是多 40KB。
2. **预览图不能量化**。2×2 的渐变底压成 256 色会被切成几段宽色带，放大就是一道道横线；
   不量化又要 44KB。最后预览图改存 WebP q92，7KB 且看不出损失。

## 三种尺寸的视觉思路

| 组件 | 做法 | 为什么 |
| --- | --- | --- |
| 1×1 | 只放图形，不放文字；淡蓝底 `#F1F8FF`，图形 `match_parent + fitCenter` 撑满安全区 | 一格宽只有 60–90dp，文字一放就得 11sp 以下，两个 1×1 摆在一起还容易打架；图形本身（人/钟）已经说明了用途 |
| 2×2 | 渐变卡（`#F3F9FF→#C3DCF6`）+ 头部后方一团柔光 + 人像 `match_parent` 撑满安全区，不放文字 | 这是最"门面"的一版：110dp 最小格子里人像约 78dp，常见的 180dp 格子里能到 148dp，整块像一张小海报 |
| 4×2 | 左热区改成「人像 + 文案」横排（人像 40% 权重、高度撑满），右热区时钟竖排 | 474dp 宽的卡片里，原来的 30dp 小图标显得空；横排之后人像能到 120dp，右侧留白也被文案吃掉了 |

两个 1×1 都去掉了文字，靠图形区分：人像 = 专注，时钟 = 屏幕用时。

主色沿用插画里的蓝：强调色 `#3C82D6`（深色模式 `#8FC2F5`），桌面图标背景是同一组淡蓝渐变。

**控制中心之前为什么不显示图标**：旧版的 `ic_tile_focus.xml` 是个 `<path>` 但漏了 `fillColor`，
矢量图渲染出来是空的——所以磁贴只有文字。现在改成位图剪影，并且按深浅色各出一套：
浅色界面深墨、深色界面纯白，系统无论是否自行着色都不会「看不见」。

## 跳转逻辑

```
点击组件
  └─ PendingIntent.getActivity
       ├─ com.xiaomi.misettings/.usagestats.FocusSettingsMainActivity   ← 澎湃 OS 2/3 正常路径
       ├─ com.xiaomi.misettings/.usagestats.FocusSettingsActivity       ← 旧版类名
       ├─ com.xiaomi.misettings/.usagestats.UsageStatsMainActivity      ← 屏幕时间页（里面也有入口）
       └─ com.android.settings/.Settings                                ← 最终兜底
```

每个候选都先用 `PackageManager.getActivityInfo().exported` 校验「存在且对外导出」再跳；
全部不可用时组件会退回本应用首页并给出提示，不会出现「点了没反应」的死键。

## 符合的小米小部件规范

| 规范项 | 官方要求 | 本工程实现 |
| --- | --- | --- |
| 尺寸 | 支持 1×1 / 2×2 / 4×2 / 4×4 | 提供 1×1、2×2、4×2 三种；`minWidth/minHeight` + `targetCellWidth/Height` |
| 圆角 | 1080p 交付 55px，2K 交付 73px | `18dp`（`values-sw411dp` 下 `21dp`），按 55/3、73/3.5 换算 |
| 内容安全区 | 1080p ≥42px，2K ≥55px | 内边距 `16dp` / `18dp`（≈48px / 62px）；1×1 缩到 `12dp` / `14dp`（格子本身只有 110dp） |
| 文字 | 主信息 MiSans Demibold，次要信息 MiSans Medium 且 40% 透明度 | `sans-serif-medium`（小米设备即 MiSans）+ `#661A1C1A` / `#66F1F4F1` |
| 深色模式 | 必须适配 | `values-night` 全套色板 + 深色预览图 |
| 预览图 | 交付直角，系统裁剪 55px 圆角 | 资源内为直角 WebP q92（220×220 / 440×440 / 948×440），浅深各一套 |
| 名称 | 2~10 个汉字，且不得与应用名相同 | 应用「静叶」，组件「专注小格」「屏幕用时」「专注入口」「专注与屏幕时间」 |
| 介绍 | ≤22 个中文字符 | 「一点，直达专注模式」等，均 ≤20 字 |
| 无障碍 | 支持 TalkBack、字体放大后不截断 | 整卡一个 `contentDescription` 焦点；全部 `maxLines=1` + 省略号 |
| 禁止能力 | 不支持滑动、不支持文字输入 | 均为单点触控，无滚动、无输入 |

## 已知限制

- **时长要在系统页面里选。** 系统没有公开「带时长直接开始专注」的接口，组件只能一步把你送到那个页面（原本要 4 步）。刻意不做假按钮。想连这一步都省掉，就用系统的自动任务定时（首页那颗「打开自动任务」），到点自动进入。
- **专注模式开了就退不出来。** 这是系统行为：到点自动结束，期间只能用相机和紧急呼叫。
- **侧载不在小米精选池。** 想出现在小米小部件中心需要企业开发者账号，按 dev.mi.com 的流程提交审核；个人自用直接装 APK 即可。
- **类名可能变。** 如果某版澎湃 OS 又改了 Activity 名，组件会退到屏幕时间页/设置页；在 `FocusLauncher.java` 的候选列表里加一行即可。

## 顺带一提：系统里还藏着一个手势入口

部分机型在 `设置 → 更多设置 → 快捷手势 → 背部轻敲` 的指令列表里，可以选到「专注模式」。
如果你的机器有这一项，那是最省事的免安装方案；没有的话（大多数版本都没有）就用这个组件。
另外澎湃 OS 3 的专注模式时长是 20–180 分钟，前 80% 时间是蓝色页面，最后 20% 转橙色。

## 点了没反应怎么办

小米默认会拦截应用之间的「链式启动」，如果组件点下去只弹一个提示或毫无反应：

1. 设置 → 应用设置 → 应用管理 → 静叶 → 权限管理 → 允许「后台弹出界面」「锁屏显示」；
2. 或在「手机管家 → 应用管理 → 权限 → 特殊权限」里给静叶放开链式启动；
3. 仍然不行的话，把 `adb logcat | grep -i "jingye\|misettings"` 的输出发我，多半是新版本改了 Activity 名。
4. 「打开自动任务」打不开同理，把关键字换成 `securitycenter` 再看一眼；管家版本升级后类名可能变，按钮会退到管家首页。

## 工程结构

```
jingye-focus/
├── app/src/main/
│   ├── AndroidManifest.xml          # 组件、磁贴、快捷方式声明（package 由 Gradle namespace / 构建脚本注入）
│   ├── java/com/jingye/focus/
│   │   ├── FocusLauncher.java       # 三组跳转候选（专注 / 屏幕时间 / 自动任务）+ 导出校验 + 兜底
│   │   ├── FocusWidgetProvider.java # 2×2 组件
│   │   ├── FocusWideWidgetProvider.java # 4×2 组件
│   │   ├── CompactWidgetProvider.java   # 1×1 组件的抽象基类
│   │   ├── FocusCompactWidgetProvider.java # 1×1 专注
│   │   ├── UsageCompactWidgetProvider.java # 1×1 屏幕用时
│   │   ├── FocusTileService.java    # 控制中心磁贴
│   │   └── MainActivity.java        # 首页：专注 / 自动任务两颗按钮 + 四种用法
│   └── res/                         # 布局、深色色板、矢量图标、预览图
├── tools/prepare_art.py             # 插画修复 + 抠图 + 出各尺寸图标
├── tools/gen_icons.py               # 矢量图标（时钟）
├── tools/make_previews.py           # 生成四种组件的预览图（浅色/深色）
├── tools/make_docs_assets.py        # 导出文档用素材
├── docs/                            # 预览页 preview.html、规范对照、预览配图
├── build_apk.sh                     # aapt2 → javac → d8 → zipalign → apksigner
└── gradlew / gradle/wrapper/        # Gradle Wrapper（官方分发源；国内网络慢可换腾讯云镜像）
```

构建产物不进版本库：`dist/`、`build/`、`build-manual/`、`*.apk`、`*.jks` 均已列入 `.gitignore`。

## 验证情况

**已验证**

| 项 | 方法 | 结果 |
| --- | --- | --- |
| APK 完整性 | `apksigner verify` / `unzip -t` | 通过，v2 签名，单签名者（minSdk 29，v1/v3 非必需） |
| 签名一致性 | 从 1.0 与 1.1.1 的 v2 签名块里各取证书算 SHA-256 | 两者同为 `77:2C:72:F3:…:0E:7D`，可直接覆盖升级 |
| 清单与组件 | `aapt2 dump xmltree` | 4 个 widget receiver、QS tile、静态快捷方式、`queries`（含 `com.miui.securitycenter`）均在 |
| 资源可解析 | 两条构建链各自 aapt2/AGP 链接 | 无缺失资源 |
| 构建可复现 | 手工链 + `gradlew assembleDebug` | 资源条目 95 项、dex 类 21 个完全一致（**内容级**；zip 里有时间戳，字节级哈希每次重构建都不同，所以校验值以 Release 上显示的为准） |
| 产物内容核对 | 直接解析 APK 内的 `classes.dex` / `resources.arsc` | dex 21 个类（`R` + 9 个 `R$*`、3 个 lambda 合成类、业务类 8 个）、`resources.arsc` 9 个类型 95 个资源项、zip 共 47 个条目 |
| 零权限核对 | 检索二进制 `AndroidManifest.xml` 字符串池（ASCII 与 UTF-16 双编码，带阳性对照） | **无任何 `uses-permission` 元素**；无 `INTERNET` / `ACCESS_NETWORK_STATE` / `ACCESS_WIFI_STATE`。仅出现 `android.permission.BIND_QUICK_SETTINGS_TILE`，那是磁贴服务被系统绑定时要求的声明，不是向用户申请的权限；`<queries>` 是包可见性声明，同样不是权限 |
| 静态检查 | `gradlew lintDebug` | **0 error / 17 warning**，全部是 API 31+ 属性提示、targetSdk 落后一档这类提示 |
| 磁贴图标 | 按 5 档密度 + 浅深各一套出图，`aapt2 dump resources` 可见 10 个配置 | 改前为空路径（无 `fillColor`），改后有图 |
| 设计规范 | 对照 dev.mi.com 规范逐项核对 | 见 `docs/spec-compliance.md` |
| 预览页 | Chromium 渲染截图检查 | 排版正常，无溢出 |
| **真机 · 点击拉起** | 红米 K80 Ultra（HyperOS）实机安装后点击组件 | 能进入系统专注模式页面（不是弹提示/无响应） |
| **真机 · 组件可添加** | 长按桌面 → 添加小组件 → 全部应用 → 安卓小部件 | 四个组件均出现在列表，可拖上桌面并正常显示 |
| **真机 · 控制中心磁贴** | 下拉控制中心 → 编辑 → 添加「专注模式」 | 磁贴显示图标与文字，点击可用 |
| **真机 · 自动任务入口** | 红米 K80 Ultra（HyperOS，手机管家 13.8.1）上 `pm dump` / `dumpsys activity` 读组件导出位，并解析 APK 清单交叉确认 | `TaskManagerActivity` `exported=true`，第三方可拉起列表页；同包 `NewTaskActivity` `exported=false`，无法直达「新建任务」 |

**未覆盖**

- 其它机型与其它 HyperOS 版本下 `exported` 是否仍然成立、类名是否仍为 `FocusSettingsMainActivity`，未逐一核对；
- 自动任务的 `TaskManagerActivity` 只在上面那一版手机管家上确认过，换了管家版本可能改名，届时按钮会退到手机管家首页；
- 不同桌面网格（4×6 / 5×7）、横屏、折叠屏下的实际留白，只在大盘上粗看过；
- 深色资源是跟随系统自动切换的（`values-night`），未逐机型核对配色对比度与文字截断；
- 1.1.1 的首页改版（第二颗按钮 + 第 4 条用法）只做了布局与深浅两套配色的静态核对，**没在真机上看过实际留白**——这台机器上 1.0 的签名先失效过一次，重装后只验了包本身。

如果别人的机器点不开，`adb logcat | grep -i "Permission Denial\|misettings"` 会直接给出原因，
按上面「点了没反应怎么办」处理即可；确认该机型系统里到底有没有「专注模式」也是第一步。

## 重新构建

```bash
# 方式一：Gradle Wrapper（已实测：Gradle 8.11.1 + AGP 8.7.3 + JDK 20）
./gradlew assembleDebug        # 产物 app/build/outputs/apk/debug/app-debug.apk
./gradlew installDebug         # 连着手机可直接装

# 方式二：不装 Android Studio / 不跑 Gradle，纯命令行
ANDROID_HOME=/path/to/android-sdk ./build_apk.sh   # 产物 dist/jingye-focus-<versionName>.apk
```

`build_apk.sh` 只调用 SDK 自带的 `aapt2 / javac / d8 / zipalign / apksigner`，中间文件落在 `build-manual/`；
`versionCode` / `versionName` 从 `app/build.gradle.kts` 里读，不另行维护，两条链打出的包版本不会打架。
两条链产物我已逐项比对：资源条目、dex 类列表完全一致。

国内网络拉不动 `services.gradle.org` 时，把 `gradle/wrapper/gradle-wrapper.properties` 里的
`distributionUrl` 换成 `https\://mirrors.cloud.tencent.com/gradle/gradle-8.11.1-bin.zip` 即可。

### 签名（发布必读）

`app/build.gradle.kts` 已内置条件签名：仓库根目录存在 `keystore.properties` 就用它签 release，不存在就退回 debug 签名，所以任何人 clone 下来都能直接构建。

**正式发布的钥匙只有一把**，换一把就等于换一个应用：

| 项 | 值 |
|---|---|
| 证书主体 | `CN=JingYe Focus, OU=Personal, O=JingYe, L=Shanghai, C=CN` |
| SHA-256 | `77:2C:72:F3:47:29:AF:27:…:D6:EF:4A:0E:7D` |
| 有效期 | 至 2054-04-05 |
| 密钥文件 | `静叶-签名密钥.jks`（PKCS#12 格式，JDK 9+ 的默认格式，后缀不影响） |
| 别名 | `focus` |

keystore 与口令都不进仓库（`.gitignore` 已挡 `*.jks` / `*.keystore` / `keystore.properties`）。它一旦泄漏，别人就能签发可覆盖你用户的升级包；一旦丢失，所有已装用户都得卸载重装才能升级。**至少离线备份两份。**

本地出正式包，在仓库根目录放 `keystore.properties`：

```properties
storeFile=/绝对/路径/静叶-签名密钥.jks
storePassword=********
keyAlias=focus
keyPassword=********
```

然后 `./gradlew assembleRelease`。`storeFile` 是相对 `app/` 模块解析的，写相对路径容易错一层，建议直接写绝对路径。

云端出正式包（本机没有 JDK 时的常规路径）：仓库 Settings → Secrets and variables → Actions 里添加 `KEYSTORE_B64`，值为 keystore 文件的单行 base64：

```bash
base64 -w0 静叶-签名密钥.jks    # 结果整串粘进 Secret，不要换行
```

`build.yml` 会在 Runner 上把它还原成 `keystore.jks`、自动生成 `keystore.properties`，跑 `assembleRelease` 并打印产物证书指纹；没配这个 Secret 时自动降级出 debug 包。

`build_apk.sh` 是纯命令行备选链，找不到 `keystore.jks` 时会**现场生成一份新的随机证书并打印警告**——那样签出来的包无法覆盖升级，只适合本地调试。

**改版本时必须同时做两件事**：`versionCode` +1，且用同一份 keystore 签名，否则老用户无法覆盖升级。

### 发版流程

1. 改 `app/build.gradle.kts`：`versionCode` +1、`versionName` 换成新号（如 `1.2`）；
2. 推 `main` → Actions 出正式签名包，并按 `v<versionName>` 自动建 Release、挂上 `jingye-focus-<versionName>.apk`；
3. 手机（或任何人）打开 Releases 点一下就能下、点一下就能装，覆盖旧版。

这条路在 1.1 和 1.1.1 上各跑通过一次（约 1 分半）。只改文档不会触发构建——`build.yml` 的 `paths-ignore` 里挡了 `**.md` 与 `docs/**`。

## 版本记录

| 版本 | versionCode | 变更 |
| --- | --- | --- |
| 1.0 | 1 | 首发：四个桌面组件、控制中心磁贴、长按快捷方式；首页一颗「进入专注模式」按钮 |
| 1.1 | 2 | 首页新增「打开自动任务」按钮与第 4 条用法（定时进入），直达手机管家的自动任务列表；清单补 `<queries>` 声明 `com.miui.securitycenter`；改由 GitHub Actions 出包 |
| 1.1.1 | 3 | 「打开自动任务」改成与主按钮同一底色（浅色白字 / 深色深字），不再用白底描边；无功能变化 |

1.0 是手工链（`build_apk.sh`）签的包，1.1 起改由 Actions 用同一把密钥签——两版能互相覆盖，
证书 SHA-256 都是 `77:2C:72:F3:…:0E:7D`；差别只在 `versionCode`，Android 认的就是「同证书 + 更大版本号」。

## 许可证

[MIT](LICENSE)。代码可自由使用、修改、再分发，请保留版权声明。
仓库内的插画与预览图随代码一同以 MIT 分发，但属于本项目的视觉素材，转载到其它产品时请自行替换。

