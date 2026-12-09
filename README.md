# StudyFlow（拾光）— 第一阶段工程初始化源码包

本压缩包是**覆盖到 DevEco Studio 自动生成的 HarmonyOS Stage 工程中的源码包**，不是独立的 Hvigor 工程模板。
这样做是为了保留 DevEco Studio 根据本机版本生成的 `hvigorfile.ts`、`oh-package.json5`、签名和构建配置，减少工具链版本不匹配风险。

## 1. 推荐开发环境

- DevEco Studio：**6.0.0 Release（建议 6.0.0.878）**
- HarmonyOS SDK：**6.0.0（API 20）**
- 工程类型：Application
- 模板：Empty Ability
- 开发语言：ArkTS
- 应用模型：Stage
- 设备类型：Phone
- 最低兼容版本：6.0.0（API 20）
- Target SDK：6.0.0（API 20）

HarmonyOS 6.0.0(20) 与 DevEco Studio 6.0.0 Release 是官方配套版本。若你的 DevEco Studio 版本不同，请先确认已安装对应 SDK，不要仅通过手动修改数字伪装成 API 20 工具链。

## 2. 创建基础工程

1. 打开 DevEco Studio。
2. 选择 `Create Project`。
3. 选择 `Application`，模板选择 `Empty Ability`。
4. 语言选择 `ArkTS`，模型选择 `Stage`，设备选择 `Phone`。
5. 工程名填写 `StudyFlow`。
6. 包名可先填写 `com.example.studyflow`（正式提交前建议改成自己的唯一包名）。
7. 选择 API 20 / HarmonyOS 6.0.0 作为兼容版本（如果创建向导提供该选项）。
8. 创建工程，等待首次 Sync 完成。

## 3. 配置 SDK 版本

打开工程根目录的 `build-profile.json5`，保留 DevEco Studio 生成的其他字段，只检查 `app.products` 中 `default` 产品的版本配置。

API 20 工程建议值：

```json5
{
  "name": "default",
  "compileSdkVersion": "6.0.0(20)",
  "targetSdkVersion": "6.0.0(20)",
  "compatibleSdkVersion": "6.0.0(20)",
  "runtimeOS": "HarmonyOS"
}
```

注意：
- 这是 `products` 数组中 default 产品的字段示意，不是完整 `build-profile.json5`，不要用它覆盖整个文件。
- 如果 DevEco Studio 已自动设置 compileSdkVersion，不要随意改成另一个本机未安装的版本。
- 版本关系应满足 `compatibleSdkVersion <= targetSdkVersion <= compileSdkVersion`。

## 4. 应用本源码包

把压缩包中的 `entry/src/main/ets/` 目录复制到你新建工程的同名目录中，允许覆盖模板中的 `EntryAbility.ets` 和 `Index.ets`。

把 `entry/src/main/resources/base/profile/main_pages.json` 复制到工程同名目录。
如果该文件已存在，确认其中至少包含：

```json
{
  "src": [
    "pages/Index"
  ]
}
```

检查 `entry/src/main/module.json5` 中的 `module.pages` 指向：

```json5
"pages": "$profile:main_pages"
```

不要覆盖 DevEco Studio 自动生成的 `app.json5`、`module.json5`、`hvigorfile.ts`、`oh-package.json5` 和签名配置；只按上述要求检查必要字段。

## 5. 首次编译与运行

1. 等待右上角/底部的工程同步结束。
2. 选择 `Build > Build Hap(s)/APP(s) > Build Hap(s)`（不同版本菜单文案可能略有差异）。
3. 选择 HarmonyOS Phone 模拟器或已连接的 HarmonyOS 设备。
4. 点击 Run。
5. 启动后应看到深色 StudyFlow 欢迎页，页面显示工程初始化信息、今日概览占位卡片和三个功能模块预览。

## 6. 第一阶段验收标准

- [ ] 工程模型为 Stage。
- [ ] Compile SDK 为 API 20（HarmonyOS 6.0.0）。
- [ ] `EntryAbility` 能正常创建窗口并加载 `pages/Index`。
- [ ] HAP 编译成功。
- [ ] 模拟器/设备能够启动应用。
- [ ] 首页无白屏、无闪退。
- [ ] Git 已初始化并完成第一阶段提交。

## 7. Git 提交

首次提交前，先在 DevEco Studio Terminal 或项目根目录终端执行：

```bash
git init
git branch -M main
git add .
git status
git commit -m "chore: initialize HarmonyOS Stage project"
```

如果已在 GitHub、Gitee 等平台创建空仓库，再配置远程地址：

```bash
git remote add origin <你的仓库地址>
git push -u origin main
```

不要把个人签名证书、密码、私钥或其他敏感文件提交到公开仓库。

## 8. 当前阶段范围

本阶段只完成：
- Stage 工程入口；
- 首页初始视觉骨架；
- 工程/API 基线；
- Git 初始化。

暂不实现：
- 底部导航和 Navigation 路由；
- RDB 数据库；
- 任务/笔记 CRUD；
- 番茄钟；
- 定位、通知和网络请求。

这些内容分别安排在后续阶段，避免第一阶段引入过多变量。

## 9. 遇到问题时请提供

如果编译失败，请把以下信息发回：
1. DevEco Studio 的 `Help > About` 版本号；
2. `File > Project Structure` 或工程配置中显示的 SDK 版本；
3. Build 窗口第一条红色错误及其上下文；
4. `build-profile.json5`、`module.json5`（注意遮盖个人签名信息）。

不要只发最后一条 `BUILD FAILED`，需要第一条具体错误才能准确定位。
