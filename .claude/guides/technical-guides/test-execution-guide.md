# 内容校验与执行验证指南

## 概述

CC-OpFlow 中没有“代码测试驱动”的硬性流程要求；相应地，我们用**内容与工作区结构校验**来保证产物质量与可追溯性。

## 核心原则

### 1) 使用脚本做结构化校验
优先使用仓库内脚本校验工作区结构与关键文件：

```bash
# 项目级前置条件（SSOT 是否齐全等）
.claude/scripts/op-check-op-prerequisites.sh --check-ssot --json

# 活动级校验
.claude/scripts/op-check-op-prerequisites.sh --camp-id "CAMP-001" --json

# 内容合规性/引用/黑名单等校验（按命令调用方式）
.claude/scripts/op-validate-content.sh --camp-id "CAMP-001" --content-id "W01-POST-001" --json
```

### 2) 使用 `/op-review` 做最终质量闸
发布前必须经过 `/op-review`，并把结论写入 `REVIEW_LOG.md`，确保：
- 宪法合规（真实性、反焦虑、价值观）
- 平台规范合规（格式、字数、标签、图文）
- 品牌一致性（BRAND/STYLE/VISUAL）

### 3) 校验失败要“就地修复”
校验失败时，优先回到上一步产物修订，而不是在别处增加绕过规则的逻辑。

