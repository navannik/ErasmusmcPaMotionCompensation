% Open Visualization PA and Bmode
close('all');

% Gut
path0 = '27thMay2024_Rat_MultiDynamic100kHz_3wvl_preChallenge#4';
path1 = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_Challange#4';
path2 = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_preChallange#4';
% Ex vivo heart
path3 = '27thMay2024_ChickenHaert_MultyWvl_Dynamic100kHz#1';
path4 = '27thMay2024_ChickenHeart_Spectrum';
path5 = '27thMay2024_ChickenHeart_MultiWvl_Static#1';

fpath = path3;

%fpath = fullfile('working folder', fpath, 'data_ref_filt_disp');
fpath = fullfile('working folder', fpath, 'data_ref_filt_subframe_disp');

BMODE = 1;
PAC = 2;
PACC = 3;

option = 1;

switch option
    case BMODE
        load( fullfile(getPathData(), fpath, 'IMGDATA.mat') );
        load( fullfile(getPathData(), fpath, 'IMGINFO.mat') );
        load( fullfile(getPathData(), fpath, 'GRID0.mat') );
        load( fullfile(getPathData(), fpath,'dispfiles', 'ROI0.mat') );
        load( fullfile(getPathData(), fpath,'dispfiles', 'X.mat') );
        load( fullfile(getPathData(), fpath,'dispfiles', 'Y.mat') );
        % filter the grid points
        nfr = size(X,3);
        ROI_mask = double(repmat(ROI{1},1,1, nfr));
        X_mask = X.*ROI_mask;
        Y_mask = Y.*ROI_mask;

        VisualisationBmodeDisp(IMGDATA, IMGINFO, GRID0, X_mask, Y_mask);
    case PAC
        load( fullfile(getPathData(), fpath, 'PADATAC.mat') );
        load( fullfile(getPathData(), fpath, 'PAINFO.mat') );
        load( fullfile(getPathData(), fpath, 'IMGDATA.mat') );
        load( fullfile(getPathData(), fpath, 'IMGINFO.mat') );
        load( fullfile(getPathData(), fpath, 'GRID0.mat') );
        VisualisationPAandBmode(PADATA, PAINFO,...
            IMGDATA, IMGINFO, GRID0);
    case PACC
        load( fullfile(getPathData(), fpath, 'PADATAC_clean_shift.mat') );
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

