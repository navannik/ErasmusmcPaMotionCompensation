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

fpath_ = path1;
%subfolder_name = 'data_ref_filt_disp_subframe_comp';
%subfolder_name = 'data_ref_filt_disp_subframe_uncomp';
subfolder_name = 'data_ref_filt_disp';

fpath = fullfile(getPathData(), 'working folder', fpath_, subfolder_name);
fpath_save = fullfile(getPathData(), 'working folder', fpath_, ['RES_COMP_' subfolder_name]);


load(fullfile(fpath, "PADATAC_clean_shift.mat"));
load(fullfile(fpath, "PAINFO_clean.mat"));
load(fullfile(fpath, "IMGDATA.mat"));
load(fullfile(fpath, "IMGINFO.mat"));
load(fullfile(fpath, "GRID0.mat"));


load(fullfile(fpath, "dispfiles", "X.mat"));
load(fullfile(fpath, "dispfiles", "Y.mat"));
load(fullfile(fpath, "dispfiles", "ROI0.mat"));

[nr, nc, ~] = size(IMGDATA);

PADATA_680 = PADATA(:, :, 1);
nfr_680 = PAINFO.index(1);
if strcmp(fpath_, path1)
    PADATA_950 = PADATA(:, :, 2);
    nfr_950 = PAINFO.index(2);
else
    PADATA_950 = PADATA(:, :, 3);
    nfr_950 = PAINFO.index(3);
end
nfr_950 = nfr_950;

coef = 20.8/33;
PADATA_950 = PADATA_950*coef;

% Calculate the compensated PADATA for each wavelength
PADATA_950_comp = PADATA_950;

nfr = size(X,3);
ROI_mask = double(repmat(ROI{1},1,1, nfr));
X_mask = X.*ROI_mask;
Y_mask = Y.*ROI_mask;

X0 = X_mask(:,:,1);
x0 = X0(:);
Y0 = Y_mask(:,:,1);
y0 = Y0(:);
X_950 = X_mask(:,:,nfr_950);
x_950 = X_950(:);
Y_950 = Y_mask(:,:,nfr_950);
y_950 = Y_950(:);

%for i = 1:length(x_950)
%    if y_950(i) ~=0 && x_950(i) ~=0
%        PADATA_950_comp(y0(i), x0(i)) = PADATA_950(y_950(i), x_950(i));
%    end
%end

% We copensate for fluence here
I = PADATA_950_comp;
Imax = max(max(I));
Imin = min(min(I));
I = I;
%I = (I)/(Imax - Imin)*Imax;
PADATA_950_comp = I;



% for i = 1:nr
%     for j = 1:nc
% 
%         i_comp = Y_mask(i,j, nfr_800);
%         j_comp = X_mask(i,j, nfr_800);
%         PADATA_800_comp(i,j) = PADATA_800(i_comp, j_comp);
% 
%         i_comp = Y_mask(i,j, nfr_950);
%         j_comp = X_mask(i,j, nfr_950);
%         PADATA_950_comp(i,j) = PADATA_950(i_comp, j_comp);
% 
%     end
% end


pa_680 = PADATA_680(:);
pa_950 = PADATA_950_comp(:);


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
sO2( cHbO2<1 & cHb<0.5 ) = 0;

CHbO2 = reshape(cHbO2,sz(1), sz(2));
CHb= reshape(cHb,sz(1), sz(2));
SO2 = reshape(sO2,sz(1), sz(2));

ROI = double(ROI{1});
CHbO2 = CHbO2.*ROI;
CHb = CHb.*ROI;
SO2 = SO2.*ROI;

% Save the data
if exist(fpath_save, 'dir')
    rmdir(fpath_save,'s');
end
mkdir(fpath_save);

save(fullfile(fpath_save, "CHb.mat"), "CHb");
save(fullfile(fpath_save, "CHbO2.mat"), "CHbO2");
%save(fullfile(fpath_save, "SO2.mat"), "SO2");

% Show the results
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

% leavs nc and nr in the center of each image
function DATA_cut = CutBorders(nr, nc, DATA)

    [nr_data, nc_data, nfr] = size(DATA);
     wc = (nc_data - nc)/2;
     wr = (nr_data - nr)/2;
     DATA_cut = zeros(nr, nc, nfr);
     for i = 1:nfr
        I_tmp = DATA(:,:,i);
        DATA_cut(:,:,i) = I_tmp(wr+1:nr_data-wr, wc+1:nc_data-wc);
     end

end
