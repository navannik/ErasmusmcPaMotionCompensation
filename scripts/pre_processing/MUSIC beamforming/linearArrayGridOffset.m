function [x,y] = linearArrayGridOffset(pitch,nLines,fs,c,rAngle,numSamps)

% LINEARARRAYGRIDOFFSET Determine the x and y-positions of a rectangular 
% linear array grid at an angle, rotated around the coordinate corresponding 
% to the first sample on the outmost line of a conventionally beamformed 
% grid
%
% NB. The center of the cooordinates corresponds to the transducer center
%
%       [x,y] = linearArrayGridOffset(pitch,nLines,fs,c,rAngle,numSamps)
%  
% INPUTS:   pitch    = element pitch of transducer [m]
%           nLines   = the number of points in x-direction
%           fs       = the sampling frequency [Hz]
%           c        = the speed of sound [m/s]
%           rAngle   = the angle at which the grid is to be constructed
%           numSamps = the number of points in y-direction
% OUTPUTS:  x        = x-coordinates of grid point
%           y        = y-coordinates of grid point
%
% VERSION 1.0: 30-08-2012 by Rik Hansen
% Medical Ultrasound Imaging Centre, RUNMC, Nijmegen, the Netherlands

dy = c/2/fs;

%determine if nLines is even or odd
if mod(nLines,2)
    zeroX = -(nLines-1)/2:(nLines-1)/2;
else
    zeroX = ((1:nLines)-(nLines+1)/2);
end
offset = max(zeroX)*pitch*sind(abs(rAngle)); 

%Determine x-coor at one zero degree row/depth
zeroX = zeroX*pitch*cosd(rAngle); %cosd, because element data forms a skewed grid in reality, see also Hansen et al. 2009, IEEE TMI


%Determine y-coor along one 0 degree image line
zeroY = 0:-dy:-(numSamps-1)*dy;
zeroY = zeroY+offset;

%Determine grid at 0 degrees
zeroXGrid = repmat(zeroX,[numSamps 1]);
zeroYGrid = repmat(zeroY',[1 nLines]);

%Rotate Grid
x = cosd(rAngle)*zeroXGrid - sind(rAngle)*zeroYGrid;
y = sind(rAngle)*zeroXGrid + cosd(rAngle)*zeroYGrid;