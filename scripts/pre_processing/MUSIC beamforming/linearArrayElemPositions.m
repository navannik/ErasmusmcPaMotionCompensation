function [x,y] = linearArrayElemPositions(pitch,numElems,tAngle)

% LINEARARRAYELEMPOSITIONS  Determine the x and y-positions of the elements
% on a transducer
% NB. The center of the transducer is always at x = 0, y = 0
%
%       [x,y] = linearArrayElemPositions(pitch,numElems,tAngle)
%  
% INPUTS:   pitch    = element pitch of transducer [m]
%           numElems = the number of transducer elements
%           tAngle   = the angle of rotation of the transducer, default 0
% OUTPUTS:  x        = x-coordinates of physical element positions
%           y        = y-coordinates of physical element positions
%
% VERSION 1.0: 30-08-2012 by Rik Hansen
% Medical Ultrasound Imaging Centre, RUNMC, Nijmegen, the Netherlands

if nargin<3
    tAngle = 0;
end

%Determine if numElems is even or odd.
if mod(numElems,2)
    zeroX = -(numElems-1)/2:(numElems-1)/2;
else
    zeroX = ((1:numElems)-(numElems+1)/2);
end
%Determine x-coordinates at 0 degree rotation angle
zeroX = zeroX*pitch;

%Calculate the x- and y-coordinates after rotation at angle tAngle
x = cosd(tAngle)*zeroX;
y = sind(tAngle)*zeroX;