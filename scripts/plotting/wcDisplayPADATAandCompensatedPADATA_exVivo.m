% display the data all in one

clear all;
close all;

fpath = '27thMay2024_ChickenHaert_MultyWvl_Dynamic100kHz#1';
fpath_spectrum = '27thMay2024_ChickenHeart_Spectrum';

subfolder = 'data_ref_filt_disp_subframe_uncomp';
subfolder = 'data_ref_filt_disp_subframe_comp';
subfolder = 'data_ref_filt_disp';

fpath_dynamic = fullfile('working folder', fpath, subfolder);
fpath_static = fullfile('working folder', fpath_spectrum, 'data_ref_similarity');
savedir = fullfile(getPathData(), 'working folder', fpath, 'figures');

img_xlim = [350, 1000];
img_ylim = [750, 1100];

paths = [fpath_dynamic];
load( fullfile(getPathData(), fpath_dynamic, 'IMGDATA.mat') );
load( fullfile(getPathData(), fpath_dynamic, 'IMGINFO.mat') );
load( fullfile(getPathData(), fpath_dynamic, 'GRID0.mat') );
load( fullfile(getPathData(), fpath_dynamic,  "PADATAC_clean_shift.mat") );
load( fullfile(getPathData(), fpath_dynamic,  "PAINFO_clean.mat") );

load( fullfile(getPathData(), fpath_dynamic,'dispfiles', 'ROI0.mat') );
load( fullfile(getPathData(), fpath_dynamic,'dispfiles', 'X.mat') );
load( fullfile(getPathData(), fpath_dynamic,'dispfiles', 'Y.mat') );

PADATA_950_disp = PADATA(:,:,3);
ROI = double(ROI{1});


load( fullfile(getPathData(), fpath_static, 'IMGDATA.mat') );
load( fullfile(getPathData(), fpath_static,  "PADATAC_clean_shift.mat") );
PADATA_950_static = PADATA(:,:,3);
PADATA_680_static = PADATA(:,:,1);

Ibmode = IMGDATA(:,:,1);
Ipa_680_static = PADATA_680_static.*ROI;
Ipa_950_static = PADATA_950_static.*ROI;
Ipa_950_disp = PADATA_950_disp.*ROI;
PADATA_950_comp = DoCompensation(PADATA_950_disp, ROI, X, Y);
Ipa_950_comp = PADATA_950_comp.*ROI;

% Rescale the images
GRID = GRID0{2};
xlin = unique(GRID.x);
ylin = unique(GRID.z);
dx = xlin(2) - xlin(1);
dy = ylin(2) - ylin(1);

aspect_ratio  = dx/dy;
ulength = ceil(1e-3/dx);

sz = size(Ibmode);
sz(2) = floor(sz(2)*aspect_ratio);

Ibmode = imresize(Ibmode,sz);
Ipa_950_static = imresize(Ipa_950_static,sz);
Ipa_950_disp = imresize(Ipa_950_disp,sz);
Ipa_950_comp = imresize(Ipa_950_comp,sz);

Ipa_680_static = imresize(Ipa_680_static,sz);

Ibmode = Ibmode(img_ylim(1):img_ylim(2), img_xlim(1):img_xlim(2));
Ipa_950_static = Ipa_950_static(img_ylim(1):img_ylim(2), img_xlim(1):img_xlim(2));
Ipa_950_disp = Ipa_950_disp(img_ylim(1):img_ylim(2), img_xlim(1):img_xlim(2));
Ipa_950_comp = Ipa_950_comp(img_ylim(1):img_ylim(2), img_xlim(1):img_xlim(2));

Ipa_680_static = Ipa_680_static(img_ylim(1):img_ylim(2), img_xlim(1):img_xlim(2));


load('bluemap.mat');
load('redmap.mat');

lims_pa_680 = [0, max(max(Ipa_680_static))];
lims_pa_950 = [0, max(max(Ipa_950_static))];

% draw_overlay_bmode(Ibmode, [0 1e+4], Ipa_680_static,bluemap,Ipa_950_disp,redmap,ulength);
% title(working_folder,'Interpreter','none');
% saveas(gcf(), [save_dir, 'PA_disp_', fpath, '.png']);

draw_overlay(Ipa_680_static,lims_pa_680,bluemap,Ipa_950_disp,lims_pa_950,redmap,ulength);
%title(subfolder,'Interpreter','none');
fname = sprintf('%s',['PA_DISP_', subfolder,'_', fpath]);
fprintf('File saved as %s\n',fname);
%saveas( gcf(), [fullfile(savedir, fname), '.png'] );
saveas( gcf(), [fullfile(savedir, fname), '.fig'] );
exportgraphics(gcf(), [fullfile(savedir, fname), '.png'], 'ContentType', 'vector');

draw_overlay(Ipa_680_static,lims_pa_680,bluemap,Ipa_950_static,lims_pa_950,redmap,ulength);
%title('Satatic');
fname = sprintf('%s',['PA_STATIC_', subfolder,'_', fpath]);
fprintf('File saved as %s\n',fname);
%saveas( gcf(), [fullfile(savedir, fname), '.png'] );
saveas( gcf(), [fullfile(savedir, fname), '.fig'] );
exportgraphics(gcf(), [fullfile(savedir, fname), '.png'], 'ContentType', 'vector');

draw_overlay(Ipa_680_static,lims_pa_680,bluemap,Ipa_950_comp,lims_pa_950,redmap,ulength);
%title(subfolder,'Interpreter','none');
fname = sprintf('%s',['PA_DISP_COMP_', subfolder,'_', fpath]);
fprintf('File saved as %s\n',fname);
%saveas( gcf(), [fullfile(savedir, fname), '.png'] );
saveas( gcf(), [fullfile(savedir, fname), '.fig'] );
exportgraphics(gcf(), [fullfile(savedir, fname), '.png'], 'ContentType', 'vector');



function draw_overlay(I1, I1lims, cmap1, I2, I2lims, cmap2, ulength)
    % Display the HbO2 only
    hfig = figure();
    hfig.Position = [100 100 800 600]; 
    set(hfig, "Color", "white")
    ax1 = axes;
    set(ax1, "Color")
    imagesc(I1, I1lims);
    hold on
    plot(ax1, [10 10+ulength], [20, 20], 'LineWidth', 5, 'Color', 'w');
    plot(ax1, [13, 13], [30 30+ulength],  'LineWidth', 5, 'Color', 'w');
    text(ax1, 20, 45, "1 mm","Color","w","FontSize",14);
    hold off
    axis image off;
    colormap(ax1, cmap1);
    cb1 = colorbar(ax1,"southoutside");
    gap = 0;% adjust spacing
    cb1.Position(2) = ax1.Position(2) - gap;
    cb1.Position(1) = ax1.Position(1);      % left aligned with axes
    cb1.Position(3) = ax1.Position(3);      % same width as axes
    cb1.Label.FontWeight = "bold";
    cb1.Label.String = 'signal intensity at 680 nm (a. u.)';
    cb1.Color = "black";
    cb1.FontSize = 14;

    ax1.Box = 'off';
    axis tight;


    ax2 = axes;
    h = imagesc(I2, I2lims);
    colormap(ax2, cmap2);
    cb2 = colorbar(ax2,"southoutside");
    cb2.Position(2) = cb2.Position(2)-0.045-gap;
    cb2.Position(1) = ax2.Position(1);      % left aligned with axes
    cb2.Position(3) = ax2.Position(3);      % same width as axes
    cb2.Label.FontWeight = "bold";
    cb2.Label.String = 'signal intensity at 950 nm (a. u.)';
    cb2.Color = "black";
    cb2.FontSize = 14;
    set(ax2, 'Position', get(ax1, 'Position'));
    axis image off;
    I2 = I2/max(max(I2));
    set(h, 'AlphaData', double(I2));
    ax2.Box = 'off';
    axis tight;
    
end



function PADATA_comp = DoCompensation(PADATA, ROI, X, Y)

    PADATA_comp = PADATA;
    
    nfr = size(X,3);
    ROI_mask = double(repmat(ROI,1,1, nfr));
    X_mask = X.*ROI_mask;
    Y_mask = Y.*ROI_mask;
    
    X0 = X_mask(:,:,1);
    x0 = X0(:);
    Y0 = Y_mask(:,:,1);
    y0 = Y0(:);
    X = X_mask(:,:,nfr);
    x = X(:);
    Y = Y_mask(:,:,nfr);
    y = Y(:);
   
    for i = 1:length(x)
        if y(i) ~= 0 && x(i) ~=0
            PADATA_comp(y0(i), x0(i)) = PADATA(y(i), x(i));
        end
    end

end





