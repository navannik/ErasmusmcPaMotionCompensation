% Open Visualization PA and Bmode
close('all');

% Gut
path1 = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_Challange#4';
path2 = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_preChallange#4';
% Cardiac
path3 = 'RatOxyHemoExtraWvl_2kHz_7May#3';
path4 = 'RatOxyHemoExtraWvl_2kHz_7May#4Challange';

path = path1;

load( fullfile(getPathData(), path,'imagedata', 'IMGDATA.mat') );
load( fullfile(getPathData(), path, 'IMGINFO.mat') );
load( fullfile(getPathData(), path,'imagedata', 'GRID0.mat') );


SegmentImages(IMGDATA, IMGINFO, GRID0);