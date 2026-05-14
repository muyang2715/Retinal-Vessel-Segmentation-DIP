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

segHybrid = segH | segM; 

fat_blobs = imopen(segHybrid, strel('disk', 7));


fat_blobs_expanded = imdilate(fat_blobs, strel('disk', 2));
segHybrid = segHybrid & ~fat_blobs_expanded;

seg = bwareaopen(segHybrid, 30); 
seg = bwmorph(seg, 'clean');
seg = bwmorph(seg, 'bridge', 'once');

if exist('fov_mask', 'var')
    seg = seg & fov_mask;
end

enhanced = Gsmooth;
fprintf('   Hybrid 融合方法 (V4.0) 执行完成\n');
end