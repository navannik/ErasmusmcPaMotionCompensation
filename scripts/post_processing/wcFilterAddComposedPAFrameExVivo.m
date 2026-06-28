% filter the reference data for heart dataset dynamic
% runa all
% 1. Here we create a composed frame and it to PA data

% Create PA with compensated jitter
clear all;
close all;
addpath(genpath("k-Wave"));
addpath(genpath("MUSIC beamforming"));

%path1 = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_Challange#4';
%path2 = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_preChallange#4';
path3 = '27thMay2024_ChickenHaert_MultyWvl_Dynamic100kHz#1';

subpath_ref = 'data_ref_filt_disp';
subpath_subframe = 'data_ref_filt_subframe_disp';
subpath_save_uncomp = 'data_ref_filt_disp_subframe_uncomp';

% do only the ex-vivo data. In-vivo do not show much


% Generate the frame
fpath = fullfile(getPathData(), 'working folder', path3);
load(fullfile(fpath, subpath_subframe, "PADATAC_clean_shift.mat"));
% load(fullfile(fpath, subpath_subframe, "IMGDATA.mat"));
% load(fullfile(fpath, subpath_subframe, "IMGINFO.mat"));
% load(fullfile(fpath, subpath_subframe, "GRID0.mat"));

nlat = size(PADATA, 2);
nlat_sub1 = floor(nlat/3);
nlat_sub2 = ceil(nlat/3);
nlat_sub3 = ceil(nlat/3);

PADATA1 = PADATA(:,:,1);
PADATA1(:,nlat_sub1+1:end) = 0;
PADATA2 = PADATA(:,:,2);
PADATA2(:,[1:nlat_sub1, nlat_sub1+nlat_sub2:end]) = 0;
PADATA3 = PADATA(:,:,3);
PADATA3(:,1:end-nlat_sub3-1) = 0;
PADATA_composed = PADATA1+PADATA2+PADATA3;

imagesc(PADATA_composed);

% plug in the frame in the data
fpath = fullfile(getPathData(), 'working folder', path3);
load(fullfile(fpath, subpath_ref, "PADATAC_clean_shift.mat"));
load(fullfile(fpath, subpath_ref, "PAINFO_clean.mat"));
load(fullfile(fpath, subpath_ref,'dispfiles', "X.mat"));
load(fullfile(fpath, subpath_ref,'dispfiles', "Y.mat"));

PADATA(:,:,end) = PADATA_composed;
fr_corr = 2;
PAINFO.index(end) = PAINFO.index(end)-fr_corr;
X = X(:,:,1:end-fr_corr);
Y = Y(:,:,1:end-fr_corr);


save(fullfile(fpath, subpath_save_uncomp, "PADATAC_clean_shift.mat"),"-v7.3","PADATA");
save(fullfile(fpath, subpath_save_uncomp, "PAINFO_clean.mat"),"-v7.3","PAINFO");
save(fullfile(fpath, subpath_save_uncomp,"dispfiles", "X.mat"),"-v7.3","X");
save(fullfile(fpath, subpath_save_uncomp,"dispfiles", "Y.mat"),"-v7.3","Y");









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


