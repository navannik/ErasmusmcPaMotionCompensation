
function wcFunCleanPADATAandPAINFO(fpath, subpath)

load(fullfile(fpath,subpath, "PAINFO.mat"));
load(fullfile(fpath,subpath, "PADATAC.mat"));

mask = PAINFO.wvl ~= -1 & PAINFO.invalid == 0;
PADATA          = (PADATA(:,:, mask));
PAINFO.index     = PAINFO.index(mask);
PAINFO.invalid  = PAINFO.invalid(mask);
PAINFO.wvl      = PAINFO.wvl(mask);
PAINFO.shifts   = PAINFO.shifts(mask);
PAINFO.t        = PAINFO.t(mask);

save( fullfile(fpath,subpath,'PAINFO_clean.mat'),'-v7.3', 'PAINFO');
save( fullfile(fpath,subpath,'PADATAC_clean.mat'),'-v7.3', 'PADATA'); 

end