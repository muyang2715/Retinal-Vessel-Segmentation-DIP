function visualize_results(I, seg, Gsmooth, method)
% 可视化结果

new_image = zeros(size(seg,1), size(seg,2), 3, 'uint8');
new_image(:,:,1) = uint8(seg * 255);

overlapImage = imfuse(I, new_image, 'blend', 'Scaling', 'joint');

figure('Name', ['Result - ' method], 'NumberTitle','off', 'Position',[100 100 1600 500]);

subplot(1,4,1); imshow(I);           title('Original Image');
subplot(1,4,2); imshow(Gsmooth,[]);  title('Preprocessed');
subplot(1,4,3); imshow(seg);         title('Vessel Map');
subplot(1,4,4); imshow(overlapImage);title('Original + Segmentation');

sgtitle(['Retinal Vessel Segmentation - ' upper(method)]);

disp('   可视化完成');
end