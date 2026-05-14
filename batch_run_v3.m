%% =========================================================================
% V3 - 青光眼辅助诊断系统 (全自动批量处理流水线)
% 包含：静默出图、CSV报表导出、高鲁棒性防崩溃特征过滤
% =========================================================================
clear; clc; close all;

%% 1. 交互式选择输入与输出路径
input_dir = uigetdir(pwd, '1. 请选择待测试的眼底图像文件夹 (例如 data/DRIVE/training/images)');
if input_dir == 0; disp('已取消'); return; end

% 自动创建输出文件夹
output_dir = fullfile(pwd, 'results', ['Batch_V3_OD_OC_', datestr(now, 'yyyymmdd_HHMM')]);
if ~exist(output_dir, 'dir')
    mkdir(output_dir);
end

% 获取所有图片文件
files = [dir(fullfile(input_dir, '*.tif')); dir(fullfile(input_dir, '*.png')); dir(fullfile(input_dir, '*.jpg'))];
num_files = length(files);

if num_files == 0
    errordlg('未找到任何图像文件！'); return;
end

%% 2. 初始化报表数据结构
ReportTable = table('Size', [num_files, 3], ...
    'VariableTypes', {'string', 'double', 'string'}, ...
    'VariableNames', {'FileName', 'vCDR', 'RiskLevel'});

fprintf('====================================================\n');
fprintf('🚀 开始批量运行 V3 青光眼辅助诊断系统...\n');
fprintf('待处理图像数量: %d 张\n', num_files);
fprintf('结果将保存至: %s\n', output_dir);
fprintf('====================================================\n');

% 创建一个隐藏的画图窗口 (防止批量处理时疯狂弹窗卡死电脑)
fig = figure('Name', 'V3 Batch Process', 'Color', 'w', 'Position', [100, 100, 1400, 400], 'Visible', 'off');

%% 3. 开始批量循环
for i = 1:num_files
    img_name = files(i).name;
    img_path = fullfile(input_dir, img_name);
    I = imread(img_path);
    
    fprintf('[%d/%d] 正在分析: %s ... ', i, num_files, img_name);
    
    % --- 核心算法开始 (加入增强型防崩溃逻辑) ---
    try
        I_double = im2double(I);
        G = I_double(:,:,2); 
        
        % 提取安全区，防止边缘反光
        fov_mask = G > 0.05;
        safe_fov = imerode(fov_mask, strel('disk', 15)); 
        
        % (1) 视盘分割
        mask_disc = false(size(I,1), size(I,2)); 
        se_large = strel('disk', 20); 
        G_closed = imclose(G, se_large); 
        G_closed(~safe_fov) = 0; 
        
        valid_pixels = G_closed(safe_fov); 
        if ~isempty(valid_pixels)
            thresh_val = prctile(valid_pixels, 90); % 放宽亮度阈值
            bw_disc_raw = (G_closed > thresh_val) & safe_fov;
            bw_disc_clean = imopen(bw_disc_raw, strel('disk', 10));
            
            if sum(bw_disc_clean(:)) > 50
                CC = bwconncomp(bw_disc_clean);
                stats = regionprops(CC, 'Area', 'Solidity', 'Eccentricity');
                % 致密度与偏心率双重几何验证 (干掉边缘假阳性)
                valid_idx = find([stats.Solidity] > 0.75 & [stats.Eccentricity] < 0.95);
                if ~isempty(valid_idx)
                    bw_valid = ismember(labelmatrix(CC), valid_idx);
                    mask_disc = bwconvhull(bwareafilt(bw_valid, 1)); 
                end
            end
        end
        
        % (2) 视杯分割
        mask_cup = false(size(I,1), size(I,2)); 
        if sum(mask_disc(:)) > 0
            G_roi = G_closed .* double(mask_disc); 
            disc_pixels = G_roi(mask_disc); 
            if ~isempty(disc_pixels)
                level_cup = graythresh(disc_pixels); 
                bw_cup_raw = (G_roi > level_cup) & mask_disc;
                bw_cup_clean = imopen(bw_cup_raw, strel('disk', 5));
                if sum(bw_cup_clean(:)) > 10
                    mask_cup = bwconvhull(bwareafilt(bw_cup_clean, 1)); 
                end
            end
        end
        
        % (3) 计算指标
        vCDR = 0; risk_level = 'Normal';
        stats_disc = regionprops(mask_disc, 'BoundingBox');
        stats_cup = regionprops(mask_cup, 'BoundingBox');
        if ~isempty(stats_disc) && ~isempty(stats_cup)
            vCDR = stats_cup.BoundingBox(4) / stats_disc.BoundingBox(4);
        end
        
        if vCDR > 0.6
            risk_level = 'High Risk (Glaucoma)';
        end
        
        % 记录到表格
        ReportTable.FileName(i) = string(img_name);
        ReportTable.vCDR(i) = round(vCDR, 4);
        ReportTable.RiskLevel(i) = string(risk_level);
        
        % (4) 绘制并保存静默图像
        clf(fig); % 清空上一张图
        R_ch = I(:,:,2); G_ch = I(:,:,2); B_ch = I(:,:,2); 
        R_ch(mask_disc) = 0; G_ch(mask_disc) = 255; B_ch(mask_disc) = 0;     
        R_ch(mask_cup) = 0;  G_ch(mask_cup) = 150;  B_ch(mask_cup) = 255;    
        Final_Overlay = cat(3, R_ch, G_ch, B_ch);
        
        subplot(1,4,1); imshow(I); title('Original', 'FontSize', 12);
        subplot(1,4,2); imshow(mask_disc); title('Optic Disc', 'FontSize', 12);
        subplot(1,4,3); imshow(mask_cup); title('Optic Cup', 'FontSize', 12);
        subplot(1,4,4); imshow(Final_Overlay); 
        if vCDR > 0.6
            title(sprintf('Clinical Overlay\nvCDR = %.3f (High Risk)', vCDR), 'FontSize', 12, 'FontWeight', 'bold', 'Color', 'r');
        else
            title(sprintf('Clinical Overlay\nvCDR = %.3f (Normal)', vCDR), 'FontSize', 12, 'FontWeight', 'bold', 'Color', [0 0.5 0]);
        end
        
        % 导出图像到输出文件夹
        out_img_name = strrep(img_name, '.tif', '_v3_result.jpg');
        exportgraphics(fig, fullfile(output_dir, out_img_name), 'Resolution', 150);
        
        fprintf('vCDR: %.3f [%s]\n', vCDR, risk_level);
        
    catch ME
        % 防崩溃捕获：即使某张图出错，也会跳过并继续下一张
        fprintf('❌ 分析失败: %s\n', ME.message);
        ReportTable.FileName(i) = string(img_name);
        ReportTable.vCDR(i) = NaN;
        ReportTable.RiskLevel(i) = "Error";
    end
end

%% 4. 保存最终数据报表
csv_path = fullfile(output_dir, 'V3_Glaucoma_Report.csv');
writetable(ReportTable, csv_path);

fprintf('====================================================\n');
fprintf('✅ 批量测试圆满完成！\n');
fprintf('所有诊断图像及 CSV 报表已保存至:\n%s\n', output_dir);
fprintf('====================================================\n');

% 关闭隐藏窗口
close(fig);