% Beamform Visual VeraSonics
clear all;
close all;

addpath('MUSIC beamforming');
addpath(genpath('k-Wave'));
addpath('k-Wave');
% read the data
%fpath = 'D:\users\Anton\Vantage-4.9.2-2308102000\VerasonicsLAZRX_processing\data\Rat_680_950_1kHz_80frames_challange_14thMay';
fpath = 'D:\users\Anton\Vantage-4.9.2-2308102000\VerasonicsLAZRX_processing\data\Rat_680_950_1kHz_80frames_challange_14thMay';
path1 = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_Challange#4';
path2 = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_preChallange#4';
%path3 = '27thMay2024_ChickenLiver_MultiDynamic100kHz#1';
path4 = '27thMay2024_ChickenHaert_MultyWvl_Dynamic100kHz#1';
path5 = '27thMay2024_ChickenHeart_MultiWvl_Static#1';
path6 = '27thMay2024_ChickenHeart_Spectrum';
path = path6;

path = fullfile('working folder', path);
load( fullfile(getPathData(), path, 'data_snip.mat') );
load( fullfile(getPathData(), path, 'RAW.mat') );
load( fullfile(getPathData(), path, 'RAWINFO.mat') );
load( fullfile(getPathData(), path, 'data_full', 'PAINFO.mat') );
%load([fpath '\data.mat']);

fr_pa1 = 1;
fr_pa2 = 1000;

fr_pa = [2, 8, 15, 21, 26, 33, 46, 68, 87, 100,...
    117, 136, 149, 167, 189, 202, 220, 237, 255,...
    272, 289, 309, 333, 338, 359, 374, 389, 409,...
    427, 442, 461, 477, 493, 515, 529, 552, 568,...
    581, 602, 616, 633, 653, 668, 691, 706, 726,...
    740, 757, 779, 792, 811, 822, 842, 860, 874,...
    892, 907, 923, 948];


y1 = 0;
y2 = -15e-3;

% we take frames from 15 to 44 for the Challenga tataset
%RAW = RAW(:,:,RAWINFO.index_bmode2(PAINFO.index(fr_pa1):PAINFO.index(fr_pa2)));
RAW = RAW(:,:,RAWINFO.index_bmode2(PAINFO.index(fr_pa)));
%RAW = RAW(:,:,RAWINFO.index_bmode2(PAINFO.index(1):PAINFO.index(end)));
% Only frames that correspond to PA frames
% RAW = RAW(:,:,RAWINFO.index_bmode2(PAINFO.index(1:132)));

isPA = false;

%% Prepare the data for beamforming
% Here we are reading the variables need for beamforming
nFrames = size(RAW,3);
nAngles = 1;
nElements         = Trans.numelements;    % number of RF lines to generate
nLines            = 10*nElements;    % number of physical transducer elements

c                 = Resource.Parameters.speedOfSound;   % Speed of sound [m/s]
wvl = c*Resource.Parameters.speedCorrectionFactor/Trans.frequency/1e+6; % wavelength [m]
pitch             = Trans.spacing*wvl; % pitch of transducer [m]

fNumber           = 0.9;    % fNumber used for dynamic apodization in receive
apodFunction      = 3;      % apodization function to use, 1 = rectwin, 
                            % 2 = hanning, 3 = hamming
apodPercentage    = 70;     % percentage of full apodFunction window shape 
%                             to use for apodization
% We assume, thesampling frequency fs is constant in all receive events
fs                = Receive(1).samplesPerWave*Trans.frequency*1e+6;  % sample frequency RF data as used in Field simulations
nAcquisitions     = length(Receive);
nSamples = size(RAW,1);

% hee we will collect the beamformed data
disp('Beamdorming works...\n');

angle = 0;
reconstructionGridAngle = angle;% angle at which the grid for the beamforming is defined [deg]
tAngle            = angle;      % Originally applied beam steering angle in transmit [deg]
rAngle            = angle;      % Beam steering angle in receive [deg]

[xNew,yNew]     = linearArrayGrid(pitch,nElements,fs,c,reconstructionGridAngle,nSamples);       % rectangular linear array grid at angle reconstructionGridAngle
xlin = unique(xNew);
xlin = linspace(xlin(1), xlin(end), nLines);
ylin = unique(yNew);
ylin = ylin(ylin<y1 & ylin>y2);
[xNew, yNew] = meshgrid(xlin, ylin);
x = xNew(:);
y0 = Receive(i).startDepth*wvl;
y = yNew(:) - y0;
nSamples = length(ylin);
RF = zeros(nSamples, nLines, nFrames);   

for i = 1:nFrames

    clc();
    str = sprintf("%d out of %d",i,nFrames);
    disp(str);

    angle = 0;
    elemData = double(RAW(1:nSamples,:,i));
    % Run the beanforming algorithm
    if isPA    
        elemData = elemData(Trans.lensCorrection*4+1:end,:);
        [rfDataVec,outOfRange] = delayAndSumPA(elemData,tAngle,pitch,fs,c,x,y,rAngle,fNumber,apodFunction,apodPercentage);
    else
        elemData = elemData(Trans.lensCorrection*2*4+1:end,:);
        [rfDataVec,outOfRange] = delayAndSumCPU(1,elemData,tAngle,pitch,fs,c,x,y,rAngle,fNumber,apodFunction,apodPercentage);
    end

    %     [rfDataVec,outOfRange] = delayAndSum(elemData,tAngle,pitch,fs,c,x,y,rAngle,fNumber,apodFunction,apodPercentage);
    RF(:,:,i) = flipud(reshape(rfDataVec,[nSamples nLines]));

end

clear('RAW');

%% Envelop and Compress the data
IMGDATA = zeros(nSamples, nLines, nFrames);
for i = 1:nFrames
    Env = envelopDetection2d(RF(:,:,i));
    IMGDATA(:,:,i) = logCompression2d(Env, 3, true);
end

GRID0{2}.x = x;
GRID0{2}.z = y;
GRID0{2}.size = [nSamples, nLines];

save( fullfile(getPathData(), path, 'GRID0.mat'), "-v7.3", 'GRID0' );
save( fullfile(getPathData(), path, 'IMGDATA.mat'), "-v7.3", 'IMGDATA' );
%save( fullfile(getPathData(), path, 'RFDATA_snip.mat'), "-v7.3", 'RF' );




