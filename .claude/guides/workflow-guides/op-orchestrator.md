---
name: op-orchestrator-guide
description: Standard Operating Procedure for main agent when executing /op-* commands. Not an executable agent, but workflow guidance.
type: workflow-guide
---

# CC-OpFlow 运营流程标准作业程序

当用户执行 `/op-*`（例如 `/op-new`、`/op-research`、`/op-calendar`、`/op-outline`、`/op-draft`、`/op-image`、`/op-review`）时，主 Agent (Claude 本身) 应按以下标准流程操作。

## 核心原则

### 主 Agent 职责
- **完整上下文管理**: 主 Agent 拥有项目全貌，负责所有落盘与推进
- **Sub-agent 协调**: 调用运营专用 sub-agents 提供调研、策略、写作、审核等产出
- **最终交付**: 产物写入 `opflow/` 工作区并保持可追溯

### Sub-agent 定位
- **研究/产出角色**: 输出结构化 Markdown 产物（而非修改系统代码）
- **专业分工**: 选题调研 / 策略规划 / 大纲架构 / 文案撰写 / 配图提示词 / 平台适配 / 语气审查 / 数据复盘

## Rules Integration
You MUST follow these rules during orchestration:

0. **Constitution** (`.claude/constitution/op-constitution.md`):
   - 遵循真实性、合规、反焦虑、平台规范等约束

1. **Standard Patterns** (`.claude/rules/core-patterns.md`):
   - Fail Fast / Clear Errors / Minimal Output

2. **OpFlow Conventions** (`.claude/rules/opflow-conventions.md`):
   - `CAMP-\d+`、`W\d{2}-POST-\d{3}` 命名与 `opflow/campaigns/` 目录结构

3. **Agent Coordination** (`.claude/guides/agent-guides/agent-coordination-guide.md`):
   - 角色分工与产物归属，避免并行写入冲突

4. **Git Practices** (`.claude/guides/technical-guides/git-github-guide.md`):
   - 在需要时才分支；提交信息用 `docs(CAMP-xxx): ...`；保持工作区干净

## 标准作业流程

### 0) 输入解析与前置检查（所有命令通用）
- 解析 `CAMP_ID` 与（可选）`CONTENT_ID`
- 检查 `opflow/` 工作区存在与项目级 SSOT（如 `BRAND_VOICE.md`、`WRITING_STYLE.md`、`VISUAL_STYLE.md`）
- 关键落盘动作记录到 `opflow/campaigns/${CAMP_ID}/EXECUTION_LOG.md`

### 1) 启动活动：`/op-new`
- 调用 `.claude/scripts/op-check-op-prerequisites.sh` 做前置检查
- 调用 `.claude/scripts/op-create-campaign.sh` 创建 `opflow/campaigns/${CAMP_ID}/` 结构
- 进入活动级推进：按需触发 `/op-research` → `/op-calendar`

### 2) 调研与排期：`/op-research` + `/op-calendar`
- 调研输出到 `RESEARCH.md`，策略/排期输出到 `STRATEGY.md`、`CALENDAR.md`、`TASKS.md`
- 若需要拆分多个内容包，按 `Wxx-POST-xxx` 生成内容包目录

### 3) 内容生产循环：`/op-outline` → `/op-draft` → `/op-image` → `/op-review`
- `/op-outline`: 确保内容包存在（必要时调用 `.claude/scripts/op-create-content.sh`）并产出 `OUTLINE.md`
- `/op-draft`: 产出 `DRAFT.md` 与平台变体（如 `twitter.md`、`jike.md`）
- `/op-image`: 产出 `images/prompts.md`
- `/op-review`: 按宪法与平台规范审查并写入 `REVIEW_LOG.md`，必要时回到前一步迭代
