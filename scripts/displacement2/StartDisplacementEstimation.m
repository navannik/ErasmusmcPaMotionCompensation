
clear all
close all

addpath('dispAlg');
addpath(genpath('dispAlg'));

c = parcluster('Processes');
c.NumWorkers = 24; % Set desired number of workers/cores
saveProfile(c);


dir_name = 'VERSION2_27thMay2024_Rat_MultiDynamic100kHz_4wvl_preChallange#4';
path = fullfile(getPathData(), 'working folder', dir_name);
path_help = fullfile(path, 'disp_help_files');


paramFile = fullfile(path_help, 'PARAM.mat');
roiFile = fullfile(path_help, 'ROI.mat');
gridFile = fullfile(path_help, 'GRID.mat');
targetListFile = fullfile(path_help, 'my_folders_to_process.txt');
procListFile = fullfile(path_help, 'my_processed_folders.txt');

target_list = readListFromTxt(targetListFile);
target_list = target_list{1};
if isfile(procListFile)
    proc_list = readListFromTxt(procListFile);
    proc_list = proc_list{1};
    folders_to_process = setdiff(target_list, proc_list);
else
    folders_to_process = target_list;
end

fprintf("%d folders to process:\n", length(folders_to_process));
for i = 1:length(folders_to_process)
    fprintf("%s\n",folders_to_process{i});
end
fprintf("\n");

% We calculate the displacments between the neigbouring frames
for i = 1:1:length(folders_to_process)

    current_folder = fullfile(path, folders_to_process{i});
    us_files = dir(fullfile(current_folder, 'US_*.mat'));
    % Remove files ending with '_border.mat'
    us_files = us_files(~endsWith({us_files.name}, '_border.mat'));

    copyfile(fullfile(path_help, "USHEADER.mat"),...
        fullfile(current_folder, "USHEADER.mat"));

    fprintf("Process folder %s [%d of %d]\n", folders_to_process{i}, i,...
        length(folders_to_process));

    for j = 1:1:length(us_files)-1
        preFile = fullfile(current_folder, us_files(j).name);
        postFile = fullfile(current_folder, us_files(j+i).name);
        resFileName = regexprep(us_files(j).name, 'US_', 'RES_');
        resFile = fullfile(current_folder, resFileName);

        if ~isfile(resFile)

            fprintf("Calculate displacements between %s and %s\n",...
                us_files(j).name, us_files(j+1).name);
            preFile_frame = addFrameToUS(preFile, paramFile);
            postFile_frame = addFrameToUS(postFile, paramFile);

            tic()
            strainMusic_01(preFile_frame, postFile_frame,...
                paramFile,roiFile,gridFile,resFile);
            t_s = toc();
            t_m = t_s/60;
            fprintf("The last calculation took %f sec (%f min)\n",...
                t_s, t_m);

            delete(preFile_frame);
            delete(postFile_frame);

        end

    end

    fid = fopen(procListFile, 'a');
    fprintf(fid, '%s\n', folders_to_process{i});
    fclose(fid);

end




function data = readListFromTxt(path)
    fid = fopen(path, 'r');
    data = textscan(fid, '%s', 'Delimiter', '\n');
    fclose(fid); 
end


function usFile_frame = addFrameToUS(usFile, paramFile, newIndex)
    
    data = load(usFile);
    load(paramFile);
    % add zeros around the image
    toLat = PARAM{1}.ccf_blockmatch(1).additional.window(2) + ...
        PARAM{1}.ccf_blockmatch(1).additional.max_disp(2);
    toAx = PARAM{1}.ccf_blockmatch(1).additional.window(1) + ...
        PARAM{1}.ccf_blockmatch(1).additional.max_disp(1);
    
    sz = size(data.USDATA);
    USDATA{1} = zeros(sz(1) + 2*toAx,...
        sz(2) + 2*toLat);
    
    USDATA{1}(toAx+1:end-toAx, toLat+1:end-toLat) =  data.USDATA;
    [path, name, ~ ] = fileparts(usFile);
    name_split = split(name,'_');
    name_new = sprintf("%s_%s_border.mat", name_split{1}, name_split{2});
    usFile_frame = fullfile(path, name_new);
    save(usFile_frame,"USDATA");

end