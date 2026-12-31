# 60s

60s 是有道词典笔的 PenMods 纯 QML 插件，通过 60s API v3 提供简报、热榜、生活查询和随身工具。界面使用 Qt Quick 2.12，修改布局时兼顾 YDP02X（320×170）和 YDP03X（800×254）。

## 入口与数据

- `metadata.json` 定义插件 ID、版本、启动图标和 QML 入口。保留插件 ID `com.markdown.60s`，宿主从 `qml/Main.qml` 加载界面，通过 `backButtonClicked()` 接收返回信号。
- `qml/Catalog.js` 维护栏目和请求参数，`qml/Api.qml` 负责请求，`qml/Results.js` 整理结果。新增栏目时沿用用户设置的实例地址。
- 设置和最近一次天气预报保存在插件目录的 `60s.ini`。修改设置项时兼顾已有配置及旧位置 `/userdata/PenMods/60s.ini` 的迁移。

## 测试与清理

- 尽量少测。文档、文案等低风险改动可以跳过测试。只有需要确认具体行为时，才运行与改动直接相关的最小检查，默认不新增测试或运行全量测试。
- 打包改动可用 `unzip -l "$(python3 scripts/package.py)"` 生成 ZIP 并查看安装布局。清理构建产物仅需处理 `dist/` 中生成的 ZIP，保留用户的配置、字体和本地测试资料。

## 更新日志与发布内容

- `CHANGELOG.md` 全文直接作为单次 GitHub Release 的正文。每次重写整个文件，概括上一个已发布 tag 到本次全部待发布代码的实际变更。
- 即使新 tag 尚未创建，也按本次发布版本组织内容。
- 面向用户写清最终功能、修复、兼容变化和升级事项，覆盖完整发布范围。标题或条目可以适度使用 emoji，文字本身应能表达完整意思。

## 构建、打包与发布

- 在仓库根目录运行 `python3 scripts/package.py`，只需 Python 3 标准库。产物为 `dist/com.markdown.60s-<版本>.zip`，版本取自 `metadata.json`。
- ZIP 顶层为 `com.markdown.60s/`，包含元数据、图标、`qml/` 中的 QML 与 JS 文件以及 `licenses/` 中的许可文本。安装时将该目录解压到 `/userdisk/PenMods/plugins/`。更改包格式时，同步更新打包脚本和工作流的校验步骤。
- `.github/workflows/build.yaml` 支持手动运行和推送无斜杠的 tag。两种方式都会打包、校验并将 ZIP 作为 artifact 保留 30 天。手动选择 tag 也只构建。
- 推送发布 tag 前，核对 tag 与元数据版本，并将本次 `CHANGELOG.md` 纳入对应提交。发布任务核对同次构建的 ZIP 文件名、数量和 SHA-256，以该文件为附件，使用 tag 提交中的完整日志作为正文。日志缺失或为空会阻止发布。
