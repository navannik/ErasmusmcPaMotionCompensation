% filter the reference data for heart dataset dynamic
% runa all
% 1. Here we create a composed frame and it to PA data

% Create PA with compensated jitter
clear all;
close all;
addpath(genpath("k-Wave"));
addpath(genpath("MUSIC beamforming"));

%path1 = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_Challange#4';
path2 = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_preChallange#4';
%path3 = '27thMay2024_ChickenHaert_MultyWvl_Dynamic100kHz#1';

subpath_ref = 'data_ref_filt_disp';
subpath_subframe = 'data_ref_filt_subframe_disp';
subpath_save_comp = 'data_ref_filt_disp_subframe_comp';

% do only the ex-vivo data. In-vivo do not show much


% Generate the frame
fpath = fullfile(getPathData(), 'working folder', path2);
load(fullfile(fpath, subpath_subframe, "PADATAC_clean_shift.mat"));
load(fullfile(fpath, subpath_subframe, "PAINFO_clean.mat"));
% load(fullfile(fpath, subpath_subframe, "IMGDATA.mat"));
% load(fullfile(fpath, subpath_subframe, "IMGINFO.mat"));
% load(fullfile(fpath, subpath_subframe, "GRID0.mat"));
% 
load(fullfile(fpath, subpath_subframe, "dispfiles", "X.mat"));
load(fullfile(fpath, subpath_subframe, "dispfiles", "Y.mat"));
load(fullfile(fpath, subpath_subframe, "dispfiles", "ROI0.mat"));


nlat = size(PADATA, 2);
nlat_sub1 = floor(nlat/3);
nlat_sub2 = ceil(nlat/3);
nlat_sub3 = ceil(nlat/3);

% Calculate the compensated PADATA for each wavelength


nfr = size(X,3);
ROI_mask = double(repmat(ROI{1},1,1, nfr));
X_mask = X.*ROI_mask;
Y_mask = Y.*ROI_mask;

nfr1 = PAINFO.index(1);
nfr2 = PAINFO.index(2);
nfr3 = PAINFO.index(3);

X1 = X_mask(:,:,nfr1);
x1 = X1(:);
Y1 = Y_mask(:,:,nfr1);
y1 = Y1(:);

X2 = X_mask(:,:,nfr2);
x2 = X2(:);
Y2 = Y_mask(:,:,nfr2);
y2 = Y2(:);

X3 = X_mask(:,:,nfr3);
x3 = X3(:);
Y3 = Y_mask(:,:,nfr3);
y3 = Y3(:);


PADATA1 = PADATA(:,:,1);
PADATA2 = PADATA(:,:,2);
PADATA3 = PADATA(:,:,3);


PADATA2_comp = PADATA(:,:,2);
PADATA3_comp = PADATA(:,:,3);

for i = 1:length(x2)
    if y2(i) ~=0 && x2(i) ~=0
        PADATA2_comp(y1(i), x1(i)) = PADATA2(y2(i), x2(i));
    end
end

for i = 1:length(x3)
    if y3(i) ~=0 && x3(i) ~=0
        PADATA3_comp(y1(i), x1(i)) = PADATA3(y3(i), x3(i));
    end
end

% for i = 1:length(x_950)
%     if y_950(i) ~=0 && x_950(i) ~=0
%         PADATA_950_comp(y0(i), x0(i)) = PADATA_950(y_950(i), x_950(i));
%     end
% end

PADATA1(:,nlat_sub1+1:end) = 0;
PADATA2_comp(:,[1:nlat_sub1, nlat_sub1+nlat_sub2:end]) = 0;
PADATA3_comp(:,1:end-nlat_sub3-1) = 0;
PADATA_composed = PADATA1+PADATA2_comp+PADATA3_comp;

imagesc(PADATA_composed);

% plug in the frame in the data
fpath = fullfile(getPathData(), 'working folder', path2);
load(fullfile(fpath, subpath_ref, "PADATAC_clean_shift.mat"));
load(fullfile(fpath, subpath_ref, "PAINFO_clean.mat"));
load(fullfile(fpath, subpath_ref,'dispfiles', "X.mat"));
load(fullfile(fpath, subpath_ref,'dispfiles', "Y.mat"));

%PADATA = PADATA(:,:,1:end-2);
PADATA(:,:,end) = PADATA_composed;
fr_corr = 1;
PAINFO.index(end) = PAINFO.index(end)-fr_corr;
X = X(:,:,1:end-fr_corr);
Y = Y(:,:,1:end-fr_corr);

save(fullfile(fpath, subpath_save_comp, "PADATAC_clean_shift.mat"),"-v7.3","PADATA");
save(fullfile(fpath, subpath_save_comp, "PAINFO_clean.mat"),"-v7.3","PAINFO");
save(fullfile(fpath, subpath_save_comp,"dispfiles", "X.mat"),"-v7.3","X");
save(fullfile(fpath, subpath_save_comp,"dispfiles", "Y.mat"),"-v7.3","Y");








% save(fullfile(fpath, subpath_save, "PADATAC_clean.mat"), "PADATA");
% save(fullfile(fpath, subpath_save, "PAINFO_clean.mat"), "PAINFO");
% save(fullfile(fpath, subpath_save, "IMGDATA.mat"), "IMGDATA");
% save(fullfile(fpath, subpath_save, "IMGINFO.mat"), "IMGINFO");
% save(fullfile(fpath, subpath_save, "GRID0.mat"), "IMGINFO");



function [PAINFO] = wcFilterPAINFO(PAINFO, fr_pa)
    PAINFO.index = PAINFO.index(fr_pa);
    PAINFO.shifts = PAINFO.shifts(fr_pa);
    PAINFO.t = PAINFO.t(fr_pa);
    PAINFO.wvl = PAINFO.wvl(fr_pa);
    PAINFO.invalid = PAINFO.invalid(fr_pa);
end


