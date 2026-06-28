% Generates the accumulative displacement X, and Y from LAT and AX
% Calculte the displacement files
clear all;
close all;

% Gut
path0 = '27thMay2024_Rat_MultiDynamic100kHz_3wvl_preChallenge#4';
path1 = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_Challange#4';
path2 = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_preChallange#4';
% Ex vivo heart
path3 = '27thMay2024_ChickenHaert_MultyWvl_Dynamic100kHz#1';
path4 = '27thMay2024_ChickenHeart_Spectrum';
path5 = '27thMay2024_ChickenHeart_MultiWvl_Static#1';

fpath = path3;

fpath = fullfile(getPathData(), 'working folder', fpath, 'data_ref_filt_disp');

load(fullfile(fpath,'dispfiles','ROI_.mat'));
load(fullfile(fpath,'IMGDATA.mat'));


[nr, nc, ~] = size(IMGDATA);

ROI{1} = CutBorders(nr, nc, ROI{1});

save(fullfile(fpath,'dispfiles','ROI0.mat'),'ROI');


% leavs nc and nr in the center of each image
function DATA_cut = CutBorders(nr, nc, DATA)

    [nr_data, nc_data, nfr] = size(DATA);
     wc = (nc_data - nc)/2;
     wr = (nr_data - nr)/2;
     DATA_cut = zeros(nr, nc, nfr);
     for i = 1:nfr
        I_tmp = DATA(:,:,i);
        DATA_cut(:,:,i) = I_tmp(wr+1:nr_data-wr, wc+1:nc_data-wc);
     end

end









