# Harness Plugin for Claude Code

[English](./README.md)

在自然对话中自动完成 Plan-Generate-Evaluate-Reflect 开发循环的 Claude Code 插件。

## 为什么需要 Harness

Harness = **一切让 Agent 输出可控的约束**。

AI Agent 有三个本质问题：

1. **自评不可信** — Agent 倾向于对自己的产出打高分，让它自我审查等于让学生批改自己的试卷
2. **上下文是稀缺资源** — Agent 在运行时无法访问的任何内容都"不存在"，而一个臃肿的指令文件会挤掉真正重要的上下文
3. **Agent 会复现已有模式** — 包括不好的模式，如果仓库里有反模式，Agent 会忠实地复制它

Harness 通过两个层面解决这些问题：

**静态 Harness（Agent 怎么理解项目）：** CLAUDE.md 作为地图而非手册、ARCHITECTURE.md 定义架构骨架、exec-plan 作为每次任务的验收合同。

**动态 Harness（怎么让 Agent 做对事）：** 独立的 Evaluator Agent 解决自评偏差、渐进式披露管理上下文、约定学习修正不良模式。

> Harness 中的每个组件都编码了一个关于"模型自身做不到什么"的假设，值得随模型进化不断压力测试。

## 核心理念

本插件将 Harness 行为嵌入自然对话，覆盖所有开发模式：

- Plan mode 完成 → **自动落盘 exec-plan**
- 代码实现完成 → **独立 Agent 评估验收（评估与执行分离）**
- 架构变更 → **自动更新 ARCHITECTURE.md**
- 用户纠正做法 → **自动提取为规则，修正不良模式**
- 对话结束 → **自动同步文档，确保知识不丢失**

## 安装

### 方式 1: 插件市场安装（推荐）

在 Claude Code 中，注册市场并安装：

```bash
/plugin marketplace add ZJUFangzh/harness-plugin
/plugin install harness@harness-marketplace
```

更新插件：

```bash
/plugin update harness
```

### 方式 2: 手动复制到 ~/.claude/

```bash
git clone https://github.com/ZJUFangzh/harness-plugin.git
cd harness-plugin

# 复制 agents
cp -r agents/* ~/.claude/agents/

# 复制 commands
cp -r commands/* ~/.claude/commands/

# 复制 skill
cp -r skills/harness ~/.claude/skills/

# 复制 hooks 配置到 ~/.claude/hooks.json
# (如果已有 hooks 配置需要手动合并)
cp hooks/hooks.json ~/.claude/hooks.json
```

## 快速开始

### 1. 初始化项目 Harness

进入你的项目目录，运行：

```
/bootstrap
```

这会创建：
- `ARCHITECTURE.md` — 项目架构文档（自动从代码扫描生成）
- `docs/exec-plans/active/` — 进行中的任务计划
- `docs/exec-plans/completed/` — 已完成的任务记录
- `docs/eval-reports/` — 评估报告
- `docs/reflections/` — 经验沉淀

### 2. 正常开发，自动 Harness

初始化后，所有 Harness 行为在自然对话中自动触发：

**使用 Plan Mode 开发：**
```
你: "帮我加一个用户认证功能"
Claude: [进入 plan mode，设计方案]
你: [批准 plan]
Claude: [自动保存 exec-plan → 实现代码 → 自动评估 → 自动沉淀经验]
```

**自由对话开发：**
```
你: "改一下登录页的样式"
Claude: [改代码，自动检查架构合规性]
Claude: [改完 3+ 文件后自动自检]
你: "这里不要用 inline style，我们用 Tailwind"
Claude: "收到。要不要把这条加到 CLAUDE.md 作为项目规则？"
```

**结束对话：**
```
你: "好了，谢谢"
Claude: [自动同步文档，报告更新了什么]
```

## 9 条自动触发规则

### Plan-Mode 触发 (Rules 1-4)

| # | 触发条件 | 自动动作 |
|---|---------|---------|
| 1 | 会话开始 | 静默检测 Harness 状态 |
| 2 | Plan 批准 | 自动保存为 exec-plan .md 文件 |
| 3 | 实现完成 | 独立 Agent 评估验收（自动修复+重试闭环） |
| 4 | 架构变更 | 自动更新 ARCHITECTURE.md |

### 自由对话触发 (Rules 5-9)

| # | 触发条件 | 自动动作 |
|---|---------|---------|
| 5 | 对话结束 | 自动同步所有文档 |
| 6 | 自由对话中改了 3+ 文件 | 自动生成回溯记录 |
| 7 | 准备编辑 / 跨模块引用 | 检查依赖方向是否符合 ARCHITECTURE.md |
| 8 | 用户纠正做法 | 提取为 CLAUDE.md 规则建议 |
| 9 | 发现验证信息 | 自动积累到 VERIFICATION.md |

## 手动命令（回退）

当自动触发不够时，也可以手动使用：

| 命令 | 用途 |
|------|------|
| `/bootstrap` | 初始化项目 Harness 结构 |
| `/eval` | 手动触发评估 |
| `/sync` | 手动同步文档 |
| `/status` | 查看 Harness 状态 |

## 4 个 Agent

| Agent | 职责 |
|-------|------|
| `evaluator` | 按验收标准逐条评估实现，返回 PASS/FAIL |
| `reflector` | 从完成的工作中提取经验，建议 CLAUDE.md 更新 |
| `architecture-sync` | 检测并更新 ARCHITECTURE.md |
| `doc-sync` | 同步现有文档（只更新不创建） |

## 自验证闭环

本插件的核心架构是一个 **Generate-Evaluate-Reflect 闭环**，借鉴 GAN（生成对抗网络）的对抗思路：

```
                ┌────────────────────────────────────┐
                │                                    │
  Plan ──→ Generate ──→ Evaluate ──→ 通过？──→ Reflect ──→ 更新规则
               ↑              │         │
               │              │        不通过
               │              ↓         │
               └──── 反馈修复 ←─────────┘
```

**为什么评估必须和执行分离？**

Agent 自评时倾向于认为自己的代码是正确的。本插件用独立的 `evaluator` agent 进行验证——它只有只读权限，按验收标准逐条检查，无法验证的默认 FAIL。这比让 Generator 自我批评有效得多。

**闭环的四个关键节点：**

1. **Plan → 验收合同**：exec-plan 不只是计划，更是 Generator 和 Evaluator 之间的"什么算完成"的契约
2. **Evaluate → 对抗验证**：独立 Agent、只读权限、怀疑优先、证据驱动
3. **Reflect → 经验沉淀**：每次循环后提取可复用规则，防止同类问题反复出现
4. **Convention Learning → 模式修正**：用户的每次纠正都是修正 Agent 不良模式的机会，自动提取为项目规则

**防腐化与熵治理：**

> 技术债就像高息贷款：不断地以小额贷款方式偿还，总比让债务累积再痛苦地一次解决要好。

- 架构守卫在编码前拦截违规，而非事后发现
- 依赖感知检查每个跨模块引用的方向是否被允许
- 渐进式自检在每 3 个文件改动后自动触发
- 文档同步确保知识不会因为"忘了更新"而腐化

## 降级策略

插件遵循**优雅降级**原则：

- 没有 `ARCHITECTURE.md` → 跳过架构检查
- 没有 `docs/exec-plans/` → 跳过 plan 保存
- 没有 `docs/` → 跳过文档同步
- Hook 脚本失败 → 静默忽略，不阻塞对话
- 用户说"跳过"→ 立即尊重

**没有初始化 Harness 的项目不会受到任何影响。**

## 文件结构

```
harness-plugin/
├── package.json                 # 包信息
├── .claude-plugin/
│   ├── plugin.json              # 插件清单
│   └── marketplace.json         # 市场定义
├── skills/
│   └── harness/
│       ├── SKILL.md             # 核心：10 条自动触发行为规则
│       └── references/
│           ├── exec-plan-format.md   # exec-plan 格式规范
│           └── eval-criteria.md      # 评估标准
├── agents/
│   ├── evaluator.md             # 实现评估 agent
│   ├── reflector.md             # 经验沉淀 agent
│   ├── architecture-sync.md     # 架构同步 agent
│   └── doc-sync.md              # 文档同步 agent
├── commands/
│   ├── bootstrap.md             # /bootstrap 初始化
│   ├── eval.md                  # /eval 手动评估
│   ├── sync.md                  # /sync 手动同步
│   └── status.md                # /status 状态查看
├── hooks/
│   ├── hooks.json               # Hooks 配置（插件格式）
│   └── scripts/
│       ├── session-start.sh     # 会话开始检测
│       ├── post-edit-track.sh   # 编辑追踪
│       └── stop-check.sh        # 会话结束提醒
└── templates/
    ├── exec-plan.template.md
    ├── architecture.template.md
    └── eval-report.template.md
```

## 设计原则

1. **评估与执行分离** — Agent 自评不可信，独立 Evaluator 保持怀疑态度
2. **上下文是稀缺资源** — CLAUDE.md 是地图不是手册，渐进式披露而非一次灌入
3. **能 lint 的不写文档** — 规则的终极归宿是机械化强制，不靠人自觉
4. **Harness 不是固定的** — 每个组件都编码了一个假设，随模型进化不断压力测试
5. **SKILL.md 是大脑** — 行为规则驱动，不靠外部编排脚本
6. **Hooks 是感知** — 检测事件，注入提醒，不做决策
7. **Agents 是手脚** — 执行专业任务，通过 .md 文件通信
8. **优雅降级** — 缺什么跳什么，永不阻塞
9. **最小噪声** — 正常时静默，有事才说话
10. **用户优先** — 用户说跳过就跳过，不坚持

## 适用场景

- 个人项目的开发流程自动化
- 团队统一的 Harness 工作流
- 老项目的渐进式文档建设
- 任何需要 Plan-Generate-Evaluate-Reflect 循环的开发任务
