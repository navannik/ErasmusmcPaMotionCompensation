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

fpath = path4;
y1 = 0;
y2 = -15e-3; % for ex-vivo
timeFactor = 50; % 50 for statis and 1 fir dynamic
onlyBeamformPA = false;


subpath = 'data_ref';
lengthFactor = 10;
fr_pa1 = 1;
% Here we can only operate with the range of wvl and not with individual
% wvl. otherwise, it will corrup the IMGINFO
% create a separate filter to set the individual wavelength
fr_pa = wcGetFrSpect(); % for spectrum

fpath = fullfile(getPathData(), 'working folder', fpath);
load( fullfile( fpath, 'RAWINFO.mat') );

if onlyBeamformPA
    index_pa = RAWINFO.index_pa(fr_pa);
    disp("BeamforminPA");
    wcFunBeamformingPA(fpath, subpath, y1, y2, lengthFactor, index_pa);
    disp("Only Beamform PA exit");
    return
end
disp("Generate PAINFO");
wcFunGeneratePAINFO(fpath, subpath, timeFactor, length(fr_pa));
load( fullfile(fpath, subpath, 'PAINFO.mat') );
index = PAINFO.index;
PAINFO = wcFilterPAINFO(PAINFO, fr_pa);
PAINFO.index = 1:59;
save(fullfile(fpath, subpath, 'PAINFO.mat'),"PAINFO");

disp("Beamforming");
load( fullfile(fpath, subpath, 'PAINFO.mat') );
index_bmode = index(fr_pa);
wcFunBeamforming(fpath, subpath, y1, y2, lengthFactor, index_bmode);

disp("Generate IMGINFO");
IMGINFO.index = 1:59;
IMGINFO.t = PAINFO.t;
IMGINFO.prf = 20;
save(fullfile(fpath, subpath, 'IMGINFO.mat'),"IMGINFO");

disp("ConpensatePAForShifts");
wcFunCompensatePAforShifts(fpath, subpath);

disp("CleanPADATAandPAINFO");
wcFunCleanPADATAandPAINFO(fpath, subpath);

function [PAINFO] = wcFilterPAINFO(PAINFO, fr_pa)
    PAINFO.index = PAINFO.index(fr_pa);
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



