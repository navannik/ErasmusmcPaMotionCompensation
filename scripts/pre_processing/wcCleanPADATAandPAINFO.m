% Clean PADATA
% Exclude data with the wvl == -1

% Generate Temporal Data
clear('all');
close('all');

% Gut
path1 = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_Challange#4';
path2 = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_preChallange#4';
%path3 = '27thMay2024_ChickenLiver_MultiDynamic100kHz#1';
path4 = '27thMay2024_ChickenHaert_MultyWvl_Dynamic100kHz#1';
path5 = '27thMay2024_ChickenHeart_MultiWvl_Static#1';
path6 = '27thMay2024_ChickenHeart_Spectrum';
% Cardiac
% path3 = 'RatOxyHemoExtraWvl_2kHz_7May#3';
% path4 = 'RatOxyHemoExtraWvl_2kHz_7May#4Challange';

path = path6;

%path = fullfile(getPathData(), path);
path = fullfile('working folder', path, 'data_full');
path = fullfile(getPathData(), path);

load(fullfile(path, "PAINFO.mat"));
load(fullfile(path, "PADATAC.mat"));

mask = PAINFO.wvl ~= -1 & PAINFO.invalid == 0;
PADATA          = (PADATA(:,:, mask));
PAINFO.index     = PAINFO.index(mask);
PAINFO.invalid  = PAINFO.invalid(mask);
PAINFO.wvl      = PAINFO.wvl(mask);
PAINFO.shifts   = PAINFO.shifts(mask);
PAINFO.t        = PAINFO.t(mask);

save( fullfile(path,'PAINFO_clean.mat'),'-v7.3', 'PAINFO');
save( fullfile(path,'PADATAC_clean.mat'),'-v7.3', 'PADATA'); 