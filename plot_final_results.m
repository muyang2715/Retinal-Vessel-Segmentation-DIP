%% ==================== 40_training.tif 三方法对比柱状图 ====================
clear; clc; close all;

% ---------- 数据定义 ----------
metricsNames = {'Accuracy', 'Sensitivity', 'Specificity', 'Dice', 'Jaccard'};

% 三个方法的指标值（行：方法，列：指标）
Hessian    = [0.9520, 0.7855, 0.9656, 0.7126, 0.5535];
Morphology = [0.9647, 0.6568, 0.9899, 0.7381, 0.5850];
Hybrid     = [0.9512, 0.8038, 0.9633, 0.7140, 0.5552];

% 组合矩阵（每列是一种指标）
data = [Hessian; Morphology; Hybrid]';
methodNames = {'Hessian', 'Morphology', 'Hybrid'};

% ---------- 绘图 ----------
figure('Position', [200 200 800 500]);
b = bar(data);

% 配色
b(1).FaceColor = [0.2 0.6 0.9];   % Hessian
b(2).FaceColor = [0.9 0.5 0.2];   % Morphology
b(3).FaceColor = [0.2 0.8 0.4];   % Hybrid

% 坐标轴与标注
set(gca, 'XTickLabel', metricsNames, 'FontSize', 12);
ylabel('Score', 'FontSize', 13);
title('Performance Comparison on 40\_training.tif', 'FontSize', 14);
legend(methodNames, 'Location', 'northeast', 'FontSize', 11);
grid on; box on;
ylim([0.45 1.05]);   % 留出 Sensitivity 较低时的显示空间

% 在柱顶标数值
for i = 1:numel(b)
    x = b(i).XEndPoints;
    y = b(i).YEndPoints;
    text(x, y, arrayfun(@(v) sprintf('%.4f', v), y, 'UniformOutput', false), ...
        'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom', 'FontSize', 9);
end

% ---------- 保存 ----------
saveDir = 'F:\MyRetinalProject\results';
if ~exist(saveDir, 'dir')
    mkdir(saveDir);
end
saveas(gcf, fullfile(saveDir, '40_training_comparison.png'));
fprintf('柱状图已保存至: %s\n', fullfile(saveDir, '40_training_comparison.png'));