---
name: image-gen
description: 文生图调用技能，封装 AI 绘图工具的调用方式和最佳实践
---

# Image Generation - 文生图技能

## Purpose
提供 AI 绘图工具的调用指南和最佳实践，帮助生成高质量配图。

## Supported Tools

### 1. Midjourney

**调用方式**: Discord Bot 或 API

**提示词格式**:
```
/imagine prompt: [描述] --ar [比例] --q [质量] --v [版本]
```

**常用参数**:
| 参数 | 说明 | 示例 |
|------|------|------|
| --ar | 宽高比 | --ar 16:9, --ar 1:1, --ar 3:4 |
| --q | 质量 | --q 1 (快速), --q 2 (高质量) |
| --v | 版本 | --v 6, --v 5.2 |
| --s | 风格化程度 | --s 100 (默认), --s 250 (高) |
| --no | 排除元素 | --no text, watermark |

**示例**:
```
/imagine prompt: A minimalist workspace with developer desk,
flat design illustration, blue accent color,
clean composition, soft lighting,
high quality, professional --ar 16:9 --q 2 --v 6
```

### 2. DALL-E 3

**调用方式**: OpenAI API 或 ChatGPT

**提示词格式**: 自然语言描述

**尺寸选项**:
- 1024x1024 (正方形)
- 1792x1024 (横向)
- 1024x1792 (纵向)

**示例**:
```
Create a minimalist illustration of a developer's workspace.
The image should have a flat design style with blue accent colors.
Clean and professional look, suitable for a tech blog header.
```

### 3. Stable Diffusion

**调用方式**: 本地部署或云服务

**提示词格式**:
```yaml
Positive: [正向描述]
Negative: [排除元素]
Steps: 30-50
CFG Scale: 7-12
Sampler: DPM++ 2M Karras
```

**示例**:
```yaml
Positive: minimalist workspace, developer desk, flat design,
blue accent, clean, professional, soft lighting, high quality

Negative: text, watermark, blurry, low quality, realistic photo,
human face, cluttered, busy

Steps: 40
CFG Scale: 8
Sampler: DPM++ 2M Karras
Size: 1200x675
```

## 风格关键词库

### 极简风 (Minimal)
```
minimalist, clean, simple, uncluttered,
flat design, 2D illustration,
geometric shapes, negative space,
modern, professional
```

### 科技感 (Tech)
```
futuristic, digital, tech-inspired,
neon accents, holographic,
circuit patterns, data visualization,
cyber, matrix-style
```

### 手绘风 (Hand-drawn)
```
hand-drawn, sketch style,
organic lines, imperfect edges,
watercolor, ink illustration,
artistic, creative
```

### 专业商务 (Business)
```
professional, corporate,
clean typography, business,
infographic style, presentation,
polished, executive
```

## 质量提升技巧

### 1. 具体化描述
```yaml
❌ "A beautiful image about coding"
✅ "A developer's hands typing on a mechanical keyboard,
    close-up shot, warm desk lamp lighting,
    shallow depth of field"
```

### 2. 指定风格
```yaml
❌ "A workspace"
✅ "A minimalist workspace in flat design illustration style"
```

### 3. 添加氛围词
```yaml
氛围词:
  - 光线: soft lighting, golden hour, ambient
  - 情绪: peaceful, focused, energetic
  - 质感: smooth, textured, glossy
```

### 4. 使用排除词
```yaml
常用排除:
  - text, watermark, logo
  - blurry, low quality, pixelated
  - human face (如不需要)
  - cluttered, busy, chaotic
```

## 平台适配

### Twitter (16:9)
```
--ar 16:9
尺寸: 1200x675 px
特点: 横向构图，主体居中
```

### 小红书 (3:4)
```
--ar 3:4
尺寸: 1242x1660 px
特点: 竖向构图，上方留标题空间
```

### 正方图 (1:1)
```
--ar 1:1
尺寸: 1200x1200 px
特点: 居中构图，均衡布局
```

## 常见问题

### Q: 生成的图有文字怎么办？
A: 添加 `--no text, letters, words` 排除文字

### Q: 图片不够清晰？
A: 使用 `--q 2` (MJ) 或增加 Steps (SD)

### Q: 风格不一致？
A: 在所有提示词中使用相同的风格关键词

### Q: 需要透明背景？
A: 生成后使用 remove.bg 等工具处理

## 工作流建议

1. **从 prompts.md 获取提示词**
2. **选择合适的工具**
3. **生成多个变体**
4. **选择最佳结果**
5. **必要时后期调整**
6. **保存到 images/ 目录**
