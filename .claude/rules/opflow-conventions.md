# CC-OpFlow 工作流约定

> **类型**: 工作流约定 (Workflow Conventions)
> **适用**: CC-OpFlow 运营工作流（Campaign + Content）
> **层级**: Rules Layer (具体约定和格式)
> **前置**: 遵循 `.claude/constitution/op-constitution.md` 和 `.claude/rules/core-patterns.md`

---

## 🎯 核心约定

### CAMP-ID 格式规范
- **格式**: `CAMP-\d+`（例如: `CAMP-001`）
- **唯一性**: 在当前仓库范围内必须唯一
- **用途**: `opflow/campaigns/${campId}/` 作为单次活动周期的 SSOT

### 内容包 ID 格式规范
- **格式**: `W\d{2}-POST-\d{3}`（例如: `W01-POST-001`）
- **范围**: 必须位于某个 `CAMP-xxx` 下

### 命令参数格式
```bash
# 新建活动（必填：CAMP_ID|名称|主题）
/op-new "CAMP-001|Q1-BuildInPublic|独立开发效率工具"

# 选题调研（必填：CAMP_ID|主题）
/op-research "CAMP-001|独立开发效率工具"

# 内容日历（必填：CAMP_ID|周期）
/op-calendar "CAMP-001|2周"

# 内容生产（必填：CAMP_ID|内容包ID）
/op-outline "CAMP-001|W01-POST-001"
/op-draft   "CAMP-001|W01-POST-001"
/op-image   "CAMP-001|W01-POST-001"
/op-review  "CAMP-001|W01-POST-001"
```

---

## 📁 文件组织约定

### 工作区目录结构
```text
opflow/
├── BRAND_VOICE.md
├── WRITING_STYLE.md
├── VISUAL_STYLE.md
└── campaigns/
    └── CAMP-001/
        ├── op_status.json
        ├── EXECUTION_LOG.md
        ├── README.md
        ├── RESEARCH.md
        ├── STRATEGY.md
        ├── CALENDAR.md
        ├── TASKS.md
        ├── content/
        │   └── W01-POST-001/
        │       ├── OUTLINE.md
        │       ├── DRAFT.md
        │       ├── twitter.md
        │       ├── jike.md
        │       ├── REVIEW_LOG.md
        │       └── images/
        │           ├── prompts.md
        │           └── *.png
        └── analytics/
            └── ANALYTICS_REPORT.md
```

### 写入原则（SSOT）
- **项目级 SSOT**: `opflow/BRAND_VOICE.md`、`opflow/WRITING_STYLE.md`、`opflow/VISUAL_STYLE.md`
- **活动级 SSOT**: `opflow/campaigns/${campId}/` 下所有文档
- **执行记录**: 所有关键事件追加写入 `EXECUTION_LOG.md`

---

## 🌿 Git 约定（可选，但推荐）

### 分支命名
```bash
op/${campId}-${slug(name)}

# 示例
op/CAMP-001-q1-buildinpublic
```

### 提交信息
```text
docs(${campId}): ${summary}

# 示例
docs(CAMP-001): add research and calendar
```

