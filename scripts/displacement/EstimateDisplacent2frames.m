% TAC displacement estimation
recalculate  = 1;
addpath('dispAlg');
addpath(genpath('dispAlg'));

% Gut
path0 = '27thMay2024_Rat_MultiDynamic100kHz_3wvl_preChallenge#4';
path1 = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_Challange#4';
path2 = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_preChallange#4';
% Ex vivo heart
path3 = '27thMay2024_ChickenHaert_MultyWvl_Dynamic100kHz#1';
path4 = '27thMay2024_ChickenHeart_Spectrum';
path5 = '27thMay2024_ChickenHeart_MultiWvl_Static#1';

fpath = path2;
fpath = fullfile(getPathData(), 'working folder', fpath, 'data_ref_filt_subframe_disp');
name = [];


paramFile = [fpath,'\dispfiles\PARAM_',name,'.mat'];
roiFile = [fpath,'\dispfiles\ROI_',name,'.mat'];
gridFile = [fpath,'\dispfiles\GRID_',name,'.mat'];


% remove previous RES files

fname = sprintf('%s\\dispfiles',fpath);
filenames = dir(fname);
for i = 1:length(filenames)

    if contains(filenames(i).name, 'RES_')
        delete([filenames(i).folder,'\', filenames(i).name]);
    end

end


% We calculate the displacments between the neigbouring frames
i = 0;
while(true)

    i = i+1;
    preFile = sprintf('%s\\dispfiles\\US_%s_%05d.mat',fpath,name,i);
    postFile = sprintf('%s\\dispfiles\\US_%s_%05d.mat',fpath,name,i+1);
    resFile = sprintf('%s\\dispfiles\\RES_%s_%05d.mat',fpath,name,i);

    if ~isfile(postFile); break; end
    RES = [];
    % save(resFile,"RES");
    tic
    strainMusic_01(preFile,postFile,paramFile,roiFile,gridFile,resFile);
    toc

end



