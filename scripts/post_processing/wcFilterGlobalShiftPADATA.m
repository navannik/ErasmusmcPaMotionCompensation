% Start JitterCompensation Gui
clear all
close all

% Gut
path0 = '27thMay2024_Rat_MultiDynamic100kHz_3wvl_preChallenge#4';
path1 = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_Challange#4';
path2 = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_preChallange#4';
% Ex vivo heart
path3 = '27thMay2024_ChickenHaert_MultyWvl_Dynamic100kHz#1';
path4 = '27thMay2024_ChickenHeart_Spectrum';
path5 = '27thMay2024_ChickenHeart_MultiWvl_Static#1';



path = path3;
%path = fullfile('working folder', path, 'data_full');
fpath = fullfile(getPathData(), 'working folder', path, 'data_ref_filt_subframe_disp');

shift = -30;% in vivo - 22, ex vivo -30, in vivo challange -23

load(fullfile(fpath, "PADATAC_clean.mat"));

nfr = size(PADATA,3);
for i = 1:nfr
    I = PADATA(:,:,i);
    Ishifted = [];
    if shift >= 0
        Ishifted = [I(shift+1:end, :); double(zeros(shift, size(I,2)))];
    end
    if shift < 0
        Ishifted = [double(zeros(-shift, size(I,2))); I(1:end+shift, :)];
    end
    PADATA(:,:,i) = Ishifted;
end

save(fullfile(fpath, "PADATAC_clean_shift.mat"), "PADATA");