%% ==================== 青光眼辅助诊断测试 ====================
clear; clc; close all;

% 默认打开的数据集文件夹（请根据实际位置调整）
defaultPath = 'F:\MyRetinalProject\data\DRIVE\training\images';
if ~exist(defaultPath, 'dir')
    defaultPath = pwd;   % 如果路径不存在，回退到当前目录
end

[filename, pathname] = uigetfile(...
    {'*.tif;*.png;*.jpg;*.gif', 'Image Files'}, ...
    '请选择一张眼底图像进行测试', ...
    defaultPath);   % ← 关键：设置初始文件夹

if isequal(filename, 0)
    return;
end
I = imread(fullfile(pathname, filename));
fprintf('正在处理图像: %s\n', filename);

I_double = im2double(I);
G = I_double(:,:,2);   % 提取绿色通道

fov_mask = G > 0.05;

fprintf(' -> 正在分割视盘...\n');
se_large = strel('disk', 20); 
G_closed = imclose(G, se_large); 
G_closed(~fov_mask) = 0; % 屏蔽背景

valid_pixels = G_closed(fov_mask); 
thresh_val = prctile(valid_pixels, 98); 
bw_disc_raw = (G_closed > thresh_val) & fov_mask;

bw_disc_clean = imopen(bw_disc_raw, strel('disk', 10));
if sum(bw_disc_clean(:)) > 100
    bw_disc_clean = bwareafilt(bw_disc_clean, 1);
    mask_disc = bwconvhull(bw_disc_clean); % 凸包拟合：极其圆润的边缘！
else
    mask_disc = false(size(I,1), size(I,2));
end
fprintf(' -> 正在分割视杯...\n');
G_roi = G_closed .* double(mask_disc); % 严格约束在视盘内部寻找
disc_pixels = G_roi(mask_disc); 

if isempty(disc_pixels) || sum(mask_disc(:)) < 50
    mask_cup = false(size(I,1), size(I,2));
else
    % Otsu 自适应阈值找视盘内最亮的核心区
    level_cup = graythresh(disc_pixels); 
    bw_cup_raw = (G_roi > level_cup) & mask_disc;
    
    bw_cup_clean = imopen(bw_cup_raw, strel('disk', 5));
    if sum(bw_cup_clean(:)) > 20
        bw_cup_clean = bwareafilt(bw_cup_clean, 1);
        mask_cup = bwconvhull(bw_cup_clean); % 视杯同样凸包化
    else
        mask_cup = false(size(I,1), size(I,2));
    end
end

%% 5. 青光眼核心指标计算：竖直杯盘比 (vCDR)
vCDR = 0;
stats_disc = regionprops(mask_disc, 'BoundingBox');
stats_cup = regionprops(mask_cup, 'BoundingBox');

if ~isempty(stats_disc) && ~isempty(stats_cup)
    H_disc = stats_disc.BoundingBox(4); % 获取视盘高度
    H_cup = stats_cup.BoundingBox(4);   % 获取视杯高度
    vCDR = H_cup / H_disc;
end
fprintf(' -> 计算完成！竖直杯盘比 (vCDR) = %.3f\n', vCDR);

%% 6. 高级临床可视化展示
R_ch = I(:,:,2); G_ch = I(:,:,2); B_ch = I(:,:,2); % 用灰度做底图更有高级感

% 染色逻辑：视盘涂绿，视杯涂蓝
R_ch(mask_disc) = 0; G_ch(mask_disc) = 255; B_ch(mask_disc) = 0;     
R_ch(mask_cup) = 0;  G_ch(mask_cup) = 150;  B_ch(mask_cup) = 255;    
Final_Overlay = cat(3, R_ch, G_ch, B_ch);

% 绘制四宫格
figure('Name', 'V3 青光眼辅助诊断系统测试', 'Color', 'w', 'Position', [100, 100, 1400, 400]);

subplot(1,4,1); imshow(I); 
title('1. 原图 (Original)', 'FontSize', 12, 'FontWeight', 'bold');

subplot(1,4,2); imshow(mask_disc); 
title('2. 视盘 (Optic Disc)', 'FontSize', 12, 'FontWeight', 'bold');

subplot(1,4,3); imshow(mask_cup); 
title('3. 视杯 (Optic Cup)', 'FontSize', 12, 'FontWeight', 'bold');

subplot(1,4,4); imshow(Final_Overlay); 
if vCDR > 0.6
    title(sprintf('4. 临床叠加 (高风险!)\nvCDR = %.3f', vCDR), 'FontSize', 12, 'FontWeight', 'bold', 'Color', 'r');
else
    title(sprintf('4. 临床叠加 (正常)\nvCDR = %.3f', vCDR), 'FontSize', 12, 'FontWeight', 'bold', 'Color', [0 0.5 0]);
end

disp('✅ 测试完成！');