function fimage = redhotoverlaynew(axh, US,USclims,PA,PAclims, ...
                                bgcolor,linelength)
%load('redhot.mat')
%fimage = figure('color',bgcolor);
%axh = axes('color','k','XTicklabel','','YTickLabel','','XColor',bgcolor,'YColor',bgcolor,'YDir','reverse');
%axh = axes('color','k','XTicklabel','','YTickLabel','','XColor','w','YColor','w','YDir','reverse');
set(axh,'ALim',USclims);
set(axh,'CLim',USclims);
set(axh,'color','k');
set(axh,'CLim',USclims);

PA = (clip(PA,PAclims)-PAclims(1))/abs(diff(PAclims))*abs(diff(USclims))+USclims(1);
imagecolormask = ones(numel(US),3);
Inan = isnan(US) & isnan(PA); su = size(US);
imagecolormask(Inan,:) = repmat(bgcolor(:),1,size(imagecolormask(Inan,:),1))';
imagecolormask = reshape(imagecolormask,su(1),su(2),3);
US(Inan) = USclims(2);
image(axh, 'CData',imagecolormask,'AlphaData',US,'AlphaDataMapping','scaled')
axis image;
image(axh, 'CData',PA,'CDataMapping','scaled','AlphaData',PA,'AlphaDataMapping','scaled')
colormap("hot")
%set(fimage,'InvertHardCopy','off') % sets background color
ncols = su(1); nrows = su(2);
linelength = nrows/2/linelength;
line([.95*nrows-linelength .95*nrows],[.95*ncols .95*ncols],'color',ones(1,3)*(mean(bgcolor(:))<0.5),'linewidth',4);

% rnddata,linelength,clims,cmap,bgcolor,filename,filetype)

% Adds background colour and saves as an image file
%   linelength = length of one A-line in mm
%   clims = limits of color scaling
%   cmap = colormap to use
%   bgcolor = RGB vector
%   filename = name of image file to be saved
%   filetype = format (see help saveas)

% nrows = size(rnddata,1); % no. of vertical pix in polar image
% ncols = size(rnddata, 2); % no. of horizontal pix in polar image
% rndimg = mat2rgb(rnddata,cmap,clims,bgcolor,1); Converts matrix X to rgb,
% %using colormap cm. Lim is min and max value.
% fimage = figure('color',bgcolor);
% image(rndimg), axis image, axis off
% linelength = nrows/2/linelength;
% line([.95*nrows-linelength .95*nrows],[.95*ncols .95*ncols],'color',ones(1,3)*(mean(bgcolor(:))<0.5),'linewidth',4)
% set(fimage,'Color',bgcolor,'InvertHardCopy','off') % sets background color
% saveas(fimage,filename,filetype)