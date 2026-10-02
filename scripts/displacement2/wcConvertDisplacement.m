% Calculte the displacement files

% Gut
path0 = '27thMay2024_Rat_MultiDynamic100kHz_3wvl_preChallenge#4';
path1 = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_Challange#4';
path2 = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_preChallange#4';
% Ex vivo heart
path3 = '27thMay2024_ChickenHaert_MultyWvl_Dynamic100kHz#1';
path4 = '27thMay2024_ChickenHeart_Spectrum';
path5 = '27thMay2024_ChickenHeart_MultiWvl_Static#1';

fpath = path2;

%fpath = fullfile(getPathData(), 'working folder', fpath, 'data_ref_filt_disp');
fpath = fullfile(getPathData(),'working folder', fpath, 'data_ref_filt_subframe_disp');
name = [];

% dosplacement data
LAT = [];
AX = [];
LATF = [];
AXF = [];
fname = sprintf('%s\\dispfiles\\GRID_%s.mat',fpath, name);
load(fname);

i = 0;
while(true)
% first get displacement
    i = i+1;
    fname = sprintf('%s\\dispfiles\\RES_%s_%05d.mat',fpath, name, i);
    if ~isfile(fname)
        break;
    end
    load(fname);
    [AX_, LAT_, AXF_, LATF_] = getDisplacement(RES,USGRID);
    if isempty(AX)

        AX = zeros(USGRID{1}.size(2),USGRID{1}.size(1));
        LAT = zeros(USGRID{1}.size(2),USGRID{1}.size(1));
        if ~isempty(AXF_)
            AXF = zeros(size(AXF_,1),size(AXF_,2));
            LATF = zeros(size(LATF_,1),size(LATF_,2));
        end

    end
    AX(:,:,i) = AX_;
    LAT(:,:,i) = LAT_;

    if ~isempty(AXF_)
        AXF(:,:,i) = AXF_;
        LATF(:,:,i) = LATF_;
    end
end

fname = sprintf('%s\\dispfiles\\LAT.mat',fpath);
save(fname, 'LAT');
fname = sprintf('%s\\dispfiles\\AX.mat',fpath);
save(fname, 'AX');
fname = sprintf('%s\\dispfiles\\LATF.mat',fpath);
save(fname, 'LATF');
fname = sprintf('%s\\dispfiles\\AXF.mat',fpath);
save(fname, 'AXF');


function [AX, LAT, AXF, LATF] = getDisplacement(RES,USGRID)
        
    tmp = zeros(USGRID{1}.size(1)*USGRID{1}.size(2), 1);
    tmp(RES{1}.dispindx{1}) = RES{1}.ax{1};
    AX = reshape(tmp,USGRID{1}.size(2),USGRID{1}.size(1));
    
    tmp = tmp*0;
    tmp(RES{1}.dispindx{1}) = RES{1}.lat{1};
    LAT = reshape(tmp,USGRID{1}.size(2),USGRID{1}.size(1));
    
    AXF = [];
    LATF = [];
    if isfield(RES{1},'axf')
        tmp = tmp*0;
        tmp(RES{1}.dispindx{1}) = RES{1}.axf{1};
        AXF = reshape(tmp,USGRID{1}.size(2),USGRID{1}.size(1));
        
        tmp = tmp*0;
        tmp(RES{1}.dispindx{1}) = RES{1}.latf{1};
        LATF = reshape(tmp,USGRID{1}.size(2),USGRID{1}.size(1));
    end

end
