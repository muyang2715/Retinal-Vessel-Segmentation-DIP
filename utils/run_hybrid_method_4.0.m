function [seg, enhanced] = run_hybrid_method(I)
% ====================== Hybrid 融合方法 V4.0（肿块切除版） ======================
fprintf('   正在执行 Hybrid 融合方法 (V4.0)...\n');

% ==================== 1. Hessian 与 形态学 基准获取 ====================
v = 0.878; sigma = 1.415;
[Gsmooth, fov_mask] = preprocessImage(I, sigma);
apc = bvd(Gsmooth, v);
segH = postprocessVessel(apc, fov_mask);

I_temp = I;
try
    acode_main_retin_vessel_seg; 
catch
end

if exist('bw_result', 'var')
    segM = bw_result;
else
    segM = segH; % 防崩溃托底
end

% ==================== 2. 退回最安全的逻辑并集 ====================
% 既然重建会溃堤，我们就退回保守的 OR 操作
segHybrid = segH | segM; 

% ==================== 3. 核心绝杀：形态学“肿块”切除术 ====================
% 原理：用一个半径为 7 的圆盘去图像里“套”。
% 正常的血管很细，圆盘套不进去，会在开运算中消失。
% 只有那些巨大的错误白块能容纳这个圆盘，从而被保留下来。
fat_blobs = imopen(segHybrid, strel('disk', 7));

% 将抓出来的“大肿块”稍微膨胀一下（确保边缘切干净），然后从总图中抠掉！
fat_blobs_expanded = imdilate(fat_blobs, strel('disk', 2));
segHybrid = segHybrid & ~fat_blobs_expanded;

% ==================== 4. 常规安全后处理 ====================
% 切除肿块后可能会留下一些碎屑，清理掉
seg = bwareaopen(segHybrid, 30); 
seg = bwmorph(seg, 'clean');
seg = bwmorph(seg, 'bridge', 'once');

% 保证不出 FOV 边界
if exist('fov_mask', 'var')
    seg = seg & fov_mask;
end

enhanced = Gsmooth;
fprintf('   Hybrid 融合方法 (V4.0) 执行完成\n');
end