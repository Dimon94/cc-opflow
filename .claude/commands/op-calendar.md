---
name: op-calendar
description: 生成内容日历和任务清单。Usage: /op-calendar "CAMP-ID|Duration"
---

# /op-calendar - 生成内容日历

## User Input
$ARGUMENTS = "CAMP-ID|Duration"
示例: `/op-calendar "CAMP-001|2周"`

Duration 选项: 1周, 2周, 1个月, 自定义

---

## 执行流程

### 阶段 1: 入口检查

```yaml
验证:
  - RESEARCH.md 存在
  - STRATEGY.md 存在 (如不存在，先生成策略)
```

### 阶段 2: 生成策略 (如需要)

如果 STRATEGY.md 不存在:

```yaml
代理: content-strategist
输入:
  - RESEARCH.md
  - 用户目标 (询问)

输出: STRATEGY.md
```

### 阶段 3: 生成日历

```yaml
代理: content-strategist
输入:
  - STRATEGY.md
  - Duration (时间范围)

执行:
  1. 规划发布节奏
  2. 分配内容到日期
  3. 生成内容矩阵
```

### 阶段 4: 生成任务清单

```yaml
任务分解:
  每个内容单元包含:
    - [ ] Outline (大纲)
    - [ ] Draft (正文)
    - [ ] Image (配图)
    - [ ] Review (审核)
    - [ ] Publish (发布)
```

### 阶段 5: 输出

**输出文件**:
- `opflow/campaigns/${CAMP_ID}/CALENDAR.md`
- `opflow/campaigns/${CAMP_ID}/TASKS.md`

**创建内容目录**:
```
opflow/campaigns/${CAMP_ID}/content/
├── W01-POST-001/
├── W01-POST-002/
├── W02-POST-001/
└── ...
```

---

## 输出预览: CALENDAR.md

```markdown
# 内容日历: CAMP-001

## Week 1
| 日期 | 平台 | 类型 | 主题 |
|------|------|------|------|
| Mon | Twitter | Thread | [选题A] |
| Wed | 即刻 | 帖子 | [选题A变体] |
| Fri | Blog | 长文 | [选题A深度版] |

## Week 2
...
```

## 输出预览: TASKS.md

```markdown
# 内容执行任务: CAMP-001

## W01-POST-001: [主题]
- [ ] Outline → /op-outline
- [ ] Draft → /op-draft
- [ ] Image → /op-image
- [ ] Review → /op-review
- [ ] Publish

## W01-POST-002: [主题]
...
```

---

## 下一步

日历生成后:
1. 查看 TASKS.md 中的任务列表
2. 按顺序执行内容创作:
   - `/op-outline "CAMP-ID|Content-ID"`
   - `/op-draft "CAMP-ID|Content-ID"`
   - `/op-image "CAMP-ID|Content-ID"`
   - `/op-review "CAMP-ID|Content-ID"`
