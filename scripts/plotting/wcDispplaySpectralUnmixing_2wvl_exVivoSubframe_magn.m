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

path3 = '27thMay2024_ChickenHaert_MultyWvl_Dynamic100kHz#1';
path4 = '27thMay2024_ChickenHeart_Spectrum';

fpath_ = path4;
%subfolder = 'data_ref_filt_disp';
%subfolder = 'data_ref_filt_disp_subframe_comp';
%subfolder = 'data_ref_filt_disp_subframe_uncomp';
subfolder = 'data_ref_similarity'; % for spectrum

RES = 'RES_UNCOMP_';
%RES = 'RES_COMP_';

fig_title = sprintf('%s\n%s', fpath_, RES);

fpath_res = fullfile(getPathData(), 'working folder', fpath_, [RES subfolder]);
fpath_data = fullfile(getPathData(), 'working folder', fpath_, subfolder);
savedir = fullfile(getPathData(), 'working folder', fpath_, 'figures');

load(fullfile(fpath_res, "CHb.mat"));
load(fullfile(fpath_res, "CHbO2.mat"));

load(fullfile(fpath_data, "IMGDATA.mat"));
load(fullfile(fpath_data, "GRID0.mat"));

% img_xlim = [350, 1000];
% img_ylim = [750, 1100];

img_xlim_magn = [620, 730];
img_ylim_magn = [870, 930];

Ibmode0 = IMGDATA(:,:,1);
Ihb0 = CHb;
Ihbo20 = CHbO2;
sO2 = CHbO2./(CHb + CHbO2)*100;
sO2(sO2<0) = 0;
sO2( CHbO2<1 & CHb<0.5 ) = 0; 
Iso20 = sO2;

% Rescale the images
GRID = GRID0{2};
xlin = unique(GRID.x);
ylin = unique(GRID.z);
dx = xlin(2) - xlin(1);
dy = ylin(2) - ylin(1);

aspect_ratio  = dx/dy;

sz = size(Ibmode0);
sz(2) = floor(sz(2)*aspect_ratio);

Ibmode0 = imresize(Ibmode0,sz);
Ihb0 = imresize(Ihb0,sz);
Ihbo20 = imresize(Ihbo20,sz);
Iso20 = imresize(Iso20,sz);

% Ibmode = Ibmode0(img_ylim(1):img_ylim(2), img_xlim(1):img_xlim(2));
% Ihb = Ihb0(img_ylim(1):img_ylim(2), img_xlim(1):img_xlim(2));
% Ihbo2 = Ihbo20(img_ylim(1):img_ylim(2), img_xlim(1):img_xlim(2));
% Iso2 = Iso20(img_ylim(1):img_ylim(2), img_xlim(1):img_xlim(2));

Ibmode_magn = Ibmode0(img_ylim_magn(1):img_ylim_magn(2), img_xlim_magn(1):img_xlim_magn(2));
Ihb_magn = Ihb0(img_ylim_magn(1):img_ylim_magn(2), img_xlim_magn(1):img_xlim_magn(2));
Ihbo2_magn = Ihbo20(img_ylim_magn(1):img_ylim_magn(2), img_xlim_magn(1):img_xlim_magn(2));
Iso2_magn = Iso20(img_ylim_magn(1):img_ylim_magn(2), img_xlim_magn(1):img_xlim_magn(2));

ulength = ceil(1e-3/dx);


draw_overlay_sO2(ulength,Ibmode_magn,[0, 1e+4], gray, Iso2_magn, [0, 100],jet);
title(subfolder,'Interpreter','none');
fname = sprintf('%s',['SO2_MAGN_', RES, subfolder,'_', fpath_]);
fprintf('File saved as %s\n',fname);
saveas( gcf(), [fullfile(savedir, fname), '.png'] );


draw_overlay_Hb(ulength,Ibmode_magn,[0, 1e+4], gray,...
    Ihb_magn, [0, max(max(Ihb_magn))], winter,...
    Ihbo2_magn, [0, max(max(Ihbo2_magn))], hot)
title(subfolder,'Interpreter','none');
fname = sprintf('%s',['HB_MAGN_', RES, subfolder,'_', fpath_]);
fprintf('File saved as %s\n',fname);
saveas( gcf(), [fullfile(savedir, fname), '.png'] );

function draw_overlay_sO2(ulength, I1, I1lims, cmap1, I2, I2lims, cmap2)
    % Display the HbO2 only
    hfig = figure();
    hfig.Position = [100 100 800 600]; 
    set(hfig, "Color", "white")
    ax1 = axes;
    set(ax1, "Color")
    imagesc(I1, I1lims);
    % hold on
    % plot(ax1, [10 10+ulength], [20, 20], 'LineWidth', 5, 'Color', 'w');
    % plot(ax1, [13, 13], [30 30+ulength],  'LineWidth', 5, 'Color', 'w');
    % text(ax1, 20, 45, "1 mm","Color","w");
    % hold off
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
    % gap = 0;                           % adjust spacing
    % cb2.Position(2) = ax2.Position(2) - gap;
    % cb2.Position(1) = ax2.Position(1);      % left aligned with axes
    % cb2.Position(3) = ax2.Position(3);      % same width as axes
    % cb2.Label.FontWeight = "bold";
    % cb2.Label.String = 'SO_2 (%)';
    % cb2.Color = "black";
    set(ax2, 'Position', get(ax1, 'Position'));
    axis image off;
    I2 = I2/max(max(I2));
    set(h, 'AlphaData', double(I2)*10);

end

function [cb1, cb2, cb3] = draw_overlay_Hb(ulength, I1, I1lims, cmap1, I2, I2lims, cmap2, I3, I3lims, cmap3)
    
    % Display the HbO2 only
    hfig = figure();
    hfig.Position = [100 100 800 600]; 
    set(hfig, "Color", "white")
    ax1 = axes;
    set(ax1, "Color")
    imagesc(I1, I1lims);
    colormap(cmap1);

    % hold on
    % plot(ax1, [10 10+ulength], [20, 20], 'LineWidth', 5, 'Color', 'w');
    % plot(ax1, [13, 13], [30 30+ulength],  'LineWidth', 5, 'Color', 'w');
    % text(ax1, 20, 45, "1 mm","Color","w");
    % hold off
    axis image off;
    
    ax2 = axes;
    h = imagesc(I2, I2lims);
    colormap(ax2, cmap2);
    % cb2 = colorbar(ax2,"southoutside");
    % gap = 0;% adjust spacing
    % cb2.Position(2) = ax2.Position(2) - gap;
    % cb2.Position(1) = ax2.Position(1);      % left aligned with axes
    % cb2.Position(3) = ax2.Position(3);      % same width as axes
    % cb2.Label.FontWeight = "bold";
    % cb2.Label.String = 'unmixed Hb concentration (a. u.)';
    % cb2.Color = "black";
    set(ax2, 'Position', get(ax1, 'Position'));
    axis image off;
    I2 = I2/max(max(I2));
    set(h, 'AlphaData', double(I2)*3);
    
    cb3 = [];
    
    if nargin < 8
        return
    end
    
    ax3 = axes;
    h = imagesc(I3, I3lims);
    colormap(ax3, cmap3);
    % cb3 = colorbar(ax3,"southoutside");
    % cb3.Position(2) = cb3.Position(2)-0.045-gap;
    % cb3.Position(1) = ax3.Position(1);      % left aligned with axes
    % cb3.Position(3) = ax3.Position(3);      % same width as axes
    % cb3.Label.FontWeight = "bold";
    % cb3.Label.String = 'unmixed HbO_2 concentration (a. u.)';
    % cb3.Color = "black";
    set(ax3, 'Position', get(ax1, 'Position'));
    axis image off;
    I3 = I3/max(max(I3));
    set(h, 'AlphaData', double(I3)*3);

end


