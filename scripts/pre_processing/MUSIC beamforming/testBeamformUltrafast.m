%elem2bmodeConv

% load data
fpath = 'D:\nav_data\PSTVerasonics\ULTRAFAST\202065161558';
% load([fpath,'\RcvData.mat']);
% load([fpath,'\Resource.mat']);
% load([fpath,'\Trans.mat']);
% load([fpath,'\Receive.mat']);

% Beam Form conventionally acquired image
nPackages = Resource.Parameters.Acq.numSuperFrames;
nFramesWP = Resource.Parameters.Acq.numFrames;
nSamples = Receive(1).endSample;
nElements = 128;

nDepths           = nSamples;   % sample points in depth to perform delay-and-sum reconstruction for
%nLines            = nLines;    % number of RF lines to generate

wvl = Resource.Parameters.speedOfSound*Resource.Parameters.speedCorrectionFactor/Trans.frequency/1e+6;        
pitch             = Trans.spacing*wvl; % pitch of transducer [m]
nElements         = Trans.numelements;    % number of physical transducer elements
tAngle            = 0;      % Originally applied beam steering angle in transmit [deg]
rAngle            = 0;      % Beam steering angle in receive [deg]
c                 = Resource.Parameters.speedOfSound;   % Speed of sound [m/s]
fNumber           = 0.9;    % fNumber used for dynamic apodization in receive
apodFunction      = 3;      % apodization function to use, 1 = rectwin,
        % 2 = hanning, 3 = hamming
apodPercentage    = 70;     % percentage of full apodFunction window shape
        %                             to use for apodization
        
fs                = Receive(1).samplesPerWave*Trans.frequency*1e+6;  % sample frequency RF data as used in Field simulations
divisionfactor    = 1;      % division factor represents ratio between fs (Field simulations) and fs as used in reality by transducer
reconstructionGridAngle = 0;% angle at which the grid for the beamforming is defined [deg]
        
startOffset = 0;  % MN Offset in seconds [s] of data from transducer, as simulated by Field. Usually Field does not start simulation at zerodepth, but a little bit deeper.

%[xNew,yNew]     = linearArrayGrid(pitch,1,fs,c,reconstructionGridAngle,nSamples);       % rectangular linear array grid at angle reconstructionGridAngle
%[xNew,yNew]    = linearArrayGridSkewed(pitch,nLines,fs,c,reconstructionGridAngle,nDepths); % skewed linear array grid at angle reconstructionGridAngle
[xNew,yNew]     = linearArrayGrid(pitch,nElements,fs,c,reconstructionGridAngle,nSamples);
yNew = yNew-Receive(1).startDepth*wvl;            
x = xNew(:);
y = yNew(:);

frames = zeros(nSamples, nElements, nFramesWP*nPackages);
nFrames = 0;
ElementData = cell(nPackages*nFrames,1);
i = 0;
%for iPackage = 1:nPackages
    for iFramesWP = 1:nFramesWP
        i = i + 1;
        % ElementData{i} = RcvData{1}((i-1)*4096+1:(i)*4096,1:128,iFramesWP);
        ElementData{i} = RcvData{2}(:,:,iFramesWP);
    end
%end
[xNew,yNew]     = linearArrayGrid(pitch,nElements,fs,c,reconstructionGridAngle,nSamples);
%for iFramesWP = 1:nFramesWP
        
        %beaforming
        reconstructionGridAngle = 0;% angle at which the grid for the beamforming is defined [deg]
        
        startOffset = 0;  % MN Offset in seconds [s] of data from transducer, as simulated by Field. Usually Field does not start simulation at zerodepth, but a little bit deeper.
        clear elemDataPre startPre
        rfframe = zeros(nSamples,nElements);
        elemData = double(ElementData{10}(1:nSamples,:));
        % determine coordinates of points to perform beam-forming for
        % center of transducer is origin of coordinate system -->(0,0), x is
        % positive to the right, y is positive upwards
            
        %xshift = -(pitch*nElements/2)+iLine*pitch;
        [rfDataVec,outOfRange] = delayAndSumCPU(1,elemData,tAngle,pitch,fs,c,x,y,rAngle,fNumber,apodFunction,apodPercentage);
%         [rfDataVec,outOfRange] = delayAndSumMatlab(elemData,tAngle,pitch,fs,c,x,y,rAngle,fNumber,apodFunction,apodPercentage);

        Ibf = reshape(rfDataVec,nSamples,nElements);
        nFrames
        
%end

[xNew,yNew]     = linearArrayGrid(pitch,nElements,fs,c,reconstructionGridAngle,nSamples);       % rectangular linear array grid at angle reconstructionGridAngle
%[xNew,yNew]    = linearArrayGridSkewed(pitch,nLines,fs,c,reconstructionGridAngle,nDepths); % skewed linear array grid at angle reconstructionGridAngle
            
%x = xNew(:);
%y = yNew(:);

tmpFrame = frames(:,:,1);
%tmpFrame = elemData;
%tmpFrame = I;
frameEnv =abs(hilbert(rfDataVec));
Ibf = reshape(frameEnv,nSamples,nElements);
maxEnv = max(max(Ibf));
minEnv = min(min(Ibf));
frameEnvlog = log(Ibf./(maxEnv - minEnv));
imagesc(frameEnvlog);
%imagesc(frameEnv,[0,maxEnv/10]);