% save data_info

close('all');
clear('all');

с
path1 = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_Challange#4';
path2 = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_preChallange#4';
path3 = '27thMay2024_ChickenLiver_MultiDynamic100kHz#1';
path4 = '27thMay2024_ChickenHaert_MultyWvl_Dynamic100kHz#1';
path5 = '27thMay2024_ChickenHeart_MultiWvl_Static#1';
path6 = '27thMay2024_ChickenHeart_Spectrum';

path = path0;

path = fullfile('working folder', path);
load( fullfile(getPathData(), path, 'data.mat') );
clear('RcvData', 'ImgData', 'ImgData');

save( fullfile(getPathData(), path, 'data_snip.mat'),'-v7.3' );

