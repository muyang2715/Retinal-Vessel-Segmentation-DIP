function main_gui()
% =========================================================================
% 视网膜血管分割系统 - 医疗辅助诊断可视化平台 (纯代码版)
% 包含: 算法下拉切换、实时指标计算、四图联动展示
% =========================================================================

    % 1. 初始化主窗口
    f = figure('Name', 'Retinal Vessel Segmentation System - Hybrid DIP', ...
               'Position', [100, 100, 1200, 650], ...
               'Color', 'w', ...
               'MenuBar', 'none', ...
               'NumberTitle', 'off');

    % 全局变量用于存储图像数据
    img_rgb = [];
    img_gray = [];
    gt_bw = [];
    img_name = '';
    projectRoot = pwd; % 假设在项目根目录运行

    % ==================== 2. 创建 UI 控制面板 ====================
    % --- 操作面板框 ---
    ctrl_panel = uipanel('Parent', f, 'Title', '控制面板 (Control Panel)', ...
                         'Position', [0.02, 0.05, 0.25, 0.25], ...
                         'FontSize', 12, 'FontWeight', 'bold', 'BackgroundColor', 'w');

    % 加载图片按钮
    uicontrol('Parent', ctrl_panel, 'Style', 'pushbutton', ...
              'String', '1. 加载眼底图像', ...
              'Position', [20, 100, 250, 35], ...
              'FontSize', 11, 'FontWeight', 'bold', ...
              'Callback', @load_img_cb);

    % 算法选择下拉菜单
    uicontrol('Parent', ctrl_panel, 'Style', 'text', ...
              'String', '2. 选择分割算法:', ...
              'Position', [20, 65, 250, 20], ...
              'FontSize', 10, 'HorizontalAlignment', 'left', 'BackgroundColor', 'w');
          
    alg_popup = uicontrol('Parent', ctrl_panel, 'Style', 'popupmenu', ...
                          'String', {'Hessian 基准 (高敏感,低特异)', 'Morphology 基准 (高特异,低敏感)', 'Hybrid V4.0 (推荐, 融合与切除)'}, ...
                          'Position', [20, 45, 250, 25], ...
                          'FontSize', 10);

    % 开始处理按钮
    uicontrol('Parent', ctrl_panel, 'Style', 'pushbutton', ...
              'String', '3. 开始运行 (Run)', ...
              'Position', [20, 10, 250, 35], ...
              'FontSize', 11, 'FontWeight', 'bold', ...
              'BackgroundColor', [0.2 0.6 0.8], 'ForegroundColor', 'w', ...
              'Callback', @run_alg_cb);

% --- 定量指标面板框 ---
    metrics_panel = uipanel('Parent', f, 'Title', '实时定量分析 (Metrics)', ...
                            'Position', [0.30, 0.05, 0.68, 0.25], ...
                            'FontSize', 12, 'FontWeight', 'bold', 'BackgroundColor', 'w');

    % 修复显示不全的问题：加入 'Units', 'normalized'，并调整 Position 撑满面板
    metrics_text = uicontrol('Parent', metrics_panel, 'Style', 'text', ...
                             'Units', 'normalized', ...  % <--- 关键修复点
                             'Position', [0.05, 0.05, 0.90, 0.90], ... % <--- 占满面板的 90% 空间
                             'String', '请加载图片并运行算法...', ...
                             'FontSize', 13, 'FontWeight', 'bold', ... % 字体稍微改成13，更加精致
                             'ForegroundColor', [0.8 0.2 0.2], ...
                             'HorizontalAlignment', 'left', 'BackgroundColor', 'w');

    % ==================== 3. 创建图像展示区 (4个Axes) ====================
    ax1 = axes('Parent', f, 'Position', [0.02, 0.38, 0.22, 0.55]); title('原图 (Original)', 'FontSize', 12); set(ax1, 'XTick', [], 'YTick', []);
    ax2 = axes('Parent', f, 'Position', [0.26, 0.38, 0.22, 0.55]); title('预处理 (Preprocessed)', 'FontSize', 12); set(ax2, 'XTick', [], 'YTick', []);
    ax3 = axes('Parent', f, 'Position', [0.50, 0.38, 0.22, 0.55]); title('血管分割网络 (Vessel Map)', 'FontSize', 12); set(ax3, 'XTick', [], 'YTick', []);
    ax4 = axes('Parent', f, 'Position', [0.74, 0.38, 0.22, 0.55]); title('病灶叠加验证 (Overlay)', 'FontSize', 12); set(ax4, 'XTick', [], 'YTick', []);

    % ==================== 4. 回调函数逻辑 ====================
    
    % [回调] 加载图片
    function load_img_cb(~, ~)
        [filename, pathname] = uigetfile({'*.tif;*.png;*.jpg', 'Image Files'}, '选择眼底图像', fullfile(projectRoot, 'data', 'DRIVE', 'training', 'images'));
        if isequal(filename, 0); return; end
        
        img_name = filename;
        imgPath = fullfile(pathname, filename);
        img_rgb = imread(imgPath);
        if size(img_rgb, 3) == 3
            img_gray = rgb2gray(img_rgb);
        else
            img_gray = img_rgb;
        end
        
        % 尝试自动寻找 Ground Truth (针对 DRIVE 数据集命名规则)
        gt_filename = strrep(filename, '_training.tif', '_manual1.gif');
        gtPath = fullfile(projectRoot, 'data', 'DRIVE', 'training', '1st_manual', gt_filename);
        if exist(gtPath, 'file')
            gt = imread(gtPath);
            if size(gt, 3) == 3; gt = rgb2gray(gt); end
            gt_bw = logical(imbinarize(gt));
            metrics_text.String = '已加载原图及金标准 (Ground Truth)！准备就绪。';
            metrics_text.ForegroundColor = [0.2 0.6 0.2];
        else
            gt_bw = [];
            metrics_text.String = '警告: 未找到匹配的 Ground Truth，只能展示效果，无法计算量化指标。';
            metrics_text.ForegroundColor = [0.8 0.6 0.1];
        end
        
        % 显示原图并清空旧数据
        imshow(img_rgb, 'Parent', ax1);
        cla(ax2); cla(ax3); cla(ax4);
    end

    % [回调] 运行算法
    function run_alg_cb(~, ~)
        if isempty(img_rgb)
            errordlg('请先加载一张眼底图像！', '错误'); return;
        end
        
        metrics_text.String = '算法正在运行，请稍候...';
        metrics_text.ForegroundColor = [0.2 0.2 0.2];
        drawnow; % 强制刷新界面
        
        % 获取选择的算法
        alg_choice = alg_popup.Value;
        
        try
            tic;
            switch alg_choice
                case 1
                    [seg_bw, enhanced_img] = run_hessian_method(img_rgb);
                case 2
                    [seg_bw, enhanced_img] = run_morphology_method(img_rgb);
                case 3
                    [seg_bw, enhanced_img] = run_hybrid_method(img_rgb);
            end
            time_cost = toc;
            
            % 展示预处理图和分割图
            imshow(enhanced_img, [], 'Parent', ax2);
            imshow(seg_bw, 'Parent', ax3);
            
            % 制作红底叠加图 (Overlay)
            R = img_gray; G = img_gray; B = img_gray;
            R(seg_bw) = 255; % 血管染成红色
            G(seg_bw) = 0;
            B(seg_bw) = 0;
            overlay_img = cat(3, R, G, B);
            imshow(overlay_img, 'Parent', ax4);
            
            % 计算指标并显示
            if ~isempty(gt_bw)
                metrics = compute_metrics(seg_bw, gt_bw);
                res_str = sprintf('当前图像: %s | 耗时: %.2f 秒\n------------------------------------------------\nAccuracy (准确率):  %.4f\nSensitivity (敏感度): %.4f   <-- 漏诊控制核心\nSpecificity (特异性): %.4f   <-- 误诊控制核心\nDice Coef (综合相似度): %.4f   <-- 终极性能指标', ...
                                  img_name, time_cost, metrics.Accuracy, metrics.Sensitivity, metrics.Specificity, metrics.Dice);
                metrics_text.String = res_str;
                metrics_text.ForegroundColor = [0 0.3 0.6];
            else
                metrics_text.String = sprintf('处理完成！耗时: %.2f 秒。\n(缺少 Ground Truth，无法计算指标)', time_cost);
            end
            
        catch ME
            errordlg(['运行出错: ', ME.message], '错误');
            metrics_text.String = '算法运行失败。';
            metrics_text.ForegroundColor = [0.8 0.2 0.2];
        end
    end

end