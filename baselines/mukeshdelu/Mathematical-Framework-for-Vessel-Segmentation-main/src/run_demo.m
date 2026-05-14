%% ====================== Retinal Vessel Segmentation - 修正版 ======================
clear; clc; close all;

% ==================== 【修改这里：你的真实路径】 ====================
datasetRoot = 'F:\RetinalVesselSegmentation\data\DRIVE';   % ← 确保这个路径正确

training_images = fullfile(datasetRoot, 'training', 'images');
training_gt     = fullfile(datasetRoot, 'training', '1st_manual');

% 添加函数路径
addpath(genpath('./functions'));
addpath(genpath('.'));

fprintf('✅ 数据集路径设置为: %s\n', datasetRoot);

%% ==================== 选择要处理的图像 ====================
imgName = '21_training.tif';        % ← 如果报错不存在，改成你文件夹里实际存在的文件名

imgPath = fullfile(training_images, imgName);
gtPath  = fullfile(training_gt, strrep(imgName, '_training.tif', '_manual1.gif'));

% 检查文件
if ~exist(imgPath, 'file')
    error('❌ 图像文件不存在: %s\n请打开 training/images 文件夹查看实际文件名', imgPath);
end

fprintf('正在处理图像: %s\n', imgName);

%% ==================== 加载图像 ====================
I = imread(imgPath);           % 读取原始彩色图像

% 项目默认参数
v = 0.878;      % fractional order
sigma = 1.415;  % Gaussian smoothing sigma

%% ==================== 执行处理流程 ====================
% 预处理
[Gsmooth, mask] = preprocessImage(I, sigma);

% 血管检测（Hessian核心算法）
apc = bvd(Gsmooth, v);

% 后处理
seg = postprocessVessel(apc, mask);

%% ==================== 显示结果 ====================
new_image = zeros(size(seg,1), size(seg,2), 3, 'uint8');
new_image(:,:,1) = seg*255;   % 红色显示血管

overlapImage = imfuse(I, new_image, 'blend', 'Scaling', 'joint');

figure('Name','Retinal Vessel Segmentation Result', 'NumberTitle','off', 'Position',[100 100 1400 500]);

subplot(1,4,1);
imshow(I);
title('Original Image');

subplot(1,4,2);
imshow(Gsmooth, []);
title('Preprocessed');

subplot(1,4,3);
imshow(seg);
title('Vessel Map');

subplot(1,4,4);
imshow(overlapImage);
title('Original + Segmentation');

sgtitle('Fractional Hessian-Based Retinal Vessel Segmentation');

disp('✅ 处理完成！');