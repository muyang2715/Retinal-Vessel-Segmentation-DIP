function [IgreenSmooth, mask] = preprocessImage(I, sigma)
% PREPROCESSIMAGE  Split channels, create mask, and smooth green channel.
% 
% INPUTS
%   Irgb  : RGB fundus image (uint8 or double in [0,1])
%   sigma : Gaussian std-dev for smoothing (e.g., 1.45)
%
% OUTPUTS
%   IgreenSmooth : Smoothed green channel (double)
%   mask         : Eroded FOV mask derived from red channel (uint8 0..255)


    % Ensure uint8 in [0,255] for consistent thresholds
    if isa(I,'double')
        if max(I(:))<=1, I = im2uint8(I); else, I = uint8(I); end
    end

    % --- Channel split
    R = I(:,:,1); % red channel
    G = I(:,:,2); % green channel
    
    %Generation of image mask from red channel
    maskBW = im2bw(R,20/255);
    se = strel('diamond',15);
    mask = im2uint8(imerode(maskBW,se));
    mask = uint8(mask) * 255;  % uint8 mask in {0,255}

    
    % --- Gaussian smoothing of green channel
    IgreenSmooth = imgaussfilt(double(G), sigma);
end
