# 劳斯莱斯 App 模拟器 · iOS 工程（自己签名安装）

这是模拟器的 iOS 版工程：装到你的 iPhone 上之后，桌面有独立图标、全屏运行，
界面和 Muse 里的模拟器完全一样（细字体、双 R、BLACK BADGE 徽标、Duo 外框、
绿点、两位小时都在），车辆切换、编辑、保存图片都能用，**完全离线**，
数据保存在手机本地。

## 先说清一件最重要的事

**未签名的 IPA 不能直接点开安装。** 苹果要求每个 App 都要用一个 Apple
账号签名后才能装到手机上。这个工程给你两种装法，都是用你自己的账号签名：

| | 方法一：有 Mac | 方法二：没有 Mac |
|---|---|---|
| 工具 | Xcode | GitHub Actions + AltStore / SideStore |
| 适合 | 有 Mac 电脑 | 只有 Windows 电脑（或借一台电脑用一次） |

两种方法都需要一个 Apple 账号（就是你下载 App 用的那个，免费的就行）。

**签名有效期：**

- 免费 Apple 账号：签名 **7 天过期**，过期后 App 打不开，需要重新签一次
  （重新装一遍，数据还在）。AltStore 在同一 Wi-Fi 下能自动续签。
- 付费开发者账号（每年 99 美元）：签名有效期 **一年**。

只为这个模拟器，不建议花 99 美元，免费账号 + 自动续签就够用了。

---

## 方法一：有 Mac，用 Xcode 装（最稳）

1. 解压这个压缩包，双击打开 `RollsRoyceSimulator.xcodeproj`
   （需要先从 App Store 装好 Xcode）。
2. 在 Xcode 左侧点最上面的 `RollsRoyceSimulator` 工程图标，
   中间选 **Signing & Capabilities** 标签页：
   - 勾选 **Automatically manage signing**（工程里已经勾好）；
   - **Team** 下拉框选你自己的账号。如果没有，先到
     Xcode → Settings → Accounts 里用你的 Apple 账号登录，
     Team 里会出现「你的名字 (Personal Team)」，选它。
3. 用数据线把 iPhone 连上 Mac，手机上点「信任这台电脑」。
   Xcode 顶部设备选择处选你的 iPhone。
4. 点左上角的 ▶ 运行按钮，等它编译完，App 就装到手机上了。
5. 第一次打开如果提示「未受信任的开发者」，按下面
   「信任开发者证书」那一节操作一次即可。
6. iOS 16 及以上可能还要求打开开发者模式：
   手机 **设置 → 隐私与安全性 → 开发者模式**，打开后按提示重启手机。

7 天后 App 打不开时，把手机连上 Mac，在 Xcode 里再点一次 ▶ 就能续上，
数据不会丢。

> 如果 Signing 页报错说 Bundle Identifier 已被占用，把
> `com.grace.rollsroycesimulator` 改成别的，比如
> `com.grace.rollsroycesimulator2`。**注意：第一次装好之后就不要再改
> Bundle ID**，改了会被当成另一个 App，之前的车辆数据不会跟过来。

## 方法二：没有 Mac，用 GitHub 生成 IPA + AltStore 签名

分两步：先让 GitHub 的服务器帮你编译出未签名 IPA，
再用 AltStore 以你自己的账号签名装到手机。

### 第一步：生成未签名 IPA

1. 注册/登录 GitHub，新建一个仓库（Repository），可以设为 Private。
2. 把**这个文件夹里面的全部内容**上传到仓库根目录
   （注意：是文件夹里面的内容，不是把文件夹本身套一层；
   上传后仓库根目录应该能直接看到 `.github` 文件夹和
   `RollsRoyceSimulator.xcodeproj`）。
   用 GitHub 网页的 Upload files 上传时，`.github` 这种以点开头的文件夹
   可能传不上去；如果 Actions 里没有出现下面的工作流，
   检查一下 `.github/workflows/build-unsigned-ipa.yml` 在不在仓库里。
3. 打开仓库的 **Actions** 标签页，左侧点 **Build unsigned IPA**，
   再点右侧的 **Run workflow**。
4. 等几分钟，运行完成后点进这次运行记录，在底部 **Artifacts** 里下载
   `RollsRoyceSimulator-unsigned-ipa`，解压得到
   `RollsRoyceSimulator-unsigned.ipa`。

### 第二步：用 AltStore 签名安装

1. 在电脑（Windows 或 Mac 都行）上按 AltStore 官网
   （altstore.io）的说明安装 AltServer，并把 AltStore 装到 iPhone 上，
   用你的 Apple 账号登录。SideStore 也可以，原理一样。
2. 把 `RollsRoyceSimulator-unsigned.ipa` 传到 iPhone
   （隔空投送、微信文件、iCloud 云盘都行）。
3. 在 iPhone 上打开 AltStore → **My Apps** → 左上角 **+**，
   选这个 IPA 文件，AltStore 会用你的账号签名并安装。
4. 第一次打开如果提示「未受信任的开发者」，按下面一节操作。
5. 续签：手机和装了 AltServer 的电脑在同一 Wi-Fi 时，AltStore 会自动
   续签；也可以在 AltStore 的 My Apps 里手动点 Refresh。
   免费账号最多同时装 3 个自签 App（AltStore 本身算一个）。

---

## 信任开发者证书（第一次打开时）

如果点开 App 提示「未受信任的开发者」：

1. 打开手机 **设置 → 通用 → VPN 与设备管理**
   （有些系统叫「描述文件与设备管理」）；
2. 在「开发者 App」下面点你的 Apple 账号；
3. 点 **信任「你的账号」**，确认。

之后就能正常打开了。这个操作每个账号只需要做一次。

## 使用说明

- 界面和 Muse 里的模拟器一致：左右滑动切换 8 辆车，
  点右上角三个点进编辑面板（改车型名、徽标、更新时间、时间、电量、
  网络字样，增删/隐藏/排序车辆，换车辆图片都在里面）。
- **保存当前画面**：在编辑面板里点「保存当前画面」，
  第一次会问相册权限，选「允许」后图片直接存进相册，
  还是原来的高清 PNG，放大看汉字、英文、符号都清晰。
- 数据（车辆、设置、你上传的图片）保存在手机本地，离线可用；
  覆盖安装/重新签名数据都在，**删除 App 数据会一起删掉**。
- 桌面图标下的名字是「劳斯莱斯」。想改的话，打开
  `RollsRoyceSimulator/Info.plist`，改 `CFBundleDisplayName` 的值。
- 系统要求 iOS 15 以上，**建议 iOS 16 以上**（界面排版用了新系统才支持的
  尺寸单位，iOS 15 上可能排版不对）。

## 工程结构（一般不用动）

```
RollsRoyceSimulator/
├── RollsRoyceSimulator.xcodeproj   Xcode 工程，双击打开
├── RollsRoyceSimulator/
│   ├── AppDelegate.swift           App 入口
│   ├── ViewController.swift        全屏 WKWebView + 保存到相册
│   ├── WebSchemeHandler.swift      本地资源加载（离线）
│   ├── Info.plist                  竖屏、隐藏状态栏、相册权限说明
│   ├── Assets.xcassets             App 图标（深紫底双 R，1024px）
│   ├── LaunchScreen.storyboard     启动黑屏
│   └── www/                        模拟器本体（HTML/CSS/JS/车辆图/字体，全部本地）
├── web/                            模拟器网页源码（改界面时用，见下）
├── .github/workflows/              GitHub 自动编译未签名 IPA
├── build-unsigned-ipa.sh           在 Mac 上本地编译未签名 IPA 的脚本
└── README.md                       本说明
```

- Bundle ID 占位：`com.grace.rollsroycesimulator`
- 部署目标：iOS 15.0，仅 iPhone，竖屏
- 签名：Automatic，Team 留空，打开工程后选你自己的账号

`www/` 是已经打包好的模拟器，直接就能编译安装，不用再构建。
`web/` 是它的源码，只有想改界面时才需要：装好 bun 后在 `web/` 里运行
`bun install && bun run build.ts`，再把生成的 `web/www/` 覆盖到
`RollsRoyceSimulator/www/`。

在 Mac 上想手动生成未签名 IPA（不用 Xcode 界面）：
在工程文件夹里运行 `./build-unsigned-ipa.sh`，
生成的 `RollsRoyceSimulator-unsigned.ipa` 再用 AltStore 签名安装。
