---
name: op-outline
description: 生成内容大纲。Usage: /op-outline "CAMP-ID|Content-ID"
scripts:
  prereq: .claude/scripts/op-check-op-prerequisites.sh
  create_content: .claude/scripts/op-create-content.sh
  mark_complete: .claude/scripts/op-mark-content-complete.sh
---

# /op-outline - 生成内容大纲

## User Input
$ARGUMENTS = "CAMP-ID|Content-ID"
示例: `/op-outline "CAMP-001|W01-POST-001"`

---

## 执行流程

### 阶段 1: 入口检查

**首先执行脚本**:
```bash
# 检查前置条件
.claude/scripts/op-check-op-prerequisites.sh --camp-id "${CAMP_ID}" --json

# 如果内容目录不存在，创建它
.claude/scripts/op-create-content.sh \
  --camp-id "${CAMP_ID}" \
  --content-id "${CONTENT_ID}" \
  --json
```

```yaml
验证:
  - Campaign 目录存在
  - CALENDAR.md 存在
  - Content-ID 在日历中有定义
```

### 阶段 2: 获取上下文

```yaml
加载:
  - CALENDAR.md: 获取内容定位和主题
  - RESEARCH.md: 获取选题背景
  - BRAND_VOICE.md: 获取品牌调性
  - VISUAL_STYLE.md: 获取配图风格 (如存在)
```

### 阶段 3: 调用 outline-architect 代理

```yaml
代理: outline-architect
输入:
  - 内容类型: 从 CALENDAR.md 获取
  - 目标平台: 从 CALENDAR.md 获取
  - 选题主题: 从 CALENDAR.md 获取
  - 品牌上下文: BRAND_VOICE.md

执行:
  1. 分析内容需求
  2. 设计大纲结构 (Hook-Core-Value-Conclusion)
  3. 规划配图位置和目的
  4. 生成可执行大纲
```

### 阶段 4: 输出

**输出路径**: `opflow/campaigns/${CAMP_ID}/content/${CONTENT_ID}/OUTLINE.md`

### 阶段 5: 更新任务状态

**执行脚本**:
```bash
# 标记大纲完成
.claude/scripts/op-mark-content-complete.sh \
  --camp-id "${CAMP_ID}" \
  --content-id "${CONTENT_ID}" \
  --phase outline \
  --json
```

```yaml
在 TASKS.md 中标记:
  W01-POST-001:
    - [x] Outline ✓
    - [ ] Draft
    - [ ] Image
    - [ ] Review
```

---

## 输出预览

```markdown
# 大纲: W01-POST-001

## 内容定位
- 目的: [内容目标]
- 目标读者: [目标人群]
- 核心价值: [读者收获]

## 大纲结构

### Hook: [引入]
- 开头方式: 问题引入
- 核心句: "..."
📷 配图位 #1: Hero 图

### Core Section 1: [小标题]
- 论点: ...
- 论据: ...
📷 配图位 #2: 概念图

### Core Section 2: [小标题]
...

### Value: [总结]
- 核心收获 1
- 核心收获 2
📷 配图位 #3: 总结卡片

### Conclusion: [结尾]
- 互动引导

## 配图清单
| 序号 | 位置 | 类型 | 目的 | 尺寸 |
|------|------|------|------|------|
| #1 | Hook | Hero | 吸引点击 | 16:9 |
| #2 | Section 1 | 概念图 | 解释 | 1:1 |
| #3 | Value | 总结卡片 | 总结 | 1:1 |
```

---

## 下一步

大纲完成后:
1. 确认大纲结构是否满意
2. 执行 `/op-draft "CAMP-ID|Content-ID"` 撰写正文
