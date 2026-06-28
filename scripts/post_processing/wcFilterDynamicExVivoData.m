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

path3 = '27thMay2024_ChickenHaert_MultyWvl_Dynamic100kHz#1';
subpath = 'data_ref';
subpath_save = 'data_ref_filt_disp';
fpath = path3;

fpath = fullfile(getPathData(), 'working folder', fpath);
load(fullfile(fpath, subpath, "PADATAC_clean.mat"));
load(fullfile(fpath, subpath, "PAINFO_clean.mat"));
load(fullfile(fpath, subpath, "IMGDATA.mat"));
load(fullfile(fpath, subpath, "IMGINFO.mat"));
load(fullfile(fpath, subpath, "GRID0.mat"));

% we puth the b-mode frames we want to keep.
% we need to change the indexes of PA data respectively
fr_bmode = [1, 61, 100:111];
fr_pa_new = [1,2, length(fr_bmode)];

IMGDATA = IMGDATA(:,:,PAINFO.index(fr_pa_bmode));
IMGINFO.index  = IMGINFO.index(PAINFO.index(fr_pa_bmode));
IMGINFO.t  = IMGINFO.t(PAINFO.index(fr_pa_bmode));

PADATA = PADATA(:,:, fr_pa);
PAINFO = wcFilterPAINFO(PAINFO, fr_pa);

% now we need to change the indexes
PAINFO.index0 = PAINFO.index;
IMGINFO.index0 = IMGINFO.index;

IMGINFO.index = 1:length(fr_pa_bmode);
for i = 1:length(fr_pa)
    PAINFO.index(i) = find(fr_pa_bmode == fr_pa(i));
end



save(fullfile(fpath, subpath_save, "PADATAC_clean.mat"), "PADATA");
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


