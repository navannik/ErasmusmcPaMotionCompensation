% script to process input RF data and position data
% global fhData
% user input data
% clear all

global tsData posData
inputPath = 'G:\murab_ugb\Free Hand Scanning\FreehandUltrafast\Verasonics\Data';
%inputFileNameNew = 'Fcal17_7_53_4_28';

% Initialization
%{
fullFileName = [inputPath,'\',inputFileNameNew,'.mat'];
fprintf('loading file %s\n',fullFileName);
load(fullFileName);
fprintf('file is uploaded\n',fullFileName);
%}
% Beaforming
%fhData = [];

fhData.img.n = nFramesWP*nPackages;

nSamplesMax = Receive(1).endSample;
nSamples = P.endDepth*2*2;

[fhData.img.frames, fhData.img.linx, fhData.img.liny] = beamformAllConv(...
    RcvData{1}, ...
    P.endDepth*2*2,... % nSamples
    Receive(1).endSample,...%nSamplesWP
    nFramesWP,... %nFramesWP
    nPackages,... % nPackages
    Trans.spacingMm*1e-3,... %pitch
    Receive(1).samplesPerWave*Trans.frequency*1e+6 ... % fs
    );

% Verasonics Time Stamps
interLineTime = SeqControl(scTimeToNextAcqLines).argument;
interFrameTime = SeqControl(scTimeToNextAcqFrames).argument;
dt = (interFrameTime+interLineTime*(nLines-1))*1e-6;
fhData.img.ts = 0: dt: (dt*nFramesWP*nPackages);


% AmfiTrack Positions
[ fhData.pos.t, fhData.pos.q ] = usbdata2pos( typecast(posData,'uint8'), 64 );
[ ~, fhData.pos.n ] = size(fhData.pos.t);

% AmfiTrack Time Stamps
dts = typecast(tsData,'int64');
fhData.pos.ts = zeros(1,length(dts));
fhData.pos.ts(1) = 0;
for i = 2:length(dts)
  if dts(i) < 0
    dts(i) = dts(i-1);
  end
    fhData.pos.ts(i) =  double(fhData.pos.ts(i-1))+double(dts(i-1))*1e-9;
end
%dt = ones(1,fhData.pos.n);% comment this
%dt = dt*fhData.img.ts(fhData.img.n)/fhData.pos.n;% comment this
%fhData.pos.ts = zeros(fhData.pos.n,1);
%for i = 2:fhData.pos.n
%    fhData.pos.ts(i) = fhData.pos.ts(i-1)+dt(i-1);
%end

% AmfiTrack Positions
% [ fhData.pos.t, fhData.pos.q ] = usbdata2pos( typecast(posData,'uint8'), 64 );

% Remove coordinates spike
i = 1;
for ihlp = 1:fhData.pos.n
    if ( fhData.pos.t(1,i) < -1e+4 ) || ( fhData.pos.t(1,i ) > 1e+4 )||...
          ( fhData.pos.t(2,i) < -1e+4 ) || ( fhData.pos.t(2,i ) > 1e+4 )|| ...
          ( fhData.pos.t(3,i) < -1e+4 ) || ( fhData.pos.t(3,i ) > 1e+4 )|| ...
          ( fhData.pos.q(1,i) < -3.14 ) || ( fhData.pos.t(1,i ) > 3.14 )|| ...
          ( fhData.pos.q(2,i) < -3.14 ) || ( fhData.pos.t(2,i ) > 3.14 )|| ...
          ( fhData.pos.q(2,i) < -3.14 ) || ( fhData.pos.t(2,i ) > 3.14 )
        fhData.pos.t(:,i) = [];
        fhData.pos.q(:,i) = [];
        fhData.pos.ts(i) = [];
        fhData.pos.n = fhData.pos.n - 1;
        i = i - 1;
    end
    i = i + 1;
end
% fill int he position frames
fhData.pos.frames = zeros(4,4,fhData.pos.n);
for i = 1:fhData.pos.n
    R = eye(4);
    R(1:3,1:3) = qGetR(fhData.pos.q(:,i));
   [ T, ~ ] = getTranslationMetrix(fhData.pos.t(1,i),fhData.pos.t(2,i),fhData.pos.t(3,i));
    H = T*R;
    fhData.pos.frames(:,:,i) = H;
end
c = clock();
inputFileName = sprintf('%i_%i_%i_%i_%i', c(4), c(5), round(c(6)), c(2), c(3));
fullFileName = [inputPath,'\','Calib',inputFileName,'.mat'];
save(fullFileName,'-v7.3','fhData');

ts = fhData.pos.ts;
subplot(3,2,1);plot( ts, fhData.pos.t(1,:)); ylabel('x'); grid on
subplot(3,2,2);plot( ts, fhData.pos.t(2,:)); ylabel('y');grid on
subplot(3,2,3);plot( ts, fhData.pos.t(3,:)); ylabel('z');grid on
subplot(3,2,4);plot( ts, fhData.pos.q(2,:)); ylabel('qx');grid on
subplot(3,2,5);plot( ts, fhData.pos.q(3,:)); ylabel('qy'); grid on
subplot(3,2,6);plot( ts, fhData.pos.q(4,:)); ylabel('qz');grid on




 