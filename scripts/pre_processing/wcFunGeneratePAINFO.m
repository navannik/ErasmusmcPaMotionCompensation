function wcFunGeneratePAINFO(fpath, subpath, timeFactor,nfr1, nfr2)


PRF_laser = 20; % Hz

data = load(fullfile(fpath, 'data_snip.mat'));
dt = data.SeqControl(data.scTimeToNextAcq_USFast).argument + ...
(data.na-1)*data.SeqControl(data.scTimeToNextAcq_USAngleFast).argument;
%dt = dt*1e-6; % for dynamic acquisition
%dt = dt*50*1e-6; % for static acquisition
dt = dt*timeFactor*1e-6;
clear('data');

% dt = 10000*1e-6;
PRF_bmode = 1/dt; % Hz
N = PRF_bmode/PRF_laser; % number of Bmode frames between PA acquisitions 20Hz is laser PRF

load(fullfile(fpath, subpath, 'PADATA.mat'));
nfr_pa = nfr2;
clear('PADATA');

load(fullfile(fpath, subpath, 'wvl.mat'));
load(fullfile(fpath, subpath, "invalid.mat"));
load(fullfile(fpath, subpath, "shifts.mat"));
%nfr_pa = length(wvl);
%nfr_pa = nfr;
nfr = nfr2 - nfr1 + 1;

PAINFO.t        = 0:1/PRF_laser:nfr/PRF_laser;
PAINFO.index    = 1:N:nfr_pa*N;
PAINFO.wvl      = wvl(nfr1:nfr2);
PAINFO.prf      = PRF_laser;
PAINFO.invalid  = invalid(nfr1:nfr2);
PAINFO.shifts   = shifts(nfr1:nfr2);

save( fullfile(fpath, subpath, 'PAINFO.mat'), 'PAINFO');

end

