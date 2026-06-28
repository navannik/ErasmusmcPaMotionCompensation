% Envelop th IQDATA
clear all
close all

fpath = 'D:\nav_data\PSTVerasonics\foc_temp2020126223142';
load([fpath, '\GRID0.mat']);
load([fpath,'\RFDATA.mat']);
load([fpath,'\Resource.mat']);
load([fpath,'\Trans.mat']);
load([fpath,'\Receive.mat']);
load([fpath,'\TX.mat']);
c                 = Resource.Parameters.speedOfSound;   % Speed of sound [m/s]
IMGDATA = zeros(340, size(RFDATA,2), size(RFDATA,3)); 
wvl = Resource.Parameters.speedOfSound*Resource.Parameters.speedCorrectionFactor/Trans.frequency/1e+6;
f0 = 5;
att = 0.5;
nElements = 128;
zlin_cm = (0:1:size(RFDATA,1)-1)*wvl/Receive(2).samplesPerWave*100;

zlin_cm = [zeros(1,10), zlin_cm];
zlin_cm(end-9:end) = [];
attExp = repmat(10.^(att*f0/20*zlin_cm'),1,nElements);

for i  = 1:size(RFDATA,3)
    
    I = RFDATA(:,:,i).*attExp;
%     I = I(1:448,:);-
    % log compression
    I = I - min(min(I));
    % Set element sensetivity
    I = I.*(I>(0.005*max(max(I))));
    I = 20*log10(I - min(min(I))) - 20*log10(0.5*( max(max(I)) - min(min(I))));
    I = I.*(~isinf(I));
    I = I - min(min(I));
    Itmp = isnan(I);
    I(Itmp(:)) = 0;
    I = I/max(max(I))*255;
    IMGDATA(:,:,i) = I(1:340,:);
    
end
% xlin = linspace(-64*wvl,64*wvl,128);
% ylin = linspace(0,170*wvl,340);
% 
% [X, Y, Z] = meshgrid(xlin,0,ylin);
% GRID0.x = X(:);
% GRID0.y = Y(:);
% GRID0.z = Z(:);
% GRID.size = [ length(xlin), 0, length(ylin)];

ROI = IMGDATA*0+1;

save([fpath, '\IMGDATA.mat'],'-v7.3', 'IMGDATA');
% save([fpath, '\GRID0.mat'],'-v7.3', 'GRID0');
save([fpath, '\ROI.mat'],'-v7.3', 'ROI');

imagesc(unique(GRID0.x),unique(GRID0.z),IMGDATA(:,:,1));