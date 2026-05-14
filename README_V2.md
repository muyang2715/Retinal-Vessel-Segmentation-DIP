# Retinal Vessel Segmentation - Hybrid DIP Approach

![Version](https://img.shields.io/badge/Version-v4.0_Final-blue)
![Language](https://img.shields.io/badge/Language-MATLAB-orange)
![Dataset](https://img.shields.io/badge/Dataset-DRIVE-brightgreen)

## 📌 项目简介
本项目为《数字图像处理》课程的期中/期末综合工程实践。项目基于纯传统数字图像处理（DIP）框架，针对眼底视网膜微血管分割这一复杂医学图像任务，提出并实现了一种**融合分数阶 Hessian 滤波与数学形态学（Hybrid Method）**的视网膜血管提取系统。

本项目不依赖任何深度学习模型，旨在探索传统特征提取算子在极端不平衡医学图像中的性能边界。

## 🚀 核心创新与算法演进 (Ablation Study)
针对视网膜血管极其微小且背景光照不均（存在视盘强边缘、虎纹背景等干扰）的痛点，本项目进行了深度的算法消融实验：

- **Baseline 1 (Hessian):** 采用多尺度 Hessian 滤波提取管状特征。敏感度高，但极易在视盘边缘与背景低频噪声处产生大面积假阳性。
- **Baseline 2 (Morphology):** 采用经典的顶帽/底帽变换。特异性极高，但对末端毛细血管不敏感，漏诊严重。
- **Hybrid V4.0 (最终版):** 提出**“逻辑并集 + 大尺度形态学切除术”**。首先取两者并集以最大化召回率（Sensitivity）；随后利用 `imopen` 与大尺寸结构元素（Disk, R=7），利用血管与伪影的**尺度先验差异**，精准切除由 Hessian 引起的非管状大块“溃堤”红斑，最后结合连通域面积过滤消除碎屑。

## 📊 定量评估结果 (DRIVE Training Set - 20 Images)

| 算法模型          | Accuracy (准确率) | Sensitivity (敏感度) | Specificity (特异性) | Dice 系数   |
| :---------------- | :---------------- | :------------------- | :------------------- | :---------- |
| **Hessian**       | 0.9423            | 0.7174               | 0.9638               | 0.6841      |
| **Morphology**    | 0.9511            | 0.5721               | **0.9873**           | 0.6620      |
| **Hybrid (V4.0)** | 0.9401            | **0.7333**           | 0.9599               | **0.6812*** |

> ***讨论与权衡 (Trade-off):** Hybrid V4.0 达到了全场最高的敏感度（0.7333），极其有效地抓取了微小毛细血管。在医疗辅助初筛中，降低漏诊（假阴性）的价值远大于轻微的误诊（假阳性）。Hybrid 方法在抑制大面积崩溃的同时，保留了最完整的血管拓扑结构。

## 📂 项目目录结构
```text
Retinal_Vessel_Project/
├── baselines/                 % 存放原始开源参考代码的底层算子
│   ├── ashkan_morphology/     % 经典形态学核心函数
│   └── mukeshdelu/            % Hessian滤波核心函数
├── data/                      % 数据集目录
│   └── DRIVE/                 % 包含 images 和 1st_manual (Ground Truth)
├── results/                   % 自动生成的测试报告与CSV报表
├── main.m                     % GUI 与单张图像调试主程序
├── batch_comparison.m         % 自动化批量测试与评估脚本（跑20张图生成表格）
├── plot_final_results.m       % 学术柱状图表生成器
├── run_hessian_method.m       % Hessian 方法封装接口
├── run_morphology_method.m    % 形态学方法封装接口
├── run_hybrid_method.m        % 核心！Hybrid V4.0 算法实现
└── compute_metrics.m          % 评价指标计算引擎