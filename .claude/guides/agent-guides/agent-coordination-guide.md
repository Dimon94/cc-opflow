# Agent Coordination Rules (OpFlow)

## 概述

CC-OpFlow 的子代理用于把“运营活动”的不同工序拆分为可并行的专业产出，并通过 `opflow/` 工作区文档实现异步协作与可追溯。

## 核心原则

1. **单一事实来源 (SSOT)**：所有最终产物写入 `opflow/`，以 `opflow/campaigns/${CAMP_ID}/` 为活动级 SSOT。
2. **主 Agent 落盘**：主 Agent 负责调用脚本与写入文件，sub-agents 输出建议/草稿/结构化内容。
3. **顺序写入、并行思考**：允许多个 sub-agents 并行产出“建议稿”，但落盘到同一文件必须串行。
4. **最小冲突**：每个阶段只写它的目标文件，避免跨文件“顺手修改”。

## 子代理职责与产物

```yaml
agent_workstreams:
  op-topic-researcher:
    outputs:
      - "opflow/campaigns/*/RESEARCH.md"
    responsibility: "选题调研、趋势/竞品/痛点分析"

  op-content-strategist:
    outputs:
      - "opflow/campaigns/*/STRATEGY.md"
      - "opflow/campaigns/*/CALENDAR.md"
      - "opflow/campaigns/*/TASKS.md"
    responsibility: "策略制定、内容排期、任务拆解"

  op-outline-architect:
    outputs:
      - "opflow/campaigns/*/content/*/OUTLINE.md"
    responsibility: "长文结构与逻辑编排、配图位置规划"

  op-copywriter:
    outputs:
      - "opflow/campaigns/*/content/*/DRAFT.md"
      - "opflow/campaigns/*/content/*/twitter.md"
      - "opflow/campaigns/*/content/*/jike.md"
    responsibility: "正文与平台变体写作"

  op-image-prompter:
    outputs:
      - "opflow/campaigns/*/content/*/images/prompts.md"
    responsibility: "配图提示词生成（遵循 VISUAL_STYLE）"

  op-platform-adapter:
    outputs:
      - "opflow/campaigns/*/content/*/*.md"
    responsibility: "平台原生化改写与格式校正"

  op-tone-checker:
    outputs:
      - "opflow/campaigns/*/content/*/REVIEW_LOG.md"
    responsibility: "宪法/平台规范审查，反焦虑与真实性护栏"

  op-analytics-reviewer:
    outputs:
      - "opflow/campaigns/*/analytics/ANALYTICS_REPORT.md"
    responsibility: "数据复盘与改进建议"
```

## 协作流程（建议顺序）

1. `/op-new` 创建活动目录与状态文件
2. `op-topic-researcher` → `RESEARCH.md`
3. `op-content-strategist` → `STRATEGY.md`、`CALENDAR.md`、`TASKS.md`
4. 对每个内容包循环：
   - `op-outline-architect` → `OUTLINE.md`
   - `op-copywriter` → `DRAFT.md` + 变体
   - `op-image-prompter` → `images/prompts.md`
   - `op-tone-checker` → `REVIEW_LOG.md`
5. 发布后：`op-analytics-reviewer` → `ANALYTICS_REPORT.md`

