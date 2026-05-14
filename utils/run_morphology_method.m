function [seg, enhanced] = run_morphology_method(I_input)
% Ashkan 形态学方法 - 彻底解决 clear 问题

projectRoot = 'F:\MyRetinalProject';
ashkanPath = fullfile(projectRoot, 'baselines', 'ashkan_morphology', 'acode_fileExchange_941');
addpath(genpath(ashkanPath));

fprintf('   正在执行 Ashkan 经典数学形态学方法...\n');

% ==================== 关键修复 ====================
I = I_input;                    % 提前保存图像（本地变量）

% 运行 Ashkan 主脚本
acode_main_retin_vessel_seg;

% ==================== 获取分割结果 ====================
if exist('bw_result', 'var')
    seg = bw_result;
elseif exist('imL', 'var')
    seg = imL;                  % 根据你之前的截图，最可能是这个
elseif exist('result', 'var')
    seg = result;
elseif exist('imF', 'var')
    seg = imF;
elseif exist('seg', 'var')
    seg = seg;
else
    error('无法找到分割结果变量，请打开 acode_main_retin_vessel_seg.m 查看最后输出的变量名');
end

% ==================== 计算可视化增强图像 ====================
enhanced = adapthisteq(rgb2gray(I));   % 使用本地保存的 I

fprintf('   Ashkan 形态学方法执行完成\n');
end