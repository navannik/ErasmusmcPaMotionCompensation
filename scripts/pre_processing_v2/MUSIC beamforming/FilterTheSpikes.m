% Clean TPlane Wave Volumetric Data

fpath = 'D:\nav_data\PSTVerasonics\Paper3v2\pw_res2020102817367';

load([fpath, '\H.mat']);
load([fpath, '\IMGDATA.mat']);

indx = [4500:5000];
H(:,:,indx) = [];
IMGDATA(:,:,indx) = [];
trj = getTrajectory(H);
plot(trj(3,:));

% save([fpath, '\IMGDATA.mat']);
% save([fpath, '\H.mat']);