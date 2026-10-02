% Beamform Visual VeraSonics
clear all;
close all;

addpath('MUSIC beamforming');
addpath(genpath('k-Wave'));
addpath('k-Wave');
% read the data
path = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_preChallange#4';
path = fullfile(getPathData(), 'working folder', path, 'US_902_1123');

load(fullfile(path,'USDATA.mat'));
IMGDATA = USDATA(:,:,[1:28, end]);

save( fullfile(path, "IMGDATA.mat"), '-v7.3', 'IMGDATA' );