% This code is implemented a vessel segmentation algorithm for retinal
% images that was introduced in the following paper:
% 
%     Heneghan, C., Flynn, J., O’Keeffe, M., & Cahill, M. (2002). 
%     Characterization of changes in blood vessel width and tortuosity 
%     in retinopathy of prematurity using image analysis. 
%     Medical Image Analysis, 6(4), 407–429.
% 
% This code was written by Ashkan Abbasi, Isfahan University, Iran. 
% 2012
%%
% ==================== 【修改点1：禁止清空外部变量】 ====================
% clear
% clc

% ==================== 【修改点2：动态获取图像数据】 ====================
if exist('I', 'var')
    im = I;  % 使用从 run_morphology_method 传进来的本地变量 I
else
    im = imread('Retina_drive_1.tif'); % 仅保留作为单独运行时的备用
end

% 动态生成或获取眼底有效区域掩膜 (FOV Mask)
if exist('bw_mask_input', 'var')
    bw_mask = logical(bw_mask_input);
else
    % 如果外部没有提供mask，自动根据绿色通道亮度提取一个粗略的眼底遮罩
    bw_mask = im(:,:,2) > 10; 
end

% ==================== 【修改点3：注释掉多余的内部GT读取】 ====================
% 因为你在 main.m 中已经统一处理了 ground truth 和定量指标
% ref_im=imread('Retina_drive_1_Ref.gif');
% ref_bw=im2bw(ref_im,0.5);

%% 图像预处理
im=im(:,:,2); % 提取绿色通道
im=mat2gray(im).*mat2gray(bw_mask);
im=imcomplement(im); % Assume vessels are lighter than background
im=im2double(im);

%% 形态学核心处理
DEG_NUM=12;
LEN_c=11;
LEN_o=11;
LEN_diff=7;
%
ic1=reconstruction_by_dilation(im,LEN_c,DEG_NUM);
io1=min_openings(im,LEN_o,DEG_NUM);
iv=mat2gray(ic1-io1);
imDiff=smooth_cross_section(iv,LEN_diff,LEN_c);
imL=reconstruction_by_dilation(imDiff,LEN_c,DEG_NUM);
imF=reconstruction_by_erosion(imL,LEN_c,DEG_NUM);
% 
% ==================== 【修改点4：注释中间过程弹窗，避免批量运行时刷屏】 ====================
% figure,imshow(iv);title('iv');
% figure,imshow(imDiff);title('imDiff');
% figure,imshow(imL);title('imL');
% figure,imshow(imF);title('imF');

%% 滞后阈值分割 (Hysteresis thresholding)
TH_LOW=30;
TH_HIGH=40;
min_obj=180;
min_hole=10;
%
mask=imbinarize(imF,TH_LOW/255);   % 将 im2bw 更新为推荐的 imbinarize
marker=imbinarize(imF,TH_HIGH/255);
bw_result=imreconstruct(marker,mask);
%
% some extra cleaning on the result.
bw_result=bw_result & bw_mask;
bw_result = clear_bw(bw_result, min_obj, min_hole);

%
% figure,imshow(bw_result);title('result');

% ==================== 【修改点5：交由主程序统一计算指标】 ====================
% r=eval_metrics(bw_result,ref_bw,bw_mask);
% fprintf('TPR=%g\n FPR=%g\n accuracy=%g\n precision=%g\n',...
%     r(1),r(2),r(3),r(4));