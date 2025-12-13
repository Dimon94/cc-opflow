---
name: op-research
description: 执行选题调研。Usage: /op-research "CAMP-ID|Topic"
---

# /op-research - 选题调研

## User Input
$ARGUMENTS = "CAMP-ID|Topic"
示例: `/op-research "CAMP-001|独立开发者效率工具"`

---

## 执行流程

### 阶段 1: 入口检查

```yaml
验证:
  - CAMP_ID 格式正确
  - Campaign 目录存在 (如不存在则创建)
  - 全局配置存在 (BRAND_VOICE.md, AUDIENCE_PERSONA.md)
```

### 阶段 2: 调用 topic-researcher 代理

```yaml
代理: topic-researcher
输入:
  - Topic: 调研主题
  - AUDIENCE_PERSONA.md: 目标受众 (如存在)
  - BRAND_VOICE.md: 品牌定位 (如存在)

执行内容:
  1. 趋势调研 (WebSearch)
  2. 受众痛点分析
  3. 竞品内容分析
  4. 选题方向建议
```

### 阶段 3: 输出调研报告

**输出路径**: `opflow/campaigns/${CAMP_ID}/RESEARCH.md`

### 阶段 4: 状态更新

```yaml
更新 op_status.json:
  status: "research_complete"
  phases_completed: [..., "research"]
  next_action: "/op-strategy or /op-calendar"
```

---

## 输出预览

```markdown
# 选题调研报告: CAMP-001

## 趋势概览
- [趋势分析]

## 受众痛点
- [痛点分析]

## 竞品分析
- [竞品内容分析]

## 选题建议
| 优先级 | 选题 | 切入角度 | 目标平台 |
|--------|------|----------|----------|
| P1 | ... | ... | ... |
```

---

## 下一步

调研完成后:
1. 查看 RESEARCH.md 确认选题方向
2. 执行 `/op-calendar` 生成内容日历
