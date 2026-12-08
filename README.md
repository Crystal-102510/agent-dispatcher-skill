# 多 Agent 调度 · Agent Dispatcher

**是什么**：一个 Claude Code skill，让 Claude 拆任务、派多个子 agent 同时做、记台账，并检查交付证据。
**解决什么**：多件事一起推进时，知道谁在做、卡在哪里，也避免把一句“做完了”当成完成。

**What**: A Claude Code skill that splits work, delegates to several sub-agents, tracks progress, and checks the results.
**Why**: Know who is doing what, what is stuck, and whether “done” is backed by evidence.

**一行安装 / One-line install** — 在本仓库的本地 Git 副本根目录运行；目标已存在时 Git 会拒绝覆盖。 / From a downloaded Git checkout, run this in the repository root; Git refuses to overwrite an existing destination.

```bash
git clone . ~/.claude/skills/agent-dispatcher
```

```mermaid
flowchart LR
    A[需求 / Request] --> B[拆任务与依赖 / Split]
    B --> C[并行派出并记账 / Delegate + track]
    C --> D[打开交付与证据 / Inspect]
    D --> E{达标? / Pass?}
    E -- 否 / No --> F[指出缺口并补做 / Revise]
    F --> C
    E -- 是 / Yes --> G[标记完成并简报 / Done + summary]
```

![台账示例：3 个子 agent 并行调研，第 4 个任务排队等前置验收（来自虚构演练）](docs/ledger-example.png)

> 截图来自 [虚构演练](examples/competitor-research.md) 的台账一步，人物和产品都是编的。项目介绍见 [作品集项目页](https://jiangyunjia.pages.dev/projects/agent-dispatcher/)。

**开始用 / Try it**：在目标项目打开 Claude Code，输入 / Open Claude Code in your project and enter:

```text
/agent-dispatcher 把这几件事拆开并行做，检查结果后给我简短汇报。
```

[中文说明](#中文说明) · [English guide](#english-guide)

## 中文说明

### 安装与前提

- 需要已登录、能调用子 agent 工具的 Claude Code。这个仓库是指令和模板，不提供模型账号或独立调度服务。
- 上面命令安装到个人 skill 目录，所有项目可用；从 ZIP 下载时没有 Git 历史，可手动将整个文件夹复制到 `~/.claude/skills/agent-dispatcher/`。
- 只给一个项目用：把文件夹放到该项目的 `.claude/skills/agent-dispatcher/`。安装后新开 Claude Code 会话。
- 可以直接输入 `/agent-dispatcher`，也可以说“这几件事派出去并行做”“巡检”“进度怎么样”。自动选择取决于任务是否匹配，明确调用更直接。

### 一次任务会留下什么

默认在你发起任务的项目内创建 `agent-hub/`，不会写进 skill 安装目录。

| 文件 | 用途 |
|---|---|
| `ledger.md` | 谁在做什么、当前状态、下一步 |
| `inbox.md` | 暂时排队或等待前置任务的工作 |
| `reports/` | 子任务交付、证据和调度员验收记录 |
| `memory/` | 用户允许保存的偏好与经验 |
| `archive.md` | 完成一周以上的任务，按需建立 |

互不依赖的任务同时派出，默认最多 3 个；需要前置结果的任务，等前置验收通过再派。子 agent 交付后，调度员打开证据、逐条核对并抽查；有缺口就打回，通过才标完成。长报告留在文件里，对话只给结果、位置和待决定事项。

### 可调项与边界

- 并发上限默认 3、卡住阈值默认 1 小时、工作目录默认 `./agent-hub/`，可在任务中指定其他值。
- “巡检”只在收到调用时执行；skill 本身不会定时唤醒或保证后台常驻。需要自动巡检时，另行配置定时工具。
- 子 agent 使用当前环境允许的模型；没有子 agent 工具时会说明限制，不把串行工作说成并行。
- 删除、发消息、花钱、改线上配置或发布代码，需要用户授权；授权只覆盖明确的范围。
- 记忆只存到当前项目的 `agent-hub/memory/`，遵守用户的记忆授权；不会自动修改个人配置。
- 查看 [虚构演练](examples/competitor-research.md)，了解拆分、排队、打回与汇总的完整过程。

## English guide

### Install and start

- Requires an authenticated Claude Code session with a sub-agent tool. This repository contains instructions and templates, not a model account or a separate background service.
- Run the one-line command above from a local Git checkout. For a ZIP download, copy the folder to `~/.claude/skills/agent-dispatcher/` manually.
- For one project only, place it at `.claude/skills/agent-dispatcher/` inside that project. Start a new Claude Code session after installation.
- Enter `/agent-dispatcher Split these tasks, run independent work in parallel, and verify the results.` Natural-language requests also work when Claude selects the skill.

### What happens

Independent tasks run together, up to 3 at a time by default. Dependent tasks wait until their inputs pass review. Each worker delivers a file with evidence; the dispatcher opens it, checks the criteria, and spot-checks details before marking it complete. Missing work goes back for revision.

Files live under `agent-hub/` in the project where you started the task:

| File | Purpose |
|---|---|
| `ledger.md` | Task owners, status, and next steps |
| `inbox.md` | Queued work and unmet dependencies |
| `reports/` | Deliverables, evidence, and acceptance records |
| `memory/` | Preferences and lessons the user permits saving |
| `archive.md` | Tasks completed more than a week ago, created when needed |

### Limits and settings

- Defaults: 3 concurrent tasks, a 1-hour stuck threshold, and `./agent-hub/`. Override them in your request.
- Check-ins run when invoked. The skill does not wake itself or guarantee a persistent background worker; automatic check-ins need a separate scheduler.
- Workers use models available in your environment. If no sub-agent tool is available, Claude reports that limitation instead of claiming parallel execution.
- Deleting files, sending messages, spending money, production changes, and publishing require authorization for that specific scope.
- Memory stays in the current project's `agent-hub/memory/`, subject to the user's permission. Personal configuration is not modified automatically.
- The skill and [fictional walkthrough](examples/competitor-research.md) are written in Chinese; ask Claude to respond in your language.

## 仓库内容 / Repository contents

- [SKILL.md](SKILL.md)：调度规则 / Dispatch rules
- [templates/](templates/)：派活、台账、报告与记忆模板 / Briefs, ledger, reports, and memory templates
- [examples/](examples/)：虚构演练 / Fictional walkthrough
- [scripts/privacy-scan.sh](scripts/privacy-scan.sh)：发布前隐私扫描 / Privacy scan before publishing

```bash
bash scripts/privacy-scan.sh /path/to/private-terms.txt
```

私人词表放仓库外，每行一个词；扫描仓库文件，不含 Git 历史。 / Keep the private terms file outside the repository, one term per line. The scan covers repository files, not Git history.

## License

MIT © Crystal
