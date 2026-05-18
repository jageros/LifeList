# 余生清单 LifeList

《余生清单》是一款纯 SwiftUI 实现的人生时间感知与梦想记录 App。它用温柔的方式展示用户已经走过的时间、预计仍拥有的日子、剩余周末/春节/夏天，并帮助用户记录、推进和回望真正重要的人生愿望。

产品核心表达：

> 看见剩下的时间，也看见你还想完成的人生。

它不是恐吓式生命倒计时，也不是复杂项目管理工具。它更像一段安静的自我对话：提醒用户时间有限，但仍然拥有选择；提醒用户梦想很远，但今天可以靠近一点。

## 当前状态

当前代码已经实现一个可运行的 iOS App MVP 主体：

- 首次启动 Onboarding。
- 非首次启动欢迎页，随机展示一句故事感文案。
- 今日页人生统计与今日推进。
- 梦想清单的新增、编辑、筛选、详情、步骤、完成、恢复和删除。
- 人生网格年/月视图。
- 高光时刻记录。
- 回望页年度概览与时间流。
- SwiftData 本地持久化。
- WidgetKit 小组件基础版。
- 清新浅色渐变视觉系统。

仍处于设计或后续实现阶段的能力：

- iCloud/CloudKit 同步与备份配置。
- 梦想照片、人生相册、分享卡片。
- 年度回顾海报、锁屏小组件、可配置小组件、Apple Watch 版本。

## 技术栈

| 项目 | 当前选择 |
| --- | --- |
| UI | SwiftUI |
| 数据持久化 | SwiftData |
| 小组件 | WidgetKit + App Group 快照 |
| 最低系统 | iOS 17.0 |
| Swift 版本 | Swift 5 |
| 架构风格 | 轻量 SwiftUI 状态 + 本地模型 |
| 账号/服务端 | 无账号、无服务端 |
| Bundle ID | `com.jager.LifeList` |
| Widget Bundle ID | `com.jager.LifeList.LifeListWidgets` |
| App Group | `group.com.jager.LifeList` |
| License | MIT |

设计文档见 [DESIGN.md](./DESIGN.md)。

## 项目结构

```text
LifeList/
├── DESIGN.md                 # 产品与 UI 设计总文档
├── LICENSE                   # MIT License
├── README.md                 # 项目代码说明
├── LifeList.xcodeproj        # Xcode 工程
├── LifeList/
    ├── LifeListApp.swift     # App 入口与 SwiftData modelContainer
    ├── RootView.swift        # 启动分流、日常欢迎页、主 Tab
    ├── Models.swift          # SwiftData 模型与业务枚举
    ├── LifeMetrics.swift     # 人生时间计算
    ├── AppTheme.swift        # 色彩、渐变、卡片样式
    ├── SharedViews.swift     # 通用 UI 组件
    ├── OnboardingView.swift  # 首次启动设置流程
    ├── TodayView.swift       # 今日页
    ├── DreamsView.swift      # 梦想清单、详情与编辑
    ├── LifeGridView.swift    # 人生网格与高光编辑
    ├── ReviewView.swift      # 回望页时间流
    ├── WidgetSnapshotSync.swift # App 侧小组件快照同步
    ├── LifeList.entitlements # App Group entitlements
    └── Assets.xcassets       # App 资源
├── LifeListShared/
│   └── WidgetSnapshot.swift  # App 与 Widget 共用的轻量快照
└── LifeListWidgets/
    ├── LifeListWidgetsBundle.swift # WidgetBundle 入口
    ├── LifeListWidget.swift        # 小组件 timeline 与 UI
    ├── LifeListWidgets.entitlements
    └── Info.plist
```

## 启动流程

`RootView` 是 App 的入口分流层。

1. 读取 SwiftData 中创建时间最早的 `UserProfile`。
2. 如果不存在 profile，或 `hasCompletedOnboarding == false`，进入 `OnboardingView`。
3. 如果用户已完成 onboarding，先展示一次 `DailyWelcomeView`。
4. 欢迎页约 2.4 秒后自动进入 `MainTabView`，用户也可以点击右下角“进入”跳过。
5. 如果本次启动中刚走过 onboarding，则不会立刻再弹日常欢迎页，避免重复打断。

主界面使用 `TabView`，包含 4 个入口：

- 今日
- 清单
- 网格
- 回望

每个 Tab 内部使用 `NavigationStack`。

## 首次启动 Onboarding

`OnboardingView` 是 6 页轻剧情设置流程：

1. 欢迎与产品情绪建立。
2. 生日设置。
3. 预估旅程长度。
4. 已完成的人生。
5. 未来梦想。
6. 完成页。

文案按句缓慢自动浮现。当前页文字未全部显示时，右下按钮会先“显示全部”；文字显示完成后，按钮才进入下一页或完成 onboarding。

完成 onboarding 时会：

- 创建或更新 `UserProfile`。
- 保存生日与预估寿命。
- 标记 `hasCompletedOnboarding = true`。
- 将已完成事项保存为 `Dream(status: .completed)`。
- 将未来梦想保存为 `Dream(status: .planned)`。

## 数据模型

模型定义集中在 `Models.swift`。

### UserProfile

保存用户的人生刻度与 App 状态。

| 字段 | 说明 |
| --- | --- |
| `birthDate` | 生日 |
| `expectedLifespanYears` | 预估旅程长度，默认 90 |
| `hasCompletedOnboarding` | 是否完成首次设置 |
| `preferredGridUnitRawValue` | 人生网格偏好，当前为 `year` 或 `month` |
| `createdAt` | profile 创建时间 |

### Dream

保存一个梦想或已完成事项。

| 字段 | 说明 |
| --- | --- |
| `title` | 梦想标题 |
| `categoryRawValue` | 梦想分类 raw value |
| `statusRawValue` | 梦想状态 raw value |
| `createdAt` | 创建时间 |
| `targetDate` | 目标日期，可选 |
| `completedAt` | 完成日期，可选 |
| `note` | 备注 |
| `completionNote` | 完成感受 |
| `steps` | 轻量步骤，一对多关系 |

### DreamStep

保存梦想详情页里的“小步骤”。

| 字段 | 说明 |
| --- | --- |
| `title` | 步骤标题 |
| `isDone` | 是否完成 |
| `createdAt` | 创建时间 |
| `dream` | 关联的梦想 |

### HighlightMoment

保存不一定依附于梦想的人生高光时刻。

| 字段 | 说明 |
| --- | --- |
| `title` | 高光标题 |
| `date` | 高光日期 |
| `note` | 备注 |
| `createdAt` | 创建时间 |

## 业务枚举

### DreamCategory

| Case | 文案 | 场景 |
| --- | --- | --- |
| `place` | 想去的地方 | 旅行、目的地 |
| `skill` | 想学的技能 | 学习、技能成长 |
| `work` | 想完成的作品 | 作品、项目、创作 |
| `person` | 想见的人 | 家人、朋友、重要关系 |
| `habit` | 想改变的习惯 | 生活习惯 |
| `experience` | 想拥有的体验 | 极光、露营、潜水等体验 |

### DreamStatus

| Case | 文案 |
| --- | --- |
| `planned` | 想做 |
| `inProgress` | 正在做 |
| `completed` | 已完成 |
| `paused` | 暂时搁置 |

### LifeGridUnit

| Case | 文案 | 说明 |
| --- | --- | --- |
| `year` | 年 | 默认视图，约 90 个格子 |
| `month` | 月 | 更细粒度，90 年约 1080 个格子 |

项目已经移除周视图，避免渲染数千个格子造成明显延迟。

## 数据兼容策略

本项目处于开发阶段，明确不做旧数据兼容：

- SwiftData schema、enum raw value 或字段含义变化后，不要求迁移历史本地数据。
- 不为已移除枚举值、旧字段、旧 raw value 添加 fallback。
- 如果开发或测试遇到旧数据冲突，以清空 App 数据或重装 App 为准。

代码层面，`UserProfile.preferredGridUnit`、`Dream.category`、`Dream.status` 都使用严格解析；遇到无效 raw value 会触发 `preconditionFailure`，让脏数据在开发期暴露。

## 人生时间计算

时间计算集中在 `LifeMetricsCalculator`，UI 不直接写复杂日期逻辑。

核心输入：

- `birthDate`
- `expectedLifespanYears`
- `now`
- `Calendar`

核心输出 `LifeSnapshot`：

- `livedDays`
- `remainingDays`
- `totalDays`
- `progress`
- `remainingWeekends`
- `remainingSpringFestivals`
- `remainingSummers`
- `totalYears`
- `livedYears`
- `totalMonths`
- `livedMonths`

人生网格中的高光定位通过：

```swift
LifeMetricsCalculator.index(for: date, from: birthDate, unit: selectedUnit)
```

年视图按年差计算，月视图按月差计算。

## 小组件

当前已经接入一个 WidgetKit Extension：`LifeListWidgets`。

### 支持尺寸

| 尺寸 | 内容 |
| --- | --- |
| Small | 生命进度百分比 + 一句轻提醒 |
| Medium | 生命进度、预计剩余天数、今日提醒、聚焦梦想 |
| Large | 今日提醒、生命进度、剩余天数/周末/春节/夏天、聚焦梦想 |

### 数据流

Widget 不直接读取 SwiftData。主 App 在 `RootView` 中监听 `UserProfile` 和 `Dream` 数据变化，然后通过 `WidgetSnapshotSync` 生成一份 `LifeListWidgetSnapshot`，写入 App Group 的 `UserDefaults`。

```text
SwiftData(UserProfile/Dream)
        ↓
WidgetSnapshotSync
        ↓
App Group UserDefaults(group.com.jager.LifeList)
        ↓
LifeListWidgets TimelineProvider
        ↓
Small / Medium / Large Widget UI
```

这样做的好处是：

- Widget 端启动轻，不需要打开 SwiftData 容器。
- 主 App 数据变化后会调用 `WidgetCenter.reloadTimelines`。
- Widget 自己会在每天零点后刷新一次快照中的日期类统计。
- 没有完成 onboarding 时，Widget 展示温柔的空状态。

### App Group

App 和 Widget 共用：

```text
group.com.jager.LifeList
```

对应 entitlements 文件：

- `LifeList/LifeList.entitlements`
- `LifeListWidgets/LifeListWidgets.entitlements`

真机运行时，需要在 Apple Developer 账号中确保该 App Group 可用；模拟器构建可以先用本地签名或关闭签名进行编译验证。

## 页面说明

### 今日页

文件：`TodayView.swift`

今日页承担日常回访与情绪入口：

- 展示今日故事文案。
- 展示人生进度。
- 列表展示已活天数、预计剩余、剩余周末、剩余春节、剩余夏天。
- 从未完成梦想中选择一个“今日只靠近一件事”。
- 支持记录一个小步骤。
- 支持将梦想状态标记为正在做。
- 设置入口可修改生日和预估旅程长度。

### 清单页

文件：`DreamsView.swift`

清单页管理所有梦想：

- 按分类筛选。
- 按状态筛选。
- 新增梦想。
- 编辑梦想标题、分类、状态、目标日期、备注。
- 查看梦想详情。
- 添加、勾选和删除小步骤。
- 标记为已完成并记录完成感受。
- 从已完成恢复为想做。
- 删除梦想。

### 人生网格页

文件：`LifeGridView.swift`

人生网格是视觉锚点：

- 支持年/月切换。
- 年视图默认更轻，展示完整人生年份。
- 月视图展示更细粒度的人生月份。
- 已走过、当前、未来、高光使用不同视觉状态。
- 点击格子后弹出 bottom sheet，展示“第 N 年/第 N 个月”的解释。
- 可添加高光时刻。
- 高光时刻会映射到对应年/月格子。

### 回望页

文件：`ReviewView.swift`

回望页强调成就感和人生时间流：

- 汇总今年完成的梦想数量。
- 汇总高光时刻数量。
- 将已完成梦想和高光时刻合并为一条 timeline。
- 时间独立显示在左侧日期列。
- 右侧卡片展示标题和说明。
- 底部可添加高光时刻。

### 日常欢迎页

文件：`RootView.swift`

非首次冷启动时展示：

- 随机一句故事感文案。
- 左侧偏上的叙事排版。
- 右下角半透明“进入”按钮。
- 约 2.4 秒自动进入主界面。

## UI 与主题

视觉系统集中在 `AppTheme.swift` 与 `SharedViews.swift`。

### 色彩

| Token | 色值 | 用途 |
| --- | --- | --- |
| `skyMist` | `#F7FBFF` | 背景 |
| `mintMist` | `#EFFAF7` | 背景 |
| `lavenderMist` | `#F6F3FF` | 背景 |
| `mint` | `#7DDDC3` | 主强调 |
| `sky` | `#8EC5FF` | 辅助强调 |
| `lavender` | `#C8B6FF` | 情绪点缀 |
| `coral` | `#FFB7B2` | 高光点缀 |
| `ink` | `#26323F` | 主文字 |
| `secondaryInk` | `#6D7A86` | 次级文字 |

### 通用组件

| 组件 | 说明 |
| --- | --- |
| `AppScreen` | 页面背景容器 |
| `FreshGradientBackground` | 多层浅色渐变背景 |
| `GlassPanel` | 玻璃感卡片容器 |
| `GradientPillButton` | 渐变胶囊按钮 |
| `StoryRevealView` | 今日页逐句展示文案 |
| `MetricCapsule` | 小型指标胶囊 |
| `DreamBubbleInput` | 聊天感输入框 |
| `FloatingAddButton` | 底部浮动添加按钮 |
| `StatTile` | 统计卡片 |
| `LifeProgressRing` | 人生进度轨道 |

## 本地运行

### 环境要求

- macOS
- Xcode 15 或更新版本，需支持 iOS 17 与 SwiftData
- iOS 17+ Simulator 或真机

### 使用 Xcode

1. 打开 `LifeList.xcodeproj`。
2. 选择 `LifeList` scheme。
3. 选择 iOS Simulator 或真机。
4. 点击 Run。

### 使用命令行构建

```bash
DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer \
xcodebuild \
  -project LifeList.xcodeproj \
  -scheme LifeList \
  -destination 'generic/platform=iOS Simulator' \
  CODE_SIGNING_ALLOWED=NO \
  build
```

### 安装并启动到模拟器

将 `SIMULATOR_ID` 替换为本机模拟器 ID。

```bash
SIMULATOR_ID="YOUR-SIMULATOR-ID"

DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer \
xcrun simctl boot "$SIMULATOR_ID" || true

APP_PATH=$(find ~/Library/Developer/Xcode/DerivedData \
  -path '*/Build/Products/Debug-iphonesimulator/LifeList.app' \
  -type d ! -path '*/Index.noindex/*' | head -n 1)

DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer \
xcrun simctl install "$SIMULATOR_ID" "$APP_PATH"

DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer \
xcrun simctl launch "$SIMULATOR_ID" com.jager.LifeList
```

### 清空旧数据

由于开发阶段不兼容旧数据，模型字段或枚举变化后，如果本地存在旧 SwiftData 数据，建议直接卸载重装：

```bash
DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer \
xcrun simctl uninstall "$SIMULATOR_ID" com.jager.LifeList
```

然后重新安装并启动 App。

## 验证

当前工程没有 XCTest 测试 target。推荐的基础验证方式：

1. 运行 `xcodebuild`，确认编译通过。
2. 在模拟器启动 App。
3. 走完首次 onboarding。
4. 验证今日页统计、梦想清单、人生网格、回望页可正常访问。
5. 修改生日或预估旅程长度，确认今日页与人生网格同步更新。
6. 添加一个梦想，新增步骤，标记完成，确认回望页出现记录。
7. 添加一个高光时刻，确认人生网格和回望页都能展示。
8. 在模拟器或真机添加“余生清单”小组件，确认 Small/Medium/Large 三种尺寸都能展示。
9. 修改人生刻度或新增梦想后，回到桌面确认小组件在刷新后展示新数据。

## 开发约定

- 保持纯 SwiftUI，不引入 Storyboard、XIB 或 UIKit 页面。
- 优先使用 SwiftUI 原生状态，如 `@State`、`@Binding`、`@Environment`、`@Query`。
- 简单页面状态留在 View 内，不为每个页面创建重型 ViewModel。
- 时间计算集中在 `LifeMetricsCalculator`。
- SwiftData 模型集中在 `Models.swift`。
- 共享视觉 token 放在 `AppTheme.swift`。
- 共享 UI 组件放在 `SharedViews.swift`。
- 不新增账号系统或服务端依赖。
- 开发阶段不做旧数据兼容，遇到脏数据重装 App。
- 新 UI 保持温柔、清新、克制，不使用恐吓式倒计时视觉。

## 常见问题

### 启动后崩溃，提示 invalid raw value

这是开发阶段严格数据策略导致的旧本地数据问题。请卸载 App 或清空模拟器数据后重新安装。

### 修改了模型后构建能过，但运行异常

SwiftData 本地旧数据可能仍在设备里。先重装 App，再确认是否仍然复现。

### iCloud 同步为什么还没生效

当前代码使用 SwiftData 本地容器，没有看到显式 CloudKit container 或 entitlements 配置。iCloud/CloudKit 是产品设计目标，需要后续接入。

### 小组件如何更新数据

App 会在启动、进入主界面、人生刻度变化、梦想变化时写入共享快照，并调用 `WidgetCenter.reloadTimelines`。Widget 端读取 App Group 里的快照，并会在每天零点后刷新日期类统计。

如果桌面小组件仍显示旧数据，可以先打开一次 App；真机上还需要确认 `group.com.jager.LifeList` 已在 Apple Developer 账号中配置。

### 为什么没有周视图

周视图需要渲染约 4680 个格子，早期交互延迟较高。当前实现改为年/月：年视图约 90 个格子，月视图约 1080 个轻量格子。

## Roadmap

建议后续优先级：

1. 增加 XCTest target，覆盖 `LifeMetricsCalculator` 和核心模型行为。
2. 配置 SwiftData + CloudKit 同步与 iCloud entitlements。
3. 为梦想和高光时刻增加照片字段与相册视图。
4. 增加年度回顾与分享卡片。
5. 增加可配置 Widget、锁屏 Widget 和 App Intent 快捷动作。
6. 增强动态字体、小屏和深色模式适配验证。

## License

本项目使用 MIT License，详见 [LICENSE](./LICENSE)。
