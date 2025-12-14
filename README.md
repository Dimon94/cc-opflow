# CC-OpFlow

> **把内容运营变成可执行的工作流** — 基于 Claude Code 的命令驱动型运营系统

告别"灵感来了写一篇"的随机创作，用结构化流程持续输出高质量内容。

---

## 这是什么？

CC-OpFlow 是一套**运营工作流编排系统**，将内容创作的完整链路（调研 → 策略 → 大纲 → 撰写 → 配图 → 审核）封装成可复用的 `/op-*` 命令。

**核心理念**：
- **命令驱动** — 每个环节对应一个命令，执行即产出
- **宪法护栏** — 内置反焦虑、反虚假数据的内容审核机制
- **多平台适配** — 一次创作，自动生成 Twitter/即刻/小红书等变体
- **Build in Public** — 为独立开发者、创作者设计的真诚分享工作流

---

## 快速开始

### 前置条件

1. 安装 [Claude Code CLI](https://docs.anthropic.com/en/docs/claude-code)
2. 克隆本仓库并进入目录

```bash
git clone https://github.com/Dimon94/cc-opflow.git
cd cc-opflow
```

### 3 分钟体验完整流程

**Step 1: 定义你的品牌声音**（仅需一次）

```
/op-brand
```
通过交互式问答，生成 `opflow/BRAND_VOICE.md` — 你的品牌人格定义。

**Step 2: 启动一个运营周期**

```
/op-new "CAMP-001|Q1内容计划|独立开发效率工具"
```

这个命令会：
- 创建 `opflow/campaigns/CAMP-001/` 目录结构
- 触发选题调研 → 生成 `RESEARCH.md`
- 生成内容日历 → `CALENDAR.md` + `TASKS.md`

**Step 3: 进入内容生产循环**

```
/op-outline "CAMP-001|W01-POST-001"   # 生成大纲
/op-draft "CAMP-001|W01-POST-001"     # 撰写正文 + 平台变体
/op-image "CAMP-001|W01-POST-001"     # 生成配图提示词
/op-review "CAMP-001|W01-POST-001"    # 宪法合规审核
```

每个命令独立可执行，也可以按顺序串联。

---

## 命令速查表

### 项目级命令（执行一次）

| 命令 | 用途 | 产出 |
|------|------|------|
| `/op-brand` | 定义品牌声音和人格 | `BRAND_VOICE.md` |
| `/op-style` | 定义写作风格规范 | `WRITING_STYLE.md` |
| `/op-visual` | 定义视觉风格指南 | `VISUAL_STYLE.md` |

### 活动级命令（每个运营周期）

| 命令 | 用途 | 产出 |
|------|------|------|
| `/op-new` | 一键启动完整流程 | 目录结构 + 调研 + 日历 |
| `/op-research` | 选题调研 | `RESEARCH.md` |
| `/op-calendar` | 生成内容日历 | `CALENDAR.md` + `TASKS.md` |

### 内容级命令（每篇内容）

| 命令 | 用途 | 产出 |
|------|------|------|
| `/op-outline` | 生成内容大纲 | `OUTLINE.md` |
| `/op-draft` | 撰写正文 | `DRAFT.md` + `twitter.md` + `jike.md` |
| `/op-image` | 生成配图提示词 | `images/prompts.md` |
| `/op-review` | 内容合规审核 | `REVIEW_LOG.md` |

---

## 工作流全景图

```
┌─────────────────────────────────────────────────────────────────┐
│                     项目级配置（一次性）                          │
│  /op-brand → /op-style → /op-visual                             │
└─────────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────────┐
│                     活动级规划（每个周期）                         │
│  /op-new ─→ /op-research ─→ /op-calendar                        │
│              ↓                  ↓                               │
│          RESEARCH.md    CALENDAR.md + TASKS.md                  │
└─────────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────────┐
│                     内容生产循环（每篇内容）                       │
│                                                                 │
│  /op-outline ──→ /op-draft ──→ /op-image ──→ /op-review        │
│       ↓              ↓             ↓             ↓              │
│   OUTLINE.md     DRAFT.md     prompts.md    REVIEW_LOG.md       │
│                  twitter.md                                     │
│                  jike.md                                        │
│                                                                 │
│                         ↓ 审核通过                               │
│                      发布到平台                                  │
└─────────────────────────────────────────────────────────────────┘
```

---

## 内置护栏：运营宪法

CC-OpFlow 内置了一套"运营宪法"（`.claude/constitution/op-constitution.md`），在内容审核环节自动检查：

### 禁止的内容

```
❌ 虚构数据（用户数、收入、增长率）
❌ FOMO 话术（"不看后悔"、"最后机会"、"弯道超车"）
❌ 焦虑营销（"内卷必备"、"卷王秘籍"、"躺赚"）
❌ 标题党（"震惊！"、"竟然！"、"居然！"）
❌ 贬低竞品或同行
```

### 鼓励的表达

```
✅ "探索"、"尝试"、"体验"
✅ "思考"、"反思"、"观察"
✅ "逐步"、"慢慢"、"持续"
✅ "也许"、"可能"、"个人觉得"
✅ "分享"、"交流"、"记录"
```

---

## 目录结构

```
cc-opflow/
├── .claude/                    # Claude Code 运行基础设施
│   ├── commands/op-*.md        # /op-* 命令定义
│   ├── agents/op-*.md          # 专业代理（调研、写作、审核等）
│   ├── constitution/           # 运营宪法与平台规范
│   ├── skills/                 # 技能库（编排器、语气护栏等）
│   ├── schemas/                # 结构化文档 Schema
│   ├── scripts/                # 命令依赖的执行脚本
│   └── docs/templates/         # 产出文档模板
│
└── opflow/                     # 运营工作区（你的产物）
    ├── BRAND_VOICE.md          # 品牌声音定义
    ├── WRITING_STYLE.md        # 写作风格规范
    ├── VISUAL_STYLE.md         # 视觉风格指南
    └── campaigns/              # 运营周期目录
        └── CAMP-001/
            ├── RESEARCH.md
            ├── CALENDAR.md
            ├── TASKS.md
            └── content/
                └── W01-POST-001/
                    ├── OUTLINE.md
                    ├── DRAFT.md
                    ├── twitter.md
                    └── images/
```

---

## 适用场景

- **独立开发者** — Build in Public，记录产品迭代过程
- **内容创作者** — 持续输出，保持调性一致
- **技术博主** — 将技术分享标准化、可复制
- **产品运营** — 多平台内容分发，统一管理

---

## 设计哲学

1. **命令即文档** — 每个 `/op-*` 命令自带完整执行流程说明
2. **约束即自由** — 宪法护栏让你专注内容本身，不担心踩坑
3. **产物可追溯** — 所有中间产物落盘，随时回溯修改
4. **渐进式采用** — 可以只用单个命令，也可以跑完整流程

---

## License

MIT

---

**CC-OpFlow** — 让内容创作像写代码一样可靠。
