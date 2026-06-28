% filter the reference data for heart dataset dynamic
% runa all
% 1. beamform only PA
% 2. Do the compensation
% 3. process the rest

% Create PA with compensated jitter
% with this script we filter already filtered data. So we prepare the data
% for the displacement estimation. We leave alone the frames at similar
% positins so we save the computationla time for the displacement.
clear all;
close all;
addpath(genpath("k-Wave"));
addpath(genpath("MUSIC beamforming"));

path2 = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_Challange#4';
subpath = 'data_ref';
subpath_save = 'data_ref_filt_similarity';
fpath = path2;

fpath = fullfile(getPathData(), 'working folder', fpath);
load(fullfile(fpath, subpath, "PADATAC_clean_shift.mat"));
load(fullfile(fpath, subpath, "PAINFO_clean.mat"));
load(fullfile(fpath, subpath, "IMGDATA.mat"));
load(fullfile(fpath, subpath, "IMGINFO.mat"));
load(fullfile(fpath, subpath, "GRID0.mat"));

nfr_pa = size(PADATA,3);
PADATA = PADATA(:, :, [1, nfr_pa]);
PAINFO.index = [1, 2];
PAINFO.wvl = [680, 950];
PAINFO.invalid = [0,0];
PAINFO.shifts = [0,0];

nfr_bmode = size(IMGDATA,3);
IMGDATA = IMGDATA(:,:,[1,nfr_bmode]);

IMGINFO.index  = [1, 2];
IMGINFO.t  = IMGINFO.t([1,2]);


save(fullfile(fpath, subpath_save, "PADATAC_clean_shift.mat"), "PADATA");
save(fullfile(fpath, subpath_save, "PAINFO_clean.mat"), "PAINFO");
save(fullfile(fpath, subpath_save, "IMGDATA.mat"), "IMGDATA");
save(fullfile(fpath, subpath_save, "IMGINFO.mat"), "IMGINFO");
save(fullfile(fpath, subpath_save, "GRID0.mat"), "IMGINFO");



function [PAINFO] = wcFilterPAINFO(PAINFO, fr_pa)
    PAINFO.index = PAINFO.index(fr_pa);
    PAINFO.shifts = PAINFO.shifts(fr_pa);
    PAINFO.t = PAINFO.t(fr_pa);
    PAINFO.wvl = PAINFO.wvl(fr_pa);
    PAINFO.invalid = PAINFO.invalid(fr_pa);
end


