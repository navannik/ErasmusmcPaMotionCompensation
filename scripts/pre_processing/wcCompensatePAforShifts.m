
global path;
global sub_path;



load(fullfile(path, sub_path, 'PADATA.mat'));
load(fullfile(path, sub_path, 'PADATA.mat'));
load(fullfile(path, sub_path, 'PAINFO.mat'));

shifts = PAINFO.shifts;
PADATAC = PADATA;
nfr = size(PADATA,3);

for i = 1:nfr
    shift = shifts(i);
    I = PADATA(:,:,i);
    Ishiftd = [];
    if shift >= 0
        Ishifted = [I(shift+1:end, :); double(zeros(shift, size(I,2)))];
    end
    if shift < 0
        Ishifted = [double(zeros(-shift, size(I,2))); I(1:end+shift, :)];
    end
    PADATAC(:,:,i) = Ishifted;
end

% xlin = unique(GRID0{2}.x);
% zlin = unique(GRID0{2}.z);
% dx = xlin(2) - xlin(1);
% dz = zlin(2) - zlin(2);
PADATA = PADATAC;
save(fullfile(path, sub_path, "PADATAC.mat"), '-v7.3', 'PADATA')
%Slicer(PADATAC, 'spacing', [dx, dz ,1] )



