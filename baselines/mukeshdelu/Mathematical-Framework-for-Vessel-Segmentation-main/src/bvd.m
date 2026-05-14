function apc = bvd(I, v)
% Blood Vessel Detection: fractional Hessianl filtering, Adaptive Principal Computation
%
%   apc = bvd(I, v)
%
% INPUTS
%   Image : the denoised green channel is used.
%   v     : fractional order (e.g., 0.878)
%
% OUTPUT
%   apc   : adaptive principal curvature map, same size as input grayscale



    % ---- Fractional kernel coefficients
    N = 1 - v + v/gamma(v);
    p = (2*gamma(v)*(1 - v) + 1) / (2*N*gamma(v));
    q = (2^(v - 1)) / (N*gamma(v));
    r = (3^v - 1) / (2*N*gamma(v));

    % fractional kernels
    kx = [  p, 0, -p;
            q, 0, -q;
            r, 0, -r ];
    ky = [  p,  q,  r;
            0,  0,  0;
           -p, -q, -r ];

    % ---- First-order fractional gradients ----
    Ix = imfilter(I, kx, 'replicate', 'conv');
    Iy = imfilter(I, ky, 'replicate', 'conv');

    % ---- Second-order (Hessian entries) ----
    FHxx = imfilter(Ix, kx, 'replicate', 'conv');
    FHxy = imfilter(Iy, kx, 'replicate', 'conv');   % mixed derivative
    FHyy = imfilter(Iy, ky, 'replicate', 'conv');

    % ---- Vectorized principal curvatures of fractional Hessian H = [gxx gxy; gxy gyy] ----
    K  = (FHxx + FHyy) / 2;                          % mean curvature 
   H = FHxx .* FHyy - (FHxy.^2);     % Gaussian curvature

    % ---- Adaptive principal curvature ----
    pc_max = K + sqrt( K.^2 - H );    

    % ---- Adaptive principal curvature ----
    pc_min = K - sqrt( K.^2 - H );

    % ---- Adaptive principal curvature ----
    apc = (3*pc_max + pc_min) / 2;         
    apc = im2uint8(apc/max(apc(:)));
end
