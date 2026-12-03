# 学习卡片 (Study Cards) - Flutter Android App

一款基于 Flutter 开发的学习卡片 Android 应用，支持 JSON 导入、HTML 富文本渲染、左侧分类快速定位、重点置顶窗口与记住归档机制，内置 GitHub Actions 一键云端编译 APK。

## 核心功能

1. **JSON 卡片导入与导出**
   - 支持通过系统文件选择器直接导入本地 `.json` 文件，也支持直接粘贴 JSON 文本导入或手动新建/编辑卡片。
   - 支持数组格式（`[{...}]`）、包装对象（`{"category": "...", "cards": [...]}`）以及单卡对象，并兼容中英文字段名（`title`/`标题`、`content`/`html`/`内容`、`category`/`分类`、`isImportant`/`重点`、`isMastered`/`归档`）。
2. **HTML 复杂排版渲染**
   - 基于 `flutter_widget_from_html_core`，支持标题、列表、表格（`<table>`）、代码块（`<pre><code>`）、引用（`<blockquote>`）、高亮（`<mark>`）等 HTML 渲染，样式统一适配默认皮肤配色。
3. **分类管理与左侧菜单快速定位**
   - 左侧抽屉菜单支持一键切换各分类，支持新建分类、长按重命名或删除分类，也支持单张卡片快速更换分类。
4. **重点机制与记住归档机制**
   - **重点窗口（左侧菜单最顶层）**：标星后的卡片集中展示在最顶层的「重点窗口」，并在各自所属分类列表中自动置顶。
   - **记住了 / 归档（左侧菜单最底部）**：点击「记住了」后卡片自动归档到最底部的「已记住 / 归档」区域（支持撤销），随时可点击「重新学习」恢复。
5. **单一默认皮肤**
   - 应用只使用一套「极简白瓷」配色，不提供运行时主题切换，卡片配色、代码块、引用、表格样式保持统一。

首次启动时列表为空，点击右下角「导入 / 新建」导入 JSON 或手动创建第一张卡片。

## App 图标

图标为极简描边方案：纯白背景 + 一张 `#2563EB` 蓝色描边卡片，卡片内文字线条与边框同色同粗，无填充色块、无渐变、无阴影、无星标，48px 下仍可辨认。源图在 `assets/icon/`，均为 1024×1024：

| 文件 | 用途 |
| --- | --- |
| `app_icon.png` | 满版图标（旧版 Android / 通用） |
| `app_icon_background.png` | 自适应图标背景层 |
| `app_icon_foreground.png` | 自适应图标前景层（透明底，内容居中） |

改图标时替换这三张图，或改 `tools/generate_app_icon.py` 后重新生成：

```bash
pip install pillow
python3 tools/generate_app_icon.py
```

CI 会在 `flutter pub get` 之后执行 `dart run flutter_launcher_icons`，按 `pubspec.yaml` 里的配置把源图切成各密度资源；本地构建同样需要先执行这一句（仓库不含 `android/` 目录，需先生成 Android 工程）。

## 用 Skill 批量制作卡片

仓库内附带了 `skills/study-card-authoring/`，用于指导 AI 把教材、笔记、错题整理成符合本应用格式的卡片：

```
skills/study-card-authoring/
├── SKILL.md                        # 制作流程、切分粒度、标题与内容写法、自检清单
└── references/
    ├── card-format.md              # 完整字段、HTML 支持范围、常见导入失败原因
    └── example-cards.json          # 可直接导入的示例卡片（仅作文档，不随 App 打包）
```

按 Agent Skill 规范编写（`SKILL.md` + YAML frontmatter）。若要让它在你常用的工具里自动生效，把整个 `study-card-authoring` 目录复制到对应目录：

- WorkBuddy：`~/.workbuddy/skills/`（用户级）或 `.workbuddy/skills/`（项目级）
- Claude Code：`~/.claude/skills/` 或 `.claude/skills/`

也可以直接把 `SKILL.md` 的内容贴进对话，让模型按规范输出卡片 JSON。

## 推送到 GitHub 自动编译 Android APK

1. 在 GitHub 创建一个新仓库（Public 或 Private 均可）。
2. 解压本项目压缩包，将文件夹内的所有内容（包含隐藏文件夹 `.github/`）推送到仓库的 `main` 分支：
   ```bash
   git init
   git add .
   git commit -m "Initial commit: Flutter study cards app"
   git branch -M main
   git remote add origin https://github.com/<你的用户名>/<你的仓库名>.git
   git push -u origin main
   ```
3. 打开 GitHub 仓库页面的 **Actions** 标签页，等待 `Build Android APK` 工作流运行完成（约 3~5 分钟）。
4. 进入该次构建详情页，在底部的 **Artifacts** 区域下载 `study-cards-android-apk`，解压即可得到 `app-release.apk` 并安装到安卓手机。

> **说明**：CI 会在构建时自动执行 `flutter create --platforms=android` 生成与当前 Flutter 稳定版完全匹配的 Android Gradle 工程，避免版本不兼容导致的编译失败。

## 导入 JSON 文件格式示例

```json
[
  {
    "title": "TCP 三次握手",
    "category": "计算机网络",
    "isImportant": true,
    "content": "<p>建立可靠连接的三个步骤：</p><ol><li>客户端发送 <code>SYN</code></li><li>服务端回复 <code>SYN + ACK</code></li><li>客户端发送 <code>ACK</code></li></ol><blockquote>核心目的：确认双方收发能力均正常。</blockquote>"
  },
  {
    "title": "纯文本卡片示例",
    "category": "英语词汇",
    "content": "ephemeral (adj.) 短暂的、朝生暮死的\n例句：Fame in the internet age is often ephemeral."
  }
]
```
