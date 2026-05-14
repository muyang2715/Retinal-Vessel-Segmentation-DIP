%% ==================== Hybrid V4.0 参数自动调优 ====================
clear; clc;
projectRoot = 'F:\MyRetinalProject';
addpath(genpath(projectRoot));
dataRoot = fullfile(projectRoot, 'data', 'DRIVE', 'training');
imgDir = fullfile(dataRoot, 'images');
gtDir  = fullfile(dataRoot, '1st_manual');

% ---------- 获取所有训练图像 ----------
imgFiles = dir(fullfile(imgDir, '*_training.tif'));
numImages = length(imgFiles);

% ---------- 定义参数搜索网格 ----------
sigmaVals    = [1.2, 1.415, 1.6];         % Hessian 平滑尺度
vVals        = [0.85, 0.878, 0.92];       % bvd 响应阈值（假设 v 越大越保守）
diskRadii    = [5, 7, 9];                  % 肿块切除圆盘半径
dilateRadii  = [1, 2, 3];                  % 肿块膨胀半径
areaThreshs  = [20, 30, 50];               % bwareaopen 最小面积

% ---------- 存储结果 ----------
bestDice = 0;
bestParams = struct();
resultsLog = [];  % 记录每一组参数的平均指标

totalCombos = length(sigmaVals)*length(vVals)*length(diskRadii)*...
              length(dilateRadii)*length(areaThreshs);
fprintf('参数组合总数：%d\n', totalCombos);
comboCount = 0;

%% ==================== 主参数循环 ====================
for s = 1:length(sigmaVals)
    sigma = sigmaVals(s);
    for v = 1:length(vVals)
        vVal = vVals(v);
        for d = 1:length(diskRadii)
            diskR = diskRadii(d);
            for dil = 1:length(dilateRadii)
                dilR = dilateRadii(dil);
                for a = 1:length(areaThreshs)
                    areaTh = areaThreshs(a);
                    
                    comboCount = comboCount + 1;
                    fprintf('\n[%d/%d] 测试 sigma=%.3f v=%.3f disk=%d dilate=%d area=%d\n',...
                        comboCount, totalCombos, sigma, vVal, diskR, dilR, areaTh);
                    
                    % ---- 对全部20张图评估 ----
                    diceSum = 0;
                    validCount = 0;
                    for i = 1:numImages
                        try
                            % 加载图像与 GT
                            imgName = imgFiles(i).name;
                            I = imread(fullfile(imgDir, imgName));
                            gtName = strrep(imgName, '_training.tif', '_manual1.gif');
                            gt = imread(fullfile(gtDir, gtName));
                            if size(gt,3)==3, gt = rgb2gray(gt); end
                            gt = logical(imbinarize(gt));
                            
                            % 调用带参数的分割函数
                            seg = segmentWithParams(I, sigma, vVal, diskR, dilR, areaTh);
                            
                            % 计算 Dice
                            metrics = compute_metrics(seg, gt);
                            diceSum = diceSum + metrics.Dice;
                            validCount = validCount + 1;
                        catch ME
                            fprintf('  图像 %s 出错: %s\n', imgFiles(i).name, ME.message);
                        end
                    end
                    avgDice = diceSum / validCount;
                    fprintf('  平均 Dice = %.4f\n', avgDice);
                    
                    % ---- 记录结果 ----
                    resultsLog = [resultsLog; struct(...
                        'sigma', sigma, 'v', vVal, 'diskR', diskR, ...
                        'dilR', dilR, 'areaTh', areaTh, 'avgDice', avgDice)];
                    
                    % ---- 更新最佳 ----
                    if avgDice > bestDice
                        bestDice = avgDice;
                        bestParams.sigma = sigma;
                        bestParams.v = vVal;
                        bestParams.diskR = diskR;
                        bestParams.dilR = dilR;
                        bestParams.areaTh = areaTh;
                        fprintf('  >>> 新最佳 Dice = %.4f\n', bestDice);
                    end
                end
            end
        end
    end
end

%% ==================== 输出最佳结果 ====================
fprintf('\n======================== 调参完成 ========================\n');
fprintf('最佳 Dice: %.4f\n', bestDice);
fprintf('最佳参数: sigma=%.3f  v=%.3f  disk=%d  dilate=%d  area=%d\n',...
    bestParams.sigma, bestParams.v, bestParams.diskR, bestParams.dilR, bestParams.areaTh);

% 保存结果
saveDir = fullfile(projectRoot, 'results', ['Tune_Hybrid_' datestr(now,'yyyymmdd_HHMM')]);
mkdir(saveDir);
save(fullfile(saveDir, 'Tuning_Results.mat'), 'resultsLog', 'bestParams', 'bestDice');
writetable(struct2table(resultsLog), fullfile(saveDir, 'All_Parameter_Results.csv'));
fprintf('结果已保存至: %s\n', saveDir);

%% ==================== 辅助函数：封装参数的分割 ====================
function seg = segmentWithParams(I, sigma, vVal, diskR, dilR, areaTh)
    % 1. 预处理 & Hessian
    [Gsmooth, fov_mask] = preprocessImage(I, sigma);
    apc = bvd(Gsmooth, vVal);
    segH = postprocessVessel(apc, fov_mask);
    
    % 2. 形态学分割（沿用原逻辑）
    I_temp = I;
    try
        acode_main_retin_vessel_seg;
    catch
    end
    if exist('bw_result', 'var')
        segM = bw_result;
    else
        segM = segH;
    end
    
    % 3. OR 融合
    segHybrid = segH | segM;
    
    % 4. 肿块切除（使用当前参数）
    fat_blobs = imopen(segHybrid, strel('disk', diskR));
    fat_blobs_expanded = imdilate(fat_blobs, strel('disk', dilR));
    segHybrid = segHybrid & ~fat_blobs_expanded;
    
    % 5. 后处理
    seg = bwareaopen(segHybrid, areaTh);
    seg = bwmorph(seg, 'clean');
    seg = bwmorph(seg, 'bridge', 'once');
    if exist('fov_mask', 'var')
        seg = seg & fov_mask;
    end
end