# CC-OpFlow 工作区

> 这是 CC-OpFlow 运营工作流的工作区目录。
> 所有运营相关的文档和内容都存放在这里。

## 目录结构

```
opflow/
├── README.md                    # 本文件
├── BRAND_VOICE.md              # 品牌声音定义 (项目级 SSOT)
├── WRITING_STYLE.md            # 写作风格规范 (项目级 SSOT)
├── VISUAL_STYLE.md             # 视觉风格指南 (项目级 SSOT)
├── AUDIENCE_PERSONA.md         # 目标受众画像 (可选)
└── campaigns/                  # 运营活动目录
    └── CAMP-XXX/               # 单个活动周期
        ├── op_status.json      # 状态追踪
        ├── EXECUTION_LOG.md    # 事件日志
        ├── README.md           # 活动说明
        ├── RESEARCH.md         # 选题调研
        ├── STRATEGY.md         # 运营策略
        ├── CALENDAR.md         # 内容日历
        ├── TASKS.md            # 执行任务
        ├── content/            # 内容产物
        │   └── W01-POST-001/   # 单个内容包
        │       ├── OUTLINE.md  # 大纲
        │       ├── DRAFT.md    # 正文
        │       ├── twitter.md  # Twitter 变体
        │       ├── jike.md     # 即刻变体
        │       ├── REVIEW_LOG.md # 审核记录
        │       └── images/     # 配图
        │           ├── prompts.md  # 提示词
        │           └── *.png   # 生成的图片
        └── analytics/          # 数据分析
            └── ANALYTICS_REPORT.md
```

## 脚本调用

CC-OpFlow 使用脚本生成工作区结构（由本仓库 `.claude/scripts/` 驱动）:

| 脚本 | 用途 |
|------|------|
| `op-create-campaign.sh` | 创建活动目录结构 |
| `op-create-content.sh` | 创建内容包目录 |
| `op-check-op-prerequisites.sh` | 检查前置条件 |
| `op-validate-content.sh` | 验证内容合规性 |
| `op-mark-content-complete.sh` | 更新内容状态 |

脚本位置: `.claude/scripts/`

## 快速开始

### 1. 初始化项目级配置

首先定义品牌和风格:

```bash
/op-brand    # 定义品牌声音
/op-style    # 定义写作风格
/op-visual   # 定义视觉风格
```

### 2. 开始新的运营活动

一键启动完整流程:

```bash
/op-new "CAMP-001|Q1-BuildInPublic|独立开发效率工具"
```

或分步执行:

```bash
/op-research "CAMP-001|独立开发效率工具"  # 选题调研
/op-calendar "CAMP-001|2周"               # 生成日历
```

### 3. 内容创作循环

按 TASKS.md 中的任务执行:

```bash
/op-outline "CAMP-001|W01-POST-001"  # 生成大纲
/op-draft "CAMP-001|W01-POST-001"    # 撰写正文
/op-image "CAMP-001|W01-POST-001"    # 生成配图提示词
/op-review "CAMP-001|W01-POST-001"   # 审核内容
```

## 命令速查

| 命令 | 用途 | 示例 |
|------|------|------|
| `/op-new` | 一键启动 | `/op-new "CAMP-001\|Name\|Topic"` |
| `/op-brand` | 定义品牌 | `/op-brand` |
| `/op-style` | 定义风格 | `/op-style` |
| `/op-visual` | 定义视觉 | `/op-visual` |
| `/op-research` | 选题调研 | `/op-research "CAMP-001\|Topic"` |
| `/op-calendar` | 生成日历 | `/op-calendar "CAMP-001\|2周"` |
| `/op-outline` | 生成大纲 | `/op-outline "CAMP-001\|W01-POST-001"` |
| `/op-draft` | 撰写正文 | `/op-draft "CAMP-001\|W01-POST-001"` |
| `/op-image` | 配图提示词 | `/op-image "CAMP-001\|W01-POST-001"` |
| `/op-review` | 内容审核 | `/op-review "CAMP-001\|W01-POST-001"` |

## 相关文档

- [运营宪法](../.claude/constitution/op-constitution.md)
- [平台规范](../.claude/constitution/op-platform-guidelines.md)
- [编排器技能](../.claude/skills/op-orchestrator/SKILL.md)
