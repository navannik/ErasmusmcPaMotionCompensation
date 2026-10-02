% Beamform Visual VeraSonics
clear all;
close all;

addpath('MUSIC beamforming');
addpath(genpath('k-Wave'));
addpath('k-Wave');
% read the data
path = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_preChallange#4';

path = fullfile(getPathData(), 'working folder', path, 'US_902_1123');
files = dir(fullfile(path,'US_*.mat'));
names = {files.name};

nFrames = length(names);
name = names{1};
data = load(fullfile(path, name));
sz = size(data.USDATA);
USDATA = zeros(sz(1), sz(2), nFrames);
USDATA(:,:,1) = data.USDATA;
for i = 1:length(names)
    name = names{i};
    fprintf("i = %d, name = %s\n",i, name);
    data = load(fullfile(path, name));
    USDATA(:,:,i) = data.USDATA;
end

save( fullfile(path, "USDATA.mat"), '-v7.3', 'USDATA' );