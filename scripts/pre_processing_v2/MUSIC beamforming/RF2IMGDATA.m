% RF2IMGDATA

clear all
close all

fpath = 'D:\nav_data\PSTVerasonics\Paper_PhantomMeasurements\reflectors_speed\200fps\phantom\#4';
att = 0.5; % for phantom
% att = 0; % for water
% att = 0; % for muscle
% att = 0;
endDepth = 170;

load([fpath,'\RFDATA_BF.mat']);
RFDATA = RFDATA_BF;
% load([fpath,'\RFDATA.mat']); % for the focal transmission
load([fpath,'\GRID0.mat']);

load([fpath,'\Resource.mat']);
load([fpath,'\Trans.mat']);
load([fpath,'\Receive.mat']);

c = Resource.Parameters.speedOfSound;
% c = 1540;
wvl = c*Resource.Parameters.speedCorrectionFactor/Trans.frequency/1e+6;  
fs                = Receive(2).samplesPerWave*Trans.frequency*1e+6;

f0 = Trans.frequency; % MHz
nElements = size(RFDATA,2);
zlin_cm = unique(GRID0.z)*100;
attLog = zlin_cm*att*f0;
IattLog = repmat(attLog,1,nElements);

zlin_cm = (0:1:size(RFDATA,1)-1)*wvl/Receive(2).samplesPerWave*100;

zlin_cm = [zeros(1,10), zlin_cm];
zlin_cm(end-9:end) = [];
attExp = repmat(10.^(att*f0/20*zlin_cm'),1,nElements);
IMGDATA = zeros(endDepth*2, nElements, size(RFDATA,3));

for ifr = 1:size(RFDATA,3)
    ifr
        rfData = RFDATA(:,:,ifr);
        rfData = rfData.*attExp;
%         rfData = imresize(rfData,[4*size(rfData,1) size(rfData,2)],'bilinear');
%         rfData = [ zeros(1000,size(rfData,2)); rfData];
%       rfData(110:1450,:) = 0;
%         rfData(2*endDepth*4:end,:) = 0;
%         for i = 1:size(rfData,2)
            rfData = highpass(rfData,1,Trans.frequency*Receive(2).samplesPerWave); % for Plane Wave
%         end
            I = abs(hilbert(rfData)); % for plainwave
%           I = rfData; % for Focus
%         rfData = imresize(rfData,[0.5*size(rfData,1) size(rfData,2)],'bilinear');
%         I = I(1001:end,:);
%         I = I(1:nDepths*4,:);

        I = I - min(min(I));
        I = I.*(I>(0.005*max(max(I))));
        I = 20*log10(I - min(min(I))) - 20*log10(0.5*( max(max(I)) - min(min(I))));
        I = I.*(~isinf(I));
        I = I - min(min(I));
        
%         I = I(1:2*endDepth,:);
        Itmp = isnan(I);
        I(Itmp(:)) = 0;
        I = reshape(I,size(Itmp,1),size(Itmp,2));
        I = imresize(I,[(Receive(1).endDepth - Receive(1).startDepth)*2, Trans.numelements]); % uncomment for PlaneWave
        I = I(1:2*endDepth,:);
        
%       I = I+Iatt;
        I = I/max(max(I))*255;
        
        
%       ylin = unique(y);
        
        %I = I.*(I<-48);

%         imagesc(xlin,ylin,I);
%         colormap(gray);
%         axis equal
%         n = n+1;
        IMGDATA(:,:,ifr) = I(1:2*endDepth,:);
%         IMGDATA(:,:,ifr) = I;
end

xlin = unique(GRID0.x);
ylin = linspace(Receive(2).startDepth*wvl, Receive(2).endDepth*wvl, (Receive(2).endDepth-Receive(2).startDepth)*2);
ylin = ylin(1:2*endDepth);
[ X, Y, Z ] = meshgrid(xlin,0, ylin);

GRID0.x = X(:);
GRID0.y = Y(:);
GRID0.z = Z(:);
GRID0.size = [ size(IMGDATA,1), size(IMGDATA,2),size(IMGDATA,3)];

ROI = IMGDATA*0+1;
save([ fpath, '\ROI.mat'],'-v7.3','ROI');
save([ fpath, '\GRID0.mat'],'-v7.3','GRID0');
save([ fpath, '\IMGDATA.mat'],'-v7.3','IMGDATA');

% save([fpath,'\IMGDATA.mat'],'-v7.3','IMGDATA');