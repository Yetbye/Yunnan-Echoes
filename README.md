# Yunnan Echoes — 云迹

用Swift Playgrounds构建一座随身携带的云南文化记忆博物馆

## 项目简介

本项目通过**交互式叙事 + 轻量级3D + 手绘动画 + 地理时间轴**，让用户在3分钟内沉浸式体验云南某一文化片段（如一位白族老匠人制作油纸伞的过程），并激发其对非遗保护的共情与行动意愿。

## 功能模块

### 1. 鹤庆油纸伞工坊 — 白族匠心模拟器
- 选竹制骨：滑动选择不同弧度的竹条
- 糊宣纸：用手指刷胶覆盖宣纸
- 手绘纹样：拖拽传统纹样到伞面
- 上桐油：倾斜设备模拟桐油流淌

### 2. 建水纸马印梦 — 彝族祈福版画创作
- 选择主题：祈福/驱邪/庆丰
- 雕刻模式：在虚拟木板上刻出图案
- 印刷模式：应用滤镜生成纸马
- 聆听故事：听非遗传承人口述史

### 3. 茶马古道时光卷轴 — 马帮记忆地图
- 横向滚动时间轴（1700-1950年）
- 点击驿站节点探索
- 环境音与老照片展示
- 哀牢山隐藏彩蛋

## 技术栈

- SwiftUI + Combine
- Core Motion（重力感应）
- Core Image（图像滤镜）
- AVFoundation（音频播放）
- Canvas/Core Graphics（动态绘制）

## 运行要求

- iOS 16.0+
- Swift Playgrounds 4.4+ 或 Xcode 15.0+
- 支持设备：iPhone、iPad

## 项目结构

```
Yunnan Echoes/
├── YunnanEchoesApp.swift      # App入口
├── ContentView.swift          # 主界面
├── Models/                    # 数据模型
├── Views/                     # 视图层
│   ├── MainMapView.swift
│   ├── UmbrellaWorkshop/      # 油纸伞模块
│   ├── PaperHorsePrint/       # 纸马模块
│   └── TeaHorseScroll/        # 茶马古道模块
├── ViewModels/                # 视图模型
├── Services/                  # 服务层
├── Extensions/                # 扩展
└── Resources/                 # 资源文件
```

## 作者

Yunnan Echoes Team

## 许可证

MIT License
