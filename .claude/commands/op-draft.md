---
name: op-draft
description: 撰写内容正文。Usage: /op-draft "CAMP-ID|Content-ID"
scripts:
  prereq: .claude/scripts/op-check-op-prerequisites.sh
  mark_complete: .claude/scripts/op-mark-content-complete.sh
  validate: .claude/scripts/op-validate-content.sh
---

# /op-draft - 撰写正文

## User Input
$ARGUMENTS = "CAMP-ID|Content-ID"
示例: `/op-draft "CAMP-001|W01-POST-001"`

---

## 执行流程

### 阶段 1: 入口检查

**首先执行脚本**:
```bash
# 检查前置条件
.claude/scripts/op-check-op-prerequisites.sh \
  --camp-id "${CAMP_ID}" \
  --check-ssot \
  --json
```

```yaml
验证:
  - OUTLINE.md 存在 (必须先完成大纲)
  - BRAND_VOICE.md 存在
  - WRITING_STYLE.md 存在
```

### 阶段 2: 加载上下文

```yaml
必须加载:
  - OUTLINE.md: 内容结构
  - BRAND_VOICE.md: 品牌声音
  - WRITING_STYLE.md: 写作规范

可选加载:
  - RESEARCH.md: 背景资料
```

### 阶段 3: 调用 copywriter 代理

```yaml
代理: copywriter
输入:
  - OUTLINE.md: 大纲结构
  - BRAND_VOICE.md: 品牌定义
  - WRITING_STYLE.md: 风格规范

执行:
  1. 按大纲逐段扩写
  2. 保持品牌调性一致
  3. 遵守宪法约束 (反焦虑)
  4. 生成完整可发布内容
```

### 阶段 4: 生成平台变体

```yaml
代理: copywriter + platform-adapter
输出:
  - DRAFT.md: 主稿
  - twitter.md: Twitter Thread 版本
  - jike.md: 即刻帖子版本
```

### 阶段 5: 输出

**输出路径**: `opflow/campaigns/${CAMP_ID}/content/${CONTENT_ID}/`
- `DRAFT.md`
- `twitter.md`
- `jike.md`

### 阶段 6: 更新任务状态

**执行脚本**:
```bash
# 验证内容合规性
.claude/scripts/op-validate-content.sh \
  --camp-id "${CAMP_ID}" \
  --content-id "${CONTENT_ID}" \
  --json

# 如果验证通过，标记草稿完成
.claude/scripts/op-mark-content-complete.sh \
  --camp-id "${CAMP_ID}" \
  --content-id "${CONTENT_ID}" \
  --phase draft \
  --json
```

```yaml
在 TASKS.md 中标记:
  W01-POST-001:
    - [x] Outline ✓
    - [x] Draft ✓
    - [ ] Image
    - [ ] Review
```

---

## 输出预览: DRAFT.md

```markdown
# [文章标题]

[Hook - 开头段落，吸引读者...]

---

## [Core Section 1 标题]

[完整的第一节内容...]

📷 [配图位置: #1]

---

## [Core Section 2 标题]

[完整的第二节内容...]

---

## [Value - 总结]

[核心收获...]

📷 [配图位置: #3]

---

[Conclusion - 结尾...]
```

## 输出预览: twitter.md

```markdown
# Twitter Thread

### 1/ (Hook)
[强力开头] 🧵👇

### 2/
[核心点1]

### 3/
[核心点2]

...

### N/ (Close)
[总结 + CTA]
```

---

## 下一步

正文完成后:
1. 审阅 DRAFT.md 和平台变体
2. 执行 `/op-image "CAMP-ID|Content-ID"` 生成配图提示词
3. 生成配图后执行 `/op-review` 审核
