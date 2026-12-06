<p align="center">
  <img src="docs/icon.png" width="128" alt="一键译图标">
</p>

<h1 align="center">一键译 · OneKeyTranslate</h1>

<p align="center">
  在任何输入框里打字或语音输入，按一下快捷键，<br>
  就变成另一种语言里<b>真人会发出去的那句话</b>。<br>
  任何语言都能互译。商务、日常、朋友闲聊，各有各的语气，地道自然。
</p>

<p align="center">
  macOS 菜单栏小工具 · 支持 Claude、OpenAI 和任何兼容接口的模型 · 默认 ⌃⌥D 德语 / ⌃⌥E 英语
</p>

<p align="center">
  <a href="https://github.com/PantengZhao/OneKeyTranslate/releases/latest">下载最新版</a> ·
  <a href="#安装">安装</a> ·
  <a href="#方式二让-ai-agent-一键部署">让 AI 一键部署</a> ·
  <a href="#选哪个模型花多少钱">选模型</a> ·
  <a href="#使用方法">使用方法</a> ·
  <a href="#常见问题">常见问题</a>
</p>

<p align="center">
  <img src="docs/demo.gif" width="900" alt="演示：在输入框打中文按 ⌃⌥D 变成德语；选中对方消息起草回复；在菜单里把快捷键换成法语，同一句话换成法语、日语、西班牙语、韩语">
</p>
<p align="center"><sub>演示动画，画面是示意图；里面的译文、回复和中文解释都是一键译的真实输出，原样照抄。</sub></p>

---

## 为什么好用

- **任何语言互译**：原文用什么语言写都行。目标语言内置 12 种，列表里没有的，在菜单「其他语言…」里填个名字就能用，比如泰语、越南语、印尼语、阿拉伯语、粤语。
- **像真人说话**：不是逐字翻译。它先弄懂你想表达的意思和语气，再用母语者的说法重新说一遍，对方看不出是翻译的。
- **多种场景、多种语气**：正式商务、自然、简单易懂、朋友聊天四种语气，每种语言各自记住；德语和英语的朋友聊天还能选地区和年龄的口味。
- **会用流行说法**：朋友聊天时，会用当地人现在真的在用的口语、俚语、缩写和表情。比如德语的 *Digga, safe*，英语的 *ngl, lowkey*，泰语用 *555* 表示笑。
- **母语者认可**：译文给多位不同语种的母语者看过，都认可读起来像本地人写的。德国朋友提过的细节也已经改进，比如 *ne, ner* 不带撇号。
- **花费低**：只需要一个 API Key，按用量付费，没有订阅。每次只发一两句话，单次花费很低。
- **在哪都能用**：只要输入框支持普通的复制粘贴就行，微信、WhatsApp、Discord、邮件、网页、后台系统都可以，不用切窗口。

## 真实效果

下面都是一键译用 Claude Opus 5.5 的真实输出，原样照抄：

| 你打的字 | 设置 | 一键译给出的 |
|---|---|---|
| 周末一起去湖边烧烤吧，我带啤酒 | 德语 · 朋友聊天 · Jugend | Digga lass am Wochenende zusammen an den See grillen, ich bring Bier mit 🍻 |
| 累死了，今天加班到十点，先睡了 | 西班牙语 · 朋友聊天 | estoy reventado, hoy me tocó currar hasta las 10, me voy a dormir ya |
| 今天累死了，先睡了，明天再聊 | 日语 · 朋友聊天 | 今日まじで疲れた〜先寝るね、また明日話そ |
| 哈哈哈笑死我了，明天见啊 | 泰语（自填）· 朋友聊天 | 555555 ขำจัด พรุ่งนี้เจอกันนะแก |
| 亲，这款包包现在有货，今天下单明天就能发货，还送一个小礼品哦 | 法语 · 正式商务 | Bonjour, ce sac est actuellement disponible en stock. Pour toute commande passée aujourd'hui, l'expédition aura lieu dès demain, et un petit cadeau vous sera offert. |
| 您好，您的订单已经发货，预计3-5个工作日送达，如有任何问题请随时联系我们。 | 越南语（自填）· 正式商务 | Xin chào Quý khách, đơn hàng của Quý khách đã được gửi đi và dự kiến sẽ được giao trong vòng 3-5 ngày làm việc. Nếu có bất kỳ thắc mắc nào, xin Quý khách vui lòng liên hệ với chúng tôi bất cứ lúc nào. |

**起草回复**：选中一位印尼买家发来的 *Kak, barangnya kapan dikirim? Saya butuh sebelum hari Jumat ya*，回复语言设成印尼语，弹窗里显示：

> **对方说**：亲（Kak：对年长或陌生人的礼貌称呼，类似“哥/姐”，网购中常用），东西什么时候发货？我周五之前要用哦。<br>
> **回复**：Baik kak, saya cek dulu ya jadwal pengirimannya, nanti saya kabari secepatnya 🙏<br>
> **意思**：好的，我先查一下发货安排，之后尽快通知您 🙏

对方要你拍板的事（这里是周五前能不能到），它不会替你随口答应。

## 适合谁

| 场景 | 怎么用 |
|---|---|
| **跨境电商** | 回复买家咨询、售后、催评，写商品描述，和海外供应商、达人沟通。用「正式商务」语气，自动用敬称；看不懂的买家消息，先用中文解释，再起草回复。小语种市场（东南亚、中东、拉美）在「其他语言…」里填上就能用 |
| **外贸和商务** | 邮件、报价、跟进客户，专业又不生硬 |
| **在海外生活、工作** | 用微信、WhatsApp 跟本地朋友、同事、房东聊天，说得像本地人 |
| **国际团队** | 跟海外队友、剪辑师、客户沟通。英语可以选「国际通用」口味，母语不是英语的人也秒懂 |
| **学外语** | 打开「句子本」，自动把“我想说的中文 → 地道外语”整理成 PDF |

## 它解决什么问题

| 以前的痛点 | 一键译怎么解决 |
|---|---|
| **来回复制太打断**：复制中文 → 打开翻译网站 → 粘贴 → 再复制回聊天框，一句话折腾半分钟 | 光标停在输入框里按 **⌃⌥D**，几秒后原文被原地替换成译文，直接发送。不用切窗口，⌘Z 能撤回 |
| **翻出来是"课本腔"**：机器翻译句子正确但很书面，发给朋友像公文，对方一眼就知道是翻译的 | 「朋友聊天」语气按母语者的说法重新表达：口语、语气词、俚语、表情都换成当地人的习惯，比如"累死了"在德语里会说成 *bin total durch* |
| **看不懂对方，也不知道怎么回**：对方发来 *Digga safe* 之类的俚语，查完意思还得自己憋回复 | 选中对方的消息按快捷键，弹窗里先用中文解释意思（俚语附注释），再给一条建议回复，并且已经复制好，⌘V 就能发 |
| **语音输入错字多**：用中文语音输入，识别出来有错字、"嗯""那个"之类的口水话 | 翻译时顺手修正明显的识别错误、去掉口水话，不增减意思 |
| **翻完就忘，外语没长进**：天天在翻，但自己想说的那些话始终不会说 | 可选的「句子本」自动记下"我想说的中文 → 地道外语"，生成 PDF 放进 iCloud 云盘，手机上能翻，也能打印出来遮住外语练习 |

## 截图

**起草回复**：选中对方的消息，按快捷键后弹出：

<img src="docs/reply-panel.png" width="560" alt="起草回复弹窗：对方说的中文意思、建议回复和回复的中文意思">

**句子本 PDF**：中文在上、外语在下，遮住外语自己先说一遍：

<img src="docs/sentence-book.png" width="560" alt="句子本 PDF 示例">

## 功能一览

- **原地翻译**：只选中一部分时，就只翻那一部分。
- **目标语言**：两个快捷键各自选一种，默认 ⌃⌥D 德语、⌃⌥E 英语，在菜单里随时换。
  - 内置：英语、德语、法语、西班牙语、意大利语、葡萄牙语（巴西）、荷兰语、俄语、日语、韩语、简体中文、繁体中文
  - 其他任何语言：菜单里「其他语言…」，填语言名，中文、英文都行。最近填过的会留在菜单里
- **原文用什么语言都行**：打法语、日语、英语进去也能翻；把快捷键设成繁体中文，还能把简体一键转成繁体。
- **起草回复**：选中别人发来的消息（输入框留空），给出中文意思和建议回复。对同一条消息再按一次，会换一条不同的回复。
- **四种语气**，每种语言各自记住自己的设置：
  - 自然（跟随原文语气）
  - 正式商务
  - 简单易懂（短句、常用词）
  - 朋友聊天（地道口语、俚语）
- **朋友聊天的口味**（德语和英语专门调过）：
  - 德语：日常口语、带点南德/弗兰肯味、很潮的 Jugendsprache
  - 英语：美式、英式、国际通用（非母语者也秒懂）
  - 其他语言：按当地年轻人发消息的习惯来写，朋友之间该用"你"就用"你"（法语 tu、西班牙语 tú、日语不用敬语、韩语用半语）
- **自动分清您和你**：原文用了"您"或者语气明显正式，就用对方语言里的敬称，比如德语 Sie、法语 vous、日语敬语、越南语 Quý khách；「正式商务」语气一律用敬称。
- **模型随便选**：Claude、OpenAI，或者任何提供 OpenAI 兼容接口的服务（Gemini、DeepSeek、OpenRouter、本机 Ollama 等）。
- **句子本**（默认关）：记录从中文翻过去的句子，每种语言一份 PDF，自动更新到 iCloud 云盘。
- **常驻菜单栏**：没有窗口，也不占 Dock，开机自动打开（菜单里可以关）。

## 选哪个模型、花多少钱

一键译不收费，也没有账号体系。你用自己的 API Key，直接向模型服务商按用量付费。

| 模型 | 推荐 | 说明 |
|---|---|---|
| **Claude Opus 5.5** | ⭐ 推荐（默认） | 作者实测，效果非常好 |
| **GPT-6.2 Astra** | ⭐ 推荐 | OpenAI 最强的一档 |
| **GPT-6.2 Sol** | ⭐ 推荐 | 比 Astra 便宜，日常沟通够用 |
| Claude Haiku 5.5 | 不推荐 | 便宜，但朋友聊天不够地道 |
| 其他模型 | 看档次 | 选和上面同一档的旗舰模型就好；小模型、本地小模型翻出来不够自然 |

标「推荐」的是作者实测过的。

关于费用：
- 每次只发你要翻的一两句话，加一段固定的说明，单次花费很低。
- 具体价格以官方页面为准：
  - [Claude API 价格](https://claude.com/pricing)
  - OpenAI：[GPT-6.2 Astra](https://developers.openai.com/api/docs/models/gpt-6.2-astra)、[GPT-6.2 Sol](https://developers.openai.com/api/docs/models/gpt-6.2-sol)
- 建议在服务商的控制台给 Key 设一个每月花费上限，心里有底。

## 安装

**系统要求**
- macOS 13 Ventura 或更新。开发和测试都在 macOS 27 上进行，更早的系统没有逐一测过。
- Apple 芯片或 Intel 都可以，安装包是通用版。
- 一个 API Key（Claude、OpenAI 或其他服务的），见下文。

### 方式一：一行命令（推荐）

打开「终端」，粘贴这一行，回车：

```bash
curl -fsSL https://raw.githubusercontent.com/PantengZhao/OneKeyTranslate/main/install.sh | bash
```

它会：
- 下载最新版，核对 SHA-256 和签名；
- 装进「应用程序」文件夹，已经装过的话原地更新；
- 自动打开。

用这种方式安装，不会被 macOS 的“无法验证开发者”拦住。脚本内容就在仓库里：[install.sh](install.sh)。

### 方式二：让 AI agent 一键部署

用 Claude Code、Codex、Cursor 这类 AI 编程助手的话，把下面这段话发给它：

```text
帮我安装 macOS 应用「一键译」：https://github.com/PantengZhao/OneKeyTranslate
按仓库里 AGENTS.md 的步骤来，装好后告诉我还有哪几步要我自己点。
```

[AGENTS.md](AGENTS.md) 里写清楚了 agent 该怎么装、怎么检查是否装好，以及哪些事必须留给你本人：
- API Key 由你自己粘贴进 app，不经过 agent；
- 辅助功能权限由你自己打开。

### 方式三：下载安装包

1. 打开 [Releases](https://github.com/PantengZhao/OneKeyTranslate/releases/latest)，下载 `OneKeyTranslate-x.y.z.zip`。
2. 双击解压，把 `OneKeyTranslate.app` 拖进「应用程序」文件夹。
3. **第一次打开要手动放行。** 这个 app 没有付费做 Apple 公证，所以浏览器下载的版本，macOS 第一次会拦住它，提示无法验证开发者。放行的办法，二选一：
   - **图形界面**：
     1. 先双击打开一次，在弹出的提示里点「完成」。
     2. 打开「系统设置 → 隐私与安全性」，往下翻到「安全性」那一栏，会看到 OneKeyTranslate 被阻止的提示。
     3. 点「仍要打开」，输入开机密码。
   - **终端**：一行命令去掉下载标记，之后就能正常双击打开：
     ```bash
     xattr -dr com.apple.quarantine /Applications/OneKeyTranslate.app
     ```
4. 打开后，屏幕右上角的菜单栏会出现一个「译」字，说明它已经在后台运行了。

### 方式四：从源码构建

不放心下载的二进制文件，可以自己编译。代码就在这个仓库里，没有任何第三方依赖。需要 Xcode 命令行工具（不用装完整的 Xcode）：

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

### 第一步：选模型，拿 API Key

**Claude**（默认）
1. 打开 [platform.claude.com](https://platform.claude.com)，注册或登录 Claude 开发者平台。
2. 在控制台的 Billing（账单）页面充值。API 按用量计费，**和 Claude.ai 的 Pro/Max 网页订阅是分开的**，订阅了 Claude.ai 也要单独给 API 充值。
3. 打开 [API Keys](https://platform.claude.com/settings/keys)，点 **Create Key**，起个名字，比如 `一键译`。
4. 复制生成的 Key（以 `sk-ant-` 开头）。**它只显示这一次**，关掉页面前先复制好。

**OpenAI**
1. 打开 [platform.openai.com](https://platform.openai.com)，登录后在 Billing 里充值。API 同样**和 ChatGPT 的订阅是分开的**。
2. 打开 [API keys](https://platform.openai.com/api-keys)，创建一个 Key 并复制。
3. 在一键译菜单「模型」里选 GPT-6.2 Astra 或 GPT-6.2 Sol。

**其他模型**

任何提供 OpenAI 兼容接口（Chat Completions）的服务都能用。在菜单「模型」→「设置其他模型（接口地址、模型名、Key）…」里填三项：

| 服务 | 接口地址 | 说明 |
|---|---|---|
| Google Gemini | `https://generativelanguage.googleapis.com/v1beta/openai/` | Key 在 Google AI Studio 创建 |
| DeepSeek | `https://api.deepseek.com` | |
| OpenRouter | `https://openrouter.ai/api/v1` | 一个 Key 能用很多家的模型 |
| 本机 Ollama | `http://localhost:11434/v1` | 不用 Key，留空 |

模型名以各家文档为准。建议选旗舰档的模型。

### 第二步：在 app 里填入 Key

点菜单栏的「译」→「设置 … API Key…」→ 粘贴 → 保存。
- Key 只保存在本机的 **macOS 钥匙串**里，每家服务各存一份，不会写进任何文件，也不会上传到别处。
- 还没设置 Key 就按快捷键，或者在「模型」里切到一个还没填 Key 的模型，会自动弹出输入框。
- 想换 Key，同一个菜单里点「更换 … API Key…」。

### 第三步：打开辅助功能权限

一键译要读取当前输入框里的文字，再把译文贴回去，这需要 macOS 的「辅助功能」权限。

1. 第一次启动时，系统会弹出提示，点「打开系统设置」。
2. 在「系统设置 → 隐私与安全性 → 辅助功能」里，打开 **OneKeyTranslate** 的开关。
3. 回到菜单栏点「译」，看到「辅助功能权限：已开启」就好了。

如果没弹提示，可以点菜单里的「⚠︎ 开启辅助功能权限…」直接跳过去。

**开机自动打开**：第一次运行时会自动设好。你会看到一条系统通知，提示添加了登录项。不想要的话，有两种办法：
- 在菜单里取消勾选「开机时自动打开」；
- 或者去「系统设置 → 通用 → 登录项」里关掉。

## 使用方法

两个快捷键：**⌃⌥D** 和 **⌃⌥E**（Control + Option + D / E），默认分别翻成德语和英语，可以在菜单里换成别的语言，见下面第 3 节。按下后，菜单栏的「译」会变成「译…」，表示正在处理。

### 1. 翻译输入框里的文字

1. 在任何 app 的输入框里打字，或者用语音输入。
2. 光标留在输入框里，按 ⌃⌥D 或 ⌃⌥E。
3. 几秒后，输入框里的原文被替换成译文，检查一下就可以发送。

小技巧：
- **只翻一部分**：先选中那部分再按，没选中的内容不动。
- **不满意**：按 ⌘Z 撤回，原文就回来了。
- **等结果时切到了别的 app**：译文不会贴错地方，会留在剪贴板里，需要时 ⌘V。
- **原文已经是目标语言**：只做轻微润色，可以用来"让这句更地道"。
- **原文是别的语言**：直接翻。比如打一句法语按 ⌃⌥E，就变成英语。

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

点菜单栏「译」→「⌃⌥D 翻成：德语」或「⌃⌥E 翻成：英语」，在子菜单里选另一种语言，马上生效，不用重启。

- **列表里没有的语言**：点子菜单最下面的「其他语言…」，填语言名，比如 `泰语`、`Vietnamese`、`阿拉伯语`、`粤语`。最近填过的语言会留在子菜单里，下次直接点。
- 跟法国同事聊天多，就把 ⌃⌥E 换成法语。
- 做东南亚市场，就把一个快捷键换成泰语或印尼语。
- 跟台湾、香港的朋友聊天，把一个快捷键换成繁体中文，打简体，一按就变繁体。
- 两个快捷键也可以设成同一种语言。

菜单最上面一行会显示两个快捷键现在各对应哪种语言。

### 4. 选语气和口味

快捷键当前用到的语言，会在菜单里各有一项「X语气」，比如「德语语气」「泰语语气」。每种语言各自记住自己的语气，比如德语用「朋友聊天 · Jugend」跟朋友瞎聊，英语用「正式商务」给客户发邮件。

| 语气 | 适合 |
|---|---|
| 自然（跟随原文语气） | 大多数场景。原文正式就正式，原文随意就随意 |
| 正式商务 | 给客户、买家、合作方、政府部门、房东发消息，一律用敬称（德语 Sie、法语 vous、日语敬语） |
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

### 5. 换模型

菜单「模型」里随时切换，马上生效。切到还没填 Key 的模型时，会自动让你填。

### 6. 句子本（可选）

想顺便学外语，可以打开句子本：菜单「译」→「句子本」→ 勾选「记录我翻译的句子」。

- 只记从**中文**翻过去的输入框翻译。下面这些都不记：
  - 起草的回复
  - 对已经翻好的文本再按一次
  - 翻成中文（比如简体转繁体）
- 每记一句，就更新 iCloud 云盘里那种语言的 PDF，每种语言一份，比如 `iCloud 云盘 / 译句子本 / 译句子本-德语.pdf`、`译句子本-泰语.pdf`。
- 手机上打开「文件」App → iCloud 云盘 → 译句子本，就能看。
- PDF 排版：
  - A4 纸，最新的日期排在前面。
  - 中文小字在上，译文大字在下，一句话不会被拆到两页。
  - 同一句翻过几次，只留最新的版本。
- 打印出来，遮住外语，看着中文先自己说一遍，这就是复习。
- 菜单里能直接打开 PDF、在 Finder 中显示文件夹，或者清空句子本。

## 隐私

- **要翻译的文字**直接从你的 Mac 发到你选的模型服务商（Anthropic、OpenAI，或你在「其他模型」里填的地址），没有经过任何中间服务器。服务商如何处理 API 数据，见各家的隐私政策，比如 [Anthropic](https://www.anthropic.com/legal/privacy)。用本机 Ollama 的话，文字不出你的电脑。
- **API Key** 存在 macOS 钥匙串里，服务名是 `com.panteng.onekeytranslate`，每家服务一条。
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

**报错 401 / 404 / 429**
- 401：API Key 无效或已删除，重新创建一个，在菜单里更换。
- 404：用「其他模型」时，接口地址或模型名填错了，对照服务商文档改一下。
- 429：请求太频繁，或者账户余额用完了，去服务商控制台的 Billing 看看。

**支持哪些语言？**
- **原文**：任何语言。
- **译文**：内置 12 种，其他任何语言在「其他语言…」里填名字。
- 内置的 12 种都调过敬称和朋友聊天的说法；自己填的语言，会按“这门语言有没有敬称”自动处理。
- 发布前实测过：
  - 中文翻成德语、法语、西班牙语、日语、韩语、葡萄牙语、繁体中文、泰语、越南语、阿拉伯语
  - 法语、日语翻成英语，西班牙语翻成德语
  - 选中韩语、英语、德语、印尼语、越南语消息，起草回复
- 想同时用三种以上语言：目前只有两个快捷键，用到第三种时在菜单里切换一下。

**能用 Claude 和 OpenAI 以外的模型吗？**
- 能，见上面的「其他模型」：任何提供 OpenAI 兼容接口的服务都可以，包括本机 Ollama。
- 效果取决于模型本身，建议选旗舰档。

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
| `Translator.swift` | 目标语言、语气、口味、提示词，以及对 Claude Messages API 和 Chat Completions 接口的调用 |
| `Endpoint.swift` | 可选的模型、服务商，以及「其他模型」的接口地址 |
| `ReplyPanel.swift` | 起草回复的浮动弹窗 |
| `SentenceBook.swift` / `SentenceBookPDF.swift` | 句子本的记录和 PDF 排版 |
| `HotKey.swift` | 全局快捷键（Carbon） |
| `Keychain.swift` | 各家 API Key 的存取 |
| `LoginItem.swift` | 开机自动打开（SMAppService） |
| `make-icon.swift` | 画 app 图标，生成 `Resources/AppIcon.icns` |
| `docs/make-demo.swift` | 画 README 里的演示动画 `docs/demo.gif` |
| `install.sh` | 一行命令安装或更新最新版 |
| `AGENTS.md` | 给 AI agent 的安装和开发说明（`CLAUDE.md` 引用它） |

不动界面就能测试的命令行参数，默认用菜单里选的模型和钥匙串里已保存的 Key：

```bash
APP=/Applications/OneKeyTranslate.app/Contents/MacOS/OneKeyTranslate
$APP --translate de chat youth 下班后要不要去喝一杯？        # 翻译一句；stderr 打印用的模型和耗时
$APP --translate other:泰语 chat 哈哈哈笑死我了             # 任何语言：other:<语言名>
$APP --reply de chat franconian "Hast du heute Abend Zeit?"   # 起草回复
$APP -model gpt-6.2-sol --translate fr natural 明天见         # 设置写在命令前面：只在这次生效，不保存
$APP --menu-dump -shortcutELanguage ja                        # 把菜单打印成文字
$APP --panel-demo /tmp/panel.png                              # 把回复弹窗渲染成图片
$APP --book-selftest /tmp/book-test                           # 用示例数据生成句子本 PDF，不碰真实数据
$APP --login-item                                             # 查看开机自动打开的状态
```

- 语言代码：`en de fr es it pt nl ru ja ko zh-Hans zh-Hant`，或 `other:<语言名>`
- 语气：`natural | formal | simple | chat`
- 口味：`everyday | franconian | youth | american | british | international`
- 模型：`claude-opus-5-5 | claude-haiku-5-5 | gpt-6.2-astra | gpt-6.2-sol | custom`。`custom` 要配合 `-customBaseURL <地址> -customModel <模型名>`
- 环境变量 `ONEKEYTRANSLATE_API_KEY`：设了就用它，不读钥匙串，方便不保存 Key 就先试一下

## English summary

**OneKeyTranslate (一键译)** is a macOS menu bar app that turns what you type into what a native speaker would actually send, in any language.

- **Translate in place**: type or dictate in any text field, press ⌃⌥D (German by default) or ⌃⌥E (English by default), and the text is replaced by the translation. The source can be in any language.
- **Any target language**: twelve are built in (English, German, French, Spanish, Italian, Brazilian Portuguese, Dutch, Russian, Japanese, Korean, Simplified and Traditional Chinese), and any other can be typed in under 其他语言… (Thai, Vietnamese, Indonesian, Arabic…).
- **Sounds like a person**: business, natural, simple and chat tones. The chat tone re-says the message the way locals text, with current slang, particles and emoji, instead of translating word for word.
- **Reply drafting**: select a message someone sent you and press the same shortcut. You get a Chinese explanation of the message and a suggested reply, already copied. Useful for cross-border e-commerce customer service.
- **Any model**: Claude (Opus 5.5 recommended), OpenAI (GPT-6.2 Astra and Sol recommended), or any service with an OpenAI-compatible endpoint, including a local Ollama. You pay the provider per use with your own API key, which stays in the macOS Keychain.
- **Sentence book** (optional): collects your sentences as a printable PDF in iCloud Drive.

Install with `curl -fsSL https://raw.githubusercontent.com/PantengZhao/OneKeyTranslate/main/install.sh | bash`, or ask a coding agent to follow [AGENTS.md](AGENTS.md). Plain Swift, no dependencies, MIT licensed.

## License

[MIT](LICENSE) © 2026 Hotpot Studio
