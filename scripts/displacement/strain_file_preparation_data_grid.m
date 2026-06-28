% prepare imaging files
close all;
clear all;

name = 'tac';

load('test\imagedata\IMGDATA.mat');

% decimate IMGDATA
IMGDATA = IMGDATA(:,:,1:10:end);
nfr = size(IMGDATA,3);

% create a series of data-files
for i = 1:nfr
    USDATA{1} = IMGDATA(:,:,i);
    fname = sprintf('test\\dispfiles\\US_%s_%05i.mat',name,i);
    save(fname,'-v7.3','USDATA');
end

% create grid-file
load('test\imagedata\GRID0.mat');
[X, Z] = meshgrid(GRID0.xlin,GRID0.zlin);
USGRID{1}.x = X(:)*1e-3;
USGRID{1}.y = [];
USGRID{1}.z = Z(:)*1e-3;
USGRID{1}.size = size(IMGDATA(:,:,1)');

DISPGRID = cell(2,1);
DISPGRID{1,1}.indices = 1:numel(IMGDATA(:,:,1));
DISPGRID{2,1}.indices = 1:numel(IMGDATA(:,:,1));

fname = sprintf('test\\dispfiles\\GRID_%s.mat',name);
save(fname,'-v7.3','USGRID','DISPGRID');
