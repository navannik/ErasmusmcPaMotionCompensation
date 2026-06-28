% Open Visualization PA and Bmode
close('all');

% Gut
path1 = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_Challange#4';
path2 = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_preChallange#4';
% path3 = '27thMay2024_ChickenLiver_MultiDynamic100kHz#1';
path3 = '27thMay2024_ChickenHaert_MultyWvl_Dynamic100kHz#1';
path4 = '27thMay2024_ChickenHeart_Spectrum';
% path5 = '27thMay2024_ChickenHeart_MultiWvl_Static#1';
% Cardiac
% path3 = 'RatOxyHemoExtraWvl_2kHz_7May#3';
% path4 = 'RatOxyHemoExtraWvl_2kHz_7May#4Challange';
fpath = path3;

fpath = fullfile('working folder', fpath, 'data_ref');

BMODE = 1;
PAC = 2;
PACC = 3;

option = 3;

switch option
    case BMODE
        load( fullfile(getPathData(), fpath, 'IMGDATA.mat') );
        load( fullfile(getPathData(), fpath, 'IMGINFO.mat') );
        load( fullfile(getPathData(), fpath, 'GRID0.mat') );
        VisualisationBmode(IMGDATA, IMGINFO, GRID0);
    case PAC
        load( fullfile(getPathData(), fpath, 'PADATAC.mat') );
        load( fullfile(getPathData(), fpath, 'PAINFO.mat') );
        load( fullfile(getPathData(), fpath, 'IMGDATA.mat') );
        load( fullfile(getPathData(), fpath, 'IMGINFO.mat') );
        load( fullfile(getPathData(), fpath, 'GRID0.mat') );
        VisualisationPAandBmode(PADATA, PAINFO,...
            IMGDATA, IMGINFO, GRID0);
    case PACC
        load( fullfile(getPathData(), fpath, 'PADATAC_clean.mat') );
        load( fullfile(getPathData(), fpath, 'PAINFO_clean.mat') );
        load( fullfile(getPathData(), fpath, 'IMGDATA.mat') );
        load( fullfile(getPathData(), fpath, 'IMGINFO.mat') );
        load( fullfile(getPathData(), fpath, 'GRID0.mat') );
        VisualisationPAandBmode(PADATA, PAINFO,...
            IMGDATA, IMGINFO, GRID0);
end

% load( fullfile(getPathData(), path, 'PADATAC_clean.mat') );
% load( fullfile(getPathData(), path, 'PAINFO_clean.mat') );
% load( fullfile(getPathData(), path, 'IMGDATA.mat') );
% load( fullfile(getPathData(), path, 'IMGINFO.mat') );
% load( fullfile(getPathData(), path, 'GRID0.mat') );

%load( fullfile(getPathData(), path, 'PADATAC.mat') );
%load( fullfile(getPathData(), path, 'PAINFO.mat') );
%load( fullfile(getPathData(), path, 'IMGDATA.mat') );
%load( fullfile(getPathData(), path, 'IMGINFO.mat') );
%load( fullfile(getPathData(), path, 'GRID0.mat') );

%VisualisationPAandBmode(PADATA, PAINFO,...
%     IMGDATA, IMGINFO, GRID0);

% VisualisationBmode(IMGDATA, IMGINFO, GRID0);

