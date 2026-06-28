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

path2 = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_preChallange#4';
subpath = 'data_ref_filt';
subpath_save = 'data_ref_filt_disp';
fpath = path2;

fpath = fullfile(getPathData(), 'working folder', fpath);
load(fullfile(fpath, subpath, "PADATAC_clean.mat"));
load(fullfile(fpath, subpath, "PAINFO_clean.mat"));
load(fullfile(fpath, subpath, "IMGDATA.mat"));
load(fullfile(fpath, subpath, "IMGINFO.mat"));
load(fullfile(fpath, subpath, "GRID0.mat"));

fr_pa = [1, 8, 15];
fr_pa_bmode1 = 1;
fr_pa_bmode2 = 15;

IMGDATA = IMGDATA(:,:,PAINFO.index(fr_pa_bmode1):PAINFO.index(fr_pa_bmode2));
IMGINFO.index  = IMGINFO.index(PAINFO.index(fr_pa_bmode1):PAINFO.index(fr_pa_bmode2));
IMGINFO.t  = IMGINFO.t(PAINFO.index(fr_pa_bmode1):PAINFO.index(fr_pa_bmode2));

PADATA = PADATA(:,:, fr_pa);
PAINFO = wcFilterPAINFO(PAINFO, fr_pa);

% now we need to change the indexes
PAINFO.index = PAINFO.index;
IMGINFO.index = IMGINFO.index;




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


