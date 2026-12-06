# 给 AI agent 的说明

这个仓库是「一键译」（OneKeyTranslate）：一个 macOS 菜单栏翻译工具，纯 Swift，没有第三方依赖。用户在任何输入框里打字，按 ⌃⌥D 或 ⌃⌥E，文字就被原地换成另一种语言里地道、像真人说的话。

用户让你“安装 / 部署一键译”时，照下面做。用户让你改代码时，看最后的「开发」一节。

## 安装

1. **确认系统**：`sw_vers -productVersion` 要 ≥ 13。不是 macOS 就告诉用户装不了。
2. **装 app**（默认用这个，下载已经编译好的最新版，大约一分钟）：

   ```bash
   curl -fsSL https://raw.githubusercontent.com/PantengZhao/OneKeyTranslate/main/install.sh | bash
   ```

   - 已经装过的话，会原地更新那一份（`/Applications` 或 `~/Applications`）。
   - 新装放进 `/Applications`；没有写权限就放进 `~/Applications`。
   - 脚本会核对 GitHub 给出的 SHA-256 和签名，装好后自动打开 app。
3. **只有用户明确要求从源码编译时**，才改用源码：

   ```bash
   xcode-select -p || xcode-select --install   # 需要 Xcode 命令行工具；没有的话这一步会弹窗，让用户点安装
   git clone https://github.com/PantengZhao/OneKeyTranslate.git
   cd OneKeyTranslate
   ./build.sh                                   # 编译并装进 ~/Applications/OneKeyTranslate.app
   open ~/Applications/OneKeyTranslate.app
   ```

4. **检查**：
   - `pgrep -x OneKeyTranslate` 有输出，说明 app 在运行，菜单栏右上角有「译」。
   - `"<app 路径>/Contents/MacOS/OneKeyTranslate" --login-item` 输出 `enabled`，说明已设为开机自动打开。

## 只能用户自己做的两步

装完后把这两步讲清楚，交给用户操作。不要替用户做：

1. **API Key**：请用户点菜单栏「译」→「模型」，选一个模型，再点「设置 … API Key」，把 Key 粘贴进 app 自己的输入框。
   - **不要**让用户把 Key 发到聊天里。
   - **不要**用 `security` 命令自己往钥匙串里写 Key。
   - 去哪里拿 Key：
     - Claude：<https://platform.claude.com/settings/keys>
     - OpenAI：<https://platform.openai.com/api-keys>
     - 其他服务：看各家文档
   - API 按用量付费，跟 Claude.ai、ChatGPT 的网页订阅是分开的，要单独充值。
2. **辅助功能权限**：系统设置 → 隐私与安全性 → 辅助功能，打开 OneKeyTranslate。可以帮用户把这个页面打开：

   ```bash
   open "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"
   ```

   如果更新以后提示没有权限：在这个列表里先删掉 OneKeyTranslate，再重新添加。

## 选模型

| 模型 | 建议 |
|---|---|
| Claude Opus 5.5 | 推荐，默认，作者实测效果很好 |
| GPT-6.2 Astra | 推荐，OpenAI 最强的一档 |
| GPT-6.2 Sol | 推荐，比 Astra 便宜，日常够用 |
| Claude Haiku 5.5 | 不推荐：便宜，但朋友聊天不够地道 |
| 其他模型 | 任何提供 OpenAI 兼容接口的服务都能用，在菜单「设置其他模型…」里填三项：接口地址、模型名、Key。建议选和上面同一档的旗舰模型 |

常见的接口地址（模型名以各家文档为准）：

| 服务 | 接口地址 |
|---|---|
| Google Gemini | `https://generativelanguage.googleapis.com/v1beta/openai/` |
| DeepSeek | `https://api.deepseek.com` |
| OpenRouter（一个 Key 用很多家的模型） | `https://openrouter.ai/api/v1` |
| 本机 Ollama（不用 Key） | `http://localhost:11434/v1` |

## 验证翻译能用

用户存好 Key 之后，可以用命令行跑一句，不用动界面：

```bash
APP="/Applications/OneKeyTranslate.app"   # 或 ~/Applications/OneKeyTranslate.app
"$APP/Contents/MacOS/OneKeyTranslate" --translate de chat 今天累死了，先睡了
```

- 正常会输出一句德语，stderr 里打印用的模型和耗时。
- 401：Key 不对。404：接口地址或模型名不对。429：额度用完，或者请求太频繁。

## 卸载

1. 菜单里取消「开机时自动打开」，退出 app。
2. 删除 `OneKeyTranslate.app`。
3. 想清干净的话，再删掉：
   - `~/Library/Application Support/OneKeyTranslate`
   - `~/Library/Logs/OneKeyTranslate.log`
   - `~/Library/Preferences/com.panteng.onekeytranslate.plist`
   - 钥匙串里服务名为 `com.panteng.onekeytranslate` 的条目

## 开发

- `swift build -c release` 编译。
- `./build.sh` 编译并安装到 `~/Applications`，会覆盖那里已有的一份。
- `./build.sh --package` 打通用版 zip，输出到 `dist/`，不安装。
- 文件分工和命令行测试参数见 README 的「给开发者」。
  - `--menu-dump` 把菜单打印成文字。
  - 设置可以写在命令前面，只在这一次生效、不保存，例如 `-model gpt-6.2-sol --translate fr chat 你好`。
- 不要提交任何 API Key，也不要提交用户的句子本数据。
