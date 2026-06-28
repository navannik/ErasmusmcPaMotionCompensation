% display the data all in one

%clear all;
close all;

fpath = '27thMay2024_ChickenHaert_MultyWvl_Dynamic100kHz#1';
fpath_spectrum = '27thMay2024_ChickenHeart_Spectrum';

subfolder = 'data_ref_filt_disp_subframe_uncomp';
%working_folder = 'data_ref_filt_disp_subframe_comp';
fpath_dynamic = fullfile('working folder', fpath, subfolder);
fpath_static = fullfile('working folder', fpath_spectrum, 'data_ref_similarity');
savedir = fullfile(getPathData(), 'working folder', fpath_, 'figures');

img_xlim = [350, 1000];
img_ylim = [750, 1100];

img_xlim_magn = [620, 730];
img_ylim_magn = [870, 930];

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
Ipa_680_static0 = PADATA_680_static.*ROI;
Ipa_950_static0 = PADATA_950_static.*ROI;
Ipa_950_disp0 = PADATA_950_disp.*ROI;
PADATA_950_comp0 = DoCompensation(PADATA_950_disp, ROI, X, Y);
Ipa_950_comp0 = PADATA_950_comp.*ROI;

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

%Ibmode = imresize(Ibmode,sz);
Ipa_950_static0 = imresize(Ipa_950_static0,sz);
Ipa_950_disp0 = imresize(Ipa_950_disp0,sz);
Ipa_950_comp0 = imresize(Ipa_950_comp0,sz);

Ipa_680_static0 = imresize(Ipa_680_static0,sz);

%Ibmode = Ibmode(img_ylim(1):img_ylim(2), img_xlim(1):img_xlim(2));
Ipa_950_static = Ipa_950_static0(img_ylim(1):img_ylim(2), img_xlim(1):img_xlim(2));
Ipa_950_disp = Ipa_950_disp0(img_ylim(1):img_ylim(2), img_xlim(1):img_xlim(2));
Ipa_950_comp = Ipa_950_comp0(img_ylim(1):img_ylim(2), img_xlim(1):img_xlim(2));

Ipa_680_static = Ipa_680_static0(img_ylim(1):img_ylim(2), img_xlim(1):img_xlim(2));

% magnified version
Ipa_950_static_magn = Ipa_950_static0(img_ylim_magn(1):img_ylim_magn(2), img_xlim_magn(1):img_xlim_magn(2));
Ipa_950_disp_magn = Ipa_950_disp0(img_ylim_magn(1):img_ylim_magn(2), img_xlim_magn(1):img_xlim_magn(2));
Ipa_950_comp_magn = Ipa_950_comp0(img_ylim_magn(1):img_ylim_magn(2), img_xlim_magn(1):img_xlim_magn(2));

Ipa_680_static_magn = Ipa_680_static0(img_ylim_magn(1):img_ylim_magn(2), img_xlim_magn(1):img_xlim_magn(2));



load('bluemap.mat');
load('redmap.mat');

lims_pa_680 = [0, max(max(Ipa_680_static))];
lims_pa_950 = [0, max(max(Ipa_950_static))];

% draw_overlay_bmode(Ibmode, [0 1e+4], Ipa_680_static,bluemap,Ipa_950_disp,redmap,ulength);
% title(working_folder,'Interpreter','none');
% saveas(gcf(), [save_dir, 'PA_disp_', fpath, '.png']);

% draw_overlay(Ipa_680_static,lims_pa_680,bluemap,Ipa_950_disp,lims_pa_950,redmap,ulength);
% title(working_folder,'Interpreter','none');
% saveas(gcf(), [savedir, 'PA_disp_', fpath, '.png']);
% 
% draw_overlay(Ipa_680_static,lims_pa_680,bluemap,Ipa_950_static,lims_pa_950,redmap,ulength);
% title('Satatic');
% saveas(gcf(), [savedir, 'PA_static_', fpath, '.png']);
% 
% draw_overlay(Ipa_680_static,lims_pa_680,bluemap,Ipa_950_comp,lims_pa_950,redmap,ulength);
% title(working_folder,'Interpreter','none');
% saveas(gcf(), [savedir, 'PA_disp_comp_', fpath, '.png']);

% draw_overlay(Ipa_680_static_magn,lims_pa_680,bluemap,Ipa_950_disp_magn,lims_pa_950,redmap,ulength);
% title(working_folder,'Interpreter','none');
% saveas(gcf(), [savedir, 'PA_disp_magn_', fpath, '.png']);
% 
% draw_overlay(Ipa_680_static_magn,lims_pa_680,bluemap,Ipa_950_static_magn,lims_pa_950,redmap,ulength);
% title('Satatic');
% saveas(gcf(), [savedir, 'PA_static_magn_', fpath, '.png']);

draw_overlay(Ipa_680_static_magn,lims_pa_680,bluemap,Ipa_950_comp_magn,lims_pa_950,redmap,ulength);
title(working_folder,'Interpreter','none');
fname = sprintf('%s',['PA_DISP_', subfolder,'_', fpath_]);
fprintf('File saved as %s\n',fname);
saveas( gcf(), [fullfile(savedir, fname), '.png'] );



function draw_overlay(I1, I1lims, cmap1, I2, I2lims, cmap2, ulength)
    % Display the HbO2 only
    hfig = figure();
    hfig.Position = [100 100 800 600]; 
    set(hfig, "Color", "white")
    ax1 = axes;
    imagesc(I1, I1lims);
    axis image off;
    colormap(ax1, cmap1);
    % cb1 = colorbar(ax1,"southoutside");
    % cb1.Position(2) = cb1.Position(2);
    % cb1.Position(1) = ax1.Position(1);      % left aligned with axes
    % cb1.Position(3) = ax1.Position(3);      % same width as axes
    % cb1.Label.FontWeight = "bold";
    % cb1.Label.String = 'signal intensity at 680 nm (a. u.)';
    % cb1.Color = "black";

    ax2 = axes;
    h = imagesc(I2, I2lims);
    colormap(ax2, cmap2);
    % cb2 = colorbar(ax2,"southoutside");
    % cb2.Position(2) = cb2.Position(2)-0.03;
    % cb2.Position(1) = ax2.Position(1);      % left aligned with axes
    % cb2.Position(3) = ax2.Position(3);      % same width as axes
    % cb2.Label.FontWeight = "bold";
    % cb2.Label.String = 'signal intensity at 950 nm (a. u.)';
    % cb2.Color = "black";
    set(ax2, 'Position', get(ax1, 'Position'));
    axis image off;
    I2 = I2/max(max(I2));
    set(h, 'AlphaData', double(I2));
    
end

function draw_overlay_bmode(Ibmode, bmode_scale, I1, cmap1, I2, cmap2, ulength)
    % Display Bmode
    figure();
    ax = axes;
    imagesc(Ibmode, bmode_scale);
    hold on
    plot(ax, [10 10+ulength], [20, 20], 'LineWidth', 5, 'Color', 'w');
    text(ax, 10, 45, "1 mm","Color","w");
    hold off
    axis image off;
    colormap(ax, gray);


    % Display the HbO2 only
    ax1 = axes;
    h = imagesc(I1);
    axis image off;
    colormap(ax1, cmap1);
    cb1 = colorbar();
    cb1.Position = [0.88 0.55 0.02 0.35];
    cb1.Label.Rotation = 0;
    cb1.Label.Position = [-3.5 4 0];
    cb1.Label.Color = [1, 1, 1];
    %cb1.Label.FontWeight = "bold";
    %cb1.Label.String = 'HbO2 (a.u.)';
    set(ax1, 'Position', get(ax, 'Position'));
    axis image off;
    I1 = I1/max(max(I1));
    set(h, 'AlphaData', double(I1));

    
    ax2 = axes;
    h = imagesc(I2);
    colormap(ax2, cmap2);
    cb2 = colorbar();
    cb2.Position = [0.88 0.1 0.02 0.35];
    cb2.Label.Rotation = 0;
    cb2.Label.Position = [-3.5 4 0];
    cb2.Label.Color = [1, 1, 1];
    %cb2.Label.FontWeight = "bold";
    %cb2.Label.String = 'HbO2 (a.u.)';
    set(ax2, 'Position', get(ax1, 'Position'));
    axis image off;
    I2 = I2/max(max(I2));
    set(h, 'AlphaData', double(I2));
    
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

function hcb = drawTransparentColorbar(cmap)
    hcb = colorbar();
    drawnow();
    alphaVal = uint8(linspace(0,255,256));
    cdata = uint8(cmap'*255);
    cdata = [cdata; alphaVal];
    hcb.Face.Texture.ColorType = 'truecoloralpha';
    hcb.Face.Texture.CData = cdata;
    drawnow();
    hcb.Face.ColorBinding = 'discrete';
end


function drawUnitLength(xlin_mm,ylin_mm, lmm, x0, y0,c)

    dxp = xlin_mm(2) - xlin_mm(1); % length of one pixel grid
    dx = round(lmm/dxp);
    dyp = ylin_mm(2) - ylin_mm(1); % length of one pixel grid
    dy = round(lmm/dyp);
    hold on
    plot([x0 x0],[y0 y0-dy],c,'LineWidth',3);
    plot([x0 x0+dx],[y0 y0],c,'LineWidth',3);
    text(x0+dx/4,y0-dy/4,sprintf('%d mm',lmm),'FontSize',24,'Color',c);
    hold off

end




