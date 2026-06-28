% Generate IMGINFO
global path;
global sub_path;


PRF_laser = 20; % Hz

data = load(fullfile(path, 'data_snip.mat'));
dt = data.SeqControl(data.scTimeToNextAcq_USFast).argument + ...
(data.na-1)*data.SeqControl(data.scTimeToNextAcq_USAngleFast).argument;
dt = dt*1e-6;% for dynamic
dt = dt*50e-6;% for static
clear('data');

% dt = 10000*1e-6;
PRF_bmode = 1/dt; % Hz
N = PRF_bmode/PRF_laser; % number of Bmode frames between PA acquisitions 20Hz is laser PRF

load(fullfile(path,sub_path, 'IMGDATA.mat'));
nfr_bmode = size(IMGDATA,3);
clear('IMGDATA');

IMGINFO.t = 0:dt:dt*nfr_bmode;
IMGINFO.index = 1:1:nfr_bmode;
IMGINFO.prf = PRF_bmode;

save( fullfile(path, sub_path, 'IMGINFO.mat'), 'IMGINFO');
