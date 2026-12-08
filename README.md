# Skyrim SE 机制记录查看器

我提出了功能需求，并参与使用测试。Codex 生成了工具代码并协助审查和修改，Agy 优化了前端界面。我对其内部实现原理了解有限。工具免费分享，源码随文件提供。

[Nexus Mods 页面与界面截图](https://www.nexusmods.com/skyrimspecialedition/mods/202298?tab=images)

查看器读取 SSEEdit 导出的插件记录，可按名称、EditorID、FormID、插件和记录类型查询。NPC 详情包含部分属性、技能、专长、法术及战斗设定，并可展开已导出的关联记录。页面离线运行。

## 环境与安装

- Skyrim Special Edition / Anniversary Edition，已测试 SSEEdit 4.1.5f 和 Chrome。
- 自行安装 [SSEEdit](https://github.com/TES5Edit/TES5Edit)；MO2 用户从 MO2 启动 SSEEdit，以读取当前 Profile 的虚拟文件。
- 将 `export-mechanics.pas` 复制到实际使用的 SSEEdit 目录下的 `Edit Scripts`。已有同名文件时先留存旧版。
- 在 MO2 中为 SSEEdit 新建独立启动入口，程序和工作目录沿用现有 SSEEdit，参数如下。

```text
-sse -script:export-mechanics.pas -DontCache
```

如果环境已有中文本地化字符串，可在参数末尾添加 `-l:Chinese`，让 SSEEdit 查找中文文本。先从少量插件开始测试。

## 使用

1. 在 MO2 中选好 Profile，启动导出入口。
2. 在 Module Selection 中勾选要查询的插件及需要核对的后续补丁，点击 OK。
3. 等待日志出现 `Mechanics export complete:`、`Done: Applying script "export-mechanics"` 和 `You can close this application now.`。其中 `Mechanics export complete:` 表示脚本成功写出文件。
4. 在 SSEEdit 程序目录找到 `mechanics-export.txt`。每次成功导出会替换同名文件，需要保留时先复制或改名。
5. 双击 `index.html`，选择或拖入导出文件。按名称、EditorID 或 FormID 搜索，可通过插件和类型筛选。中文乱码时尝试切换备用文本编码。

网页默认使用内置背景，也可选择本地图片。新版导出有完整性标记，旧版文件仍可读取，但页面无法验证其完整性。

## 结果范围

结果只包含本次实际加载的插件及脚本支持的 `NPC_`、`SPEL`、`CSTY`、`PERK`、`AVIF`、`IDLE` 记录。最终覆盖以本次加载范围为准。记录展示的是静态配置，模板继承、自动计算、脚本或其他运行时机制可能影响游戏表现。字段存储范围不代表游戏中的有效或推荐范围。

脚本先写入 `mechanics-export.txt.pending`，再替换输出。异常中止后若该目录仍存在，确认 SSEEdit 已退出。若正式文件缺失且目录中有 `previous.txt`，先将其恢复为 `mechanics-export.txt`，再清理临时目录并重试。

## 验证与反馈

隔离的 SSEEdit 4.1.5f 曾使用 `Skyrim.esm` 导出 9,914 条记录。Chrome 曾读取约 220 MB、34,183 条记录的旧格式导出，并核对搜索、覆盖和关联详情。不同浏览器、插件组合以及新版脚本的完整整合包导出仍需进一步验证。

欢迎报告问题，请注明 SSEEdit 和浏览器版本、选中的插件、操作步骤及错误信息。公开分享日志或截图前，请检查其中的个人路径和其他隐私信息。
