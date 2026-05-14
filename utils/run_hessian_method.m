function [seg, Gsmooth] = run_hessian_method(I)
    projectRoot = 'F:\MyRetinalProject';
    addpath(genpath(fullfile(projectRoot, 'baselines', 'mukeshdelu')));

    v = 0.878; sigma = 1.415;
    [Gsmooth, mask] = preprocessImage(I, sigma);
    apc = bvd(Gsmooth, v);
    seg = postprocessVessel(apc, mask);

    fprintf('   Hessian 方法执行完成\n');
end