% Image with displacement over B mode image for start and end points
close all;
clear all;
% In vivo
path1 = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_Challange#4';
path2 = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_preChallange#4';
path3 = '27thMay2024_ChickenHaert_MultyWvl_Dynamic100kHz#1';

fpath_ = path3;
%subfolder = 'data_ref_filt_disp';
subfolder = 'data_ref_filt_subframe_disp';

fpath = fullfile(getPathData(), 'working folder', fpath_, subfolder);

load(fullfile(fpath,'dispfiles','X.mat'));
load(fullfile(fpath,'dispfiles','Y.mat'));
load(fullfile(fpath,'GRID0.mat'));
load(fullfile(fpath,'IMGDATA.mat'));
load(fullfile(fpath,'ROI0.mat'));
%load( fullfile(getPathData(), fpath_dynamic,'dispfiles', 'ROI0.mat') );


GRID = GRID0{2};
xlin = unique(GRID.x);
ylin = unique(GRID.z);
dx = xlin(2) - xlin(1);
dy = ylin(2) - ylin(1);

dx = dx*1000;
dy = dy*1000;


lat = (X(:,:,end) - X(:,:,1));
ax = (Y(:,:,end) - Y(:,:,1));

lat = lat*dx;
ax = ax*dy;

disp = sqrt(lat.^2 + ax.^2);
roi = ROI{1}(:);

lat = lat(roi>0);
ax = ax(roi>0);

lat = abs(lat);
ax = abs(ax);

disp = disp(disp>0);

max_lat = max(lat);
max_ax = max(ax);
max_disp = max(disp);

median_lat = median(lat);
median_ax = median(ax);
median_disp = median(disp);

mean_lat = mean(lat);
mean_ax = mean(ax);
mean_disp = mean(disp);

std_lat = std(lat);
std_ax = std(ax);
std_disp = std(disp);

% Create a table with all statistics
statsTable = table( ...
    max_lat,    max_ax,    max_disp, ...
    median_lat, median_ax, median_disp, ...
    mean_lat, mean_ax, mean_disp, ...
    std_lat,    std_ax,    std_disp, ...
    'VariableNames', { ...
    'Max_Lat', 'Max_Ax', 'Max_Disp', ...
    'Median_Lat', 'Median_Ax', 'Median_Disp', ...
    'Mean_Lat', 'Mean_Ax', 'Mean_Disp', ...
    'Std_Lat', 'Std_Ax', 'Std_Disp' ...
    } ...
    );

% Save to CSV
save_path = ['stats_output_', fpath_,'_',subfolder, '.csv'];
writetable(statsTable, save_path);








