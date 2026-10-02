% Creates a test file with the list of folder to calculate
% displacement for

% Start JitterCompensation Gui
clear all
close all

path = 'VERSION2_27thMay2024_Rat_MultiDynamic100kHz_4wvl_preChallange#4';
path = fullfile(getPathData(),'working folder',path);

dirs = dir(path);

names = {dirs([dirs.isdir]).name};  % only directories
pattern = '^US_\d+_\d+$';
dirs_us = names(~cellfun(@isempty, regexp(names, pattern, 'once')));

% write all those names in text file
outputFile = fullfile(path,'disp_help_files', 'folders_to_process.txt');
fileId = fopen(outputFile, 'w');
fprintf(fileId, '%s\n', dirs_us{:});
fclose(fileId);
