% Start JitterCompensation Gui
clear all
close all

path = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_preChallange#4';
path = fullfile(getPathData(),'working folder',path);
path_padata = fullfile(path, "PADATA_filt");
path_usdata = fullfile(path, "USDATA");
load(fullfile(path_usdata, "GRID0.mat"));

load('bluemap.mat');
load('redmap.mat');

img_xlim = [100, 810];
%img_xlim = [100, 900];
img_ylim = [300, 700];

files = dir(fullfile(path_padata,'PA_*.mat'));
names_pa = {files.name};

% Rescale the images
GRID = GRID0{2};
xlin = unique(GRID.x);
ylin = unique(GRID.z);
dx = xlin(2) - xlin(1);
dy = ylin(2) - ylin(1);

aspect_ratio  = dx/dy;
ulength = ceil(1e-3/dx);

% === Settings ===
outputVideo = VideoWriter('myVideo.mp4', 'MPEG-4');
outputVideo.FrameRate = 3;   % frames per second
open(outputVideo);

for i = 1:length(names_pa)-1
    if contains(names_pa{i}, "680") && contains(names_pa{i+1}, "950")
        name_pa680 =  names_pa{i};
        name_pa950 = names_pa{i+1};

        num_pa680 = regexp(name_pa680, '^PA_(\d+)_', 'tokens');

        num_us680 = str2num(num_pa680{1}{1}) + 2;
        name_us680 = sprintf('US_%d.mat', num_us680);

        data = load(fullfile(path_padata, name_pa680));
        Ipa680 = data.PADATA;
        data = load(fullfile(path_padata, name_pa950));
        Ipa950 = data.PADATA;
        data = load(fullfile(path_usdata, name_us680));
        Ibmode = data.USDATA;

        sz = size(Ibmode);
        sz(2) = floor(sz(2)*aspect_ratio);

        Ibmode = imresize(Ibmode,sz);
        Ipa680 = imresize(Ipa680,sz);
        Ipa950 = imresize(Ipa950,sz);

        Ibmode = Ibmode(img_ylim(1):img_ylim(2), img_xlim(1):img_xlim(2));
        Ipa680 = Ipa680(img_ylim(1):img_ylim(2), img_xlim(1):img_xlim(2));
        Ipa950 = Ipa950(img_ylim(1):img_ylim(2), img_xlim(1):img_xlim(2));

        draw_overlay3(ulength,Ibmode,[0, 1e+4], gray,...
            Ipa680, [0, max(max(Ipa680))], bluemap,...
            Ipa950, [0, max(max(Ipa950))], redmap);
        frame = getframe(gcf);
        writeVideo(outputVideo, frame);

    end
end
% === Finish ===
close(outputVideo);
disp('Video saved as myVideo.mp4');

function [cb1, cb2, cb3] = draw_overlay3(ulength, I1, I1lims, cmap1, I2, I2lims, cmap2, I3, I3lims, cmap3)

% Display the HbO2 only
hfig = figure();
hfig.Position = [100 100 800 600]; 
set(hfig, "Color", "white")
ax1 = axes;
set(ax1, "Color")
imagesc(I1, I1lims);
colormap(cmap1);

hold on
plot(ax1, [10 10+ulength], [20, 20], 'LineWidth', 5, 'Color', 'w');
plot(ax1, [13, 13], [30 30+ulength],  'LineWidth', 5, 'Color', 'w');
text(ax1, 20, 45, "1 mm","Color","w", "FontSize", 14);
hold off
axis image off;

ax2 = axes;
h = imagesc(I2, I2lims);
colormap(ax2, cmap2);
%cb2 = colorbar(ax2,"southoutside");
%gap = 0;% adjust spacing
%cb2.Position(2) = ax2.Position(2) - gap;
%cb2.Position(1) = ax2.Position(1);      % left aligned with axes
%cb2.Position(3) = ax2.Position(3);      % same width as axes
%cb2.Label.FontWeight = "bold";
%cb2.Label.String = 'unmixed Hb concentration (a. u.)';
%cb2.Color = "black";
%cb2.FontSize = 14;
set(ax2, 'Position', get(ax1, 'Position'));
axis image off;
I2 = I2/max(max(I2));
set(h, 'AlphaData', double(I2)*2);

cb3 = [];

if nargin < 8
    return
end

ax3 = axes;
h = imagesc(I3, I3lims);
colormap(ax3, cmap3);
%cb3 = colorbar(ax3,"southoutside");
%cb3.Position(2) = cb3.Position(2)-0.045-gap;
%cb3.Position(1) = ax3.Position(1);      % left aligned with axes
%cb3.Position(3) = ax3.Position(3);      % same width as axes
%cb3.Label.FontWeight = "bold";
%cb3.Label.String = 'unmixed HbO_2 concentration (a. u.)';
%cb3.Color = "black";
%cb3.FontSize = 14;
set(ax3, 'Position', get(ax1, 'Position'));
axis image off;
I3 = I3/max(max(I3));
set(h, 'AlphaData', double(I3)*1);

end