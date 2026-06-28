
function wcFunCompensatePaForShifts(fpath, subpath)

load(fullfile(fpath, subpath, 'PADATA.mat'));
load(fullfile(fpath, subpath, 'PADATA.mat'));
load(fullfile(fpath, subpath, 'PAINFO.mat'));

shifts = PAINFO.shifts;
PADATAC = PADATA;
nfr = size(PADATA,3);

for i = 1:nfr
    shift = shifts(i);
    I = PADATA(:,:,i);
    Ishifted = [];
    if shift >= 0
        Ishifted = [I(shift+1:end, :); double(zeros(shift, size(I,2)))];
    end
    if shift < 0
        Ishifted = [double(zeros(-shift, size(I,2))); I(1:end+shift, :)];
    end
    PADATAC(:,:,i) = Ishifted;
end

PADATA = PADATAC;
save(fullfile(fpath, subpath, "PADATAC.mat"), '-v7.3', 'PADATA')

end



