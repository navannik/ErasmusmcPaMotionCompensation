% Image with displacement over B mode image for start and end points
close all;
clear all;
% In vivo
path1 = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_Challange#4';
path2 = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_preChallange#4';
% Ex vivo 
%path3 = '27thMay2024_ChickenHaert_MultyWvl_Dynamic100kHz#1';


fpath_ = path2;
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

Ibmode = IMGDATA(:,:,end);
% Ix = X(:,:,end) - X(:,:,1);
% Iy = Y(:,:,end) - Y(:,:,1);
% 
% Idisp = sqrt(Ix.^2 + Iy.^2);


% Rescale the images
GRID = GRID0{2};
xlin = unique(GRID.x);
ylin = unique(GRID.z);
dx = xlin(2) - xlin(1);
dy = ylin(2) - ylin(1);
sz = size(Ibmode);
xlin = linspace(0, dx*sz(2), sz(2));
ylin = linspace(0, dy*sz(1), sz(1));

X = X*dx;
Y = Y*dy;

X0 = X(:,:,1);
X1 = X(:,:,end);
Y0 = Y(:,:,1);
Y1 = Y(:,:,end);

Ix = X(:,:,end) - X(:,:,1);
Iy = Y(:,:,end) - Y(:,:,1);
Idisp = sqrt(Ix.^2 + Iy.^2);

aspect_ratio  = dx/dy;
ulength = 1e-3;

sz = size(Ibmode);
sz(2) = floor(sz(2)*aspect_ratio);

% Ibmode = imresize(Ibmode,sz);
Idisp = Idisp*dy/1e-3;

% Display Bmode
hfig = figure();
hfig.Position = [100 100 800 600]; 
set(hfig,"Color", "white");
ax = axes;
bmode_scale = [0, 1e+4];
cmap_disp = "jet";
imagesc(xlin, ylin, Ibmode, bmode_scale);
hold on
plot(ax, [1.4e-3 1.4e-3+ulength], [4.1e-3, 4.1e-3], 'LineWidth', 5, 'Color', 'w');
plot(ax, [1.45e-3, 1.45e-3], [4.2e-3 4.2e-3+ulength],  'LineWidth', 5, 'Color', 'w');
text(ax, 1.6e-3, 4.5e-3, "1 mm","Color","w","FontSize", 14);
hold off
axis image off;
axis equal
colormap(ax, gray);


% Display magnitude
ax1 = axes;
h = imagesc(xlin, ylin, Idisp, [0 0.6]);
axis image off;
colormap(ax1, cmap_disp);
cb1 = colorbar(ax1,"southoutside");
gap = -0.03;% adjust spacing
cb1.Position(2) = ax1.Position(2) - gap;
cb1.Position(1) = ax1.Position(1);      % left aligned with axes
cb1.Position(3) = ax1.Position(3);      % same width as axes
%cb1.Label.Rotation = 0;
%cb1.Label.Position = [-0.5 4 0];
cb1.Label.Color = [1, 1, 1];
cb1.Label.FontWeight = "bold";
cb1.Label.String = 'absolute dispalcement (mm)';
cb1.Color = "black";
cb1.FontSize = 14;
set(ax1, 'Position', get(ax, 'Position'));
axis image off;
Idisp = Idisp/max(max(Idisp));
set(h, 'AlphaData', double(Idisp)*0.6);

hold on
x0 = X0(:);
x1 = X1(:);
y0 = Y0(:);
y1 = Y1(:);

dcm = 1000;
x0 = x0(1:dcm:end);
y0 = y0(1:dcm:end);
x1 = x1(1:dcm:end);
y1 = y1(1:dcm:end);

u = (x1 - x0);
v = (y1 - y0);

% Normalize magnitudes to colormap range
mag = sqrt(u.^2 + v.^2);
magNorm = (mag - min(mag(:))) ./ (0.6e-3 - min(mag(:)));
%magNorm = (mag - min(mag(:))) ./ (max(mag(:)) - min(mag(:)));

% Choose colormap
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

xlim(ax,[xlin(img_xlim(1)) xlin(img_xlim(2))]);
ylim(ax,[ylin(img_ylim(1)),ylin(img_ylim(2))]);
xlim(ax1,[xlin(img_xlim(1)),xlin(img_xlim(2))]);
ylim(ax1,[ylin(img_ylim(1)),ylin(img_ylim(2))]);


function displayDisplacementFieldColored(x0, y0, x1, y1, Img, scale)
    
    % Compute displacement vectors
    u = (x1 - x0);
    v = (y1 - y0);
    
    % Displacement magnitude
    mag = sqrt(u.^2 + v.^2);
    
    
    % Normalize magnitudes to colormap range
    magNorm = (mag - min(mag(:))) ./ (max(mag(:)) - min(mag(:)));
    
    % Choose colormap
    cmap = jet(256);
    
    % Show image
    figure;
    ax = axes;
    imshow(Img, []);
    %colormap("gray")
    hold on;
    
    % Plot each arrow individually with color
    for i = 1:numel(x0)
        % Map magnitude to color index
        cidx = max(1, round(magNorm(i) * 255));
        col = cmap(cidx, :);
    
        quiver(ax, x0(i), y0(i), u(i), v(i), 0, ...
            'Color', col,'ShowArrowHead','on','MaxHeadSize', 1);
    end
    %colormap(ax, cmap);
    title('Displacement Vector Field (Color = Magnitude)');
    colorbar;  % Show magnitude scale
    hold off;
end

function [x0, x1, y0, y1] = formatDispCrop(X, Y, decimation, xlim, ylim)
    X0 = X(:,:,1);
    X0 = X0(ylim(1):ylim(2), xlim(1):xlim(2),:);
    x0 = X0(:);
    x0 = x0(1:decimation:end);
    Y0 = Y(:,:,1);
    Y0 = Y0(ylim(1):ylim(2), xlim(1):xlim(2),:);
    y0 = Y0(:);
    y0 = y0(1:decimation:end);

    X1 = X(:,:,end);
    X1 = X1(ylim(1):ylim(2), xlim(1):xlim(2),:);
    x1 = X1(:);
    x1 = x1(1:decimation:end);
    Y1 = Y(:,:,end);
    Y1 = Y1(ylim(1):ylim(2), xlim(1):xlim(2),:);
    y1 = Y1(:);
    y1 = y1(1:decimation:end);
end

function [x0, x1, y0, y1] = formatDisp(X, Y, decimation)
    x0 = X(:,:,1);
    x0 = x0(:);
    x0 = x0(1:decimation:end);
    y0 = Y(:,:,1);
    y0 = y0(:);
    y0 = y0(1:decimation:end);
    x1 = X(:,:,end);
    x1 = x1(:);
    x1 = x1(1:decimation:end);
    y1 = Y(:,:,end);
    y1 = y1(:);
    y1 = y1(1:decimation:end);
end



function draw_overlay_bmode(Ibmode, bmode_scale, I1, cmap1, ulength)
    % Display Bmode
    hfig = figure();
    hfig.Position = [100 100 800 600]; 
    set(hfig,"Color", "white");
    ax = axes;
    imagesc(Ibmode, bmode_scale);
    hold on
    plot(ax, [10 10+ulength], [20, 20], 'LineWidth', 5, 'Color', 'w');
    plot(ax, [13, 13], [30 30+ulength],  'LineWidth', 5, 'Color', 'w');
    text(ax, 20, 45, "1 mm","Color","w","FontSize", 14);
    hold off
    axis image off;
    colormap(ax, gray);
    
    
    % Display the HbO2 only
    ax1 = axes;
    h = imagesc(I1);
    axis image off;
    colormap(ax1, cmap1);
    cb1 = colorbar(ax1,"southoutside");
    gap = 0;% adjust spacing
    cb1.Position(2) = ax1.Position(2) - gap;
    cb1.Position(1) = ax1.Position(1);      % left aligned with axes
    cb1.Position(3) = ax1.Position(3);      % same width as axes
    %cb1.Label.Rotation = 0;
    %cb1.Label.Position = [-3.5 4 0];
    cb1.Label.Color = [1, 1, 1];
    cb1.Label.FontWeight = "bold";
    cb1.Label.String = 'absolute dispalcement (mm)';
    cb1.Color = "black";
    cb1.FontSize = 14;
    set(ax1, 'Position', get(ax, 'Position'));
    axis image off;
    I1 = I1/max(max(I1));
    set(h, 'AlphaData', double(I1)*0.6);

end
