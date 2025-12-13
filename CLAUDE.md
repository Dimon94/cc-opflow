# CC-OpFlow 架构速览

目标：把运营工作流（OpFlow）作为独立工程交付；`.claude` 提供运行所需的基础设施与 op 组件，`opflow/` 承载产物工作区。

## 目录结构

```
.
├── .claude/                       # Claude Code 项目配置与运行基础设施
│   ├── settings.json              # 权限与 hooks 注册
│   ├── hooks/                     # 执行前/后守卫与追踪脚本
│   ├── rules/                     # 项目协作与写作/工程规范
│   ├── schemas/                   # 结构化文档 schema（含宪法 schema）
│   ├── guides/                    # 通用指南
│   ├── agents/                    # 运营专用 Agents（`op-*.md`）
│   ├── commands/                  # `/op-*` 命令入口（`op-*.md`）
│   ├── skills/                    # 运营技能库（`op-*/SKILL.md`）
│   ├── constitution/              # 运营宪法与平台规范（`op-*.md`）
│   ├── docs/templates/            # 运营文档模板（`op-*.md`）
│   └── scripts/                   # 命令依赖的落盘脚本（`op-*.sh`）
├── opflow/                        # 运营工作区（campaigns 与 SSOT）
│   ├── README.md                  # 工作区说明与命令手册
│   └── campaigns/                 # 每个 campaign 的产物目录
└── docs/design/CC-OpFlow_Design_Document.md  # 设计文档（蓝图）
```

## 关键依赖关系

- `.claude/commands/op-*.md` 调用 `.claude/scripts/op-*.sh` 来创建/校验/推进 `opflow/` 下的产物。
- `opflow/README.md` 是“操作手册 + 入口索引”，链接到 `.claude/constitution/op-*` 与 `.claude/skills/op-*`。
