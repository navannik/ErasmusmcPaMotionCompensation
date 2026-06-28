% Read all displacement files
name = '';

fpath = 'E:\nav\projects\Verasonics_Cardiac_Beamforming_Tracking';
fpath = 'data_chicken_800CW';
fpath = 'E:\nav_data\VerasonicsLAZRX\RatOxyHemo_ExtraWvl_2kHz_7May#1';
fpath = 'E:\nav_data\VerasonicsLAZRX\RatOxyHemoExtraWvl_2kHz_7May#3';
fpath = 'E:\nav_data\VerasonicsLAZRX\Heart_ExtraWvl_1kHz_Motion_1k_680_792_924_970';
fpath = 'D:\users\Anton\Vantage-4.9.2-2308102000\VerasonicsLAZRX_processing\data\Rat_680_950_1kHz_80frames_challange_14thMay';
path1 = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_Challange#4';
path2 = '27thMay2024_Rat_MultiDynamic100kHz_4wvl_preChallange#4';
fpath = fullfile(getPathData(), path1, 'data_ref_filt_disp');
recalculate = 1;

fname = sprintf('%s\\dispfiles\\GRID_%s.mat',fpath,name);
load(fname);
fname = sprintf('%s\\dispfiles\\ROI_%s.mat',fpath,name);
load(fname);
fname = sprintf('%s\\dispfiles\\PARAM_%s.mat',fpath,name);
load(fname);
fname = sprintf('%s\\dispfiles\\IMGDATA.mat',fpath);
load(fname);

xlin = unique(USGRID{1}.x);
zlin = unique(USGRID{1}.z);



if recalculate
    
    % dosplacement data
    LAT = [];
    AX = [];
    LATF = [];
    AXF = [];

    % strain data
    SXX = [];
    SXZ = [];
    SZX = [];
    SZZ = [];

    IMGDATA = [];
    i = 0;
    while(true)
    % first get displacement
    i = i+1;
        fname = sprintf('%s\\dispfiles\\RES_%s_%05d.mat',fpath, name, i);
        if ~isfile(fname), break; end;
        load(fname);
        [AX_, LAT_, AXF_, LATF_] = getDisplacement(RES,USGRID);
%         [SXX_, SXZ_, SZX_,SZZ_] = getStrain(RES,USGRID);
        if isempty(AX)
    
            AX = zeros(USGRID{1}.size(2),USGRID{1}.size(1));
            LAT = zeros(USGRID{1}.size(2),USGRID{1}.size(1));
            IMGDATA = zeros(USGRID{1}.size(2),USGRID{1}.size(1));
            if ~isempty(AXF_)
                AXF = zeros(size(AXF_,1),size(AXF_,2));
                LATF = zeros(size(LATF_,1),size(LATF_,2));
            end

%             SXX = zeros(USGRID{1}.size(2),USGRID{1}.size(1));
%             SXZ = zeros(USGRID{1}.size(2),USGRID{1}.size(1));
%             SZX = zeros(USGRID{1}.size(2),USGRID{1}.size(1));
%             SZZ = zeros(USGRID{1}.size(2),USGRID{1}.size(1));
    
        end
        AX(:,:,i) = AX_;
        LAT(:,:,i) = LAT_;
%         SXX(:,:,i) = SXX_;
%         SXZ(:,:,i) = SXZ_;
%         SZX(:,:,i) = SZX_;
%         SZZ(:,:,i) = SZZ_;
        if ~isempty(AXF_)
            AXF(:,:,i) = AXF_;
            LATF(:,:,i) = LATF_;
        end
    % next get the image data
    fname = sprintf('%s\\dispfiles\\US_%s_%05d.mat', fpath, name, i);
    load(fname);
    IMGDATA(:,:,i) = USDATA{1};
        
    end
    fname = sprintf('%s\\imagedata\\DISP.mat',fpath);
    save(fname,'-v7.3','AX','LAT','AXF','LATF');
else
    fname = sprintf('%s\\imagedata\\DISP.mat',fpath);
    load(fname);
end

% create the dot grid over the region


fname = sprintf('%s\\dispfiles\\RES_%s_00001.mat', fpath, name);
load(fname);
roi = ROI{1}(:);
roi_ = roi*0;
roi_(1:1000:end) = 1;
roi = roi_.*roi;

xlin = unique(1:USGRID{1}.size(1));
zlin = unique(1:USGRID{1}.size(2));
[ X, Z ] = meshgrid(xlin, zlin );

x0 = X(:);
z0 = Z(:);
x = x0(roi>0);
z = z0(roi>0);

imagesc(IMGDATA(:,:,1));
hold on;
plot(x,z,'.r',"MarkerSize", 4);
hold off;

nfr = size(IMGDATA,3);

wax = PARAM{1}.ccf_blockmatch(1).additional.window(1); %for 2D [ax lat]
wlat = PARAM{1}.ccf_blockmatch(1).additional.window(2); %for 2D [ax lat]
mdispax = PARAM{1}.ccf_blockmatch(1).additional.max_disp(1); %[220 1];%for 2D [ax lat]
mdisplat = PARAM{1}.ccf_blockmatch(1).additional.max_disp(2); %[220 1];%for 2D [ax lat]

fname = sprintf("Disp_%d_%d_%d_%d.avi", wax, wlat, mdispax, mdisplat);
writeObj = VideoWriter( fullfile(fpath, fname), "Uncompressed AVI" );
writeObj.FrameRate = 1;
open(writeObj);
F = [];
for i = 1:nfr-1
    amp = [];
    for j = 1:length(x)
        dx = LATF(z(j), x(j), i);
        dz = AXF(z(j), x(j), i);
        d = sqrt(dx^2 + dz^2);
        %if d < 5
            x(j) = x(j) + ceil(dx);
            z(j) = z(j) + ceil(dz);
            amp = [amp, d];
        %else
        %    amp = [amp, 0];
        %end
    end
    imagesc(IMGDATA(:,:,i+1));
    colormap("gray");

    hold on;
    %scatter(x, z, 8, amp, 'filled');
    plot(x, z, '.r');
    wx0 = 1000;
    wy0 = 1500;
    plot( [wx0, wx0, wx0+wlat, wx0+wlat, wx0 ], [wy0, wy0+wax, wy0+wax, wy0, wy0 ] );
    plot( [wx0, wx0, wx0+mdisplat, wx0+mdisplat, wx0 ], [wy0, wy0+mdispax, wy0+mdispax, wy0, wy0 ] );
    hold off;
    title(sprintf("wax=%d wlat=%d mdax=%d mdlat=%d", wax, wlat, mdispax, mdisplat));
    F = [F, getframe(gcf())];

    pause(1);
end
for i = 1:length(F)
    frame = F(i);
    writeVideo(writeObj, frame.cdata);
end
close(writeObj);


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

function [SXX, SXZ, SZX, SZZ] = getStrain(RES,USGRID)
        
tmp = zeros(USGRID{1}.size(1)*USGRID{1}.size(2), 1);
tmp(RES{1}.dispindx{1}) = RES{1}.sxx{1};
SXX = reshape(tmp,USGRID{1}.size(2),USGRID{1}.size(1));

tmp = tmp*0;
tmp(RES{1}.dispindx{1}) = RES{1}.sxz{1};
SXZ = reshape(tmp,USGRID{1}.size(2),USGRID{1}.size(1));

tmp = tmp*0;
tmp(RES{1}.dispindx{1}) = RES{1}.szx{1};
SZX = reshape(tmp,USGRID{1}.size(2),USGRID{1}.size(1));

tmp = tmp*0;
tmp(RES{1}.dispindx{1}) = RES{1}.szz{1};
SZZ = reshape(tmp,USGRID{1}.size(2),USGRID{1}.size(1));

end
