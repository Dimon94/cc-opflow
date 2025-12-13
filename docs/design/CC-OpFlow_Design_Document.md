# CC-OpFlow 运营工作流设计文档

> **Version**: v1.1.0 (Final Design)
> **Date**: 2025-12-12
> **Base System**: cc-devflow architecture
> **Target**: hit-refresh Operations (Build in Public + Content Marketing)

---

## 一、 核心架构 (Architecture)

### 1.1 设计理念
CC-OpFlow 是基于 Claude Code 的**命令驱动型运营工作流系统**。它将传统的"灵感-写作-发布"过程转化为结构化的工程流程：
1.  **文档驱动 (Document-Driven)**：所有策略、调研、日历、草稿均以 Markdown 文档沉淀，作为单一事实来源 (SSOT)。
2.  **日历即任务 (Calendar-as-Code)**：`CALENDAR.md` 是核心指挥棒，自动生成执行级的 `TASKS.md`。
3.  **分层代理 (Multi-Agent)**：将运营工作拆解为调研、策略、大纲、写作、配图、审核等独立工序。
4.  **宪法护栏 (Constitutional Guardrails)**：通过系统级约束确保内容的真实性、价值观一致性（反焦虑）和品牌调性。



### 1.2 核心产物链

```
【Project Level - 全局配置】
  /brand   → BRAND_VOICE.md    (品牌声音/人格)
  /audience → AUDIENCE_PERSONA.md (目标受众画像)
  /style   → WRITING_STYLE.md  (写作风格) + PROMO_STYLE.md (宣传风格)
  /visual  → VISUAL_STYLE.md   (视觉配图风格)

       ⬇ (作为 Context 注入所有流程)

【Campaign Level - 运营活动】
  /init    → 📂 opflow/campaigns/CAMP-001/
  /research → RESEARCH.md      (选题/竞品/趋势调研报告)
  /strategy → STRATEGY.md      (运营策略/目标/平台打法)
  /calendar → CALENDAR.md      (内容排期表)
                ⬇ (自动分解)
  /tasks   → TASKS.md          (执行任务清单: [ ] Write, [ ] Image...)

       ⬇ (Task 执行循环)

【Content Level - 单个内容单元】
  /outline → OUTLINE.md        (长文大纲/逻辑结构/配图思路)
  /draft   → DRAFT.md          (正文草稿 + 平台变体)
  /image   → images/prompts.md (AI绘画提示词) → images/*.png
  /review  → REVIEW_LOG.md     (审核记录)
  /publish → published/        (归档)
```

┌─────────────────────────────────────────────────────────────────────────────────┐
│                        CC-OpFlow 产物链 v1.1                                     │
├─────────────────────────────────────────────────────────────────────────────────┤
│                                                                                 │
│  【项目级 - 执行一次】                                                            │
│                                                                                 │
│  /brand         /audience       /style          /visual            │
│      │                  │                 │                  │                  │
│      ▼                  ▼                 ▼                  ▼                  │
│  ┌──────────┐    ┌───────────┐    ┌───────────┐      ┌───────────────┐         │
│  │BRAND_    │    │AUDIENCE_  │    │WRITING_   │      │VISUAL_STYLE.md│         │
│  │VOICE.md  │    │PERSONA.md │    │STYLE.md   │      │(配图风格指南)  │         │
│  └──────────┘    └───────────┘    │PROMO_     │      └───────────────┘         │
│                                   │STYLE.md   │                                 │
│                                   └───────────┘                                 │
│                                                                                 │
├─────────────────────────────────────────────────────────────────────────────────┤
│                                                                                 │
│  【活动级 - 每个运营活动执行】                                                     │
│                                                                                 │
│  /init        /research      /strategy       /calendar             │
│      │                │                 │                  │                    │
│      ▼                ▼                 ▼                  ▼                    │
│  ┌────────┐     ┌───────────┐    ┌───────────┐     ┌──────────────┐            │
│  │项目目录 │  →  │RESEARCH.md│ →  │STRATEGY.md│  →  │CALENDAR.md   │            │
│  │status│     │选题调研报告│    │运营策略   │     │(日历 + 任务)  │            │
│  └────────┘     └───────────┘    └───────────┘     └──────────────┘            │
│                                                           │                     │
│                                           ┌───────────────┼───────────────┐     │
│                                           ▼               ▼               ▼     │
│                                      ┌─────────┐    ┌─────────┐    ┌─────────┐ │
│                                      │ Week 1  │    │ Week 2  │    │ Week N  │ │
│                                      │ Tasks   │    │ Tasks   │    │ Tasks   │ │
│                                      └─────────┘    └─────────┘    └─────────┘ │
│                                                                                 │
├─────────────────────────────────────────────────────────────────────────────────┤
│                                                                                 │
│  【内容生产 - 按日历任务执行】                                                     │
│                                                                                 │
│  /outline       /draft        /image         /review               │
│      │                 │                │                  │                    │
│      ▼                 ▼                ▼                  ▼                    │
│  ┌───────────┐   ┌───────────┐   ┌───────────┐     ┌───────────┐              │
│  │OUTLINE.md │ → │DRAFT.md   │ → │images/    │  →  │审核通过    │              │
│  │(长文大纲)  │   │+ variants/│   │ hero.png  │     │           │              │
│  │(段落配图)  │   │ twitter/  │   │ p1.png    │     │           │              │
│  │           │   │ jike/     │   │ p2.png    │     │           │              │
│  │           │   │ blog/     │   │ cover.png │     │           │              │
│  └───────────┘   └───────────┘   └───────────┘     └───────────┘              │
│                                                           │                     │
│                                                           ▼                     │
│  /analytics    /publish                                                   │
│      │                │                                                         │
│      ▼                ▼                                                         │
│  ┌───────────┐   ┌───────────┐                                                 │
│  │ANALYTICS_ │ ← │published/ │                                                 │
│  │REPORT.md  │   │(发布存档)  │                                                 │
│  └───────────┘   └───────────┘                                                 │
│                                                                                 │
└─────────────────────────────────────────────────────────────────────────────────┘


---

## 二、 目录结构设计 (Directory Structure)

为保持结构易读且便于定位，运营相关组件统一使用 `op-` 前缀命名（不再使用中间 `op/` 文件夹）。

```text
.claude/
├── agents/                          # [Agents] 运营专用代理
│   ├── op-topic-researcher.md       # 选题调研
│   ├── op-content-strategist.md     # 策略与日历规划
│   ├── op-outline-architect.md      # 大纲架构师 (长文逻辑)
│   ├── op-copywriter.md             # 文案撰写
│   ├── op-image-prompter.md         # 配图提示词生成
│   ├── op-platform-adapter.md       # 平台适配 (Twitter/Jike/小红书)
│   ├── op-tone-checker.md           # 语气与宪法审核
│   └── op-analytics-reviewer.md     # 数据复盘
│
├── commands/                        # [Commands] 运营命令入口（`op-*.md` → `/op-*`）
│   ├── op-new.md                   # 一键启动流
│   ├── op-brand.md                 # 定义品牌 (Project级)
│   ├── op-style.md                 # 定义风格 (Project级)
│   ├── op-visual.md                # 定义视觉 (Project级)
│   ├── op-research.md              # 选题调研
│   ├── op-calendar.md              # 生成日历与任务
│   ├── op-outline.md               # 生成大纲
│   ├── op-draft.md                 # 生成草稿
│   ├── op-image.md                 # 生成配图
│   └── op-review.md                # 审核
│
├── skills/                          # [Skills] 运营技能库
│   ├── op-orchestrator/SKILL.md     # 流程编排器
│   ├── op-image-gen/SKILL.md        # 文生图调用技能
│   └── op-tone-guard/SKILL.md       # 语气护栏
│
├── docs/templates/                  # [Templates] 文档模板
│   ├── op-RESEARCH_TEMPLATE.md
│   ├── op-CALENDAR_TEMPLATE.md
│   ├── op-WRITING_STYLE_TEMPLATE.md
│   └── op-OUTLINE_TEMPLATE.md
│
├── constitution/                    # [Constitution] 运营宪法
│   ├── op-constitution.md           # 核心宪法
│   └── op-platform-guidelines.md    # 平台规范
│
└── settings.json                    # (需更新) 注册 op-hooks

opflow/                              # [Workspace] 运营工作区
├── BRAND_VOICE.md                   # 全局品牌定义
├── WRITING_STYLE.md                 # 全局写作风格
├── VISUAL_STYLE.md                  # 全局视觉风格
├── campaigns/
│   └── CAMP-001/                    # 单个活动/周期
│       ├── op_status.json           # 状态追踪
│       ├── RESEARCH.md              # 调研
│       ├── CALENDAR.md              # 日历
│       ├── TASKS.md                 # 任务 (由日历生成)
│       ├── content/                 # 内容产物
│       │   ├── W01-POST-001/        # 单个内容包
│       │   │   ├── OUTLINE.md       # 大纲 & 配图思路
│       │   │   ├── DRAFT.md         # 主稿
│       │   │   ├── twitter.md       # 推特变体
│       │   │   ├── jike.md          # 即刻变体
│       │   │   ├── images/          # 图片资源
│       │   │   │   ├── prompts.md   # 提示词
│       │   │   │   └── hero.png     # 生成图
│       │   │   └── status.json
│       │   └── ...
│       └── analytics/
```

---

## 三、 详细命令设计 (Commands)

### 3.1 项目级初始化

**`/brand` & `/style` & `/visual`**
*   **输入**: 交互式问答。
*   **处理**: `content-strategist` 分析并生成全局规范。
*   **产出**:
    *   `BRAND_VOICE.md`: 核心价值观（反效率、真实）、人格（思考者、构建者）。
    *   `WRITING_STYLE.md`: 语言偏好（中英混排规则）、叙事视角、词汇黑名单（禁止营销号词汇）。
    *   `VISUAL_STYLE.md`: 配图调性（极简、黑白、手绘风格、赛博朋克等）、色彩代码。

### 3.2 活动级流程

**`/research "CAMP-ID|Topic"`**
*   **Agent**: `topic-researcher`
*   **Actions**:
    1.  WebSearch 搜索相关领域热门话题。
    2.  分析目标受众（基于 `AUDIENCE_PERSONA.md`）的痛点。
    3.  分析竞品内容。
*   **产出**: `RESEARCH.md` (包含选题方向、差异化切入点)。

**`/calendar "CAMP-ID"`**
*   **Agent**: `content-strategist`
*   **Input**: `RESEARCH.md`, `STRATEGY.md`
*   **Actions**:
    1.  规划发布节奏（Weekly/Daily）。
    2.  生成内容矩阵（长文 vs 短贴 vs Thread）。
    3.  **关键**: 将日历项转化为 `TASKS.md` 中的 Todo Items。
*   **产出**:
    *   `CALENDAR.md`: 可视化排期。
    *   `TASKS.md`:
        ```markdown
        - [ ] Content: W01-POST-01 (Idea: 为什么放弃番茄钟)
          - [ ] Outline & Image Plan (Command: /outline)
          - [ ] Draft Main Text (Command: /draft)
          - [ ] Generate Images (Command: /image)
          - [ ] Platform Adaption
          - [ ] Review & Verify (Command: /review)
        ```

### 3.3 内容生产流程

**`/outline "CAMP-ID|Content-ID"`**
*   **Agent**: `outline-architect`
*   **Actions**:
    1.  设计文章架构（Hook -> Core -> Value -> Conclusion）。
    2.  规划**配图思路**：在哪个段落需要配图，配图目的是什么（解释概念/展示界面/营造氛围）。
*   **产出**: `OUTLINE.md` (包含文本大纲和 `Image Slots` 定义)。

**`/draft "CAMP-ID|Content-ID"`**
*   **Agent**: `copywriter` + `platform-adapter`
*   **Input**: `OUTLINE.md`, `WRITING_STYLE.md`
*   **Actions**:
    1.  撰写正文。
    2.  根据目标平台（Twitter/Jike/Blog）生成变体（Variants）。
*   **产出**: `DRAFT.md`, `twitter.md`, `jike.md`。

**`/image "CAMP-ID|Content-ID"`**
*   **Agent**: `image-prompter`
*   **Input**: `OUTLINE.md` (读取 Image Slots), `DRAFT.md`, `VISUAL_STYLE.md`
*   **Actions**:
    1.  为每个插图位生成 AI 绘画提示词（Prompt）。
    2.  针对不同平台调整宽高比（Twitter 16:9, 小红书 3:4）。
    3.  调用文生图工具（如 gemini-3-pro-image-preview 接口或模拟生成）。
*   **产出**: `images/prompts.md`, `images/*.png`。

---

## 四、 代理职责定义 (Agents)

| Agent | 角色 | 关键能力 | 工具权限 |
| :--- | :--- | :--- | :--- |
| **topic-researcher** | 猎手 | 抓取趋势、挖掘痛点、分析竞品 | WebSearch, WebFetch |
| **content-strategist** | 指挥官 | 制定策略、生成日历、分解任务 | Read, Write |
| **outline-architect** | 结构师 | **[核心]** 构建逻辑框架、规划配图位置 | Read, Write |
| **copywriter** | 作家 | 输出高质量文本、多平台适配 | Read, Write |
| **image-prompter** | 画师助手 | **[核心]** 将文本转化为视觉提示词，理解视觉风格 | Read, Write, ImageGen |
| **tone-checker** | 检察官 | 宪法审核、语气一致性检查、反焦虑审查 | Read (Guardrail) |

---

## 五、 运营宪法 (Op-Constitution)

> 将作为 `.claude/constitution/op-constitution.md` 存在，所有 Agent 必须遵守。

### Article I: 真实性与透明度 (Authenticity)
*   **No Fake Pros data**: 禁止虚构数据。
*   **Build in Public**: 承认失败和挑战，不仅仅分享成功。
*   **Source Citation**: 所有外部观点必须标注来源。

### Article II: 价值观一致性 (Value Alignment)
*   **Anti-Anxiety (反焦虑)**:
    *   禁止使用 *"不看后悔"*, *"最后机会"*, *"弯道超车"* 等 FOMO 话术。
    *   提倡 *"探索"*, *"思考"*, *"体验"* 等温和词汇。
*   **Long-termism**: 关注长期价值而非短期点击率。

### Article III: 平台规范 (Platform Compliance)
*   **Format Strictness**: 严格遵守各平台字数限制、Hashtag 规范、图片尺寸规范。
*   **Native Feel**: 内容必须感觉像是为该平台原生创作的，而非简单的复制粘贴。

---

## 六、 实施计划 (Implementation Roadmap)

1.  **Phase 1: 基础设施 (Day 1-2)**
    *   建立 `.claude/agents/` 等目录结构（使用 `op-` 前缀命名）。
    *   编写 `op-constitution.md`。
    *   实现项目级命令 `/brand`, `/style`。

2.  **Phase 2: 策划流 (Day 3-4)**
    *   实施 `topic-researcher` 和 `content-strategist`。
    *   实现 `/research` 和 `/calendar` (包含任务生成逻辑)。

3.  **Phase 3: 生产流 (Day 5-6)**
    *   实施 `outline-architect` (含配图规划) 和 `copywriter`。
    *   实施 `image-prompter` 和 `/image` 命令。

4.  **Phase 4: 审核与发布 (Day 7)**
    *   实施 `tone-checker` 护栏。
    *   全流程集成测试 `/new`。

---

> 此文档即刻作为构建 CC-OpFlow 的蓝图。无需修改，可直接用于后续的代码生成参考。
