---
name: op-image
description: 生成配图提示词。Usage: /op-image "CAMP-ID|Content-ID"
scripts:
  prereq: .claude/scripts/op-check-op-prerequisites.sh
  mark_complete: .claude/scripts/op-mark-content-complete.sh
---

# /op-image - 生成配图提示词

## User Input
$ARGUMENTS = "CAMP-ID|Content-ID"
示例: `/op-image "CAMP-001|W01-POST-001"`

---

## 执行流程

### 阶段 1: 入口检查

**首先执行脚本**:
```bash
# 检查前置条件
.claude/scripts/op-check-op-prerequisites.sh \
  --camp-id "${CAMP_ID}" \
  --json
```

```yaml
验证:
  - OUTLINE.md 存在 (获取配图位置)
  - DRAFT.md 存在 (获取内容上下文)
  - VISUAL_STYLE.md 存在 (获取视觉风格)
```

### 阶段 2: 加载上下文

```yaml
必须加载:
  - OUTLINE.md: 配图位置和目的
  - DRAFT.md: 内容上下文
  - VISUAL_STYLE.md: 视觉风格指南

提取信息:
  - 配图清单 (位置、类型、目的)
  - 平台规格要求
  - 风格关键词
```

### 阶段 3: 调用 image-prompter 代理

```yaml
代理: image-prompter
输入:
  - 配图清单: 从 OUTLINE.md 提取
  - 内容上下文: 从 DRAFT.md 获取
  - 风格规范: 从 VISUAL_STYLE.md 获取

执行:
  1. 为每个配图位生成提示词
  2. 针对不同平台调整尺寸/比例
  3. 包含正向和负向提示词
  4. 提供工具使用建议
```

### 阶段 4: 输出

**输出路径**: `opflow/campaigns/${CAMP_ID}/content/${CONTENT_ID}/images/prompts.md`

### 阶段 5: 更新任务状态

**执行脚本**:
```bash
# 标记配图完成
.claude/scripts/op-mark-content-complete.sh \
  --camp-id "${CAMP_ID}" \
  --content-id "${CONTENT_ID}" \
  --phase image \
  --json
```

```yaml
在 TASKS.md 中标记:
  W01-POST-001:
    - [x] Outline ✓
    - [x] Draft ✓
    - [x] Image ✓ (提示词已生成)
    - [ ] Review
```

---

## 输出预览

```markdown
# 配图提示词: W01-POST-001

## 风格基准
- 主色调: #3B82F6
- 风格: minimal, flat design
- 禁止: 人脸、低质量

---

## 配图 #1: Hero 图

**中文描述**:
一个简洁的程序员工作场景...

**English Prompt**:
A minimalist workspace with a developer's desk,
clean flat design, blue accent color,
centered composition, soft lighting,
high quality, professional,
--ar 16:9 --q 2

**参数**:
- 比例: 16:9
- 尺寸: 1200×675
- 工具: Midjourney

---

## 配图 #2: 概念图
...

## 配图 #3: 总结卡片
...
```

---

## 下一步

提示词生成后:
1. 使用提示词在 AI 绘图工具中生成图片
2. 将生成的图片保存到 `images/` 目录
3. 执行 `/op-review "CAMP-ID|Content-ID"` 进行审核
