%% ====================== Retinal Vessel Segmentation - run_demo.m ======================
clear; clc; close all;

% ==================== 路径设置 ====================
projectRoot = 'F:\MyRetinalProject';   % ← 如果你的路径不同，请修改这里

baselinesPath = fullfile(projectRoot, 'baselines', 'mukeshdelu');
dataRoot      = fullfile(projectRoot, 'data', 'DRIVE');

% 添加 mukeshdelu 项目的所有路径
addpath(genpath(baselinesPath));

fprintf('✅ mukeshdelu 项目路径已添加: %s\n', baselinesPath);
fprintf('✅ 数据集路径: %s\n', dataRoot);

% ==================== 选择图像 ====================
imgName = '21_training.tif';   % ← 改成你 data/DRIVE/training/images/ 里实际存在的文件名

imgPath = fullfile(dataRoot, 'training', 'images', imgName);
gtPath  = fullfile(dataRoot, 'training', '1st_manual', ...
                   strrep(imgName, '_training.tif', '_manual1.gif'));

if ~exist(imgPath, 'file')
    error('❌ 图像不存在: %s\n请检查文件名！', imgPath);
end

fprintf('正在处理: %s\n', imgName);

% ==================== 加载图像 ====================
I = imread(imgPath);

% 项目默认参数
v = 0.878;      % fractional order
sigma = 1.415;  % Gaussian smoothing

% ==================== 执行 mukeshdelu 项目流程 ====================
% 预处理
[Gsmooth, mask] = preprocessImage(I, sigma);

% 血管检测（核心 Hessian 算法）
apc = bvd(Gsmooth, v);

% 后处理
seg = postprocessVessel(apc, mask);

% ==================== 显示结果 ====================
new_image = zeros(size(seg,1), size(seg,2), 3, 'uint8');
new_image(:,:,1) = uint8(seg * 255);   % 红色高亮血管

overlapImage = imfuse(I, new_image, 'blend', 'Scaling', 'joint');

figure('Name','Fractional Hessian-Based Retinal Vessel Segmentation', ...
       'NumberTitle','off', 'Position',[100 100 1600 500]);

subplot(1,4,1); imshow(I);           title('Original Image');
subplot(1,4,2); imshow(Gsmooth,[]);  title('Preprocessed');
subplot(1,4,3); imshow(seg);         title('Vessel Map');
subplot(1,4,4); imshow(overlapImage);title('Original + Segmentation');

sgtitle('Fractional Hessian-Based Retinal Vessel Segmentation');

disp('✅ 处理完成！');