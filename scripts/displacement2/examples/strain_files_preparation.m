%created on 04-04-2018
%this function prepares the data and files for reading in strainMusic_01.m
%as well as saves the displacement and strain plots in the specified folder
%changes made on 05-04-2018 on ROI part 
%changes made on 06-04-2018 on ROI part 
%changes made on 10-04-2018 on GRID part
%running from 12-04-2018 with 1 iteration 
%changes made on 16-04-2018 to call the function each_block_modified.m
%and the MUSIC strain algorithm directly
%changes made on 28-05-2018 to call the muscle_with_mask.m function
%changes made with Rik on 31-05-2018 to have the proper numbers while calling the filters
%changes made with Rik and Jan on 04-06-2018 to have the proper numbers 
%while calling the filters and the ccf factor and the ncores
%changes made on 05-06-2018 to have the modified USGRID
%changes made on 08-06-2018 to have the correct meshgrid part
%changes regarding the strainLSQSE_01.m function (derived from strainLSQSE.m function)
%changes made on 11-06-2018 to have correct meshgrid and PixelSpacing and SpacingBetweenSlices in m for strain
%suggestion by rik on 12-06-2017 to use 'sort' for DISPGRID
%changes made on 14-06-2018 to call the display_strain_figures.m function
%changes made on 15-06-2018 to call the median_plots.m function
%changes made on 21-06-2018 to call the clear_currentfolder.m function

%inputs to the below function (for example)
%filename = 'IMG_20140818_1_104_1.dcm';%from GE data or friedas data
%frame_no = 1; %for the ROI (muscle at rest, for example)

%function [PREFILE,POSTFILE,PARAMFILE,ROIFILE,GRIDFILE,RESFILE] = strain_files_preparation(filename)
%{
function [PREFILE,POSTFILE,PARAMFILE,RESFILE] = strain_files_preparation(filename, frame_no)

%to have the MATLAB default folder
default_folder = [pwd '\'];

%calling of the each_block_modified.m function to create the blocks of data
[Y,fileno,nof,x] = each_block_modified(filename);
%}
%{
fprintf ('Reading some information ...\n');
Y = dicominfo(filename);
fileno = 104;
nof = 148;
x = dicominfo(sprintf('reshaped_dicom_%d_1.dcm', fileno));
%}

fpath = 'I:\WORKDIR\Anton\March29_AnnaBlue_with_and_without_pad\AnnaBlue_7_ela_last_pad_20N_0.1\strain_383_385';
%preparation of the header file
fprintf('\nPreparing the header file. Please wait...\n');

USHEADER.c = 1540; %m/s
USHEADER.fs = 1.5521; %MHz
USHEADER.fc = 8; %MHz
USHEADER.nFrames = 1;
%USHEADER.nFrames = x.NumberOfFrames/x.NumberOfTemporalPositions; %for GE dataset
%USHEADER.nFrames = x.NumberOfFrames; %for EPIQ dataset
%USHEADER.system = x.ManufacturerModelName;
USHEADER.transducer = 'RAB4-8 MHz curved array volume transducer';
USHEADER.xmitAngles = [0];
%USHEADER.acquisitionDimension = x.Unknown_0020_9311;
%USHEADER.pitch = double([x.Columns x.Rows]);
USHEADER.rcvFnum = 1;
%USHEADER.signaltype = x.Format;

%USHEADER = {c, fs, fc, nFrames, system, transducer, xmitAngles, acquisitionDimension, pitch, rcvFnum, signaltype};

%a = importdata('USHEADER_pelvicfloor%d', fileno);
%open(a);
%a(1, 5) %this is an example to display string data
%a{1, 7} %this is an example to see matrix data having double data type

%saving of the header file
fileno = 1;
header = sprintf('USHEADER_elasto.mat');
fullfname = [ fpath, '/', header];
save(fullfname, 'USHEADER');

fprintf('\nThe header file has been made.\n');

%preparation of the parameter file
fprintf('\nPreparing the parameter file. Please wait...\n');

% example to build a PARAM file for 1 compound angles
 
  nrAngles = 1;
  %no_iter = 1;
  no_iter = 2;
  
  for iAngle = 1:nrAngles
    
    % set the number of iterations and the signaltype. First iteration is
    % enveloppe and second RF data (no downsampling)
    PARAM{iAngle}.no_iter = no_iter;
    PARAM{iAngle}.signaltype = {'ENV' 'RAW'};
    %PARAM{iAngle}.signaltype = {'RAW' 'RAW'};
    PARAM{iAngle}.downsampling = [];
    PARAM{iAngle}.nCCF{1} = 120;%500; %multiple of 12 because there are 12 workers/cores on musicgpuserver
    PARAM{iAngle}.nCCF{2} = 120;%500;
    
  % we use in the first iteration the standard template/kernels as
  % programmed in the function <rigidBlockMatch and in the second the      
  % freeshape mode (as descibed in the thesis of Richard Lopata). Both       
  % function has a <window> and <max_disp> parameter
    
    PARAM{iAngle}.ccf_blockmatch(1).func = @rigidBlockMatch;
    %PARAM{iAngle}.ccf_blockmatch(1).func = [];
    PARAM{iAngle}.ccf_blockmatch(1).additional.window = [5 7];%for 2D
    PARAM{iAngle}.ccf_blockmatch(1).additional.max_disp = [10 10]; %[220 1];%for 2D
    %PARAM{iAngle}.ccf_blockmatch(1).additional.window = [25 25 5];%for 3D
    %PARAM{iAngle}.ccf_blockmatch(1).additional.max_disp = [30 15 15];%for 3D  
    
    PARAM{iAngle}.ccf_blockmatch(2).func = @rigidBlockMatch;
    %PARAM{iAngle}.ccf_blockmatch(2).func = @freeshapeBlockMatch;
    PARAM{iAngle}.ccf_blockmatch(2).additional.window = [ 3 4 ];%for 2D
    PARAM{iAngle}.ccf_blockmatch(2).additional.max_disp = [6 8];%[110 1];%for 2D
    %PARAM{iAngle}.ccf_blockmatch(2).additional.window = [5 5 5];%for 3D
    %PARAM{iAngle}.ccf_blockmatch(2).additional.max_disp = [1 1 1];%for 3D
    
    % for finding the maximum shift we use the normalized cross-correlation
    % function as developed by Piotr Dollar. Use all available cores
    
    for i=1:no_iter
      
      PARAM{iAngle}.ccf_method(i).func = @normXcorrPiotr;
      PARAM{iAngle}.ccf_method(i).additional.ncores = 11;
    
    end
    
    % a standard a parabolicFit function is used for peak interpolation in both 
    % iterations.
    
    %{
    PARAM{iAngle}.ccf_peakinterp(1).func = @parabolicFit;
    PARAM{iAngle}.ccf_peakinterp(1).additional = [];
    
    PARAM{iAngle}.ccf_peakinterp(2).func = @parabolicFit;
    PARAM{iAngle}.ccf_peakinterp(2).additional = [];
    %}
    
    PARAM{iAngle}.ccf_peakinterp(1).func = [];%@parabolicFit;
    PARAM{iAngle}.ccf_peakinterp(1).additional = [];
    
    PARAM{iAngle}.ccf_peakinterp(2).func = @interpFast;%@parabolicFit;
    PARAM{iAngle}.ccf_peakinterp(2).additional.nIter = 10;
    %PARAM{iAngle}.ccf_peakinterp(2).additional.fieldsnIter = 10;
    PARAM{iAngle}.ccf_peakinterp(2).additional.psize = 3;
    PARAM{iAngle}.ccf_peakinterp(2).additional.method = 'spline';
    PARAM{iAngle}.ccf_peakinterp(2).additional.ncores = 11;%23;
    
    % we use a filter, implemented in the function <RigidMedian> in both
    % axial and lateral direction. Only 3 cores are used. Kernel is given
    % in mtr
    
    for i=1
    
      PARAM{iAngle}.axfilter(i).func = @rigidMedianFilter;
      %PARAM{iAngle}.axfilter(i).func = [];
      PARAM{iAngle}.axfilter(i).additional.kernel = [1e-02 1e-02];%for 2D
      %PARAM{iAngle}.axfilter(i).additional.kernel = [1e-03 1e-03 1e-03];%for 3D
      PARAM{iAngle}.axfilter(i).additional.ncores = 11;%23;
 
      PARAM{iAngle}.latfilter(i).func = @rigidMedianFilter;
      %PARAM{iAngle}.latfilter(i).func = [];
      PARAM{iAngle}.latfilter(i).additional.kernel = [1e-02 1e-02];%for 2D
      %PARAM{iAngle}.latfilter(i).additional.kernel = [1e-03 1e-03 1e-03];%for 3D
      PARAM{iAngle}.latfilter(i).additional.ncores = 11;%23;
      
      %PARAM{iAngle}.elefilter(i).func = @rigidMedianFilter;
      PARAM{iAngle}.elefilter(i).func = [];
      %PARAM{iAngle}.elefilter(i).additional.kernel = [5.39e-05 2.078e-04];%for 2D
      %PARAM{iAngle}.elefilter(i).additional.kernel = [1e-03 1e-03 1e-03];%for 3D
      %PARAM{iAngle}.elefilter(i).additional.ncores = 11;%23;
      
    end
    
     for i=2:(no_iter + 1)
    
      PARAM{iAngle}.axfilter(i).func = @rigidMedianFilter;
      %PARAM{iAngle}.axfilter(i).func = [];
      PARAM{iAngle}.axfilter(i).additional.kernel = [1e-02 1e-02]; %[5.39e-05 2.078e-04];%for 2D
      %PARAM{iAngle}.axfilter(i).additional.kernel = [1e-04 1e-04 1e-04];%for 3D
      PARAM{iAngle}.axfilter(i).additional.ncores = 11;%23;
 
      PARAM{iAngle}.latfilter(i).func = @rigidMedianFilter;
      %PARAM{iAngle}.latfilter(i).func = [];
      PARAM{iAngle}.latfilter(i).additional.kernel = [1e-02 1e-02];%[5.39e-05 2.078e-04];%for 2D
      %PARAM{iAngle}.latfilter(i).additional.kernel = [1e-04 1e-04 1e-04];%for 3D
      PARAM{iAngle}.latfilter(i).additional.ncores = 11;%23;
      
      %PARAM{iAngle}.elefilter(i).func = @rigidMedianFilter;
      PARAM{iAngle}.elefilter(i).func = [];
      %PARAM{iAngle}.elefilter(i).additional.kernel = [5.39e-05 2.078e-04];%for 2D
      %PARAM{iAngle}.elefilter(i).additional.kernel = [1e-04 1e-04 1e-04];%for 3D
      %PARAM{iAngle}.elefilter(i).additional.ncores = 11;%23;
      
    end
    
    
    % strain is calculated in the last iteration by a LSQSE method,
    % implemented in the function <strainLSQSE>
    
    PARAM{iAngle}.postprocessing(1).func = [];
    PARAM{iAngle}.postprocessing(1).additional = [];
    PARAM{iAngle}.postprocessing(2).func = [];
    PARAM{iAngle}.postprocessing(2).additional = [];
    
    %PARAM{iAngle}.postprocessing(1).func = @strainLSQSE_01;
    %PARAM{iAngle}.postprocessing(1).additional.window = [1 1 1];%for 3D
    %PARAM{iAngle}.postprocessing(1).additional.window = [5e-03 5e-03 5e-03];%for 3D
    %PARAM{iAngle}.postprocessing(1).additional.window = [1e-03 1e-03 1e-03];%for 3D
    %PARAM{iAngle}.postprocessing(1).additional.ncores = 6;
        
     PARAM{iAngle}.postprocessing(2).func = @strainLSQSE_01;
     %PARAM{iAngle}.postprocessing(2).func = [];
     PARAM{iAngle}.postprocessing(2).additional.window = [1e-02 1e-02];%for 2D
     %PARAM{iAngle}.postprocessing(2).additional.window = [1e-03 1e-03 1e-03];%for 3D
     PARAM{iAngle}.postprocessing(2).additional.ncores = 11;
    
    % and after all we do a clean up 
    %{
    PARAM{iAngle}.final_iter_only = 1;
    PARAM{iAngle}.filtered_disps_only = 1;
    %}
    
    PARAM{iAngle}.final_iter_only = 0;
    PARAM{iAngle}.filtered_disps_only = 0;
    
  end  

%saving of the parameter file
param = sprintf('PARAM_elasto.mat');
fullfname = [ fpath, '/', param];
save(fullfname, 'PARAM');

%for running strainMusic_01.m
PARAMFILE = param;

fprintf('\nThe parameter file has been made.\n');
%{
%preparation of the ROI file, PRE file and POST file
fprintf('\nPreparing the ROI file. Please wait...\n\n');

%to choose the block of data for prefile, postfile and then ROI
%{
fprintf('There are %d frames of data.\n' , x.NumberOfTemporalPositions);
prompt = 'Write the frame no. for prefile and press "Enter"\n';
fr1 = input(prompt);
%}
%{
for fr1 = (1:(x.NumberOfTemporalPositions -1))
%if else condition to choose the right pre data block
if fr1<10 
    pre = sprintf ('US_pelvicfloor%d_0000%d.mat' , fileno, fr1);
elseif (fr1>=10 || fr1<=99)
    pre = sprintf ('US_pelvicfloor%d_000%d.mat' , fileno, fr1);
else
    pre = sprintf ('US_pelvicfloor%d_00%d.mat' , fileno, fr1);
end

%for running strainMusic_01.m
PREFILE = pre;
%}
%the below part is to get the ROI by drawing the muscle manually
%{
Y1 = importdata(post); %all frames of data from USDATA
Y2 = reshape(Y1{1},Y.Rows,Y.Columns,nof);
fprintf('Please draw the region of interest (ROI) in the image from postfile.\n');
figure(1), frame1 = imshow(Y2(:,:,52));%arbitrarily chosen frame in POSTFILE

R = imfreehand;
R1 = createMask(R, frame1);
%R2 =(R1.* nof);
%}

%the below part is to get the ROI from friedas segmentation
fprintf('Reading the mask file for ROI. Please wait...\n');
[R1] = muscle_with_mask(filename, frame_no,Y,fileno,nof,x);

%running of this loop to create a ROI in 3D same size
%as the PRE and POST files
ROI_3D = 0;
for i= 1:nof
    %ROI_3D(:,:,1,i) = R1(:,:);%when R1 comes from the manual drawing of the muscle
    ROI_3D(:,:,1,i) = R1(:,:,1,i);%when R1 comes from deep learning segmentation
    %the if condition is to make first and last 3 frames as blank/black
    if i == 1 || i == 2 || i == 3 || i == (nof-2) || i == (nof-1) || i == (nof)
    ROI_3D(:,:,1,i) = 0; %pixel value as zero means black
    end
end
%ROI{1} = (ROI_3D);
%ROI{1} = squeeze(ROI_3D);

ROI{1} = logical(squeeze(ROI_3D));

%{
%ROI{1} = [];
%the strainMusic_01.m now works with empty ROI
%}

%saving of the roi file
roi = sprintf('ROI_pelvicfloor%d.mat', fileno);
save(roi, 'ROI');

%for running strainMusic_01.m
ROIFILE = roi;

fprintf('\nThe ROI file has been made.\n');

%preparation of the GRID file
fprintf('\nPreparing the GRID file. Please wait...\n');

%{
%USGRID = [];
%DISPGRID = [];
%}

ROI_3Ds = logical(squeeze(ROI_3D));
siz = size(ROI_3Ds); %the whole size of the data

%the linear indices of the whole data for all values
%{
for i = 1:(siz(1)*siz(2)*siz(3))
IND(i) = i;
end

[USGRD.x USGRD.y USGRD.z] = ind2sub(siz, IND);
USGRD.size = siz;

USGRID{1} = USGRD;
%}

%the linear indices in distance form

Width = double(Y.Width);
Height = double(Y.Height);
nof = double(nof);  

%PixelSpacing and SpacingBetweenSlices in m
PixelSpacing = Y.PixelSpacing.*10^-3;
SpacingBetweenSlices = Y.SpacingBetweenSlices.*10^-3;

%the below three lines should have PixelSpacing and SpacingBetweenSlices
x_cart = 0:PixelSpacing(1):((Width-1)*PixelSpacing(1));
y_cart = 0:SpacingBetweenSlices :((nof-1)*SpacingBetweenSlices);
z_cart = 0:PixelSpacing(2):((Height-1)*PixelSpacing(2));
[xMatrix, yMatrix, zMatrix] = meshgrid(x_cart,z_cart,y_cart);
%(the above line is to get the size properly 238x226x148)

%{
x_cart = 1:Y.PixelSpacing(1):((Height+2)*Y.PixelSpacing(1));
y_cart = 1:Y.PixelSpacing(2):((Width+2)*Y.PixelSpacing(2));
z_cart = 1:Y.SpacingBetweenSlices:((nof+2)*Y.SpacingBetweenSlices);
[xMatrix, yMatrix, zMatrix] = meshgrid(y_cart,x_cart,z_cart);
%}

%USGRID{1}.x = [xMatrix(:)]';
%USGRID{1}.y = [yMatrix(:)]';
%USGRID{1}.z = [zMatrix(:)]';
%USGRID{1}.y = [zMatrix(:)]';
%USGRID{1}.z = [yMatrix(:)]';
%(imp -- x is lateral, y is axial and z is elevational in cartesian(probably)
%xMatrix is lateral, yMatrix is elevational, zMatrix is axial for strainMusic_01.m)
USGRID{1}.size = siz;

%to get the indices for only the 1 values in the ROI
%(required for sub2ind)
%the number of displacement calculations come from the dispgrid

n = 0;
for i = 1:siz(1)
    for j = 1:siz(2)
        for k = 1:siz(3)
            if ROI_3Ds(i,j,k) == 1
            n = n+1;
            I(n) = i;
            J(n) = j;
            K(n) = k;
            end
        end
    end
end

indices = sub2ind(siz, I, J, K);%for GRID file
DSPGRD.indices = sort(uint32(indices));%to have the indices in ascending order

DISPGRID{1,1} = DSPGRD;
DISPGRID{2,1} = DSPGRD;
DISPGRID{3,1} = DSPGRD;

%saving of the grid file
grid = sprintf('GRID_pelvicfloor%d.mat', fileno);
save(grid, 'USGRID', 'DISPGRID');

%for running strainMusic_01.m
GRIDFILE = grid;

fprintf('\nThe GRID file has been made.\n');

%preparation of the RESULT file
fprintf('\nPreparing the RES file. Please wait...\n');
%}
%creation and saving of the empty res file
RES = [];
resfile = sprintf('RES_elasto.mat');
fullfname = [ fpath, '/', resfile];
save(fullfname, 'RES');

%for running strainMusic_01.m
RESFILE = resfile;

fclose all; %this command is to close the open USHEADER etc. files. otherwise deleting does not work

fprintf('\nThe RES file has been made.\n\n');

%{
%all the outputs of the function, which are required for strainMusic_01.m
%PREFILE = pre;%the first block of data
%POSTFILE = post;%the last block of data
%PARAMFILE = param;
%ROIFILE = roi;
%GRIDFILE = grid;
%RESFILE = resfile;

%to run the prefile loops
for fr1 = (1:(x.NumberOfTemporalPositions -1))
%if else condition to choose the right pre data block
if fr1<10 
    pre = sprintf ('US_pelvicfloor%d_0000%d.mat' , fileno, fr1);
elseif (fr1>=10 || fr1<=99)
    pre = sprintf ('US_pelvicfloor%d_000%d.mat' , fileno, fr1);
else
    pre = sprintf ('US_pelvicfloor%d_00%d.mat' , fileno, fr1);
end

%for running strainMusic_01.m
PREFILE = pre;

%to run the postfile loop
for fr2= (fr1+1)%1:(x.NumberOfTemporalPositions)
    
%taking all the postfiles from first frame to last frame
if fr2<10
    post = sprintf ('US_pelvicfloor%d_0000%d.mat' ,fileno ,fr2);
elseif fr2>=10 || fr2<=99
    post = sprintf ('US_pelvicfloor%d_000%d.mat' ,fileno ,fr2);
else
    post = sprintf ('US_pelvicfloor%d_00%d.mat' ,fileno ,fr2);
end

%for running strainMusic_01.m
POSTFILE = post;

%calling of the MUSIC strain algorithm
fprintf('Dataname: GE Data %d Preframe: %d Postframe: %d\n' ,fileno ,fr1 ,fr2);
fprintf('Total no. of frames in data: %d' ,x.NumberOfTemporalPositions);
fprintf ('\nStarting strain calculations. Please wait...\n');

res = strainMusic_01(PREFILE, POSTFILE, PARAMFILE, ROIFILE, GRIDFILE, RESFILE);

%to check the codes running
%res = importdata(sprintf('RES_pelvicfloor%d.mat', fileno));

%creating and saving the res and figures in a folder
new_dir = sprintf('GE_Data_%d' ,fileno);
mkdir(new_dir);
cd (new_dir);

%saving of the res in a RESFILE and the GRIDFILE in the created folder
saved_res = sprintf('RES_pelvicfloor%d_preframe_%d_postframe_%d.mat', fileno, fr1, fr2);
save(saved_res, 'res');
grid = sprintf('GRID_pelvicfloor%d.mat', fileno);
save(grid, 'USGRID', 'DISPGRID');
param = sprintf('PARAM_pelvicfloor%d.mat', fileno);
save(param, 'PARAM');

%saving of the figure in created folder
%folder_part1 = 'C:\Users\z172181\Documents\MATLAB\';
%folder_part2 = sprintf('GE_Data_%d_mesh' , fileno);
%folder1 = [folder_part1 folder_part2];
%folder_part1 = 'C:\Users\Shreya\Documents\MATLAB\';
%folder1 = [folder_part1 new_dir];
folder1 = [default_folder new_dir];
display_strain_figures(folder1, fileno, fr1, fr2, default_folder)

%return to the MATLAB default folder
%cd C:\Users\z172181\Documents\MATLAB\

end
%end of the for loop for strain calculations and postfiles

end
%end of the for loop for strain calculations and prefiles

%fclose all; %this command is to close the open RESFILE etc. files. otherwise deleting does not work

%plotting and saving of the strain versus number of frames plot
median_plots(new_dir, fileno, 1, x.NumberOfTemporalPositions, default_folder);

%return to the MATLAB default folder
cd (default_folder);
%cd C:\Users\z172181\Documents\MATLAB\ %for MUSIC GPU server
%cd C:\Users\Shreya\Documents\MATLAB\ %for GPU PC

%clearing the current folder/MATLAB default folder
clear_currentfolder(fileno, x.NumberOfTemporalPositions);

end
%this is the end of the whole function


%displaying the results from RESFILE and saving the figures
%{
%fig = figure(fr2),
figure(fr2),
scatter3(USGRID{1}.x(res{1}.dispindx{1}),USGRID{1}.y(res{1}.dispindx{1}),USGRID{1}.z(res{1}.dispindx{1}),[],res{1,1}.axf{1,1}),
caxis([-35 15]),
title(title1);
%}
%{
fig = figure(fr2);
fig_name = sprintf('Dataname_%d_Preframe_%d_Postframe_%d.fig' ,fileno ,fr1 ,fr2);
% new_dir = sprintf('GE_Data_%d' ,fileno);
% mkdir(new_dir);
% cd (new_dir);
savefig(fig, fig_name);
close(fig);
%openfig(fig_name);%to open the figure
%}
%}
