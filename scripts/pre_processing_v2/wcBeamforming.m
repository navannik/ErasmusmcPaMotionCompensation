% Beamform Visual VeraSonics
clear all;
close all;

addpath('MUSIC beamforming');
addpath(genpath('k-Wave'));
addpath('k-Wave');
% read the data
path = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_preChallange#4';

path = fullfile('working folder', path);
load( fullfile(getPathData(), path, 'data_snip.mat') );
load( fullfile(getPathData(), path, 'RAW.mat') );
load( fullfile(getPathData(), path, 'RAWINFO.mat') );

y1 = 0;
y2 = -10e-3;

index_bmode2 = RAWINFO.index_bmode2;
RAWUS = RAW(:,:,index_bmode2);
clear("RAW");

%% Prepare the data for beamforming
% Here we are reading the variables need for beamforming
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
nSamples = size(RAWUS,1);

disp('Beamforming works...\n');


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

% Do the beamforming
nFrames = size(RAWUS,3);
fprintf("The beamforming for PA data is working.\n");
save_dir = fullfile(getPathData(), path, 'USDATA');
prepareFolder(save_dir);
parfor i = 1:nFrames
    fprintf('Beamforming     \b\b\b\b%d out of %d', i, nFrames);

    elemData = double(RAWUS(1:nSamples,:,i));
    elemData = elemData(Trans.lensCorrection*2*4+1:end,:);
    [rfDataVec,outOfRange] = delayAndSumCPU(1,elemData,tAngle,pitch,fs,c,x,y,rAngle,fNumber,apodFunction,apodPercentage);
    
    % post process
    RF = flipud(reshape(rfDataVec,[nSamples nLines]));
    ENV = envelopDetection2d(RF);
    USDATA = logCompression2d(ENV, 3, true);
    save_name = sprintf("US_%05d.mat", RAWINFO.index_bmode2(i));
    s = struct("USDATA", USDATA );
    save( fullfile(save_dir, save_name), "-fromstruct", s );
end

GRID0{2}.x = x;
GRID0{2}.z = y;
GRID0{2}.size = [nSamples, nLines];
save( fullfile(save_dir, "GRID0.mat"), "GRID0" );

function prepareFolder(folderName)
    if exist(folderName, 'dir')
        rmdir(folderName, 's');
    end
    mkdir(folderName);
end