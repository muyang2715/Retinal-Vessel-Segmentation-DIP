%% ====================== 两种方法对比实验 ======================
clear; clc; close all;

projectRoot = 'F:\MyRetinalProject';
addpath(genpath(projectRoot));

dataRoot = fullfile(projectRoot, 'data', 'DRIVE');
imgName = '21_training.tif';

imgPath = fullfile(dataRoot, 'training', 'images', imgName);
gtPath  = fullfile(dataRoot, 'training', '1st_manual', ...
                   strrep(imgName, '_training.tif', '_manual1.gif'));

I = imread(imgPath);
gt = imread(gtPath);
if size(gt,3)==3, gt = rgb2gray(gt); end
gt = logical(imbinarize(gt));

fprintf('开始两种方法对比实验...\n\n');

%% ==================== 方法1: Hessian ====================
fprintf('1. Running Fractional Hessian...\n');
[segH, ~] = run_hessian_method(I);
metricsH = compute_metrics(segH, gt);

%% ==================== 方法2: Morphology ====================
fprintf('\n2. Running Mathematical Morphology...\n');
[segM, ~] = run_morphology_method(I);
metricsM = compute_metrics(segM, gt);

%% ==================== 对比表格 ====================
fprintf('\n================== 方法对比结果 ==================\n');
T = table();
T.Method = {'Hessian'; 'Morphology'};
T.Accuracy = [metricsH.Accuracy; metricsM.Accuracy];
T.Sensitivity = [metricsH.Sensitivity; metricsM.Sensitivity];
T.Specificity = [metricsH.Specificity; metricsM.Specificity];
T.Dice = [metricsH.Dice; metricsM.Dice];
T.Jaccard = [metricsH.Jaccard; metricsM.Jaccard];

disp(T);

% 保存表格
resultDir = fullfile(projectRoot, 'results', datestr(now,'yyyymmdd_HHMMSS'));
mkdir(resultDir);
writetable(T, fullfile(resultDir, 'Method_Comparison.csv'));

%% ==================== 可视化对比 ====================
figure('Name','两种方法对比', 'Position',[100 100 1600 600]);

subplot(2,3,1); imshow(I); title('Original');
subplot(2,3,2); imshow(segH); title('Hessian Result');
subplot(2,3,3); imshow(segM); title('Morphology Result');

% 重叠对比
subplot(2,3,4); imshowpair(I, segH, 'blend'); title('Hessian Overlay');
subplot(2,3,5); imshowpair(I, segM, 'blend'); title('Morphology Overlay');
subplot(2,3,6); imshowpair(segH, segM); title('Hessian vs Morphology');

sgtitle('Retinal Vessel Segmentation Method Comparison');

saveas(gcf, fullfile(resultDir, 'Comparison_Result.png'));

fprintf('\n✅ 对比实验完成！结果保存在: %s\n', resultDir);