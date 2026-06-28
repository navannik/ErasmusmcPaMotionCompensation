% Beamform Visual VeraSonics
clear all;
close all;

addpath('MUSIC beamforming');
addpath(genpath('k-Wave'));
addpath('k-Wave');
% read the data
path1 = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_Challange#4';
path2 = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_preChallange#4';

path3 = '27thMay2024_ChickenHaert_MultyWvl_Dynamic100kHz#1';
path4 = '27thMay2024_ChickenHeart_Spectrum';
fpath = path2;

fpath = fullfile('working folder', fpath);
load( fullfile(getPathData(), fpath, 'data.mat') );


isExtraPW = 1;
coef = 50; % 50 for dynamic data

nfr = Resource.RcvBuffer(2).numFrames;
nfr = nfr*(na*1 + ne + 1);
%nfr = length(Receive);

% Spleat the data on Subframes
RAW = zeros(1920,128,nfr);
k = 0;
count = 1;
for i = start_receive+1:length(Receive)
    fr1 = Receive(i).startSample;
    fr2 = Receive(i).endSample;
    k = k+1;
    RAW(:,:,k) = RcvData{2}(fr1:fr2,:,Receive(i).framenum);
end

save([fpath '\RAW.mat'],'-v7.3','RAW');
clear('all');