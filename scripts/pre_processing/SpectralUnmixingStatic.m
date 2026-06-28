% Spectral unmixing static
close('all');
clear('all');

% Gut
path1 = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_Challange#4';
path2 = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_preChallange#4';

path3 = '27thMay2024_ChickenHaert_MultyWvl_Dynamic100kHz#1';
path4 = '27thMay2024_ChickenHeart_Spectrum';

path = path2;
compensated = 1;
subpath_ref = 'data_ref';
subpath_unmix = 'data_unmix';

fpath = fullfile(getPathData(), 'working folder', fpath);
load(fullfile(fpath, subpath_ref, "PADATAC_clean.mat"));
load(fullfile(fpath, subpath, "PAINFO_clean.mat"));
load(fullfile(fpath, subpath, "GRID0.mat"));




fr680 = 1;
fr800 = 2;
fr950 = 3;


PADATA_680 = PADATA(:, :, fr680);
PADATA_760 = PADATA(:, :, fr760);
PADATA_950 = PADATA(:, :, fr950);

pa_680 = PADATA_680(:);
pa_760 = PADATA_760(:);
pa_950 = PADATA_950(:);

Hb = readtable("Hb_ec.txt");
Hb_680 = Hb.ec(Hb.wvl == 680);
Hb_760 = Hb.ec(Hb.wvl == 760);
Hb_950 = Hb.ec(Hb.wvl == 950);

HbO2 = readtable("HbO2_ec.txt");
HbO2_680 = HbO2.ec(HbO2.wvl == 680);
HbO2_760 = HbO2.ec(HbO2.wvl == 760);
HbO2_950 = HbO2.ec(HbO2.wvl == 950);

cHb = zeros(1, length(pa_680));
cHbO2 = zeros(1, length(pa_680));

eps = [HbO2_680, Hb_680;...
       HbO2_760, Hb_760;...
       HbO2_950, Hb_950;];


n = length(pa_680);
cHbO2 = zeros(1,n);
cHb = zeros(1,n);

parfor i = 1:n
    i
    p = [pa_680(i);...
         pa_760(i);...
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
sO2( cHbO2<0.5 ) = 0;

CHbO2_ref = reshape(cHbO2,sz(1), sz(2));
CHb_ref = reshape(cHb,sz(1), sz(2));
SO2 = reshape(sO2,sz(1), sz(2));


save(fullfile(savepath, "CHb_ref.mat"),'-v7.3', "CHb_ref", "CHbO2_ref");
% SO2 = medfilt2(SO2);


xlin = unique(GRID0{2}.x);
zlin = unique(GRID0{2}.z);

subplot(1,3,1); imagesc(xlin*1e+3, zlin*1e+3, CHb_ref); 
axis equal; axis tight; xlabel("axial [mm]"); ylabel("lateral [mm]");
cb = colorbar(); cb.Title.String = "cHb";
ax = gca();
ax.FontSize = 14;
subplot(1,3,2); imagesc(xlin*1e+3, zlin*1e+3, CHbO2_ref);
axis equal; axis tight; xlabel("axial [mm]"); ylabel("lateral [mm]");
cb = colorbar(); cb.Title.String = "cHbO_2";ax = gca();
ax.FontSize = 14;
subplot(1,3,3); imagesc(xlin*1e+3, zlin*1e+3, SO2);
colormap('jet');
axis equal; axis tight; xlabel("axial [mm]"); ylabel("lateral [mm]");
cb = colorbar(); cb.Title.String = "sO_2 [%]";
ax = gca();
ax.FontSize = 14;

figure();
subplot(1,3,1);
ibmode = PAINFO.index(fr680);
I = IMGDATA(:,:, ibmode);
I = I/max(I,[],'all')*255;
imagesc(xlin*1e+3, zlin*1e+3, I,[0, 120]);
xlabel("axial [mm]"); ylabel("lateral [mm]");
colormap("gray");
axis equal; axis tight;
ax = gca();
ax.FontSize = 14;

% read calculate sO2 from the ROI
load( fullfile(getPathData(), path, "ROI_sO2.mat") );
sO2 = double(ROI).*(SO2+0.0001);
sO2 = sO2(sO2>10);
fprintf("sO2: %d +- %d", mean(sO2), std(sO2));

% indexes in PADATAC
% pa_indx = find(mask == 1);
% fprintf("Index in PADATA 680 nm: %d\n", pa_indx(fr680) );
% fprintf("Index in PADATA 760 nm: %d\n", pa_indx(fr760) );
% fprintf("Index in PADATA 950 nm: %d\n\n", pa_indx(fr950) );
% 
% fprintf("Index in IMGDATA 680 nm: %d\n", PAINFO.index( pa_indx(fr680) ) );
% fprintf("Index in IMGDATA 760 nm: %d\n", PAINFO.index( pa_indx(fr760) ) );
% fprintf("Index in IMGDATA 950 nm: %d\n\n", PAINFO.index( pa_indx(fr950) ) );