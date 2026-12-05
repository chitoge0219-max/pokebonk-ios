# PokéBonk iOS 套壳（个人自用）

把 https://pokebonk.com/ 用 WKWebView 包成一个 iOS App，用 **Xcode 27.1 / iOS 27.1 SDK** 编译，产出未签名 IPA。

> 仅供个人自用。PokéBonk 是非官方 Pokémon fan-game，站长在 `/legal` 明确声明「不作为下载分发，也不上架应用商店，只能在本站网页游玩」。请勿分发或上架。

## 产物

`Pokebonk-unsigned.ipa`（GitHub Actions artifact，保留 30 天）

## 怎么跑

1. 把这个目录推到你的 GitHub 仓库（public 仓库用 GitHub-hosted macOS runner 免费）：

   ```bash
   git remote add origin https://github.com/<你的用户名>/<仓库名>.git
   git push -u origin main
   ```

2. 打开仓库 → **Actions** → **Build Unsigned IPA** → **Run workflow**。

3. 跑完（约 3–6 分钟）在该次运行的 **Artifacts** 里下载 `Pokebonk-unsigned-ipa`。

## 装到 iPhone

未签名 IPA 不能直接装，需要自己签：

| 工具 | 说明 |
| --- | --- |
| **AltStore / SideStore** | 用你的 Apple ID 重签，免费账号每 7 天需重签一次 |
| **Sideloadly** | 同上，Windows / macOS 都有 |
| **TrollStore** | 需设备满足漏洞条件，永久签名 |

有付费开发者账号（$99/年）的话，可以用 `xcodebuild -exportArchive` 走正式签名，IPA 有效期一年。

## SDK 版本是怎么锁死的

workflow 里有三重校验，任何一项不符直接 fail：

- `xcodebuild -version` 必须等于 `27.1`、build 必须等于 `27A9275`
- `xcodebuild -showsdks` 必须列出 `iphoneos27.1`
- 构建完成后读产物 `Info.plist` 的 `DTSDKName`，必须等于 `iphoneos27.1`

runner 用 `xcode-27` 标签（macOS 27 arm64），该镜像默认 Xcode 即 27.1。

## 已针对站点做的适配

| 站点特性 | 处理 |
| --- | --- |
| `display: fullscreen`、`orientation: landscape` | 锁定横屏、隐藏状态栏与 Home Indicator |
| WebGL 3D 渲染 | 开启 `isElementFullscreenEnabled`，关闭滚动/回弹 |
| 靠 `localStorage` 存会话与存档 | 使用 `.default()` 持久化 data store |
| 游戏音效 | 关闭「需用户手势才能播放」限制 |
| 外链（Discord 等） | 站内留在 WebView，站外交给系统浏览器 |
| `frame-ancestors 'self'` / `X-Frame-Options` | WKWebView 是原生视图，不受 iframe 类响应头限制 |

## 本地改代码

工程是纯代码写的，没有 storyboard。改完推上去重跑 workflow 即可。

关键文件：

- `PokebonkApp/GameWebView.swift` — WebView 配置与导航策略
- `PokebonkApp/ContentView.swift` — 加载态与错误重试界面
- `PokebonkApp/Info.plist` — 方向、状态栏、bundle 信息
- `.github/workflows/build-ipa.yml` — 构建与打包
