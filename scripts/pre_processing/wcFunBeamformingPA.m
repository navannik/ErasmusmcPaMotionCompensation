function wcFunBeamformingPA( ...
    fpath, subpath,...
    y1, y2,...
    lengthFactor,...
    index_pa)

load( fullfile( fpath, 'data_snip.mat') );
load( fullfile( fpath, 'RAW.mat') );
load( fullfile( fpath, 'RAWINFO.mat') );
%RAW = RAW(:, :, RAWINFO.index_pa(fr_pa));
RAW = RAW(:, :, index_pa);

isPA = true;


nFrames = size(RAW,3);
nAngles = 1;
nElements         = Trans.numelements;    % number of RF lines to generate
nLines            = lengthFactor*nElements;    % number of physical transducer elements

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
RF = zeros(nSamples, nLines, nFrames);    

for i = 1:nFrames

    clc();
    str = sprintf("%d out of %d",i,nFrames);
    disp(str);


    elemData = double(RAW(1:nSamples,:,i));
    % Run the beanforming algorithm
    if isPA 
        tic
        elemData = elemData(Trans.lensCorrection*4+1:end,:);
        [rfDataVec,outOfRange] = delayAndSumPA(elemData,tAngle,pitch,fs,c,x,y,rAngle,fNumber,apodFunction,apodPercentage);
        toc
    else
        elemData = elemData(Trans.lensCorrection*2*4+1:end,:);
        [rfDataVec,outOfRange] = delayAndSumCPU(1,elemData,tAngle,pitch,fs,c,x,y,rAngle,fNumber,apodFunction,apodPercentage);
    end

    %     [rfDataVec,outOfRange] = delayAndSum(elemData,tAngle,pitch,fs,c,x,y,rAngle,fNumber,apodFunction,apodPercentage);
    RF(:,:,i) = flipud(reshape(rfDataVec,[nSamples nLines]));

end

clear('RAW');

%% Envelop and Compress the data
PADATA = zeros(nSamples, nLines, nFrames);
for i = 1:nFrames
    PADATA(:,:,i) = envelopDetection2d(RF(:,:,i));
end

GRID0{2}.x = x;
GRID0{2}.z = y;
GRID0{2}.size = [nSamples, nLines];

save( fullfile(fpath, subpath, 'GRID0.mat'), "-v7.3", 'GRID0' );
save( fullfile(fpath, subpath, 'PADATA.mat'), "-v7.3", 'PADATA' );


end