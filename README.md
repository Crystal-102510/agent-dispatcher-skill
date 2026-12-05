# Agent Dispatcher · 多 Agent 调度 Skill

[中文](#中文) | [English](#english)

---

## 中文

**一句话**：让 Claude Code 当你的"调度员"——它不亲自干活，而是把任务派给子 agent 并行做，用台账跟踪，看到证据才算完成。

### 解决什么问题

- **一个人同时推好几个 AI 任务，很快就乱**：哪个做到哪了、谁在做、卡在哪，全靠脑子记。
- **子 agent 说"完成了"，其实没做完**：漏了一项、数据没来源、测试没跑，你转手就交出去了。
- **对话越聊越长**：子 agent 的长输出把上下文塞满，主对话变慢变糊涂。
- **同样的错反复犯**：你纠正过的事，换个会话又忘了。

### 它怎么做

| 规矩 | 作用 |
|---|---|
| 只调度，不亲自干 | 多步任务派子 agent，主对话只留台账、结论、待你决定的事 |
| 派活单 | 目标（可检验）、背景、边界、交付、卡住怎么办，五项写清 |
| 台账 | 每个任务一行，状态一变立刻更新 |
| 验收看证据 | 逐条对照完成标准 + 抽查，不够就打回 |
| 巡检 | 定时看进度、催卡住的、补空位；没变化就安静 |
| 并发上限 | 同时最多 3 个任务（可调） |
| 红线 | 删除、对外发消息、花钱、改线上配置，先问你 |
| 长期记忆 | 你纠正或认可的做法存成文件，下次自动遵守 |

### 流程图

```mermaid
flowchart TD
    A[你提需求] --> B{一两条命令能搞定?}
    B -- 是 --> C[中枢自己做]
    B -- 否 --> D[写派活单]
    D --> E{进行中少于 3 个?}
    E -- 否 --> F[放进 inbox 排队]
    E -- 是 --> G[派子 agent 并行做<br/>台账加一行]
    G --> H[子 agent 回报: 做了什么/证据/遗留]
    H --> I{验收: 证据够?}
    I -- 不够 --> J[打回, 写清缺什么] --> G
    I -- 够 --> K[台账: 完成]
    K --> L[一屏汇报: 发生了什么 + 要你定的]
    L --> M{你纠正或认可?}
    M -- 是 --> N[存进 memory/]
    P[定时巡检] --> Q[读台账 + 子 agent 最新状态]
    Q --> R[催卡住的 / 验收完成的 / 从 inbox 补位]
    R --> S{有你需要知道的变化?}
    S -- 否 --> T[保持安静]
    S -- 是 --> L
```

### 安装

```bash
git clone <本仓库地址> ~/.claude/skills/agent-dispatcher
```

或者手动把整个文件夹复制到 `~/.claude/skills/agent-dispatcher/`（项目级可放 `<项目>/.claude/skills/`）。重启 Claude Code 后生效。

### 使用

- 直接说：「这几件事派给子 agent 并行做，记台账」「巡检」「汇报一下进展」「验收一下 T003」。
- 或手动调用：`/agent-dispatcher`。
- 第一次用时，Claude 会按 `templates/` 在工作目录建出 `agent-hub/`（台账、收件箱、报告、记忆）。
- 想定时巡检：用你环境里的定时机制（cron、`/loop`、调度器等）定时发"巡检"。
- 想改并发上限、卡住阈值、工作区位置：直接改 `SKILL.md` 里对应的数字和路径。

### 目录

```
agent-dispatcher/
├── SKILL.md                       # skill 本体：角色、派活、台账、验收、巡检、收敛、汇报、红线、记忆
├── templates/
│   ├── ledger.md                  # 台账空模板
│   ├── inbox.md                   # 待派任务收件箱
│   ├── dispatch.md                # 派活单模板
│   ├── report.md                  # 子 agent 交付 + 中枢验收报告模板
│   ├── memory-index.md            # 记忆索引 MEMORY.md 模板
│   └── memory-entry.md            # 单条记忆模板
├── examples/
│   └── competitor-research.md     # 虚构例子：竞品对比从派活到汇报的全过程（含一次打回）
├── scripts/
│   └── privacy-scan.sh            # 发布前隐私扫描（查路径、邮箱、手机号、密钥等）
├── README.md
└── LICENSE
```

---

## English

**In one line**: Turn Claude Code into your dispatcher — it doesn't do the work itself; it delegates to sub-agents in parallel, tracks everything in a ledger, and only calls a task "done" when it has seen the evidence.

### The problem

- **Running several AI tasks at once gets messy fast** — what's done, who's on it, what's stuck all lives in your head.
- **Sub-agents say "done" when they aren't** — a missing item, an unsourced number, tests never run — and you pass it on.
- **The main chat bloats** — long sub-agent output fills the context and the coordinator gets slow and confused.
- **The same mistakes repeat** — corrections you made last session are forgotten in the next.

### How it works

| Rule | What it does |
|---|---|
| Dispatch, don't do | Multi-step work goes to sub-agents; the main chat keeps only the ledger, conclusions, and decisions for you |
| Dispatch brief | Goal (verifiable), context, boundaries, deliverable, what to do when stuck |
| Ledger | One row per task, updated the moment status changes |
| Evidence-based acceptance | Check every done-criterion and spot-check; send it back if evidence is thin |
| Check-ins | Periodically review progress, nudge stuck tasks, fill free slots; stay silent if nothing changed |
| Concurrency cap | At most 3 active tasks (configurable) |
| Red lines | Ask before deleting, messaging anyone, spending money, or changing production config |
| Long-term memory | Your corrections and approvals become files the agent follows next time |

See the flowchart in the Chinese section above.

### Install

```bash
git clone <this-repo-url> ~/.claude/skills/agent-dispatcher
```

Or copy the folder to `~/.claude/skills/agent-dispatcher/` (or `<project>/.claude/skills/` for a single project). Restart Claude Code.

### Usage

- Just say: "dispatch these to sub-agents and track them", "check-in" (巡检), "give me a status update", "verify T003".
- Or invoke it directly: `/agent-dispatcher`.
- On first use, Claude creates an `agent-hub/` workspace (ledger, inbox, reports, memory) from `templates/`.
- For scheduled check-ins, use whatever scheduler you have (cron, `/loop`, etc.) to send "巡检" / "check-in".
- To change the concurrency cap, stuck threshold, or workspace path, edit the numbers and paths in `SKILL.md`.

The skill body and templates are written in Chinese; Claude reads them fine and will reply in your language.

### Layout

See the directory tree in the Chinese section above. `examples/competitor-research.md` walks through a fully fictional task end to end, including one rejected delivery.

## License

MIT © Crystal
