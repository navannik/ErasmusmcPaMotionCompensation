% runa all
% 1. beamform only PA
% 2. Do the compensation
% 3. process the rest

% Remark: to create Ref data from Static and spectrum data, use
% wcRunAllSpectrum

% Create PA with compensated jitter
clear all;
close all;
addpath(genpath("k-Wave"));
addpath(genpath("MUSIC beamforming"));

% Gut
path0 = '27thMay2024_Rat_MultiDynamic100kHz_3wvl_preChallenge#4';
path1 = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_Challange#4';
path2 = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_preChallange#4';
% Ex vivo heart
path3 = '27thMay2024_ChickenHaert_MultyWvl_Dynamic100kHz#1';
path4 = '27thMay2024_ChickenHeart_Spectrum';
path5 = '27thMay2024_ChickenHeart_MultiWvl_Static#1';

fpath = path1;


subpath = 'data_ref';
timeFactor = 1; % 50 for statis and 1 fir dynamic
lengthFactor = 10;
y1 = 0;
%y2 = -15e-3; % for ex-vivo
y2 = -10e-3; % for in vivo
fr_pa1 = 683; % keep fr_pa1 = 1, otherwise there will be prblems!
fr_pa2 = 700; % for spectrum use 59, Dynamic 18
onlyBeamformPA = false;

% Here we can only operate with the range of wvl and not with individual
% wvl. otherwise, it will corrup the IMGINFO
% create a separate filter to set the individual wavelengths
fr_pa = fr_pa1:fr_pa2;
%fr_pa = wcGetFrSpect(); % for spectrum

fpath = fullfile(getPathData(), 'working folder', fpath);
load( fullfile( fpath, 'RAWINFO.mat') );
nfr_pa_max = length(RAWINFO.index_pa);

if onlyBeamformPA
    index_pa = RAWINFO.index_pa(fr_pa);
    disp("BeamforminPA");
    wcFunBeamformingPA(fpath, subpath, y1, y2, lengthFactor, index_pa);
    disp("Only Beamform PA exit");
    return
end
disp("Generate PAINFO");
wcFunGeneratePAINFO(fpath, subpath, timeFactor, 1, nfr_pa_max);

disp("Beamforming");
load( fullfile(fpath, subpath, 'PAINFO.mat') );
index_bmode = RAWINFO.index_bmode2(PAINFO.index(fr_pa1):PAINFO.index(fr_pa2));
wcFunBeamforming(fpath, subpath, y1, y2, lengthFactor, index_bmode);

disp("Generate IMGINFO");
wcFunGenerateIMGINFO(fpath, subpath, timeFactor);

disp("AdjustPAINFO");
% We have aleady loaded it during the BEamforming step
PAINFO = wcFilterPAINFO(PAINFO, fr_pa);
PAINFO.index = PAINFO.index - PAINFO.index(1) + 1;
save(fullfile(fpath, subpath, 'PAINFO.mat'),"PAINFO");

disp("ConpensatePAForShifts");
wcFunCompensatePAforShifts(fpath, subpath);

disp("CleanPADATAandPAINFO");
wcFunCleanPADATAandPAINFO(fpath, subpath);

function [PAINFO] = wcFilterPAINFO(PAINFO, fr_pa)
    PAINFO.index = PAINFO.index(fr_pa);
    PAINFO.index = PAINFO.index - PAINFO.index(1) + 1;
    PAINFO.shifts = PAINFO.shifts(fr_pa);
    PAINFO.t = PAINFO.t(fr_pa);
    PAINFO.wvl = PAINFO.wvl(fr_pa);
    PAINFO.invalid = PAINFO.invalid(fr_pa);
end

function [IMGINFO] = wcFilterIMGINFO(IMGINFO, fr_bmode)
    IMGINFO.index = IMGINFO.index(fr_bmode);
    IMGINFO.t = IMGINFO.t(fr_bmode);
end

function [fr_pa, wvl] = wcGetFrSpect()
    wvl = 680:5:970;
    fr_pa = [1, 7, 14, 21, 26, 35, 43, 60, 79, 97, 115, 132, 156, 163,...
184, 201, 220, 235, 252, 270, 286, 310, 321, 340, 355, 375, 390, 410, 425,...
440, 460, 480, 495, 510, 525, 545, 560, 580, 595, 615, 630, 650, 665, 685,...
700, 720, 735, 750, 770, 785, 802, 820, 840, 855, 870, 888, 904, 921, 940];

end

function indexes = GetPaBmodeIndexes(nfr, timeFactor, fpath)
    PRF_laser = 20; % Hz

    data = load(fullfile(fpath, 'data_snip.mat'));
    dt = data.SeqControl(data.scTimeToNextAcq_USFast).argument + ...
    (data.na-1)*data.SeqControl(data.scTimeToNextAcq_USAngleFast).argument;
    %dt = dt*1e-6; % for dynamic acquisition
    %dt = dt*50*1e-6 % for static acquisition
    dt = dt*timeFactor*1e-6;
    clear('data');
    
    % dt = 10000*1e-6;
    PRF_bmode = 1/dt; % Hz
    N = PRF_bmode/PRF_laser; % number of Bmode frames between PA acquisitions 20Hz is laser PRF
    
    
    indexes    = 1:N:nfr*N;

end



