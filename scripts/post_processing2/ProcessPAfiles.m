% Start JitterCompensation Gui
clear all
close all

path = 'VERSION2_27thMay2024_Rat_MultiDynamic100kHz_4wvl_preChallange#4';
path = fullfile(getPathData(),'working folder',path);
path_data = fullfile(path, "PADATA");
path_save_data = fullfile(path, "PADATA_filt");
load(fullfile(path_data, "wvl.mat"));
load(fullfile(path_data, "invalid.mat"));
load(fullfile(path_data, "shifts.mat"));
load(fullfile(path_data, "GRID0.mat"));

global_shift = -22; % in vivo - 22, ex vivo -30, in vivo challange -23

files = dir(fullfile(path_data,'PA_*.mat'));
names = {files.name};

prepareFolder(path_save_data);
nFrames = length(names);
for i = 1:length(names)
    name = names{i};
    data = load(fullfile(path_data, name));
    I = data.PADATA;
    shift = shifts(i) + global_shift;
    [~, name, ~] = fileparts(name);
    % this is 680 frame
    if wvl(i) == 680 && invalid(i) == 0
        fprintf("wvl = %d, next wvl = %d\n", wvl(i), wvl(i+1));
        PADATA = compensateForShift(I, shift);
        sname = sprintf("%s_680.mat",name);
        save(fullfile(path_save_data, sname), "PADATA");
    end
    if wvl(i) == 950 && invalid(i) == 0
        fprintf("wvl = %d, next wvl = %d\n", wvl(i), wvl(i+1));
        PADATA = compensateForShift(I, shift);
        sname = sprintf("%s_950.mat",name);
        save(fullfile(path_save_data, sname), "PADATA");
    end

end
save(fullfile(path_save_data, "GRID0.mat"), "GRID0");


function Ishifted = compensateForShift(I, shift)

    Ishifted = [];
    if shift >= 0
        Ishifted = [I(shift+1:end, :); double(zeros(shift, size(I,2)))];
    end
    if shift < 0
        Ishifted = [double(zeros(-shift, size(I,2))); I(1:end+shift, :)];
    end

end
    

function prepareFolder(folderName)
    if exist(folderName, 'dir')
        rmdir(folderName, 's');
    end
    mkdir(folderName);
end