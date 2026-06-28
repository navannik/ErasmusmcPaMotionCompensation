% calculate number of cycles

% Start JitterCompensation Gui
clear all;
% Gut
path0 = '27thMay2024_Rat_MultiDynamic100kHz_3wvl_preChallenge#4';
path1 = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_Challange#4';
path2 = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_preChallange#4';
% Ex vivo heart
path3 = '27thMay2024_ChickenHaert_MultyWvl_Dynamic100kHz#1';
path4 = '27thMay2024_ChickenHeart_Spectrum';
path5 = '27thMay2024_ChickenHeart_MultiWvl_Static#1';



path = path1;
path = fullfile('working folder', path, 'data_full');


load(fullfile(getPathData(),path,"PAINFO.mat"));
 wvl = PAINFO.wvl;

 plot(wvl);

 % calculate how many ccycles we have
bin = wvl == 680;

count = 0;
i = 1;
while true
    if bin(i) == 1
        count = count + 1;
        while bin(i)==1 && i < length(bin)
            i = i+1;
        end
    end
    if i >= length(bin)
        break
    else
        i = i+1;
    end
end
count

 