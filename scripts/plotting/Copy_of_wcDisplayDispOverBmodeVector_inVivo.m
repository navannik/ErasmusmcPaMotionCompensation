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
    img_xlim = [100, 810];
else
    img_xlim = [100, 900];
end
img_ylim = [300, 700];

fpath = fullfile(getPathData(), 'working folder', fpath_, subfolder);
savedir = fullfile(getPathData(), 'working folder', fpath_, 'figures');

load(fullfile(fpath,'dispfiles','X.mat'));
load(fullfile(fpath,'dispfiles','Y.mat'));
load(fullfile(fpath,'GRID0.mat'));
load(fullfile(fpath,'IMGDATA.mat'));

Ibmode = IMGDATA(:,:,end);
Ix = X(:,:,end) - X(:,:,1);
Iy = Y(:,:,end) - Y(:,:,1);

Idisp = sqrt(Ix.^2 + Iy.^2);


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
Idisp = imresize(Idisp,sz)*dy/1e-3;
X = imresize(X,sz);
Y = imresize(Y,sz);


%Ibmode = Ibmode(img_ylim(1):img_ylim(2), img_xlim(1):img_xlim(2));
%Idisp = Idisp(img_ylim(1):img_ylim(2), img_xlim(1):img_xlim(2));


%[x0, x1, y0, y1] = formatDispCrop(X, Y, 1000, img_xlim, img_ylim);
[x0, x1, y0, y1] = formatDisp(X, Y, 1000);
% displayDisplacementFieldColored(x0, y0, x1, y1, Ibmode, 1);
draw_overlay_bmode(Ibmode,[0, 1e+4],Idisp, 'jet', ulength);
ax3 = axes();
u = (x1 - x0);
v = (y1 - y0);
quiver(ax3, x0, y0, u, v);
set(ax3, 'Position', get(gca(), 'Position'));
xlim(img_xlim)
ylim(img_ylim)
% displayDisplacementFieldColored(x0, y0, x1, y1, Ibmode, 1);
% displayDisplacementField(x0, y0, x1, y1, Ibmode, 1);

%title(subfolder,'Interpreter','none');
%saveas( gcf(), fullfile(savedir, ['DispOverBmode', subfolder,'_', fpath_, '.png']) );
%saveas( gcf(), [fullfile(savedir, fname), '.fig'] );
save_path = fullfile(savedir, ['DispOverBmode', subfolder,'_', fpath_, '.png']);
exportgraphics(gcf(), save_path, 'ContentType', 'vector');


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
