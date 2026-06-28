% Generate RAW INFO
% Crop a small Snip of RAW data for further beamforming and tracking

close('all');
clear('all');

% fr1 = 474;
% fr2 = 494;
path0 = '27thMay2024_Rat_MultiDynamic100kHz_3wvl_preChallenge#4';
path1 = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_Challange#4';
path2 = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_preChallange#4';
path3 = '27thMay2024_ChickenLiver_MultiDynamic100kHz#1';
path4 = '27thMay2024_ChickenHaert_MultyWvl_Dynamic100kHz#1';
path5 = '27thMay2024_ChickenHeart_MultiWvl_Static#1';
path6 = '27thMay2024_ChickenHeart_Spectrum';
path = path0;

na = 3;
path = fullfile('working folder', path);
load( fullfile(getPathData(),path, 'RAW.mat') );

%load( fullfile(getPathData(), path, 'time_stamp_pa.mat') );
%load( fullfile(getPathData(), path, 'time_stamp_bmode.mat') );
% load( fullfile(getPathData(), path, 'IMGINFO.mat') );
% load( fullfile(getPathData(), path, 'PAINFO.mat') );

% how many frames are between pa frames including the pa frame
% This is for dynamic
Nfr = na*5+2; 
Nfr_bmode = na*5;
% this is for static
%Nfr = na*1+2; 
%Nfr_bmode = na*1;

nindex = size(RAW, 3);
% exclude the additional frame and pa transmission
indx3rdfr = 17:17:nindex;
indxpa = 18:17:nindex;
index_excl = sort( [1, 17:17:nindex, 18:17:nindex] );
index = 1:1:nindex;
index(index_excl) = [];

%RAW = RAW(:, :, fr1*Nfr+1:fr2*Nfr+1);

nfr = size(RAW, 3);
index = 1:1:nfr;
index_pa = 1:Nfr:nfr;
index_skip = Nfr:Nfr:nfr;
index_bmode = index;
index_bmode( sort([index_pa, index_skip]) ) = [];
index_bmode1 = index_bmode(1:3:end);
index_bmode2 = index_bmode(2:3:end);
index_bmode3 = index_bmode(3:3:end);

RAWINFO.index_pa = index_pa;
RAWINFO.index_bmode1 = index_bmode1;
RAWINFO.index_bmode2 = index_bmode2;
RAWINFO.index_bmode3 = index_bmode3;
% save(fullfile(getPathData(), path, 'RAW_snip.mat'), '-v7.3', 'RAW');
save(fullfile(getPathData(), path, 'RAWINFO.mat'), '-v7.3', 'RAWINFO');
clear("all");