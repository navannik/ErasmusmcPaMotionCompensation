% Start JitterCompensation Gui
clear all
close all

path = 'VERSION2_27thMay2024_Rat_MultiDynamic100kHz_4wvl_preChallange#4';
path = fullfile(getPathData(),'working folder',path);
path_padata = fullfile(path, "PADATA_filt");
path_usdata = fullfile(path, "USDATA");


files = dir(fullfile(path_padata,'PA_*.mat'));
names_pa = {files.name};
us_folder_copyfrom = fullfile(path, "USDATA");

cnt = 0;
us_cnt = 0;
for i = 1:length(names_pa)-1
    
    if contains(names_pa{i}, "_680") && contains(names_pa{i+1}, "_950")
        fprintf("%d: %s, %s\n",cnt, names_pa{i},names_pa{i+1});
        index_pa_680 = extractIndex(names_pa{i});
        index_pa_950 = extractIndex(names_pa{i+1});
        folder_name = sprintf("US_%05d_%05d",index_pa_680, index_pa_950);
        us_folder_copyto = fullfile(path, folder_name);
        prepareFolder(us_folder_copyto);
        
        for index_bmode = index_pa_680+2:1:index_pa_950+2
            us_file_name = sprintf("US_%05d.mat", index_bmode);
            full_us_file_name = fullfile(us_folder_copyfrom, us_file_name);
            if isfile(full_us_file_name)
                copyfile(full_us_file_name,...
                    fullfile(us_folder_copyto, us_file_name));
            cnt = cnt + 1;    
            end
        end

        
    end
 
end


function index = extractIndex(name)
    res = split(name,'_');
    num_str = res{2};
    index = str2num(num_str);
end


function prepareFolder(folderName)
    if exist(folderName, 'dir')
        rmdir(folderName, 's');
    end
    mkdir(folderName);
end