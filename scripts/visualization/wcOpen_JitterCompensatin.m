% Start JitterCompensation Gui
clear all;
% Gut
path0 = '27thMay2024_Rat_MultiDynamic100kHz_3wvl_preChallenge#4';
path1 = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_Challange#4';
path2 = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_preChallange#4';
% Ex vivo heart
path3 = '27thMay2024_ChickenHaert_MultyWvl_Dynamic100kHz#1';
path4 = '27thMay2024_ChickenHeart_Spectrum';
path5 = '27thMay2024_ChickenHeart_MultiWvl_Static#1';

path6 = fullfile(path2, "PADATA_low_res");


path = fullfile('working folder', path6);
%path = fullfile('working folder', path2, 'data_full');
%path = fullfile('working folder', path, 'data_full_extra_pa_frame');

fullPath = fullfile(getPathData(), path);
JitterCompensation(fullPath);