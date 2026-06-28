function wcFunGeneratePAINFO(path, subpath, timeFactor)


PRF_laser = 20; % Hz

data = load(fullfile(path, 'data_snip.mat'));
dt = data.SeqControl(data.scTimeToNextAcq_USFast).argument + ...
(data.na-1)*data.SeqControl(data.scTimeToNextAcq_USAngleFast).argument;
%dt = dt*1e-6; % for dynamic acquisition
%dt = dt*50*1e-6; % for static acquisition
dt = dt*timeFactor*1e-6;
clear('data');

% dt = 10000*1e-6;
PRF_bmode = 1/dt; % Hz
N = PRF_bmode/PRF_laser; % number of Bmode frames between PA acquisitions 20Hz is laser PRF

load(fullfile(path, subpath, 'PADATA.mat'));
nfr_pa = size(PADATA, 3);
clear('PADATA');

load(fullfile(path, subpath, 'wvl.mat'));
load(fullfile(path, subpath, "invalid.mat"));
load(fullfile(path, subpath, "shifts.mat"));

PAINFO.t        = 0:1/PRF_laser:nfr_pa/PRF_laser;
PAINFO.index    = 1:N:nfr_pa*N;
PAINFO.wvl      = wvl(1:nfr_pa);
PAINFO.prf      = PRF_laser;
PAINFO.invalid  = invalid(1:nfr_pa);
PAINFO.shifts   = shifts(1:nfr_pa);

save( fullfile(path, subpath, 'PAINFO.mat'), 'PAINFO');

end

