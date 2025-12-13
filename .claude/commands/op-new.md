---
name: op-new
description: 一键启动运营流程。Usage: /op-new "CAMP-ID|Campaign Name|Topic"
scripts:
  prereq: .claude/scripts/op-check-op-prerequisites.sh
  create: .claude/scripts/op-create-campaign.sh
  validate: .claude/scripts/op-validate-content.sh
---

# /op-new - 一键启动运营流程

## User Input
$ARGUMENTS = "CAMP-ID|Campaign Name|Topic"
示例: `/op-new "CAMP-001|Q1-BuildInPublic|独立开发效率工具"`

---

## 执行流程

### 阶段 1: 参数解析与初始化

**首先执行脚本**:
```bash
# 检查前置条件
.claude/scripts/op-check-op-prerequisites.sh --check-ssot --json

# 创建活动目录结构
.claude/scripts/op-create-campaign.sh "${CAMP_ID}" \
  --name "${CAMP_NAME}" \
  --topic "${TOPIC}" \
  --json
```

```yaml
解析输入:
  CAMP_ID: 从参数提取 (如 CAMP-001)
  CAMP_NAME: Campaign 名称
  TOPIC: 调研主题

创建目录结构:
  opflow/campaigns/${CAMP_ID}/
  ├── op_status.json          # 状态追踪
  ├── EXECUTION_LOG.md        # 事件日志
  ├── README.md               # 活动说明
  ├── RESEARCH.md             # (待生成)
  ├── STRATEGY.md             # (待生成)
  ├── CALENDAR.md             # (待生成)
  ├── TASKS.md                # (待生成)
  ├── content/                # 内容目录
  └── analytics/              # 数据分析目录
```

### 阶段 2: 检查全局配置

```yaml
检查项目级文件:
  必需:
    - opflow/BRAND_VOICE.md
    - opflow/WRITING_STYLE.md

  推荐:
    - opflow/VISUAL_STYLE.md
    - opflow/AUDIENCE_PERSONA.md

如果缺失:
  → 提示先执行 /op-brand, /op-style, /op-visual
```

### 阶段 3: 顺序执行完整流程

```yaml
流程编排:
  1. /op-research "${CAMP_ID}|${TOPIC}"
     → 生成 RESEARCH.md

  2. (用户确认选题方向)

  3. /op-strategy "${CAMP_ID}"
     → 生成 STRATEGY.md

  4. /op-calendar "${CAMP_ID}|2周"
     → 生成 CALENDAR.md + TASKS.md

  5. 提示用户开始内容创作循环
```

### 阶段 4: 状态更新

```yaml
更新 op_status.json:
  {
    "camp_id": "CAMP-001",
    "camp_name": "Q1-BuildInPublic",
    "status": "calendar_ready",
    "created_at": "2025-12-12T10:00:00Z",
    "phases_completed": ["init", "research", "strategy", "calendar"],
    "next_action": "Start content creation with /op-outline"
  }
```

---

## 输出

### 创建的文件

```
opflow/campaigns/CAMP-001/
├── op_status.json
├── RESEARCH.md
├── STRATEGY.md
├── CALENDAR.md
├── TASKS.md
├── content/
└── analytics/
```

### 返回信息

```markdown
## ✅ Campaign 初始化完成

**Campaign ID**: CAMP-001
**名称**: Q1-BuildInPublic
**状态**: 日历已就绪

### 已生成文档
- [x] RESEARCH.md - 选题调研
- [x] STRATEGY.md - 运营策略
- [x] CALENDAR.md - 内容日历
- [x] TASKS.md - 执行任务

### 下一步
查看 TASKS.md 中的任务列表，使用以下命令开始内容创作:

1. `/op-outline "CAMP-001|W01-POST-001"` - 生成大纲
2. `/op-draft "CAMP-001|W01-POST-001"` - 撰写正文
3. `/op-image "CAMP-001|W01-POST-001"` - 生成配图
4. `/op-review "CAMP-001|W01-POST-001"` - 审核内容
```

---

## 错误处理

| 错误情况 | 处理方式 |
|----------|----------|
| 参数格式错误 | 提示正确格式 |
| CAMP_ID 已存在 | 询问是否覆盖或使用新 ID |
| 缺少全局配置 | 阻止并提示先初始化 |

---

## 相关命令

- `/op-brand` - 定义品牌声音
- `/op-style` - 定义写作风格
- `/op-visual` - 定义视觉风格
- `/op-research` - 单独执行调研
- `/op-calendar` - 单独执行日历生成
