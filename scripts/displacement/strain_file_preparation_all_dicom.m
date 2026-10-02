% prepare all files for displacement estimation from a single B-mode
% dataset
% in this version of the code, the parameterfile is simplified to only one
% angle and one itteration

% Gut
path0 = '27thMay2024_Rat_MultiDynamic100kHz_3wvl_preChallenge#4';
path1 = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_Challange#4';
path2 = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_preChallange#4';
% Ex vivo heart
path3 = '27thMay2024_ChickenHaert_MultyWvl_Dynamic100kHz#1';
path4 = '27thMay2024_ChickenHeart_Spectrum';
path5 = '27thMay2024_ChickenHeart_MultiWvl_Static#1';



fpath = path3;
recalcUSandGRID = 1;
decimation = 1;
StartFrame = 1;
EndFrame = -1;

%fpath = fullfile(getPathData(), 'working folder', fpath, 'data_ref_filt_disp');
fpath = fullfile(getPathData(), 'working folder', fpath, 'data_ref_filt_subframe_disp');

load(fullfile(fpath, "IMGDATA.mat"));
load(fullfile(fpath, "GRID0.mat"));
load(fullfile(fpath, "ROI0.mat"));
if EndFrame == -1
    EndFrame = size(IMGDATA, 3);
end


% na = 3;
name = [];

% prepare USHEADER
USHEADER.c = 1540;
fname = sprintf('%s\\dispfiles\\USHEADER_%s',fpath,name);
save(fname, '-v7.3', 'USHEADER');

% prepare PARAM
% preparation of the header file
fprintf('\nPreparing the header file. Please wait...\n');

% set the number of iterations and the signaltype. First iteration is
% enveloppe and second RF data (no downsampling)
PARAM{1}.no_iter = 1;
PARAM{1}.signaltype = {'ENV'};
PARAM{1}.downsampling = [];
PARAM{1}.nCCF{1} = 120; % multiple of 12 because there are 12 workers/cores on musicgpuserver
    
% we use in the first iteration the standard template/kernels as
% programmed in the function <rigidBlockMatch and in the second the      
% freeshape mode (as descibed in the thesis of Richard Lopata). Both       
% function has a <window> and <max_disp> parameter
    
PARAM{1}.ccf_blockmatch(1).func = @rigidBlockMatch;
PARAM{1}.ccf_blockmatch(1).additional.window = [80 100]; %for 2D [ax lat]
PARAM{1}.ccf_blockmatch(1).additional.max_disp = [20 50]; %[220 1];%for 2D [ax lat]

% for finding the maximum shift we use the normalized cross-correlation
% function as developed by Piotr Dollar. Use all available cores

PARAM{1}.ccf_method(1).func = @normXcorrPiotr;
% PARAM{1}.ccf_method(1).additional.ncores = 11;
PARAM{1}.ccf_method(1).additional.ncores = 23; % For Verasonics V2 of ErasmusMC

% a standard a parabolicFit function is used for peak interpolation in both 
% iterations.

PARAM{1}.ccf_peakinterp(1).func = @parabolicFit;
PARAM{1}.ccf_peakinterp(1).func = [];
PARAM{1}.ccf_peakinterp(1).additional = [];

% we use a filter, implemented in the function <RigidMedian> in both
% axial and lateral direction. Only 3 cores are used. Kernel is given
% in mtr
    
% PARAM{1}.axfilter(1).func = @rigidMedianFilter;
% PARAM{1}.axfilter(1).func = [];
% Ex-vivo:
% PARAM{1}.axfilter(1).additional.kernel = [1e-04 1e-04];%for 2D
% PARAM{1}.axfilter(1).additional.ncores = 11;%23;
% 
% PARAM{1}.latfilter(1).func = @rigidMedianFilter;
% % PARAM{1}.latfilter(1).func = [];
% PARAM{1}.latfilter(1).additional.kernel = [1e-04 1e-04];%for 2D
% PARAM{1}.latfilter(1).additional.ncores = 11;%23;

% In-vivo
PARAM{1}.axfilter(1).func = @rigidMedianFilter;
%PARAM{1}.axfilter(1).func = [];
PARAM{1}.axfilter(1).additional.kernel = [1e-04 1e-04];%for 2D
PARAM{1}.axfilter(1).additional.ncores = 23;%23;

PARAM{1}.latfilter(1).func = @rigidMedianFilter;
%PARAM{1}.latfilter(1).func = [];
PARAM{1}.latfilter(1).additional.kernel = [1e-04 1e-04];%for 2D
PARAM{1}.latfilter(1).additional.ncores = 23;%23;

PARAM{1}.elefilter(1).func = [];
    
%      for i=2:(no_iter + 1)
%     
%       PARAM{iAngle}.axfilter(i).func = @rigidMedianFilter;
%       %PARAM{iAngle}.axfilter(i).func = [];
%       PARAM{iAngle}.axfilter(i).additional.kernel = [1e-02 1e-02]; %[5.39e-05 2.078e-04];%for 2D
%       %PARAM{iAngle}.axfilter(i).additional.kernel = [1e-04 1e-04 1e-04];%for 3D
%       PARAM{iAngle}.axfilter(i).additional.ncores = 11;%23;
%  
%       PARAM{iAngle}.latfilter(i).func = @rigidMedianFilter;
%       %PARAM{iAngle}.latfilter(i).func = [];
%       PARAM{iAngle}.latfilter(i).additional.kernel = [1e-02 1e-02];%[5.39e-05 2.078e-04];%for 2D
%       %PARAM{iAngle}.latfilter(i).additional.kernel = [1e-04 1e-04 1e-04];%for 3D
%       PARAM{iAngle}.latfilter(i).additional.ncores = 11;%23;
%       
%       %PARAM{iAngle}.elefilter(i).func = @rigidMedianFilter;
%       PARAM{iAngle}.elefilter(i).func = [];
%       %PARAM{iAngle}.elefilter(i).additional.kernel = [5.39e-05 2.078e-04];%for 2D
%       %PARAM{iAngle}.elefilter(i).additional.kernel = [1e-04 1e-04 1e-04];%for 3D
%       %PARAM{iAngle}.elefilter(i).additional.ncores = 11;%23;
%       
%     end
    
    
% strain is calculated in the last iteration by a LSQSE method,
% implemented in the function <strainLSQSE>

PARAM{1}.postprocessing(1).func = [];
PARAM{1}.postprocessing(1).additional = [];

PARAM{1}.final_iter_only = 0;
PARAM{1}.filtered_disps_only = 0;
%     
% PARAM{1}.postprocessing(1).func = @strainLSQSE_01;
% PARAM{1}.postprocessing(1).additional.window = [1e-04 1e-04];%for 3D
% PARAM{1}.postprocessing(1).additional.ncores = [];             

% saving of the parameter file

fname = sprintf('%s\\dispfiles\\PARAM_%s',fpath,name);
save(fname, '-v7.3', 'PARAM');

% Generate Grid and US files
if recalcUSandGRID

    % in this test, we generate US files from the pre generated GRID and
    % GRID
    
    load(fullfile(fpath, "IMGDATA.mat"));

    if EndFrame == -1
        EndFrame = size(IMGDATA, 3);
    end
    
    % remove previous USDATA objects
    fname = sprintf('%s\\dispfiles',fpath);
    filenames = dir(fname);
    for i = 1:length(filenames)
    
        if contains(filenames(i).name, 'US_')
            delete([filenames(i).folder,'\', filenames(i).name]);
        end
    
    end
    
    % estimate IMGDATA
    IMGDATA = IMGDATA(:,:,StartFrame:decimation:EndFrame);
    nfr = size(IMGDATA,3);
    % add zeros around the image
    toLat = PARAM{1}.ccf_blockmatch(1).additional.window(2) + ...
        PARAM{1}.ccf_blockmatch(1).additional.max_disp(2);
    toAx = PARAM{1}.ccf_blockmatch(1).additional.window(1) + ...
        PARAM{1}.ccf_blockmatch(1).additional.max_disp(1);

    IMGDATA_ =zeros(size(IMGDATA, 1) + 2*toAx,...
        size(IMGDATA, 2) + 2*toLat, nfr);

    ROI_ =zeros(size(ROI{1}, 1) + 2*toAx,...
        size(ROI{1}, 2) + 2*toLat);
    ROI_(toAx+1:end-toAx, toLat+1:end-toLat) =  ROI{1};
    ROI{1} = ROI_;
    for i = 1:nfr
        IMGDATA_(toAx+1:end-toAx, toLat+1:end-toLat, i) =  IMGDATA(:,:,i);
    end
    IMGDATA = IMGDATA_;
    save([fpath,'/dispfiles/IMGDATA.mat'],'-v7.3','IMGDATA','decimation','StartFrame','EndFrame');
    fname = sprintf('%s\\dispfiles\\ROI_.mat',fpath);
    save(fname,'-v7.3','ROI');
    % create a series of data-files
    for i = 1:nfr
        USDATA{1} = IMGDATA(:,:,i);
        fname = sprintf('%s\\dispfiles\\US_%s_%05i.mat',fpath,name,i);
        save(fname,'-v7.3','USDATA');
    end
    
    % create grid-file
    load(fullfile(fpath, "GRID0.mat"));
    
    % recalculate grid if needed
    xlin = unique(GRID0{2}.x);
    zlin = unique(GRID0{2}.z);
    dx = xlin(2) - xlin(1);
    dz = zlin(2) - zlin(1);
    xlin = linspace(xlin(1)-toLat*dx, xlin(end)+toLat*dx, length(xlin)+2*toLat);
    zlin = linspace(zlin(1)-toAx*dz, zlin(end)+toAx*dz, length(zlin)+2*toAx);

    [X, Z] = meshgrid(xlin,zlin);

    USGRID{1}.x = X(:);
    USGRID{1}.y = [];
    USGRID{1}.z = Z(:);

%     USGRID{1}.x = GRID0{2}.x;
%     USGRID{1}.y = [];
%     USGRID{1}.z = GRID0{2}.z;
    USGRID{1}.size = size(IMGDATA(:,:,1)');
    
    DISPGRID = cell(2,1);
    DISPGRID{1,1}.indices = 1:numel(IMGDATA(:,:,1));
    DISPGRID{2,1}.indices = 1:numel(IMGDATA(:,:,1));
    
    fname = sprintf('%s\\dispfiles\\GRID_%s.mat',fpath,name);
    save(fname,'-v7.3','USGRID','DISPGRID');
    fprintf('dx = %f mm, dz = %f mm\n', dx*1e+3, dz*1e+3);

end





