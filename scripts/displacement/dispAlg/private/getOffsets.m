function [ax,lat,ele] = getOffsets(iter,angle,res,window)
% getOffsets               returns the offset from previous iteration
%
%   this routine returns the axial, lateral and elevational offset as these are
%   calculated in the previous iteration. 
%   If window is defined, a full matrix is returned, else only the points
%   of the indices are returned (faster)
%   Beacuse it's used to calculate offsets for sample-points the values are
%   rounded
%
%       syntax [ax,lat,ele] = getOffsets(ier,res,window)
%
%   with
%       iter         :   iteration number
%       res          :   results struct
%       window       :   if given, whole matrix is returned, else only points


% Modifications
%   15-jul-2015  JM    derived from getOffsetMatrix
%   12-aug-2015  JM    now 3D added
%   24-aug-2015  JM    extrapolation method = nearest ipv default 'linear'
%   07-okt-2015  JM    adapted (memory problems, row-vectors)
%   13-okt-2015  JM    now lines are handled (for 2D) and planes (for 3D)
%   15-jan-2016  JM    bug found if points are in elevational plane
%   15-jan-2016  JM    pnt->pnts in filling wholeMatrix3D
%   20-jan-2016  JM    some small typo's in OnlyIndices3D
%   12-jan-2017  JM    scatterinterpolant only calculated for changed iteration or angle (161215-01)

%% check number arguments

  narginchk(3,4);
  if nargin<3, window = []; end

  persistent f;
  persistent prevIteration;
  persistent prevAngle;
  
%% if iteration and angle changed, clear interpolant function

  if isempty(prevIteration), prevIteration = 0; end
  if isempty(prevAngle), prevAngle = 0; end

  if ((prevIteration ~= iter) || (prevAngle ~= angle))
    f.axial = [];
    f.lateral = [];
    f.elevational = []; 
  end

  prevIteration = iter;
  prevAngle = angle;
  
%% call 2D or 3D variant 

  switch length(res.roi{iter}.size)
    
    case 2
      if isempty(window)
        [ax,lat,ele,f] = onlyIndices2D(iter,res,f);
      else
        [ax,lat,ele,f] = wholeMatrix2D(iter,res,window,f);
      end
    
    case 3
      if isempty(window)
        [ax,lat,ele,f] = onlyIndices3D(iter,res,f);
      else
        [ax,lat,ele,f] = wholeMatrix3D(iter,res,window,f);
      end
      
    otherwise
      error('StrainMusic:wrongdim','not a 2D or 3D dataszet');
  end

%% and round because it are indices/samples
   
    ax = round(ax);
    lat = round(lat); 
    ele = round(ele);
   
end


%% onlyIndices2D
%
%   calculates the offset if only indices are required based on the
%   displacement in the previous iteration, lines are not supported

function [ax,lat,ele,f] = onlyIndices2D(iter,res,f)

  ele = [];
  
  if (iter == 1)

    % first iteration, returns zeros
    
    ax = zeros(size(res.dispindx{iter}));
    lat = zeros(size(res.dispindx{iter}));
  
  else
    
    % get the coordinatates of the previous iteration and check they are in
    % a plane
    
    [prevAxPnts,prevLatPnts] = ind2sub(res.roi{iter-1}.size,double(res.dispindx{iter-1}'));
    [newAxPnts,newLatPnts] = ind2sub(res.roi{iter}.size,double(res.dispindx{iter}));
    
    axEqual = isequal(min(prevAxPnts),max(prevAxPnts));
    latEqual = isequal(min(prevLatPnts),max(prevLatPnts));
    
    if (axEqual || latEqual)
      
      % points are on a line
      
      if axEqual
        ax = interp1(prevLatPnts,res.axf{iter-1},newLatPnts);
        lat = interp1(prevLatPnts,res.latf{iter-1},newLatPnts);
      end
      
      if latEqual
        ax = interp1(prevAxPnts,res.axf{iter-1},newAxPnts);
        lat = interp1(prevAxPnts,res.latf{iter-1},newAxPnts);
      end
       
    else
    
      % not on a line, simple 2D interpolation can be done
      
      if isempty(f.axial), f.axial = scatteredInterpolant(prevAxPnts,prevLatPnts,res.axf{iter-1}','linear','nearest'); end
      if isempty(f.lateral), f.lateral = scatteredInterpolant(prevAxPnts,prevLatPnts,res.latf{iter-1}','linear','nearest'); end
      
      ax = f.axial(newAxPnts,newLatPnts);
      lat = f.lateral(newAxPnts,newLatPnts);
       
    end  
  end
end


%% wholeMatrix2D
%
%   returns the new offsets for the next iteration, based on previous one,
%   but now not the indices are returned but a whole matrix

function [ax,lat,ele,f] = wholeMatrix2D(iter,res,window,f)
    
  ax = zeros(res.roi{iter}.size);
  lat = zeros(res.roi{iter}.size);
  ele = [];
    
  if (iter > 1)
    
    [prevAxPnts,prevLatPnts] = ind2sub(res.roi{iter-1}.size,double(res.dispindx{iter-1}'));
    [newAxPnts,newLatPnts] = ind2sub(res.roi{iter}.size,double(res.dispindx{iter}));
    
    minAxPnts = min(newAxPnts) - window(1);
    maxAxPnts = max(newAxPnts) + window(1);
    
    minLatPnts = min(newLatPnts) - window(1);
    maxLatPnts = max(newLatPnts) + window(1);
        
    if minAxPnts < 1, minAxPnts =  1; end;
    if maxAxPnts > res.roi{iter}.size(1), maxAxPnts = res.roi{iter}.size(1); end;

    if minLatPnts < 1, minAxPnts =  1; end;
    if maxLatPnts > res.roi{iter}.size(2), maxLatPnts = res.roi{iter}.size(2); end;
        
    [axPnts,latPnts] = ndgrid(minAxPnts:maxAxPnts,minLatPnts:maxLatPnts);
  
    axEqual = isequal(min(prevAxPnts),max(prevAxPnts));
    latEqual = isequal(min(prevLatPnts),max(prevLatPnts));
    
    if (axEqual || latEqual)
    
      % points are on a line
      
      if axEqual
        ax(minAxPnts:maxAxPnts,minLatPnts:maxLatPnts) = interp1(prevLatPnts,res.axf{iter-1},latPnts);
        lat(minAxPnts:maxAxPnts,minLatPnts:maxLatPnts) = interp1(prevLatPnts,res.latf{iter-1},latPnts);
      end
      
      if latEqual
        ax(minAxPnts:maxAxPnts,minLatPnts:maxLatPnts) = interp1(prevAxPnts,res.axf{iter-1},axPnts);
        lat(minAxPnts:maxAxPnts,minLatPnts:maxLatPnts) = interp1(prevAxPnts,res.latf{iter-1},axPnts);
      end
    
    else
      
      % just normmal 2D mode 
      
      if isempty(f.axial), f.axial = scatteredInterpolant(prevAxPnts,prevLatPnts,res.axf{iter-1}','linear','nearest'); end;
      % fixed Anton Nikolaev from isemtpy, 1st of may 2024
    	if isempty(f.lateral), f.lateral = scatteredInterpolant(prevAxPnts,prevLatPnts,res.latf{iter-1}','linear','nearest'); end;
      
      ax(minAxPnts:maxAxPnts,minLatPnts:maxLatPnts) = f.axial(axPnts,latPnts);
      lat(minAxPnts:maxAxPnts,minLatPnts:maxLatPnts) = f.lateral(axPnts,latPnts);
        
    end
    
  end
end


%% onlyIndices3D
%
%   calculates the offset if only indices are required based on the
%   displaement in the previous iteration. 2@ planes are supported

function [ax,lat,ele,f] = onlyIndices3D(iter,res,f)

  if (iter == 1)

    % first iteration, returns zeros
    
    ax = zeros(size(res.dispindx{iter}));
    lat = zeros(size(res.dispindx{iter}));
    ele = zeros(size(res.dispindx{iter}));
  
  else
    
    % get the coordinatates of the previous iteration and check they are in
    % a plane
    
    [prevAxPnts,prevLatPnts,prevElePnts] = ind2sub(res.roi{iter-1}.size,double(res.dispindx{iter-1}'));
    [newAxPnts,newLatPnts,newElePnts] = ind2sub(res.roi{iter}.size,double(res.dispindx{iter}));
    
    axEqual = isequal(min(prevAxPnts),max(prevAxPnts));
    latEqual = isequal(min(prevLatPnts),max(prevLatPnts));
    eleEqual = isequal(min(prevElePnts),max(prevElePnts));
    
    if (axEqual || latEqual || eleEqual)
      
      % points are in a plane
      
      if axEqual
       
        if isempty(f.axial), f.axial = scatteredInterpolant(prevLatPnts,prevElePnts,res.axf{iter-1}','linear','nearest'); end;
        if isempty(f.lateral), f.lateral = scatteredInterpolant(prevLatPnts,prevElePnts,res.latf{iter-1}','linear','nearest'); end;
        if isempty(f.elevational), f.elevational = scatteredInterpolant(prefLatPnts,prevElePnts,res.elef{iter-1}','linear','nearest'); end;
        
        ax = f.axial(newLatPoints,newElePnts);
        lat = f.lateral(newLatPoints,newElePnts);
        ele = f.elevational(newLatPnts,newElePnts);
        
      end
      
      if latEqual
        
        if isempty(f.axial), f.axial = scatteredInterpolant(prevAxPnts,prevElePnts,res.axf{iter-1}','linear','nearest'); end;
        if isempty(f.lateral), f.lateral = scatteredInterpolant(prevAxPnts,prevElePnts,res.latf{iter-1}','linear','nearest'); end;
        if isempty(f.elevational), f.elevational = scatteredInterpolant(prevAxPnts,prevElePnts,res.elef{iter-1}','linear','nearest'); end;
        
        ax = f.axial(newAxPnts,newElePnts);
        lat = f.lateral(newAxPnts,newElePnts);
        ele = f.elevational(newAxPnts,newElePnts);
        
      end
      
      if eleEqual
        
        if isempty(f.axial), f.axial = scatteredInterpolant(prevAxPnts,prevLatPnts,res.axf{iter-1}','linear','nearest'); end;
        if isempty(f.lateral), f.lateral = scatteredInterpolant(prevAxPnts,prevLatPnts,res.latf{iter-1}','linear','nearest'); end;
        if isempty(f.elevational), f.elevational = scatteredInterpolant(prevAxPnts,prevLatPnts,res.elef{iter-1}','linear','nearest'); end;
        
        ax = f.axial(newAxPnts,newLatPnts);
        lat = f.lateral(newAxPnts,newLatPnts);
        ele = f.elevational(newAxPnts,newLatPnts);
        
      end
      
    else
    
      % not in a plane,simple 3D interpolation can be done
      
      if isempty(f.axial), f.axial = scatteredInterpolant(prevAxPnts,prevLatPnts,prevElePnts,res.axf{iter-1}','linear','nearest'); end;
      if isempty(f.lateral), f.lateral = scatteredInterpolant(prevAxPnts,prevLatPnts,prevElePnts,res.latf{iter-1}','linear','nearest'); end;
      if isempty(f.elevational), f.elevational = scatteredInterpolant(prevAxPnts,prevLatPnts,prevElePnts,res.elef{iter-1}','linear','nearest'); end;
      
      ax = f.axial(newAxPnts,newLatPnts,newElePnts);
      lat = f.lateral(newAxPnts,newLatPnts,newElePnts);
      ele = f.elevational(newAxPnts,newLatPnts,newElePnts);
      
    end  
  end
end


%% wholeMatrix3D
%
%   returns the new offseta for the next iteration, based on previous one,
%   but now not the indices are returned but a whole matrix

function [ax,lat,ele,f] = wholeMatrix3D(iter,res,window,f)
    
  ax = zeros(res.roi{iter}.size);
  lat = zeros(res.roi{iter}.size);
  ele = zeros(res.roi{iter}.size);
    
  if (iter > 1)
    
    [prevAxPnts,prevLatPnts,prevElePnts] = ind2sub(res.roi{iter-1}.size,double(res.dispindx{iter-1}'));
    [newAxPnts,newLatPnts,newElePnts] = ind2sub(res.roi{iter}.size,double(res.dispindx{iter}));
    
    minAxPnts = min(newAxPnts) - window(1);
    maxAxPnts = max(newAxPnts) + window(1);
    
    minLatPnts = min(newLatPnts) - window(1);
    maxLatPnts = max(newLatPnts) + window(1);
    
    minElePnts = min(newElePnts) - window(1);
    maxElePnts = max(newElePnts) + window(1);
    
    if minAxPnts < 1, minAxPnts =  1; end;
    if maxAxPnts > res.roi{iter}.size(1), maxAxPnts = res.roi{iter}.size(1); end;

    if minLatPnts < 1, minAxPnts =  1; end;
    if maxLatPnts > res.roi{iter}.size(2), maxLatPnts = res.roi{iter}.size(2); end;
    
    if minElePnts < 1, minElePnts =  1; end;
    if maxElePnts > res.roi{iter}.size(3), maxElePnts = res.roi{iter}.size(3); end;
    
    [axPnts,latPnts,elePnts] = ndgrid(minAxPnts:maxAxPnts,minLatPnts:maxLatPnts,minElePnts,maxElePnts);
  
    axEqual = isequal(min(prevAxPnts),max(prevAxPnts));
    latEqual = isequal(min(prevLatPnts),max(prevLatPnts));
    eleEqual = isequal(min(prevElePnts),max(prevElePnts));
    
    if (axEqual || latEqual || eleEqual)
    
      % points are in a plane
      
      if axEqual
        
        if isempty(f.axial), f.axial = scatteredInterpolant(prevLatPnts,prevElePnts,res.axf{iter-1}','linear','nearest'); end;
        if isempty(f.lateral), f.lateral = scatteredInterpolant(prevLatPnts,prevElePnts,res.latf{iter-1}','linear','nearest'); end;
        if isempty(f.elevational), f.elevational = scatteredInterpolant(prevLatPnts,prevElePnts,res.elef{iter-1}','linear','nearest'); end;

        ax(minAxPnts:maxAxPnts,minLatPnts:maxLatPnts,minElePnts:maxElePnts) = f.axial(latPnts,elePnts);
        lat(minAxPnts:maxAxPnts,minLatPnts:maxLatPnts,minElePnts:maxElePnts) = f.lateral(latPnts,elePnts);
        ele(minAxPnts:maxAxPnts,minLatPnts:maxLatPnts,minElePnts:maxElePnts) = f.elevational(latPnts,elePnts);
      
      end
      
      if latEqual
        
        if isempty(f.axial), f.axial = scatteredInterpolant(prevAxPnts,prevElePnts,res.axf{iter-1}','linear','nearest'); end;
        if isempty(f.lateral), f.lateral = scatteredInterpolany(prevAxPnts,prevElePnts,res.latf{iter-1}','linear','nearest'); end;
        if isempty(f.elevational), f.elevational = scatteredInterpolant(prevAxPnts,prevElePnts,res.elef{iter-1}','linear','nearest'); end;

        ax(minAxPnts:maxAxPnts,minLatPnts:maxLatPnts,minElePnts:maxElePnts) = f.axial(axPnts,elePnts);
        lat(minAxPnts:maxAxPnts,minLatPnts:maxLatPnts,minElePnts:maxElePnts) = f.lateral(axPnts,elePnts);
        ele(minAxPnts:maxAxPnts,minLatPnts:maxLatPnts,minElePnts:maxElePnts) = f.elevational(axPnts,elePnts);

      end
      
      if eleEqual
        
        if isempty(f.axial), f.axial = scatteredInterpolant(prevAxPnts,prevLatPnts,res.axf{iter-1}','linear','nearest'); end;
        if isempty(f.lateral), f.lateralf = scatteredInterpolant(prevAxPnts,prevLatPnts,res.latf{iter-1}','linear','nearest'); end;
        if isempty(f.elevational), f.elevational = scatteredInterpolant(prevAxPnts,prevLatPnts,res.elef{iter-1}','linear','nearest'); end;
        
        ax(minAxPnts:maxAxPnts,minLatPnts:maxLatPnts,minElePnts:maxElePnts) = f.axial(axPnts,latPnts);
        lat(minAxPnts:maxAxPnts,minLatPnts:maxLatPnts,minElePnts:maxElePnts) = f.lateral(axPnts,latPnts);
        ele(minAxPnts:maxAxPnts,minLatPnts:maxLatPnts,minElePnts:maxElePnts) = f.elevational(axPnts,latPnts);
        
      end
      
    else
      
      % just normmal 3D mode 
      
      if isempty(f.axial), f.axial = scatteredInterpolant(prevAxPnts,prevLatPnts,prevElePnts,res.axf{iter-1}','linear','nearest'); end;
    	if isempty(f.lateral), f.lateral = scatteredInterpolant(prevAxPnts,prevLatPnts,prevElePnts,res.latf{iter-1}','linear','nearest'); end;
      if isempty(f.elevational), f.elevational = scatteredInterpolant(prevAxPnts,prevLatPnts,prevElePnts,res.elef{iter-1}','linear','nearest'); end;
      
      ax(minAxPnts:maxAxPnts,minLatPnts:maxLatPnts,minElePnts:maxElePnts) = f.axial(axPnts,latPnts,elePnts);
      lat(minAxPnts:maxAxPnts,minLatPnts:maxLatPnts,minElePnts:maxElePnts) = f.lateral(axPnts,latPnts,elePnts);
      ele(minAxPnts:maxAxPnts,minLatPnts:maxLatPnts,minElePnts:maxElePnts) = f.elevational(axPnts,latPnts,elePnts);
        
    end
    
  end
end


