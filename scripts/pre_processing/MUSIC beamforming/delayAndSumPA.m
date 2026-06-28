function [rfData,outOfRange] = delayAndSum(elemData,tAngle,pitch,fs,c,x,y,rAngle,fNumber,apodFunction,apodPercent,delayCorrection,firstRecvElement,lastRecvElement, symAperture)
% DELAYANDSUM  Perform delay-and-sum reconstruction to generate beam-formed 
% RF data out of single-element RF data.
%
%       [rfData,outOfRange] = delayAndSum(elemData,tAngle,pitch,fs,c,x,y,rAngle,fNumber,apodFunction,apodPercent,delayCorrection,firstRecvElement,lastRecvElement, symAperture)
%  
% INPUTS:   elemData = matrix containing the received RF-signal for each
%                      transducer element, 1st dimension sample points, 
%                      2nd dimension elements
%           tAngle   = beam steering angle used in transmit during actual
%                      acquisition [deg]
%           pitch    = element pitch of transducer [m]
%           fs       = sampling frequency of elemData [Hz]
%           c        = speed of sound [m/s]
%           x        = x-coordinates of points to perform the beamforming
%                      for
%           y        = y-coordinates of points to perform the beamforming
%                      for
%           rAngle   = desired beam steering angle in receive [deg]
%           fNumber      = fNumber used for dynamic apodization in receive
%           apodFunction = apodization function to use, 1 = rectwin, 
%                          2 = hanning, 3 = hamming
%           apodPercent =  percentage of full apodFunction window shape 
%                       to use for apodization
%           delayCorrection = additional offset in transmit for each
%                       individual element that needs to be corrected for.
%           firstRecvElement = the number of the first active element in 
%                       receive counted with respect to the leftside of the transducer, 
%                       acts as the left border of the active transducer. This to avoid
%                       assymmetric contribution of elements
%           lastRecvElement = the number of the lasst active element in 
%                       receive counted with respect to the leftside of the transducer, 
%                       acts as the right border of the active transducer. This to avoid
%                       assymmetric contribution of elements
%           symAperture = 1 --> aperture will be made symmetric if border of transducer is crossed 
%                       when selecting contributing elements for beamforming a point (x,y)
%                       = 0 --> aperture will be asymmetric when border of
%                       transducer is crossed (default)
%
% OUTPUTS:  rfData     = beam-formed rfData at desired points
%           outOfRange = vector containing zeroes and ones. If one
%           the image point could not be properly reconstructed, because
%           RF data for a certain element was asked at a timepoint outside
%           the acquisition time.
%   See also DELAYANDSUMEXAMPLE
%
% VERSION 1.0: 12-06-2012 by Rik Hansen based on DELAYANDSUMEXAMPLE
% Medical Ultrasound Imaging Centre, RUNMC, Nijmegen, the Netherlands
% VERSION 2.0: 06-01-2014 by Rik Hansen (& Anne Saris)
%   Changed: (new)ApertureHalfWidth recalculated after border-problems in
%   aperture are corrected for, only for the imagepoints which needed this
%   correction.
% VERSION 3.0: 07-02-2014 by Rik Hansen
%   Changed title back to delayAndSum.m and updated help of the function 
%   Fixed bug on line 163
%   calcApodAtPoints has also been corrected
% VERSION 3.1: 29-07-2014 by Rik Hansen and Anne Saris. Symmetry option
% added. Default value is asymmetric

if length(x)~=length(y)
    error('Unequal length of x and y vector. An x and y value should be defined for each image point. Process terminated!')
end

% INITIALIZATION
if nargin<2
    tAngle = 0;                    
end
if nargin<3
    pitch             = 135e-6;    %default value Philips L11-3 transducer
end
if nargin<4
    fs                = 39e6;      %default value Philips L11-3 transducer
end
if nargin<5      
    c                 = 1540;      %default value in medical ultrasound
end
if nargin<8
    rAngle            = 0;         %default
end
if nargin<9
    fNumber           = 0.875;     %default value Philips L11-3 transducer
end
if nargin<10
    apodFunction      = 3;         %Hamming is default Philips L11-3 probe
end
if nargin<11
    apodPercent    = 70;        %default value Philips L11-3 transducer
end


TDCANGLE              = 0;         %Angle of rotation of the transducer. Should normally be kept at 0,
                                   %makes sure the x,y-coordinate axis is centered at the transducer center with the transducer elements all laying on y = 0
                                   %center of transducer is origin of coordinate system -->(0,0), x is positive to the right, y is positive upwards
NSAMPS              = 10000;       %max number of samples in reconstruction block (data is reconstructed in blocks to prevent memory overload)
PATHTOSAMPLESFACTOR = fs/c;

[nRows,nElements] = size(elemData);

if nargin<12||isempty(delayCorrection)
    delayCorrection = zeros(1,nElements);
end
if nargin<13||isempty(firstRecvElement)
    firstRecvElement = 1;
end
if nargin<14||isempty(lastRecvElement)
    lastRecvElement = nElements;
end
if nargin<15||isempty(symAperture)
    symAperture = 0;
end

[xElem,yElem]     = linearArrayElemPositions(pitch,nElements,TDCANGLE); % physical element positions

totalSamps = length(x);            %total number of samples to perform RF reconstruction for


% Initialization outputs
rfData     = zeros(totalSamps,1);      %output matrix, containing beamformed RF-data at imagepoints
outOfRange = zeros(totalSamps,1);      %output matrix, telling which values were fully reconstructed

% BEAM-FORMING

for startSamp = 1:NSAMPS:totalSamps;    % piecewise calculation of recontructed data at imagepoints to avoid memory overload
    endSamp = startSamp+NSAMPS-1;
    if endSamp>totalSamps 
        endSamp = totalSamps;
    end
    sampsInBlock = endSamp-startSamp+1; %actual number of samples in reconstruction block (data is reconstructed in blocks to prevent memory overload)
    
    % Apodization center for all points on grid
    apodizationCenter     = x(startSamp:endSamp)+tand(rAngle)*y(startSamp:endSamp); % x-coordinate of intersection of line from imagepoint to transducer plane at receive-angle
    
    %%% Aperture width [m]
    imageDepth            = sqrt((x(startSamp:endSamp)-apodizationCenter).^2+(y(startSamp:endSamp)-0).^2); % shortest distance from imagepoint to apodizationCenter
    apertureWidth         = imageDepth./fNumber;      % width of aperture for each image point in [m]
    apertureWidth(apertureWidth/pitch < 1) = pitch; % minimal aperture always equal to pitch == two elements
    apertureHalfWidth     = apertureWidth./2;
    %%%
    
    apodizationStart      = apodizationCenter-apertureHalfWidth;
    apodizationEnd        = apodizationCenter+apertureHalfWidth;
    apodizationCenterInElements =       (apodizationCenter-xElem(1))/pitch +1; % element counting starts at leftmost element 
    apodizationStartElem  = round((apodizationStart -xElem(1))/pitch)+1; 
    apodizationEndElem    = round((apodizationEnd   -xElem(1))/pitch)+1;
    %apodizationEndElem and apodizationStartElem can be assymetric with
    %respect to the image points, due to rounding. This is a matter of
    %definition. In order to have both symmetric uncomment the code
    %below.
    %%% AS & RH, jan 2014: not desired, the contribution of element should be assymetric if
    % imagepoint in located in an arbitrairy position in between two
    % elements. If imagepoint is located exactly under an element or exactly
    % in between two elements, to contribution of elements should be
    % symmetric.
    %%%
    %apodizationStartElem = floor(round(apodizationCenterInElements)-apertureHalfWidth/pitch);
    %apodizationEndElem   = ceil(round(apodizationCenterInElements)+apertureHalfWidth/pitch);

    %detect and correct apodization problems at borders of active part of
    %the transducer
    exceedLeftBorder = apodizationStartElem < firstRecvElement; % left border
    apodizationStartElem(exceedLeftBorder)  = firstRecvElement; 
    if symAperture == 1
        apodizationEndElem(exceedLeftBorder)    = round(2*apodizationCenterInElements(exceedLeftBorder))-firstRecvElement; % recreate symmetry in aperture
    end
    exceedRightBorder                          = apodizationEndElem>lastRecvElement; %right border
    apodizationEndElem(exceedRightBorder)      = lastRecvElement;
    if symAperture == 1
        apodizationStartElem(exceedRightBorder)    = round(2*apodizationCenterInElements(exceedRightBorder))-lastRecvElement;
    end 
    % ApertureHalfWidth has to be recalculated, only for the imagepoints
    % where apod-problems at borders of active transducer were corrected
    % for. Start&End elements were reassigned, so the width of aperture has
    % changed. Here the exact width (difference from start to end element, times the pitch) is
    % calculated (always an integer amount times the pitch). For all the other imagepoints, which did not need a
    % correction at the border of their aperture, we keep on using the unrounded ApertureHalfWidth (can thus be a non-integer amount times the pitch) 
    newApertureHalfWidth = apertureHalfWidth;
    overwrite = (exceedLeftBorder|exceedRightBorder); %only for the imagepoint where correction at borders was necessary, bug fixed (exceedLeftBorder|exceedLeftBorder) changed to (exceedLeftBorder|exceedRightBorder)
    newApertureHalfWidth(overwrite) = max(apodizationCenterInElements(overwrite)-apodizationStartElem(overwrite),apodizationEndElem(overwrite)-apodizationCenterInElements(overwrite))*pitch; %half width after rounding

    for elem = firstRecvElement:lastRecvElement
        %Travel distance towards a certain point from transmit for plane 
        %wave = shortest distance at tAngle from transducer footplate to 
        %point, because plane wave is transmitted simultaneously for
        %all points, --> distance = |tan(theta)*x_point-y_point|*cos(theta)
        %= sin(theta)*x_point-cos(theta)*y_point
        
        %Tilted plane wave is centered at center of transducer, i.e.
        %it crosses (0,0)!
        tPathLength               = sind(tAngle)*x(startSamp:endSamp)-cosd(tAngle)*y(startSamp:endSamp);
        
        %Travel length in receive is distance from point to each element
        rPathLength               = sqrt((x(startSamp:endSamp)-xElem(elem)).^2+(y(startSamp:endSamp)-yElem(elem)).^2);
        
        %Total travel length of pulse to point = travel in reveive + travel
        %in transmit
%         pathLength           = rPathLength+tPathLength; % total pathlength [m]
        pathLength = rPathLength;
   
        %Sample number to contribute to RF value for point =
        %traveltime*fs+1
        pathLengthSamples             = (pathLength-delayCorrection(elem)*c)*PATHTOSAMPLESFACTOR+1; % total pathlength [samples]
        
        outOfRange(startSamp:endSamp) = outOfRange(startSamp:endSamp)|(pathLengthSamples>nRows)|(pathLengthSamples<1);
        
        %Determine the values of the element data at the calculated 
        %subsample points by spline interpolation. 
        %Input is elemData, the data is interpolated on the new subsample 
        %positions defined by totalSamples. 
        %ba_interp2 is a fast 2D interpolation function that assumes the  
        %original elemData is at y-positions 1:nSamples, and x-positions 1. 
        %Because we want to perform 1D interpolation, x is set at 1 for all 
        %elements. We use this 2D function because it is fast.
        elemContribution  = ba_interp2(elemData(:,elem),ones(sampsInBlock,1),pathLengthSamples,'cubic');
        
        %Determine the degree the element contributes to the point, given
        %the apodization function parameters

        apodValues = calcApodAtPoints(repmat(xElem(elem),[sampsInBlock,1]),apertureWidth,apodizationStart,apodFunction,apodPercent,newApertureHalfWidth);
                
        %Weighted sum of the contribution of each individual element to the rfData.
        rfData(startSamp:endSamp) = rfData(startSamp:endSamp)+elemContribution.*apodValues;

    end
    
end

% extra check
if sum(outOfRange)>0
    warning('some points were not constructed properly') %#ok<WNTAG>
end