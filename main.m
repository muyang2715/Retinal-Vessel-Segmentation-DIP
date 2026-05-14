%% ====================== Retinal Vessel Segmentation 主程序 (v2 龙凤版) ======================
clear; clc; close all;

%% ==================== 路径设置 ====================
projectRoot = 'F:\MyRetinalProject';   % ← 请确认你的v2路径是否正确

addpath(genpath(projectRoot));

dataRoot = fullfile(projectRoot, 'data', 'DRIVE');

fprintf('=== v2 龙凤版 项目启动 ===\n');
fprintf('项目根目录: %s\n', projectRoot);
fprintf('数据集路径: %s\n\n', dataRoot);

%% ==================== 参数设置 ====================
imgName = '40_training.tif';     
method  = 'hybrid';        % 可选: 'hessian', 'morphology', 'hybrid'

%% ==================== 加载图像 ====================
imgPath = fullfile(dataRoot, 'training', 'images', imgName);
gtPath  = fullfile(dataRoot, 'training', '1st_manual', ...
                   strrep(imgName, '_training.tif', '_manual1.gif'));

I = imread(imgPath);
fprintf('正在处理图像: %s (方法: %s)\n\n', imgName, method);

%% ==================== 执行对应方法 ====================
switch lower(method)
    case 'hessian'
        [seg, Gsmooth] = run_hessian_method(I);
        
    case 'morphology'
        [seg, Gsmooth] = run_morphology_method(I);
        
    case 'hybrid'
        [seg, Gsmooth] = run_hybrid_method(I);
        
    otherwise
        error('未知方法: %s\n支持的方法: hessian, morphology, hybrid', method);
end

%% ==================== 可视化 ====================
visualize_results(I, seg, Gsmooth, method);

%% ==================== 计算定量指标 ====================
if exist(gtPath, 'file')
    gt = imread(gtPath);
    if size(gt,3)==3
        gt = rgb2gray(gt);
    end
    gt = logical(imbinarize(gt));
    
    metrics = compute_metrics(seg, gt);
    
    % 保存结果
    resultDir = fullfile(projectRoot, 'results', ['v2_' datestr(now,'yyyymmdd_HHMM')]);
    if ~exist(resultDir, 'dir')
        mkdir(resultDir);
    end
    writetable(struct2table(metrics), ...
        fullfile(resultDir, [imgName(1:end-4) '_' method '_metrics.csv']));
end

fprintf('\n✅ v2 主程序运行完成！方法: %s\n', upper(method));