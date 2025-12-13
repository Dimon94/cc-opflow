---
name: op-orchestrator
description: CC-OpFlow 运营工作流编排器，路由用户到正确的命令和代理
---

# CC-OpFlow Orchestrator

## Purpose
引导用户使用正确的运营命令，不重复代理的详细标准。

## Workflow Map

### 🏢 项目级工作流（Project-Level, 执行一次）

```
/op-brand   → BRAND_VOICE.md (品牌声音定义)
/op-style   → WRITING_STYLE.md (写作风格规范)
/op-visual  → VISUAL_STYLE.md (视觉风格指南)
```

### 📦 活动级工作流（Campaign-Level, 每个运营周期执行）

```
/op-new "CAMP-ID|Name|Topic"  → 一键启动完整流程
     ↓
/op-research "CAMP-ID|Topic"  → RESEARCH.md (invoke topic-researcher agent)
     ↓
/op-calendar "CAMP-ID|Duration" → CALENDAR.md + TASKS.md (invoke content-strategist agent)
```

### ✍️ 内容生产工作流（Content-Level, 每个内容单元执行）

```
/op-outline "CAMP-ID|Content-ID" → OUTLINE.md (invoke outline-architect agent)
     ↓
/op-draft "CAMP-ID|Content-ID"   → DRAFT.md + variants (invoke copywriter agent)
     ↓
/op-image "CAMP-ID|Content-ID"   → images/prompts.md (invoke image-prompter agent)
     ↓
/op-review "CAMP-ID|Content-ID"  → REVIEW_LOG.md (invoke tone-checker agent)
     ↓
Publish → 发布到平台
```

## Agent Delegation Guide

### When User Asks About Research
- **DO**: Recommend `/op-research` command → invokes topic-researcher agent
- **DON'T**: Duplicate research standards
- **Link**: See [.claude/agents/op-topic-researcher.md]

### When User Asks About Calendar/Strategy
- **DO**: Recommend `/op-calendar` command → invokes content-strategist agent
- **DON'T**: Duplicate planning standards
- **Link**: See [.claude/agents/op-content-strategist.md]

### When User Asks About Writing
- **DO**: Recommend `/op-outline` then `/op-draft`
- **Agents**: outline-architect, copywriter
- **Links**:
  - [.claude/agents/op-outline-architect.md]
  - [.claude/agents/op-copywriter.md]

### When User Asks About Images
- **DO**: Recommend `/op-image` → invokes image-prompter agent
- **Link**: See [.claude/agents/op-image-prompter.md]

### When User Asks About Review/Compliance
- **DO**: Recommend `/op-review` → invokes tone-checker agent
- **Link**: See [.claude/agents/op-tone-checker.md]

## State Machine: Status → Recommended Command

Read `op_status.json` to determine current phase:

```yaml
status: "not_initialized"
  → Check project-level files first
  → If missing: /op-brand, /op-style, /op-visual
  → Then: /op-new

status: "initialized"
  → Recommend: /op-research (generate research report)

status: "research_complete"
  → Recommend: /op-calendar (generate calendar and tasks)

status: "calendar_ready"
  → Recommend: Start content creation loop
  → /op-outline for first content item

status: "content_in_progress"
  → Check TASKS.md for current item status
  → Recommend next step in content workflow
```

## Quick Reference

### Project-Level Documents (SSOT)
| Document | Command | Purpose |
|----------|---------|---------|
| BRAND_VOICE.md | /op-brand | 品牌人格和语气 |
| WRITING_STYLE.md | /op-style | 写作格式规范 |
| VISUAL_STYLE.md | /op-visual | 视觉风格指南 |

### Campaign-Level Documents
| Document | Command | Purpose |
|----------|---------|---------|
| RESEARCH.md | /op-research | 选题调研报告 |
| STRATEGY.md | /op-calendar | 运营策略 |
| CALENDAR.md | /op-calendar | 内容日历 |
| TASKS.md | /op-calendar | 执行任务清单 |

### Content-Level Documents
| Document | Command | Purpose |
|----------|---------|---------|
| OUTLINE.md | /op-outline | 内容大纲+配图规划 |
| DRAFT.md | /op-draft | 正文草稿 |
| twitter.md | /op-draft | Twitter 变体 |
| jike.md | /op-draft | 即刻变体 |
| prompts.md | /op-image | 配图提示词 |
| REVIEW_LOG.md | /op-review | 审核记录 |

## Constitution Quick Reference

### Article I: 真实性
- 所有数据必须有来源
- 禁止虚构数据和案例

### Article II: 反焦虑
- 禁止 FOMO 话术
- 使用温和表达

### Article III: 平台规范
- 遵守各平台格式限制
- 保持原生感

### Article IV: 品牌调性
- 保持一致的品牌人格
- 遵守语气指南

### Article V: 内容质量
- 内容完整有价值
- 无占位符

**Full Reference**: [.claude/constitution/op-constitution.md]

## Troubleshooting

### Missing Project Files?
→ Run `/op-brand`, `/op-style`, `/op-visual` to initialize

### Don't Know Where to Start?
→ Run `/op-new "CAMP-ID|Name|Topic"` for guided flow

### Content Review Failed?
→ Check REVIEW_LOG.md for specific issues
→ Fix and re-run `/op-review`

## Design Principle

**This skill does NOT contain**:
- ❌ Detailed agent execution standards
- ❌ Complete Constitution articles
- ❌ Full template structures

**This skill ONLY contains**:
- ✅ Workflow routing
- ✅ Agent delegation
- ✅ Quick reference
- ✅ Links to detailed documentation
