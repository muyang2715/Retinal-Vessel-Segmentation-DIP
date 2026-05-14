function metrics = compute_metrics(seg, gt)
% 计算视网膜血管分割常用评价指标

% 确保是二值图像
seg = logical(seg > 0);
gt  = logical(gt > 0);

% 计算混淆矩阵
TP = sum(seg(:) & gt(:));
TN = sum(~seg(:) & ~gt(:));
FP = sum(seg(:) & ~gt(:));
FN = sum(~seg(:) & gt(:));

% 计算指标
metrics.Accuracy    = (TP + TN) / (TP + TN + FP + FN);
metrics.Sensitivity = TP / (TP + FN);     % 召回率（对血管的检测能力）
metrics.Specificity = TN / (TN + FP);
metrics.Precision   = TP / (TP + FP);
metrics.Dice        = 2*TP / (2*TP + FP + FN);   % 也叫 F1-score
metrics.Jaccard     = TP / (TP + FP + FN);        % IoU

% 显示结果
fprintf('=== 评价指标 ===\n');
fprintf('Accuracy:    %.4f\n', metrics.Accuracy);
fprintf('Sensitivity: %.4f\n', metrics.Sensitivity);
fprintf('Specificity: %.4f\n', metrics.Specificity);
fprintf('Dice:        %.4f\n', metrics.Dice);
fprintf('Jaccard:     %.4f\n', metrics.Jaccard);

end