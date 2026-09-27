function [ metrixes ] = usbdata2tm( data, szPackage )
%UNTITLED3 Summary of this function goes here
%   Detailed explanation goes here

nFrames = floor(length(data)/szPackage);

metrixes = zeros(4,4,nFrames);

for i = 1:nFrames
    iStart = (i-1)*szPackage + 1;
    
    % XPos
    tx = amfiData2Dec(data(iStart+10:iStart+12)'); tx = tx*0.01;% mm
    ty = amfiData2Dec(data(iStart+13:iStart+15)'); ty = ty*0.01;% mm
    tz = amfiData2Dec(data(iStart+16:iStart+18)'); tz = tz*0.01;% mm
    qx = amfiData2Dec(data(iStart+19:iStart+21)'); qx = qx*1e-6;
    qy = amfiData2Dec(data(iStart+22:iStart+24)'); qy = qy*1e-6;
    qz = amfiData2Dec(data(iStart+25:iStart+27)'); qz = qz*1e-6;
    qw = amfiData2Dec(data(iStart+28:iStart+30)'); qw = qw*1e-6;
    q  = [qw, qx, qy, qz ];
    R = myQuat2rotm(q);
    T = getTranslationMetrix;
    metrixes(:,:,iFrame) = T*R;

end
end


function [ decNumber] = amfiData2Dec(value)
    lenData = length(value);
    if lenData~=3, decNumber = 0; return; end;
    % Format Number
    decNumber = double(value(3))*16.^4 + double(value(2))*16.^2 + double(value(1));
    
    numTh = pow2(23) - 1 ;
    numMax = pow2(24) - 1;
    
    if decNumber > numTh, decNumber = decNumber - numMax; end;
end

function [R] = myQuat2rotm(q)
    xx = q(2)*q(2);
    xy = q(2)*q(3);
    xz = q(2)*q(4);
    xw = q(2)*q(1);
    
    yy = q(3)*q(3);
    yz = q(3)*q(4);
    yw = q(3)*q(1);
    
    zz = q(4)*q(4);
    zw = q(4)*q(1);
    
    R = zeros(4,4);
    
    R(1,1) = 1 - 2*(yy + zz);
    R(1,2) =     2*(xy - zw);
    R(1,3) =     2*(xz + yw);
    R(1,4) =     0;
    
    R(2,1) =     2*(xy + zw);
    R(2,2) = 1 - 2*(xx + zz);
    R(2,3) =     2*(yz - xw);
    R(2,4) =     0;
    
    R(3,1) =     2*(xz - yw);
    R(3,2) =     2*(yz + xw);
    R(3,3) = 1 - 2*(xx + yy);
    R(3,4) =     0;
    
    R(4,1) =     0;
    R(4,2) =     0;
    R(4,3) =     0;
    R(4,4) =     1;
end

