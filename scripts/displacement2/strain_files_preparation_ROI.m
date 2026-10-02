% create ROI
clear all;
close all;

% Gut
path0 = '27thMay2024_Rat_MultiDynamic100kHz_3wvl_preChallenge#4';
path1 = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_Challange#4';
path2 = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_preChallange#4';
% Ex vivo heart
path3 = '27thMay2024_ChickenHaert_MultyWvl_Dynamic100kHz#1';
path4 = '27thMay2024_ChickenHeart_Spectrum';
path5 = '27thMay2024_ChickenHeart_MultiWvl_Static#1';

fpath= path1;

fpath = fullfile(getPathData(),'working folder', fpath, 'data_ref_filt_disp');
load(fullfile(fpath, "IMGDATA.mat"));

I = uint8(IMGDATA(:,:,1));
imagesc(IMGDATA(:,:,1));

p = drawpolygon();
mask = double(poly2mask(p.Position(:,1),p.Position(:,2),size(I,1),size(I,2)));
mask(mask==0)=NaN;
mask = reshape(mask,size(I,1),size(I,2));

subplot(1,2,1);imagesc(I.*uint8(mask));
subplot(1,2,2);imagesc(I);
ROI{1} = uint32(mask);

save([fpath, '\dispfiles\ROI0.mat'],'-v7.3','ROI');