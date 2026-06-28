% filter the reference data for heart dataset dynamic
% runa all
% 1. beamform only PA
% 2. Do the compensation
% 3. process the rest

% Create PA with compensated jitter
clear all;
close all;
addpath(genpath("k-Wave"));
addpath(genpath("MUSIC beamforming"));

path1 = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_preChallange#4';
path2 = '27thMay2024_ChickenHaert_MultyWvl_Dynamic100kHz#1';
fpath_spect = '27thMay2024_ChickenHeart_Spectrum';
subpath = 'data_ref';
subpath_save = 'data_ref_filt_disp';
fpath = path2;

fpath = fullfile(getPathData(), 'working folder', fpath);
load(fullfile(fpath, subpath, "PADATAC_clean_shift.mat"));
load(fullfile(fpath, subpath, "PAINFO_clean.mat"));
load(fullfile(fpath, subpath, "IMGDATA.mat"));
load(fullfile(fpath, subpath, "IMGINFO.mat"));
load(fullfile(fpath, subpath, "GRID0.mat"));

% load an additional 680nm frame from the spectral dataset
fpath_spect = fullfile(getPathData(), 'working folder', fpath_spect);
add_data = load(fullfile(fpath_spect, subpath, "PADATAC_clean.mat"));
PADATA_680 = add_data.PADATA(:,:,1);
add_data = load(fullfile(fpath_spect, subpath, "IMGDATA.mat"));
IMGDATA_680 = add_data.IMGDATA(:,:,1);

% in-vivo
%fr_bmode = [1, 61, 100:111];
%fr_pa_new = [1, 2, length(fr_bmode)];

% ex-vivo
index_pa = [1,2,5,6,7,8,11,13,16,18,19];
index_pa_680 = 1;
index_pa_800 = 13;
index_pa_950 = 19;

index_bmode = PAINFO.index(index_pa);
IMGDATA = IMGDATA(:,:,index_bmode);
IMGDATA = cat(3,IMGDATA_680, IMGDATA);
nfr_bmode = size(IMGDATA, 3);
IMGINFO.index = 1:nfr_bmode;
IMGINFO.t = IMGINFO.t(1:nfr_bmode);


index_680 = 1;
index_800 = find(index_pa == index_pa_800);
index_950 = find(index_pa== index_pa_950);


PAINFO.index = [index_680, index_800+1, index_950+1];
PADATA = PADATA(:,:,[index_pa_680, index_pa_800, index_pa_950]);
PADATA(:,:,1) = PADATA_680;



save(fullfile(fpath, subpath_save, "PADATAC_clean.mat"), "PADATA");
save(fullfile(fpath, subpath_save, "PAINFO_clean.mat"), "PAINFO");
save(fullfile(fpath, subpath_save, "IMGDATA.mat"), "IMGDATA");
save(fullfile(fpath, subpath_save, "IMGINFO.mat"), "IMGINFO");
save(fullfile(fpath, subpath_save, "GRID0.mat"), "GRID0");





