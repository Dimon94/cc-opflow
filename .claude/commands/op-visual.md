---
name: op-visual
description: 定义视觉配图风格。Usage: /op-visual (交互式)
---

# /op-visual - 定义视觉风格

## User Input
$ARGUMENTS = "(交互式)"

---

## 执行流程

### 阶段 1: 收集视觉偏好

```yaml
问题 1: 整体风格
  "你偏好什么样的视觉风格？"
  选项:
    - 极简扁平 (Flat & Minimal)
    - 科技感 (Tech & Futuristic)
    - 手绘插画 (Hand-drawn & Illustration)
    - 照片写实 (Photography & Realistic)
    - 复古怀旧 (Retro & Vintage)

问题 2: 色彩偏好
  "你的品牌主色调是什么？"
  示例: "#3B82F6 蓝色"

问题 3: 配色方案
  "偏好什么类型的配色？"
  选项:
    - 单色系 (Monochrome)
    - 互补色 (Complementary)
    - 柔和色 (Pastel)
    - 高对比 (High Contrast)

问题 4: 图像元素
  "配图中常见的元素是什么？"
  示例: "代码、终端、工作台、咖啡"

问题 5: 禁止元素
  "配图中要避免什么元素？"
  示例: "人脸特写、过于卡通的元素"
```

### 阶段 2: 生成 VISUAL_STYLE.md

**输出路径**: `opflow/VISUAL_STYLE.md`

---

## 输出模板: VISUAL_STYLE.md

```markdown
# Visual Style - 视觉风格指南

**创建日期**: {{DATE}}
**最后更新**: {{DATE}}
**状态**: Active

---

## 一、风格定位

### 1.1 整体风格
**主风格**: {{PRIMARY_STYLE}}
**风格关键词**: minimal, clean, modern, professional

### 1.2 风格描述
[详细描述视觉风格的特点和感觉]

### 1.3 参考示例
| 类型 | 参考 | 说明 |
|------|------|------|
| 整体调性 | [参考链接/描述] | [说明] |
| 配图风格 | [参考链接/描述] | [说明] |

---

## 二、色彩系统

### 2.1 品牌色

| 色彩 | HEX | RGB | 用途 |
|------|-----|-----|------|
| 主色 | #3B82F6 | 59, 130, 246 | 主要强调、按钮 |
| 辅助色 | #10B981 | 16, 185, 129 | 成功、正向 |
| 强调色 | #F59E0B | 245, 158, 11 | 警示、注意 |

### 2.2 中性色

| 色彩 | HEX | 用途 |
|------|-----|------|
| 深灰 | #1F2937 | 正文文字 |
| 中灰 | #6B7280 | 次要文字 |
| 浅灰 | #F3F4F6 | 背景 |
| 白色 | #FFFFFF | 主背景 |

### 2.3 配色方案

**主配色**: 蓝-白-灰
```
主色 #3B82F6 (10%)
背景 #FFFFFF (70%)
灰色 #F3F4F6 (20%)
```

**辅助配色**: 单色渐变
```
深蓝 → 浅蓝 → 白
```

---

## 三、图像规范

### 3.1 图像类型

| 类型 | 使用场景 | 风格要求 |
|------|----------|----------|
| Hero 图 | 文章封面 | 简洁、主题明确 |
| 概念图 | 解释概念 | 清晰、信息优先 |
| 流程图 | 展示步骤 | 线条简洁、层次清晰 |
| 截图 | 展示界面 | 清晰、有标注 |
| 插画 | 营造氛围 | 符合整体风格 |

### 3.2 图像尺寸

| 平台 | 类型 | 比例 | 尺寸建议 |
|------|------|------|----------|
| Twitter | 单图 | 16:9 | 1200×675 |
| Twitter | 正方图 | 1:1 | 1200×1200 |
| 即刻 | 默认 | 1:1 | 1200×1200 |
| 小红书 | 封面 | 3:4 | 1242×1660 |
| Blog | Hero | 16:9 | 1200×675 |

### 3.3 图像质量

```yaml
要求:
  - 分辨率: ≥72 DPI (web), ≥150 DPI (打印)
  - 格式: PNG (透明背景), JPG (照片), SVG (图标)
  - 大小: ≤500KB (web 优化)
  - 清晰度: 无模糊、无像素化
```

---

## 四、排版规范

### 4.1 字体

**中文字体**:
- 首选: 思源黑体 / Noto Sans SC
- 备选: PingFang SC / Microsoft YaHei

**英文字体**:
- 首选: Inter / SF Pro
- 代码: Fira Code / JetBrains Mono

### 4.2 配图文字

```yaml
标题文字:
  - 字号: 24-48px
  - 字重: Bold (700)
  - 颜色: 主色或深灰

正文文字:
  - 字号: 14-18px
  - 字重: Regular (400)
  - 颜色: 深灰

标注文字:
  - 字号: 12-14px
  - 字重: Regular (400)
  - 颜色: 中灰
```

---

## 五、元素规范

### 5.1 常用元素

| 元素 | 风格 | 使用场景 |
|------|------|----------|
| 图标 | 线性/填充 | UI 示意 |
| 箭头 | 简洁、直线 | 流程指示 |
| 边框 | 圆角 8px | 容器、卡片 |
| 阴影 | 柔和阴影 | 层次区分 |

### 5.2 推荐元素

```yaml
场景相关:
  - 代码编辑器界面
  - 终端/命令行
  - 工作台/桌面
  - 咖啡/笔记本

抽象元素:
  - 几何图形
  - 渐变背景
  - 网格/点阵
```

### 5.3 禁止元素

```yaml
禁止使用:
  ❌ 人脸特写 (隐私考虑)
  ❌ 过于卡通的元素 (与专业调性不符)
  ❌ 低质量素材
  ❌ 版权不明图片
  ❌ 过于复杂的装饰
  ❌ 夸张的 3D 效果
```

---

## 六、AI 绘图指南

### 6.1 通用提示词模板

```
[主题描述],
[风格]: minimal, flat design, clean,
[颜色]: {{PRIMARY_COLOR}} accent, white background,
[构图]: centered, balanced,
[质量]: high quality, professional,
--ar [比例] --q 2
```

### 6.2 风格关键词

**极简风**:
```
minimalist, clean, simple, uncluttered,
flat design, 2D illustration,
geometric shapes, negative space
```

**科技感**:
```
futuristic, digital, tech-inspired,
neon accents, holographic,
circuit patterns, data visualization
```

### 6.3 负面提示词

```
--no text, watermark, logo,
realistic photo, human face,
cluttered, busy, complex,
low quality, blurry
```

---

## 七、一致性检查

### 配图审核清单

- [ ] 色调符合品牌色
- [ ] 风格与整体一致
- [ ] 无禁止元素
- [ ] 尺寸符合平台要求
- [ ] 质量足够清晰
- [ ] 无版权问题

---

**此文档为 CC-OpFlow 视觉风格的 Single Source of Truth**
```

---

## 相关命令

- `/op-brand` - 定义品牌声音
- `/op-style` - 定义写作风格
- `/op-image` - 生成配图提示词
