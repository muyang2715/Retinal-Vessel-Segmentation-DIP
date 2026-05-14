function seg = postprocessVessel(apc, mask)
% Post-processing Step: masking, CLAHE, threshold, and removal of small segment.
%
% INPUTS
%   apc: adaptive principal curvature
%   mask    : region of interest
%
% OUTPUT
%   seg : vessel map after post-processing

% Masking
apc_mask = apc.*(mask/255);

%CLAHE
apc_clahe = adapthisteq(apc_mask,'numTiles',[4 4],'nBins',256);

% Thresholding
thresh = isodata(apc_clahe);
apc_thresh = uint8(im2bw(apc_clahe,thresh ));

%If the ISODATA method fails to produce a suitable threshold, a manually
%selected threshold value may be used instead.
% thresh = 0.15;
%apc_thresh = uint8(im2bw(apc_clahe,thresh));


% Filtering out small segments
seg = bwareaopen(apc_thresh, 50);


    % ---- local ISODATA function ----
 function [level,MAT,MBT]=isodata(Image)

% Reference :T.W. Ridler, S. Calvard, Picture thresholding using an iterative selection method, 
%            IEEE Trans. System, Man and Cybernetics, SMC-8 (1978) 630-632.

Image = im2uint8(Image(:));

% STEP 1: Compute mean intensity of image from histogram, set T=mean(I)
[counts,N]=imhist(Image);
counts(1)=0;
i=1;
mu=cumsum(counts);
T(i)=(sum(N.*counts))/mu(end);
T(i)=round(T(i));

% STEP 2: compute Mean above T (MAT) and Mean below T (MBT) using T from
% step 1
mu2=cumsum(counts(1:T(i)));
MBT=sum(N(1:T(i)).*counts(1:T(i)))/mu2(end);

mu3=cumsum(counts(T(i):end));
MAT=sum(N(T(i):end).*counts(T(i):end))/mu3(end);
i=i+1;
% new T = (MAT+MBT)/2
T(i)=round((MAT+MBT)/2);

% STEP 3 to n: repeat step 2 if T(i)~=T(i-1)
while abs(T(i)-T(i-1))>=1
    mu2=cumsum(counts(1:T(i)));
    MBT=sum(N(1:T(i)).*counts(1:T(i)))/mu2(end);
    
    mu3=cumsum(counts(T(i):end));
    MAT=sum(N(T(i):end).*counts(T(i):end))/mu3(end);
    
    i=i+1;
    T(i)=round((MAT+MBT)/2); 
    Threshold=T(i);
end

 % Normalize the threshold to the range [i, 1].
level = (Threshold - 1) / (N(end) - 1);
MAT = MAT / (N(end) - 1);
MBT = MBT / (N(end) - 1);
 end
end
