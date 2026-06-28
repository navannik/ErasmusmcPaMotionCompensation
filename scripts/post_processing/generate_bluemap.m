close all;
clear all;

% Get the absolute path of the currently running script
current_script = mfilename('fullpath');

% Extract the folder path
[script_dir, ~, ~] = fileparts(current_script);

load(fullfile(script_dir,'redhot.mat'))

bluemap = fliplr(redmap);

imagesc(redmap);
colormap(bluemap);

figure();
imagesc(redmap);
colormap(redmap);

save(fullfile(script_dir, 'bluemap.mat'), "bluemap");