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
path4 = '27thMay2024_ChickenHeart_Spectrum';

fpath_ = path3;
subfolder = 'data_ref_filt_disp';
subfolder = 'data_ref_filt_disp_subframe_comp';
subfolder = 'data_ref_filt_disp_subframe_uncomp';
%subfolder = 'data_ref_similarity'; % for spectrum

%RES = 'RES_UNCOMP_';
RES = 'RES_COMP_';

fig_title = sprintf('%s\n%s', fpath_, RES);

fpath_res = fullfile(getPathData(), 'working folder', fpath_, [RES subfolder]);
fpath_data = fullfile(getPathData(), 'working folder', fpath_, subfolder);
savedir = fullfile(getPathData(), 'working folder', fpath_, 'figures');

load(fullfile(fpath_res, "CHb.mat"));
load(fullfile(fpath_res, "CHbO2.mat"));

load(fullfile(fpath_data, "IMGDATA.mat"));
load(fullfile(fpath_data, "GRID0.mat"));

img_xlim = [350, 1000];
img_ylim = [750, 1100];


Ibmode = IMGDATA(:,:,1);
Ihb = CHb;
Ihbo2 = CHbO2;
sO2 = CHbO2./(CHb + CHbO2)*100;
sO2 = sO2( CHbO2<1 & CHb<0.5 );





