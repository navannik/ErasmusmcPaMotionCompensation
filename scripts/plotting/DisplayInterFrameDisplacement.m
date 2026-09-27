% Image with displacement over B mode image for start and end points
close all;
clear all;
% In vivo
path1 = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_Challange#4';
path2 = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_preChallange#4';
% Ex vivo 
%path3 = '27thMay2024_ChickenHaert_MultyWvl_Dynamic100kHz#1';


fpath_ = path1;
subfolder = 'data_ref_filt_disp';


if strcmp(fpath_, path2)
    img_xlim = [100, 1100];
else
    img_xlim = [100, 1200];
end
img_ylim = [300, 700];

fpath = fullfile(getPathData(), 'working folder', fpath_, subfolder);
savedir = fullfile(getPathData(), 'working folder', fpath_, 'figures');

load(fullfile(fpath,'dispfiles','X.mat'));
load(fullfile(fpath,'dispfiles','Y.mat'));
load(fullfile(fpath,'GRID0.mat'));
load(fullfile(fpath,'IMGDATA.mat'));
load(fullfile(fpath,'IMGINFO.mat'));
load(fullfile(fpath,'PADATAC_clean_shift.mat'));
load(fullfile(fpath,'PAINFO_clean.mat'));

% Display Displacements

index_bmode = [1, 5, 10, 14];

[xlin, ylin] = grid2lim(GRID0);
dx = xlin(2) - xlin(1);
dy = ylin(2) - ylin(1);
X = X*dx;
Y = Y*dy;

for i = 1:length(index_bmode)-1
    Bmode = IMGDATA(:,:,index_bmode(i));
    i0 = index_bmode(i);
    i1 = index_bmode(i+1);
    [ax, ax1] = plot_displacement_color(Bmode, xlin, ylin, X, Y, i0, i1);

    xlim(ax,[xlin(img_xlim(1)) xlin(img_xlim(2))]);
    ylim(ax,[ylin(img_ylim(1)),ylin(img_ylim(2))]);
    xlim(ax1,[xlin(img_xlim(1)),xlin(img_xlim(2))]);
    ylim(ax1,[ylin(img_ylim(1)),ylin(img_ylim(2))]);
end


% Display the BMode with Vectors
function [x0, x1] = format_displacements(X, i0, i1, decimation)
    X0 = X(:,:, i0);
    x0 = X0(:);
    x0 = x0(1:decimation:end);
    X1 = X(:,:, i1);
    x1 = X1(:);
    x1 = x1(1:decimation:end);
end


function [xlin, ylin] = grid2lim(GRID0)
    GRID = GRID0{2};
    xlin = unique(GRID.x);
    ylin = unique(GRID.z);
    dx = xlin(2) - xlin(1);
    dy = ylin(2) - ylin(1);
    sz = GRID.size;
    xlin = linspace(0, dx*sz(2), sz(2));
    ylin = linspace(0, dy*sz(1), sz(1));
end


function [ax, ax1] = plot_displacement_color(Ibmode, xlin, ylin, X, Y, i0, i1)
    ulength = 1e-3;
    decimation = 1000;



    % Display Bmode
    hfig = figure();
    hfig.Position = [100 100 800 600]; 
    set(hfig,"Color", "white");
    ax = axes;
    bmode_scale = [0, 1e+4];
    cmap_disp = "jet";
    imagesc(xlin, ylin, Ibmode, bmode_scale);
    % hold on
    % plot(ax, [1.4e-3 1.4e-3+ulength], [4.1e-3, 4.1e-3], 'LineWidth', 5, 'Color', 'w');
    % plot(ax, [1.45e-3, 1.45e-3], [4.2e-3 4.2e-3+ulength],  'LineWidth', 5, 'Color', 'w');
    % text(ax, 1.6e-3, 4.5e-3, "1 mm","Color","w","FontSize", 14);
    % hold off
    axis image off;
    axis equal
    colormap(ax, gray);
    
    
    % Display magnitude
    Ix = X(:,:,i0) - X(:,:,i1);
    Iy = Y(:,:,i0) - Y(:,:,i1);
    Idisp = sqrt(Ix.^2 + Iy.^2);

    ax1 = axes;
    h = imagesc(xlin, ylin, Idisp);
    axis image off;
    colormap(ax1, cmap_disp);
    cb1 = colorbar(ax1,"southoutside");
    gap = -0.03;% adjust spacing
    cb1.Position(2) = ax1.Position(2) - gap;
    cb1.Position(1) = ax1.Position(1);      % left aligned with axes
    cb1.Position(3) = ax1.Position(3);      % same width as axes
    cb1.Label.Color = [1, 1, 1];
    cb1.Label.FontWeight = "bold";
    cb1.Label.String = 'absolute dispalcement (mm)';
    cb1.Color = "black";
    cb1.FontSize = 14;
    set(ax1, 'Position', get(ax, 'Position'));
    axis image off;
    Idisp = Idisp/max(max(Idisp));
    set(h, 'AlphaData', double(Idisp)*0.0);
    
    hold on

    [x0, x1] = format_displacements(X, i0, i1, decimation);
    [y0, y1] = format_displacements(Y, i0, i1, decimation);
    u = (x1 - x0);
    v = (y1 - y0);
    
    % Normalize magnitudes to colormap range
    mag = sqrt(u.^2 + v.^2);
    magNorm = (mag - min(mag(:))) ./ (0.6e-3 - min(mag(:)));

    cmap = jet(256);   
    % Plot each arrow individually with color
    for i = 1:numel(x0)
        % Map magnitude to color index
        cidx = max(1, round(magNorm(i) * 255));
        if cidx  > 255
            cidx = 255;
        end
        col = cmap(cidx, :);
        quiver(x0(i), y0(i), u(i), v(i), ...
            'Color', col, 'AutoScale', 'off','ShowArrowHead','on','LineWidth',2,...
            'MaxHeadSize', 4);
    end
    
    hold off
    axis equal

end