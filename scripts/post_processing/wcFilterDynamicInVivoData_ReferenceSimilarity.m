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

path1 = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_Challange#4';
path2 = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_preChallange#4';
subpath = 'data_ref';
subpath_save = 'data_ref_similarity';
fpath = path2;

fpath = fullfile(getPathData(), 'working folder', fpath);
load(fullfile(fpath, subpath, "PADATAC_clean.mat"));
load(fullfile(fpath, subpath, "PAINFO_clean.mat"));
load(fullfile(fpath, subpath, "IMGDATA.mat"));
load(fullfile(fpath, subpath, "IMGINFO.mat"));
load(fullfile(fpath, subpath, "GRID0.mat"));
load(fullfile(fpath, subpath, "wvl.mat"));


pa_index = [1, 11, 12];
bmode_index = PAINFO.index(pa_index);

PADATA = PADATA(:,:,pa_index);

PAINFO.index = [1,2,3];
PAINFO.wvl = [680, 800, 950];
wvl = [680, 800, 950];

IMGDATA = IMGDATA(:,:,bmode_index);

IMGINFO.index = [1,2,3];
IMGINFO.t = IMGINFO.t(1:3);





save(fullfile(fpath, subpath_save, "PADATAC_clean.mat"), "PADATA");
save(fullfile(fpath, subpath_save, "PAINFO_clean.mat"), "PAINFO");
save(fullfile(fpath, subpath_save, "IMGDATA.mat"), "IMGDATA");
save(fullfile(fpath, subpath_save, "IMGINFO.mat"), "IMGINFO");
save(fullfile(fpath, subpath_save, "GRID0.mat"), "GRID0");
save(fullfile(fpath, subpath_save, "wvl.mat"), "wvl");


function [PAINFO] = wcFilterPAINFO(PAINFO, fr_pa)
    PAINFO.index = PAINFO.index(fr_pa);
    PAINFO.shifts = PAINFO.shifts(fr_pa);
    PAINFO.t = PAINFO.t(fr_pa);
    PAINFO.wvl = PAINFO.wvl(fr_pa);
    PAINFO.invalid = PAINFO.invalid(fr_pa);
end


