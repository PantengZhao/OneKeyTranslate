<p align="center">
  <img src="docs/icon.png" width="128" alt="一键译图标">
</p>

<h1 align="center">一键译 · OneKeyTranslate</h1>

<p align="center">
  在任何输入框里用中文打字（或语音输入），按一下快捷键，<br>
  它就变成德国人、英语母语者真的会发出去的那句话。<br>
  也能换成法语、日语、西班牙语、韩语等 12 种语言；原文用什么语言写都可以。
</p>

<p align="center">
  macOS 菜单栏小工具 · 基于 Claude API · 默认 ⌃⌥D 德语 / ⌃⌥E 英语
</p>

<p align="center">
  <a href="https://github.com/PantengZhao/OneKeyTranslate/releases/latest">下载最新版</a> ·
  <a href="#安装">安装</a> ·
  <a href="#首次设置三步">首次设置</a> ·
  <a href="#使用方法">使用方法</a> ·
  <a href="#常见问题">常见问题</a>
</p>

<p align="center">
  <img src="docs/demo.gif" width="900" alt="演示：在输入框打中文按 ⌃⌥D 变成德语；选中对方消息起草回复；把快捷键换成法语，同一句话换成法语、日语、西班牙语、韩语">
</p>
<p align="center"><sub>演示动画，画面是示意图；里面的译文、回复和中文解释都是一键译的真实输出，原样照抄。</sub></p>

---

## 它解决什么问题

在德国和欧洲生活、工作的中国人，每天都要在微信、WhatsApp、Discord、邮件里用德语和英语跟人沟通。常用的翻译工具在这件事上有几个很烦的地方，「一键译」就是冲着它们做的：

| 以前的痛点 | 一键译怎么解决 |
|---|---|
| **来回复制太打断**：复制中文 → 打开翻译网站 → 粘贴 → 再复制回聊天框，一句话折腾半分钟 | 光标停在输入框里按 **⌃⌥D**，几秒后中文被原地替换成德语，直接发送。不用切窗口，⌘Z 能撤回 |
| **翻出来是"课本德语"**：机器翻译句子正确但很书面，发给朋友像公文，对方一眼就知道是翻译的 | 「朋友聊天」语气不是逐字翻译，而是按母语者的说法重新表达：口语、语气词、俚语、表情都换成当地人的习惯，比如"累死了"会说成 *bin total durch* |
| **看不懂对方，也不知道怎么回**：对方发来 *Digga safe* 之类的俚语，查完意思还得自己憋回复 | 选中对方的消息按快捷键，弹窗里先用中文解释意思（俚语附注释），再给一条建议回复，并且已经复制好，⌘V 就能发 |
| **语音输入错字多**：用中文语音输入，识别出来有错字、"嗯""那个"之类的口水话 | 翻译时顺手修正明显的识别错误、去掉口水话，不增减意思 |
| **翻完就忘，德语没长进**：天天在翻，但自己想说的那些话始终不会说 | 可选的「句子本」自动记下"我想说的中文 → 地道德语"，生成 PDF 放进 iCloud 云盘，手机上能翻，也能打印出来遮住德语练习 |

还有一些细节：
- 德语再随意的口语也保留**名词大写**。
- 缩略冠词写成德国人发消息的习惯：*ne, nen, ner*，不带撇号。
- 原文用了"您"或者语气明显正式时，德语自动用 Sie；「朋友聊天」语气一律用 du。

## 截图

**起草回复**：选中对方的消息，按快捷键后弹出：

<img src="docs/reply-panel.png" width="560" alt="起草回复弹窗：对方说的中文意思、建议回复和回复的中文意思">

**句子本 PDF**：中文在上、德语在下，遮住德语自己先说一遍：

<img src="docs/sentence-book.png" width="560" alt="句子本 PDF 示例">

## 功能一览

- **原地翻译**：只要输入框支持普通的复制粘贴，任何 app 里都能用。已经在微信、Discord 里日常使用，Mail、浏览器网页也可以。只选中一部分时，就只翻那一部分。
- **12 种目标语言**：两个快捷键各自选一种，默认 ⌃⌥D 德语、⌃⌥E 英语，在菜单里随时换。可选：
  - 欧洲语言：英语、德语、法语、西班牙语、意大利语、葡萄牙语（巴西）、荷兰语、俄语
  - 亚洲语言：日语、韩语、简体中文、繁体中文
- **原文用什么语言都行**：虽然是为中文设计的，打法语、日语、英语进去也能翻；把快捷键设成繁体中文，还能把简体一键转成繁体。
- **起草回复**：选中别人发来的消息（输入框留空），给出中文意思和建议回复。对方用什么语言写都可以，看不懂的外语消息也能先看懂再回。对同一条消息再按一次，会换一条不同的回复。
- **四种语气**，每种语言各自记住自己的设置：
  - 自然（跟随原文语气）
  - 正式商务
  - 简单易懂（短句、常用词）
  - 朋友聊天（地道口语、俚语）
- **朋友聊天的口味**（德语和英语专门调过）：
  - 德语：日常口语、带点南德/弗兰肯味、很潮的 Jugendsprache
  - 英语：美式、英式、国际通用（非母语者也秒懂）
  - 其他语言：按当地年轻人发消息的习惯来写，朋友之间该用"你"就用"你"（法语 tu、西班牙语 tú、日语不用敬语、韩语用半语）
- **自动分清您和你**：原文用了"您"或者语气明显正式，就用对方语言里的敬称，比如德语 Sie、法语 vous、日语敬语；「正式商务」语气一律用敬称。
- **两个模型**可选：Claude Opus 5.5（质量优先，默认）、Claude Haiku 5.5（更快、更便宜）。
- **句子本**（默认关）：记录从中文翻过去的句子，每种语言一份 PDF，自动更新到 iCloud 云盘。
- **常驻菜单栏**：没有窗口，也不占 Dock，开机自动打开（菜单里可以关）。

## 安装

**系统要求**
- macOS 13 Ventura 或更新。开发和测试都在 macOS 27 上进行，更早的系统没有逐一测过。
- Apple 芯片或 Intel 都可以，安装包是通用版。
- 一个 Claude API Key，见下文。

### 方式一：下载安装包（推荐）

1. 打开 [Releases](https://github.com/PantengZhao/OneKeyTranslate/releases/latest)，下载 `OneKeyTranslate-x.y.z.zip`。
2. 双击解压，把 `OneKeyTranslate.app` 拖进「应用程序」文件夹。
3. **第一次打开要手动放行。** 这个 app 没有付费做 Apple 公证，所以 macOS 第一次会拦住它，提示无法验证开发者。放行的办法，二选一：
   - **图形界面**：先双击打开一次，在弹出的提示里点「完成」。然后打开「系统设置 → 隐私与安全性」，往下翻到安全性那一栏，会看到 OneKeyTranslate 被阻止的提示，点「仍要打开」，输入开机密码。
   - **终端**：一行命令去掉下载标记，之后就能正常双击打开：
     ```bash
     xattr -dr com.apple.quarantine /Applications/OneKeyTranslate.app
     ```
4. 打开后，屏幕右上角的菜单栏会出现一个「译」字，说明它已经在后台运行了。

> 不放心下载的二进制文件？可以用方式二，自己从源码编译。代码就在这个仓库里，没有任何第三方依赖。

### 方式二：从源码构建

需要 Xcode 命令行工具（不用装完整的 Xcode）：

```bash
xcode-select --install
```

然后：

```bash
git clone https://github.com/PantengZhao/OneKeyTranslate.git
cd OneKeyTranslate
./build.sh
open ~/Applications/OneKeyTranslate.app
```

`build.sh` 会编译 release 版，组装成 `~/Applications/OneKeyTranslate.app` 并签名。

- **有 Apple Development 证书**（钥匙串里有，比如用 Xcode 登录过 Apple ID）：会自动用它签名，以后重新构建，辅助功能权限也不会丢。
- **没有证书**：用 ad hoc 签名，每次重新构建后要重新打开一次辅助功能权限。

想自己打一个发布用的安装包（通用版、ad hoc 签名、zip 格式）：

```bash
./build.sh --package   # 输出到 dist/OneKeyTranslate-x.y.z.zip
```

## 首次设置（三步）

### 第一步：获取 Claude API Key

一键译直接调用 Anthropic 官方的 Claude API，所以需要你自己的 API Key。

1. 打开 [platform.claude.com](https://platform.claude.com)，注册或登录 Claude 开发者平台。
2. 在控制台的 Billing（账单）页面充值。API 按用量计费，**和 Claude.ai 的 Pro/Max 网页订阅是分开的**，订阅了 Claude.ai 也要单独给 API 充值。
3. 打开 [API Keys](https://platform.claude.com/settings/keys)，点 **Create Key**，起个名字，比如 `一键译`。
4. 复制生成的 Key（以 `sk-ant-` 开头）。**它只显示这一次**，关掉页面前先复制好。

关于费用：
- 每次翻译只发一小段文字，单次花费很低。
- Haiku 比 Opus 便宜得多；日常聊天想省钱，可以在菜单里把模型切到 Haiku。
- 具体价格以官方页面为准：[Claude API 价格](https://claude.com/pricing)。
- 建议在控制台给 Key 设一个每月花费上限，心里有底。

### 第二步：在 app 里填入 Key

点菜单栏的「译」→「设置 API Key…」→ 粘贴 → 保存。

- Key 只保存在本机的 **macOS 钥匙串**里，不会写进任何文件，也不会上传到别处。
- 还没设置 Key 就按快捷键的话，也会自动弹出这个输入框。
- 想换 Key，同一个菜单里点「更换 API Key…」。

### 第三步：打开辅助功能权限

一键译要读取当前输入框里的文字，再把译文贴回去，这需要 macOS 的「辅助功能」权限。

1. 第一次启动时，系统会弹出提示，点「打开系统设置」。
2. 在「系统设置 → 隐私与安全性 → 辅助功能」里，打开 **OneKeyTranslate** 的开关。
3. 回到菜单栏点「译」，看到「辅助功能权限：已开启」就好了。

如果没弹提示，可以点菜单里的「⚠︎ 开启辅助功能权限…」直接跳过去。

**开机自动打开**：第一次运行时会自动设好。你会看到一条系统通知，提示添加了登录项。不想要的话，在菜单里取消勾选「开机时自动打开」，或者去「系统设置 → 通用 → 登录项」里关掉。

## 使用方法

两个快捷键：**⌃⌥D** 和 **⌃⌥E**（Control + Option + D / E），默认分别翻成德语和英语，可以在菜单里换成别的语言，见下面第 3 节。按下后，菜单栏的「译」会变成「译…」，表示正在处理。

### 1. 翻译输入框里的文字

1. 在任何 app 的输入框里打中文，或者用语音输入。
2. 光标留在输入框里，按 ⌃⌥D 或 ⌃⌥E。
3. 几秒后，输入框里的中文被替换成译文，检查一下就可以发送。

小技巧：
- **只翻一部分**：先选中那部分再按，没选中的内容不动。
- **不满意**：按 ⌘Z 撤回，原来的中文就回来了。
- **等结果时切到了别的 app**：译文不会贴错地方，会留在剪贴板里，需要时 ⌘V。
- **原文已经是目标语言**：只做轻微润色，可以用来"让这句更地道"。
- **原文是别的语言**：直接翻。比如打一句法语按 ⌃⌥E，就变成英语；打一句西班牙语按 ⌃⌥D，就变成德语。

### 2. 起草回复

1. 在聊天窗口里**选中对方发来的消息**，自己的输入框保持空着。
2. 按 ⌃⌥D 或 ⌃⌥E，选择用哪种语言回复。
3. 弹窗会显示三样东西：
   - 对方说了什么（中文翻译，俚语和缩写附解释）
   - 建议的回复
   - 回复的中文意思
4. 回复**已经复制好了**，点一下输入框，⌘V 粘贴。

回复不合适的话，对同一条消息再按一次快捷键，会换一条明显不同的回复。

> 如果对方问的事需要你本人做决定（时间、钱、答应什么），建议回复会保持友好但不替你拍板，具体细节你自己补上。

### 3. 换目标语言

点菜单栏「译」→「⌃⌥D 翻成：德语」或「⌃⌥E 翻成：英语」，在子菜单里选另一种语言，马上生效，不用重启。比如：
- 跟法国同事聊天多，就把 ⌃⌥E 换成法语。
- 跟台湾、香港的朋友聊天，把一个快捷键换成繁体中文，打简体，一按就变繁体。
- 两个快捷键也可以设成同一种语言。

菜单最上面一行会显示两个快捷键现在各对应哪种语言。

### 4. 选语气和口味

快捷键当前用到的语言，会在菜单里各有一项「X语气」，比如「德语语气」「法语语气」。每种语言各自记住自己的语气，比如德语用「朋友聊天 · Jugend」跟朋友瞎聊，英语用「正式商务」给客户发邮件。

| 语气 | 适合 |
|---|---|
| 自然（跟随原文语气） | 大多数场景。原文正式就正式，原文随意就随意 |
| 正式商务 | 给客户、合作方、Behörde（政府部门）、房东发消息，一律用敬称（德语 Sie、法语 vous、日语敬语） |
| 简单易懂 | 对方不是母语者，用短句和常用词 |
| 朋友聊天 | 跟朋友、同学、队友聊天。会按母语者的说法重新表达，而不是逐句翻译 |

德语和英语的「朋友聊天」还能选口味，在各自语气菜单的「朋友聊天的口味」里；其他语言的朋友聊天用通用的当地口语，没有口味可选：

| 德语 | 效果 |
|---|---|
| 日常口语 | 全德国二三十岁的人发消息的样子：*hab, grad, Bock haben, passt, läuft* |
| 带点南德/弗兰肯味 | 普通口语里加一两处地方味：*daheim, a weng, fei, passt scho, gell* |
| 很潮的 Jugendsprache | 二十岁左右的人：*Digga, safe, lost, cringe, gönn dir* 😭 |

| 英语 | 效果 |
|---|---|
| 美式 | *gonna, lowkey, ngl, sounds good*，多用小写 |
| 英式 | *mate, cheers, knackered, reckon*，英式拼写 |
| 国际通用 | 简单随意的英语，母语是葡萄牙语、韩语的队友也能秒懂 |

### 5. 句子本（可选）

想顺便学外语，可以打开句子本：菜单「译」→「句子本」→ 勾选「记录我翻译的句子」。

- 只记从**中文**翻过去的输入框翻译。下面这些都不记：
  - 起草的回复
  - 对已经翻好的文本再按一次
  - 翻成中文（比如简体转繁体）
- 每记一句，就更新 iCloud 云盘里那种语言的 PDF，每种语言一份，比如 `iCloud 云盘 / 译句子本 / 译句子本-德语.pdf`、`译句子本-法语.pdf`。
- 手机上打开「文件」App → iCloud 云盘 → 译句子本，就能看。
- PDF 排版：
  - A4 纸，最新的日期排在前面。
  - 中文小字在上，译文大字在下，一句话不会被拆到两页。
  - 同一句翻过几次，只留最新的版本。
- 打印出来，遮住外语，看着中文先自己说一遍，这就是复习。
- 菜单里能直接打开 PDF、在 Finder 中显示文件夹，或者清空句子本。

## 隐私

- **要翻译的文字**直接从你的 Mac 发到 Anthropic 的 Claude API，没有经过任何中间服务器。Anthropic 如何处理 API 数据，见他们的[隐私政策](https://www.anthropic.com/legal/privacy)。
- **API Key** 存在 macOS 钥匙串里，服务名是 `com.panteng.onekeytranslate`。
- **日志** `~/Library/Logs/OneKeyTranslate.log` 每次按快捷键记一行：哪个 app、焦点是什么类型的控件、选了翻译还是回复。它**从不记录文字内容**，只用来排查"某个 app 里判断错了"这类问题。
- **句子本**只有打开开关才记录：
  - 原始记录在 `~/Library/Application Support/OneKeyTranslate/sentence-book.jsonl`。
  - PDF 在你自己的 iCloud 云盘里。
  - 「清空句子本…」会把这两样都删掉。
- 剪贴板：读取和粘贴时会临时借用剪贴板，用完会恢复你原来复制的内容。

## 常见问题

**按快捷键没反应，菜单里提示快捷键被占用**
- 说明另一个 app 已经占用了 ⌃⌥D 或 ⌃⌥E。
- 目前快捷键是固定的，可以关掉冲突的那个 app 的快捷键。
- 或者改源码：`Sources/OneKeyTranslate/main.swift` 里的 `kVK_ANSI_D` / `kVK_ANSI_E`，改完重新构建。

**提示没有辅助功能权限，但我明明开了**
- 常见于更新或重新构建之后：系统里还记着旧版本的授权。
- 解决：在「系统设置 → 隐私与安全性 → 辅助功能」里选中 OneKeyTranslate，点「−」删掉，再点「+」重新添加 app，打开开关。

**菜单栏里找不到「译」**
- 带刘海的 MacBook 上，菜单栏图标太多时，新图标会被挤到刘海后面。
- 可以按住 ⌘ 把图标拖到靠右的位置，或者在终端里固定它的位置，然后重启 app：

```bash
defaults write com.panteng.onekeytranslate "NSStatusItem Preferred Position Item-0" -float 300
```

**某个 app 里读不到文字，或者贴不进去**
- 密码框、部分终端、远程桌面之类的输入框，不允许读写，或者不响应模拟按键。
- 可以先在别处翻好，再复制过去。
- 如果是常用的聊天 app 判断错了模式（该翻译却起草了回复，或者反过来），日志里那一行能看出原因，欢迎提 Issue 附上那一行。

**报错 401 / 429**
- 401：API Key 无效或已删除，重新创建一个，在菜单里更换。
- 429：请求太频繁，或者账户余额用完了，去控制台的 Billing 看看。

**大概要花多少钱？**
- 取决于你用多少、用哪个模型。每次只发一两句话加一段说明，单次花费很低。
- 日常聊天用 Haiku 更省钱。
- 价格见 [claude.com/pricing](https://claude.com/pricing)。在控制台设置每月上限最稳妥。

**支持哪些语言？**
- **译文**有 12 种：英语、德语、法语、西班牙语、意大利语、葡萄牙语（巴西）、荷兰语、俄语、日语、韩语、简体中文、繁体中文。两个快捷键各选一种。
- **原文**可以是任何语言。发布前实测过这些：
  - 中文翻成德语、法语、西班牙语、日语、韩语、葡萄牙语、繁体中文
  - 法语、日语翻成英语，西班牙语翻成德语
  - 选中韩语、英语消息，起草回复
- 想同时用三种以上语言：目前只有两个快捷键，用到第三种时在菜单里切换一下。
- 想加一种不在列表里的语言：在 `Translator.swift` 的 `TargetLanguage` 里加一项（代码、英文名、中文名，有敬称的话写上敬称），欢迎 PR。

**怎么卸载？**
- 先在菜单里取消「开机时自动打开」，然后退出。
- 把 `OneKeyTranslate.app` 拖进废纸篓。
- 想清干净的话，再删掉：
  - `~/Library/Application Support/OneKeyTranslate`
  - `~/Library/Logs/OneKeyTranslate.log`
  - `~/Library/Preferences/com.panteng.onekeytranslate.plist`（设置）
  - 钥匙串里名为 `com.panteng.onekeytranslate` 的条目

## 给开发者

项目是一个纯 Swift Package，没有第三方依赖：

| 文件 | 作用 |
|---|---|
| `main.swift` | 菜单栏、菜单、快捷键流程、命令行测试入口 |
| `TextBridge.swift` | 用辅助功能 API 判断焦点、读取文字，用 ⌘C/⌘V 读写，并且不弄丢剪贴板 |
| `Translator.swift` | 语气、口味、提示词，以及对 Claude Messages API 的调用 |
| `ReplyPanel.swift` | 起草回复的浮动弹窗 |
| `SentenceBook.swift` / `SentenceBookPDF.swift` | 句子本的记录和 PDF 排版 |
| `HotKey.swift` | 全局快捷键（Carbon） |
| `Keychain.swift` | API Key 存取 |
| `LoginItem.swift` | 开机自动打开（SMAppService） |
| `make-icon.swift` | 画 app 图标，生成 `Resources/AppIcon.icns` |
| `docs/make-demo.swift` | 画 README 里的演示动画 `docs/demo.gif` |

不动界面就能测试的命令行参数（用钥匙串里已保存的 Key）：

```bash
APP=~/Applications/OneKeyTranslate.app/Contents/MacOS/OneKeyTranslate
$APP --translate de chat youth 下班后要不要去喝一杯？        # 翻译一句，耗时打印在 stderr
$APP --translate fr natural 明天的会我可能晚到十分钟           # 任何一种目标语言
$APP --reply de chat franconian "Hast du heute Abend Zeit?"   # 起草回复
$APP --menu-dump -shortcutELanguage ja                        # 把菜单打印成文字；后面的设置只在这次生效，不保存
$APP --panel-demo /tmp/panel.png                              # 把回复弹窗渲染成图片
$APP --book-selftest /tmp/book-test                           # 用示例数据生成句子本 PDF，不碰真实数据
$APP --login-item                                             # 查看开机自动打开的状态
```

- 语言代码：`en de fr es it pt nl ru ja ko zh-Hans zh-Hant`
- 语气：`natural | formal | simple | chat`
- 口味：`everyday | franconian | youth | american | british | international`

## English summary

**OneKeyTranslate (一键译)** is a macOS menu bar app for Chinese speakers who chat in other languages.

- **Translate in place**: type or dictate Chinese in any text field, press ⌃⌥D (German by default) or ⌃⌥E (English by default), and the text is replaced by what a native speaker would actually send. Text in any other language works as well.
- **12 target languages**: English, German, French, Spanish, Italian, Portuguese (Brazil), Dutch, Russian, Japanese, Korean, and Simplified and Traditional Chinese. Each shortcut gets its own language in the menu.
- **Chat tone**: re-says the message the way locals text, with slang, particles and emoji, instead of translating word for word.
- **Reply drafting**: select a message someone sent you and press the same shortcut. You get a Chinese explanation of the message and a suggested reply, already copied.
- **Sentence book** (optional): collects your sentences as a printable PDF in iCloud Drive.

It uses the Claude API with your own API key, which is stored in the macOS Keychain. The source is plain Swift with no dependencies. MIT licensed.

## License

[MIT](LICENSE) © 2026 Hotpot Studio
