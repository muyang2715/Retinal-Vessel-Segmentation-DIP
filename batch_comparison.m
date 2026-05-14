%% ====================== 批量对比实验 - 三模型消融实验 ======================
clear; clc; close all;
projectRoot = 'F:\MyRetinalProject';
addpath(genpath(projectRoot));
dataRoot = fullfile(projectRoot, 'data', 'DRIVE');
trainImageDir = fullfile(dataRoot, 'training', 'images');
trainGtDir    = fullfile(dataRoot, 'training', '1st_manual');

% 获取所有训练图像
imageFiles = dir(fullfile(trainImageDir, '*_training.tif'));
fprintf('找到 %d 张训练图像，开始批量测试 (Hessian vs Morphology vs Hybrid)...\n\n', length(imageFiles));
numImages = length(imageFiles);

results = table();

%% ==================== 批量处理 ====================
for i = 1:numImages
    imgName = imageFiles(i).name;
    fprintf('(%d/%d) 正在处理: %s\n', i, numImages, imgName);
    
    % 加载图像和Ground Truth
    I = imread(fullfile(trainImageDir, imgName));
    gtName = strrep(imgName, '_training.tif', '_manual1.gif');
    gt = imread(fullfile(trainGtDir, gtName));
    if size(gt,3)==3, gt = rgb2gray(gt); end
    gt = logical(imbinarize(gt));
    
    % ==================== 1. Hessian 方法 ====================
    [segH, ~] = run_hessian_method(I);
    metricsH = compute_metrics(segH, gt);
    
    % ==================== 2. Morphology 方法 ====================
    [segM, ~] = run_morphology_method(I);
    metricsM = compute_metrics(segM, gt);

    % ==================== 3. Hybrid 方法 (V4.0) ====================
    [segHyb, ~] = run_hybrid_method(I);
    metricsHyb = compute_metrics(segHyb, gt);
    
    % ==================== 记录单张结果 (新增 Specificity) ====================
    results.Image{i}         = imgName(1:end-4);
    
    results.Hessian_Acc(i)   = metricsH.Accuracy;
    results.Hessian_Sen(i)   = metricsH.Sensitivity;
    results.Hessian_Spec(i)  = metricsH.Specificity; % 新增
    results.Hessian_Dice(i)  = metricsH.Dice;
    
    results.Morph_Acc(i)     = metricsM.Accuracy;
    results.Morph_Sen(i)     = metricsM.Sensitivity;
    results.Morph_Spec(i)    = metricsM.Specificity; % 新增
    results.Morph_Dice(i)    = metricsM.Dice;

    results.Hybrid_Acc(i)    = metricsHyb.Accuracy;
    results.Hybrid_Sen(i)    = metricsHyb.Sensitivity;
    results.Hybrid_Spec(i)   = metricsHyb.Specificity; % 新增
    results.Hybrid_Dice(i)   = metricsHyb.Dice;
end

%% ==================== 计算平均值 ====================
avgTable = table();
avgTable.Method = {'Hessian'; 'Morphology'; 'Hybrid'};

% 计算三者的平均指标
avgTable.Accuracy    = [mean(results.Hessian_Acc); mean(results.Morph_Acc); mean(results.Hybrid_Acc)];
avgTable.Sensitivity = [mean(results.Hessian_Sen); mean(results.Morph_Sen); mean(results.Hybrid_Sen)];
avgTable.Specificity = [mean(results.Hessian_Spec); mean(results.Morph_Spec); mean(results.Hybrid_Spec)];
avgTable.Dice        = [mean(results.Hessian_Dice); mean(results.Morph_Dice); mean(results.Hybrid_Dice)];

fprintf('\n======================== 批量测试平均结果 (20张图像) ========================\n');
disp(avgTable);

%% ==================== 保存结果 ====================
resultDir = fullfile(projectRoot, 'results', ['Batch_Ablation_' datestr(now,'yyyymmdd_HHMM')]);
if ~exist(resultDir, 'dir'), mkdir(resultDir); end

writetable(results,    fullfile(resultDir, 'Single_Image_Results.csv'));
writetable(avgTable,   fullfile(resultDir, 'Average_Comparison.csv'));

fprintf('\n✅ 批量三模型对比实验完成！\n');
fprintf('结果已保存至: %s\n', resultDir);
fprintf('提示：请直接使用 Average_Comparison.csv 中的数据绘制期末报告的对比柱状图！\n');