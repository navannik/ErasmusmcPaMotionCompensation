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

%path_data = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_preChallange#4';
path_data = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_Challange#4';
path_spectrum = '27thMay2024_ChickenHeart_Spectrum';

subpath = 'data_full';
subpath_save = 'data_full_extra_pa_frame';


fpath = fullfile(getPathData(), 'working folder', path_spectrum);
load(fullfile(fpath, subpath, "PADATA.mat"));
PADATA_spectrum = PADATA;

fpath = fullfile(getPathData(), 'working folder', path_data);
load(fullfile(fpath, subpath, "PADATA.mat"));
PADATA_data = PADATA;

% fit the PADATA to PADATA_spectrum
sz = size(PADATA_data);

PADATA_spectrum = PADATA_spectrum(1:sz(1), :, :);


PADATA = zeros(sz(1), sz(2), sz(3) + 1);
PADATA(:,:,1) = PADATA_spectrum(:,:,1);
PADATA(:,:,2:end) = PADATA_data;

save(fullfile(fpath, subpath_save, "PADATA.mat"), "PADATA");




% save(fullfile(fpath, subpath_save, "PADATAC_clean.mat"), "PADATA");
% save(fullfile(fpath, subpath_save, "PAINFO_clean.mat"), "PAINFO");
% save(fullfile(fpath, subpath_save, "IMGDATA.mat"), "IMGDATA");
% save(fullfile(fpath, subpath_save, "IMGINFO.mat"), "IMGINFO");
% save(fullfile(fpath, subpath_save, "GRID0.mat"), "GRID0");





