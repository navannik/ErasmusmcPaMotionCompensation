% Combine Measurements
fpath = 'D:\nav_data\PSTVerasonics\L7_4_Plane_WiresATS_Direct';

IMGDATA = [];
H = [];

ldir = dir(fpath);
for i = 3:length(ldir)
    
    if ldir(i).isdir
        
        if exist([fpath, '\', ldir(i).name, '\IMGDATA.mat'])>0 && exist([fpath, '\', ldir(i).name, '\H.mat'])>0
            if isempty(IMGDATA)
              load([fpath, '\', ldir(i).name, '\IMGDATA.mat']);
              load([fpath, '\', ldir(i).name, '\H.mat']);  
              load([fpath, '\', ldir(i).name, '\ROI.mat']);  
              load([fpath, '\', ldir(i).name, '\GRID0.mat']);
            else
                LDATA = load([fpath, '\', ldir(i).name, '\IMGDATA.mat']);
                size(LDATA.IMGDATA)
                IMGDATA=cat(3, IMGDATA, LDATA.IMGDATA);
                LDATA = load([fpath, '\', ldir(i).name, '\H.mat']);
                H=cat(3, H, LDATA.H);
                LDATA = load([fpath, '\', ldir(i).name, '\ROI.mat']);
                ROI=cat(3, ROI, LDATA.ROI);
            end
            
        end
        
    end
    
end

save([fpath, '\IMGDATA.mat'],'-v7.3','IMGDATA');
save([fpath, '\GRID0.mat'],'-v7.3','GRID0');
save([fpath, '\H.mat'],'-v7.3','H');
save([fpath, '\ROI.mat'],'-v7.3','ROI');

