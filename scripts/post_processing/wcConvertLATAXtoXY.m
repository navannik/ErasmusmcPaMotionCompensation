% Generates the accumulative displacement X, and Y from LAT and AX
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

%fpath = fullfile(getPathData(), 'working folder', fpath, 'data_ref_filt_disp');
fpath = fullfile(getPathData(),'working folder', fpath, 'data_ref_filt_subframe_disp');

load(fullfile(fpath,'dispfiles','LAT.mat'));
load(fullfile(fpath,'dispfiles','AX.mat'));
load(fullfile(fpath,'dispfiles','LATF.mat'));
load(fullfile(fpath,'dispfiles','AXF.mat'));
load(fullfile(fpath,'IMGDATA.mat'));


[nr, nc, ~] = size(IMGDATA);
LAT = CutBorders(nr, nc, LAT);
AX = CutBorders(nr, nc, AX);
% make a grid to display
xlin = 1:size(IMGDATA,2);
ylin = 1:size(IMGDATA,1);


[X0, Y0] = meshgrid(xlin,ylin);


nfr = size(AX, 3);
X = zeros(size(X0,1), size(X0,2), nfr+1);
Y = X;

X(:,:,1) = X0;
Y(:,:,1) = Y0;
for i = 1:nfr
    X(:,:,i+1) = X(:,:,i) + LAT(:,:,i);
    Y(:,:,i+1) = Y(:,:,i) + AX(:,:,i);
end

save(fullfile(fpath,'dispfiles','X.mat'),'X');
save(fullfile(fpath,'dispfiles','Y.mat'),'Y');

% leavs nc and nr in the center of each image
function DATA_cut = CutBorders(nr, nc, DATA)

    [nr_data, nc_data, nfr] = size(DATA);
     wc = (nc_data - nc)/2;
     wr = (nr_data - nr)/2;
     DATA_cut = zeros(nr, nc, nfr);
     for i = 1:nfr
        I_tmp = DATA(:,:,i);
        DATA_cut(:,:,i) = I_tmp(wr+1:nr_data-wr, wc+1:nc_data-wc);
     end

end









