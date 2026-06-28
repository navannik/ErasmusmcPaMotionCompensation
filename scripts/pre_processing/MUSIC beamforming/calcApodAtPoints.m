function apodValues = calcApodAtPoints(xCoor,apodizationSize,apodizationStartCoor,apodFunction,apodPercentage,apodRange)
%CALCAPODATPOINTS  Determine the apodizationValue at (a) certain
%coordinate(s) given information about the size and shape of the 
%apodization function
%
%        apodValues = calcApodAtPoints(xCoor,apodizationSize,apodizationStartCoor,apodFunction,apodPercentage,apodRange)
%
%Inputs: -xCoor = x-coordinate of the point(s) to calculate the apod value for
%        -apodizationSize = size of the apodization function
%        -apodizationStartCoor = coor of left-most point of the apodization
%        function
%        -apodFunction = shape of the apodization function, 1 = rectwin, 2
%        = hanning, 3 = hamming (default), other = hanning^2
%        -apodPercentage = percentual part of original full-shaped hamming
%        or hanning window function to be used for the apodization
%        -apodRange = additional limit which causes all values at a
%        certain distance from the apodization function center to be
%        overwritten by zeroes
%Output: -apodValues = values of the apodizationFunction at the coordinates
%        defined by xcoor
%
% VERSION 1.0: RH, 27-08-2012
% VERSION 2.0: RH (& AS), 06-01-2014

if nargin<3
    apodizationStartCoor = 0;
end
if nargin<4
    apodFunction = 1; %rectwin
end
if nargin<5
    apodPercentage = 100;
end
if nargin<6
    apodRange = apodizationSize/2; 
end

apodPercentage = apodPercentage/100;
apodWinLength  = apodizationSize/apodPercentage;
x = xCoor-apodizationStartCoor+1/2*(apodWinLength-apodizationSize); %distance with respect to left side of full apodizationwindow

switch apodFunction
    case 1 %RectWin
        apodValues = ones(size(x));
    case 2 %Hanning (comparable to Matlab function hann.m)
        apodValues = 0.5 - 0.5*cos(2*pi*(x)./(apodWinLength));
    case 3 %Hamming (comparable to Matlab function hamming.m)
        apodValues = 0.54-0.46*cos(2*pi*(x)./(apodWinLength));
    otherwise
        apodValues = (0.5 * (1 - cos(2*pi*(x)./apodWinLength))).^2;
end

xCenter = 1/2*apodWinLength-x; %distance to center of apodization function, Center x around apodfunction center
apodValues(abs(xCenter)-apodRange>2*eps)=0; %Set apodvalues for points at a distance from the center of the apodization function that is larger than the value specified by apodRange to zero.
% diff > 2* eps (ipv of >0) used as offset, because of machine precision of doubles in Matlab