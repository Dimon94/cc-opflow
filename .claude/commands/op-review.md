---
name: op-review
description: 审核内容合规性。Usage: /op-review "CAMP-ID|Content-ID"
scripts:
  prereq: .claude/scripts/op-check-op-prerequisites.sh
  validate: .claude/scripts/op-validate-content.sh
  mark_complete: .claude/scripts/op-mark-content-complete.sh
---

# /op-review - 内容审核

## User Input
$ARGUMENTS = "CAMP-ID|Content-ID"
示例: `/op-review "CAMP-001|W01-POST-001"`

---

## 执行流程

### 阶段 1: 入口检查

**首先执行脚本**:
```bash
# 检查前置条件
.claude/scripts/op-check-op-prerequisites.sh --camp-id "${CAMP_ID}" --json

# 执行内容验证（宪法合规检查）
.claude/scripts/op-validate-content.sh \
  --camp-id "${CAMP_ID}" \
  --content-id "${CONTENT_ID}" \
  --json
```

```yaml
验证:
  - DRAFT.md 存在
  - 平台变体存在 (twitter.md, jike.md 等)
```

### 阶段 2: 加载审核标准

```yaml
加载:
  - .claude/constitution/op-constitution.md: 运营宪法
  - opflow/BRAND_VOICE.md: 品牌定义
  - .claude/constitution/op-platform-guidelines.md: 平台规范
```

### 阶段 3: 调用 tone-checker 代理

```yaml
代理: tone-checker
输入:
  - 所有待审核文件
  - 宪法和品牌文档

审核项:
  Article I: 真实性检查
    - 数据来源
    - 无虚构内容

  Article II: 反焦虑检查
    - 违禁词扫描
    - 语气审核

  Article III: 平台合规
    - 字数限制
    - 格式规范

  Article IV: 品牌一致性
    - 调性检查
    - 语气匹配

  Article V: 内容质量
    - 完整性
    - 价值评估
```

### 阶段 4: 生成审核报告

**输出路径**: `opflow/campaigns/${CAMP_ID}/content/${CONTENT_ID}/REVIEW_LOG.md`

### 阶段 5: 返回结果

**如果审核通过，执行脚本**:
```bash
# 标记审核完成
.claude/scripts/op-mark-content-complete.sh \
  --camp-id "${CAMP_ID}" \
  --content-id "${CONTENT_ID}" \
  --phase review \
  --json
```

```yaml
结果类型:
  PASS: 审核通过，可以发布
  WARN: 建议修改，可以发布
  BLOCK: 必须修改，阻止发布
```

---

## 输出预览

```markdown
# 内容审核报告: W01-POST-001

## 审核结果: PASS / WARN / BLOCK

---

## Article I: 真实性
| 检查项 | 结果 | 说明 |
|--------|------|------|
| 数据有来源 | ✓ | |
| 无虚构数据 | ✓ | |

## Article II: 反焦虑
### 违禁词扫描
| 位置 | 词汇 | 建议替换 |
|------|------|----------|
| DRAFT.md L23 | "不看后悔" | "值得一看" |

## Article III: 平台合规
| 平台 | 字数 | 限制 | 结果 |
|------|------|------|------|
| Twitter | 256 | 280 | ✓ |
| 即刻 | 420 | 500 | ✓ |

---

## 问题汇总

### 必须修改 (BLOCK)
无

### 建议修改 (WARN)
1. DRAFT.md L23: "不看后悔" → "值得一看"

---

## 下一步
- PASS → 可以发布
- WARN → 建议修改后发布
- BLOCK → 必须修改后重新审核
```

---

## 审核后操作

### 如果 PASS
内容已通过审核，可以:
1. 准备发布
2. 记录发布时间和平台

### 如果 WARN
建议修改:
1. 根据建议修改内容
2. 可以选择修改后发布或直接发布

### 如果 BLOCK
必须修改:
1. 根据问题列表修改内容
2. 重新执行 `/op-review` 复审
3. 通过后方可发布

---

## 相关命令

- `/op-draft` - 如需重写正文
- `/op-outline` - 如需调整结构
