% Calculte the displacement files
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

fpath = path2;

fpath = fullfile(getPathData(), 'working folder', fpath, 'data_ref_filt_disp');

load(fullfile(fpath,'dispfiles','LAT.mat'));
load(fullfile(fpath,'dispfiles','AX.mat'));
load(fullfile(fpath,'dispfiles','LATF.mat'));
load(fullfile(fpath,'dispfiles','AXF.mat'));
load(fullfile(fpath,'dispfiles','IMGDATA.mat'));
load(fullfile(fpath,'dispfiles','GRID_.mat'));
load(fullfile(fpath,'dispfiles','ROI_.mat'));

% make a grid to display
xlin = 1:size(IMGDATA,2);
ylin = 1:size(IMGDATA,1);


[X0, Y0] = meshgrid(xlin,ylin);


nfr = size(AX, 3);
X = zeros(size(X0,1), size(X0,2), nfr);
Y = X;
D = X;

X(:,:,1) = X0;
Y(:,:,1) = Y0;
for i = 1:nfr-1
    X(:,:,i+1) = X(:,:,i) + LAT(:,:,i);
    Y(:,:,i+1) = Y(:,:,i) + AX(:,:,i);
    D = sqrt(X.^2 + Y.^2);
end

ROI_mask = repmat(ROI{1},1,1, nfr);
X_mask = X.*ROI_mask;
Y_mask = Y.*ROI_mask;

for i = 1:nfr

    x = X_mask(:,:,i);
    x = x(:);
    y = Y_mask(:,:,i);
    y = y(:);
    imagesc(IMGDATA(:,:,i));
    hold on;
    x = x(1:200:end);
    y = y(1:200:end);
    plot(x,y,'.r');

end












