# 多 Agent 调度 Skill · Agent Dispatcher

**这是什么**：一个 Claude Code skill，让 Claude 当"调度员"——把大活拆成小块，同时派给几个子 agent 去做，自己记账、盯进度、验货。
**解决什么**：一个人同时推好几件 AI 任务，很容易乱，也常有子 agent 说"做完了"其实没做完。
**怎么用**：把文件夹放进 `~/.claude/skills/`，然后跟 Claude 说"这几件事派出去并行做"，之后说"巡检"看进度。

**What**: A Claude Code skill that turns Claude into a dispatcher — it splits big jobs into pieces, hands them to several sub-agents at once, and keeps a ledger while it checks their work.
**Why**: Juggling several AI tasks gets messy fast, and sub-agents often say "done" when they aren't.
**How**: Drop the folder into `~/.claude/skills/`, tell Claude "split this up and run it in parallel", then say "check-in" to see progress.

[中文](#中文) | [English](#english)

---

## 中文

### 它会怎么做

**1. 编排（核心）**

| 步骤 | 做什么 |
|---|---|
| 拆任务 | 按"能单独验收"拆成小块，分清哪些能同时做、哪些要排队 |
| 派活 | 每块写一张派活单：做完什么样、背景、不能碰什么、交到哪、卡住怎么办 |
| 并行 | 互不相干的块同时派给不同子 agent |
| 台账 | 每个任务一行，状态一变马上改，随时看得出谁在做什么 |
| 验收/打回 | 子 agent 说完成，先逐条对标准、抽查几处；不够就打回，写清缺什么 |
| 巡检 | 定时看进度，催卡住的，补空位；没变化就不打扰你 |
| 并发上限 | 同时最多 3 个任务（可改），多的排队 |
| 第二意见（可选） | 大方案让另一个模型独立出一份，不看 Claude 的，再逐条对比合成 |

**2. 记忆**：你纠正过、夸过的做法存成文件，下次派活自动照做。

**3. 配套规矩**：汇报一屏读完；删东西、对外发消息、花钱、改线上配置之前先问你。

### 流程图

```mermaid
flowchart TD
    A[你提需求] --> B{一两条命令能搞定?}
    B -- 是 --> C[Claude 自己做]
    B -- 否 --> D[拆成能单独验收的小块]
    D --> E[每块写派活单]
    E --> F{进行中少于 3 个?}
    F -- 否 --> G[放进 inbox 排队]
    F -- 是 --> H[同时派给多个子 agent<br/>台账各加一行]
    H --> I[子 agent 交付: 做了什么 / 证据 / 遗留]
    I --> J{验收: 逐条对标准 + 抽查}
    J -- 不够 --> K[打回, 写清缺什么] --> H
    J -- 够 --> L[台账: 完成]
    L --> M[一屏汇报: 发生了什么 + 要你定的]
    M --> N{你纠正或认可?}
    N -- 是 --> O[存进 memory, 下次写进派活单]
    P[定时巡检] --> Q[看每个子 agent 最新输出]
    Q --> R[催卡住的 / 验收完成的 / 从 inbox 补位]
    R --> S{有你需要知道的变化?}
    S -- 否 --> T[保持安静]
    S -- 是 --> M
```

### 安装

```bash
git clone <本仓库地址> ~/.claude/skills/agent-dispatcher
```

也可以直接把文件夹复制到 `~/.claude/skills/agent-dispatcher/`（只给某个项目用就放 `<项目>/.claude/skills/`），重启 Claude Code。

### 使用

- 说："这三件事派出去并行做""巡检""进度怎么样""验收一下 T003"。也可以直接输入 `/agent-dispatcher`。
- 第一次用时，Claude 会按 `templates/` 建一个 `agent-hub/` 文件夹，放台账、排队清单、报告和记忆。
- 想定时巡检：用你手边的定时工具（cron、`/loop` 等）定时发一句"巡检"。
- 想改并发数、卡住多久算卡住、文件放哪：直接改 `SKILL.md` 里的数字和路径。
- 想看完整过程：`examples/competitor-research.md`（虚构例子，含一次打回）。

### 目录

```
agent-dispatcher/
├── SKILL.md                     skill 本体：编排 → 记忆 → 配套规矩
├── templates/
│   ├── dispatch.md              派活单
│   ├── ledger.md                台账
│   ├── inbox.md                 排队清单
│   ├── report.md                交付 + 验收报告
│   ├── memory-index.md          记忆索引
│   └── memory-entry.md          单条记忆
├── examples/
│   └── competitor-research.md   虚构例子：从拆任务到汇报的全过程
├── scripts/
│   └── privacy-scan.sh          发布前隐私扫描
├── README.md
└── LICENSE
```

---

## English

### What it does

**1. Orchestration (the core)**

| Step | What happens |
|---|---|
| Split | Break the job into pieces that can each be checked on their own; sort out what can run at once and what must wait |
| Brief | Each piece gets a brief: what "done" looks like, context, what not to touch, where to deliver, what to do when stuck |
| Parallel | Independent pieces go to different sub-agents at the same time |
| Ledger | One row per task, updated the moment anything changes |
| Verify / send back | When a sub-agent says "done", check every criterion and spot-check a few details; if it falls short, send it back with exactly what's missing |
| Check-in | Periodically review progress, nudge stuck tasks, fill free slots; stay quiet if nothing changed |
| Concurrency cap | At most 3 tasks at once (configurable); the rest wait in a queue |
| Second opinion (optional) | For big decisions, another model drafts its own plan without seeing Claude's, then the two are merged point by point |

**2. Memory**: Corrections and approvals are saved as files, and Claude applies them the next time it writes a brief.

**3. House rules**: Reports fit on one phone screen; Claude asks before deleting anything, messaging anyone, spending money, or changing production settings.

The flowchart is in the Chinese section above.

### Install

```bash
git clone <this-repo-url> ~/.claude/skills/agent-dispatcher
```

Or copy the folder into `~/.claude/skills/agent-dispatcher/` (or `<project>/.claude/skills/` for one project) and restart Claude Code.

### Use

- Say: "split this up and run it in parallel", "check-in", "what's the status?", "verify T003" — or type `/agent-dispatcher`.
- On first use Claude creates an `agent-hub/` folder from `templates/` for the ledger, queue, reports, and memory.
- For scheduled check-ins, have cron, `/loop`, or any scheduler send "check-in" on a timer.
- To change the task cap, the "stuck" threshold, or file locations, edit the numbers and paths in `SKILL.md`.
- The skill text is in Chinese; Claude reads it fine and replies in your language. A full walkthrough lives in `examples/competitor-research.md`.

### Layout

See the directory tree in the Chinese section above.

## License

MIT © Crystal
