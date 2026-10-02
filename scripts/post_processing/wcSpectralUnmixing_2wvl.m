% filter the reference data for heart dataset dynamic
% runa all
% 1. beamform only PA
% 2. Do the compensation
% 3. process the rest

% Create PA with compensated jitter
clear all;
close all;

addpath(genpath("k-Wave"));
addpath(genpath("MUSIC beamforming"));

path1 = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_Challange#4';
path2 = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_preChallange#4';

path3 = '27thMay2024_ChickenHaert_MultyWvl_Dynamic100kHz#1';
path4 = '27thMay2024_ChickenHeart_Spectrum';

fpath_ = path3;
subfolder_name = 'data_ref_filt_disp';
%subfolder_name = 'data_ref_similarity'; % for spectrum

%fpath = fullfile(getPathData(), 'working folder', fpath_, 'data_ref_similarity');
fpath = fullfile(getPathData(), 'working folder', fpath_, subfolder_name);
fpath_save = fullfile(getPathData(), 'working folder', fpath_, ['RES_UNCOMP_' subfolder_name]);

load(fullfile(fpath, "PADATAC_clean_shift.mat"));
load(fullfile(fpath, "PAINFO_clean.mat"));
load(fullfile(fpath, "IMGDATA.mat"));
load(fullfile(fpath, "IMGINFO.mat"));
load(fullfile(fpath, "GRID0.mat"));

if strcmp(fpath_, path4)
    load(fullfile(fpath, "ROI0.mat"));
else
    load(fullfile(fpath,"dispfiles", "ROI0.mat"));
end

callib_coef = 1;
callib_coef = 20.8/33;


PADATA_680 = PADATA(:, :, 1);

% for challange data we use index 2 because the data has 2 wvl
if strcmp(fpath_, path1)
    PADATA_950 = PADATA(:, :, 2);
else
    PADATA_950 = PADATA(:, :, 3);
end

% for Challange
%PADATA_950 = PADATA(:, :, 2);

pa_680 = PADATA_680(:);
pa_950 = PADATA_950(:)*callib_coef;

Hb = readtable("Hb_ec.txt");
Hb_680 = Hb.ec(Hb.wvl == 680);
Hb_950 = Hb.ec(Hb.wvl == 950);

HbO2 = readtable("HbO2_ec.txt");
HbO2_680 = HbO2.ec(HbO2.wvl == 680);
HbO2_950 = HbO2.ec(HbO2.wvl == 950);

cHb = zeros(1, length(pa_680));
cHbO2 = zeros(1, length(pa_680));

eps = [HbO2_680, Hb_680;...
       HbO2_950, Hb_950;];


n = length(pa_680);
cHbO2 = zeros(1,n);
cHb = zeros(1,n);

parfor i = 1:n
    p = [pa_680(i);...
         pa_950(i);];
    c = pinv(eps)*p;
    cHbO2(i) = c(1);
    cHb(i) = c(2);
end
sz = size(PADATA_680);
cHbO2(cHbO2<0) = 0;
cHb(cHb<0) = 0;
sO2 = cHbO2./(cHb + cHbO2)*100;
sO2(sO2<0) = 0;
sO2( cHbO2<1 & cHb<1 ) = 0;

CHbO2 = reshape(cHbO2,sz(1), sz(2));
CHb = reshape(cHb,sz(1), sz(2));
SO2 = reshape(sO2,sz(1), sz(2));

ROI = double(ROI{1});
CHbO2 = CHbO2.*ROI;
CHb = CHb.*ROI;
SO2 = SO2.*ROI;

% tmp code
imagesc(SO2);
figure();
imagesc(PADATA_950);

% Save the data
if exist(fpath_save, 'dir')
    rmdir(fpath_save,'s');
end
mkdir(fpath_save);

save(fullfile(fpath_save, "CHb.mat"), "CHb");
save(fullfile(fpath_save, "CHbO2.mat"), "CHbO2");

subplot(1,3,1); imagesc(CHb); title("Hb"); 
axis equal; axis tight; xlabel("axial [mm]"); ylabel("lateral [mm]");
cb = colorbar(); cb.Label.String = "C(Hb)";
subplot(1,3,2); imagesc(CHbO2); title("HbO2");
axis equal; axis tight; xlabel("axial [mm]"); ylabel("lateral [mm]");
cb = colorbar(); cb.Label.String = "C(HbO_2)";
subplot(1,3,3); imagesc(SO2); title("sO2");
colormap('jet');
axis equal; axis tight; xlabel("axial [mm]"); ylabel("lateral [mm]");
cb = colorbar(); cb.Label.String = "sO_2";
