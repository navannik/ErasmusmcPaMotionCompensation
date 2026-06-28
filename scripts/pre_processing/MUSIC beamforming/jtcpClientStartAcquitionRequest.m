addpath(genpath('G:\murab_ugb\libs'));

% Simple tcp server example
port = 55556;
localhost = '127.0.0.1';

% protocol messages
mssgPrepare     = 1;
mssgReady       = 2;
mssgStart       = 3;

% create a listning object with no time out
try
    tcpObj = [];
    tcpObj = jtcp('request', localhost, port, 'timeout', 1000,...
        'serialize', false);
    disp('Connection has been established');
    
    mssg = jtcp('read', tcpObj);
    if mssg ~= mssgPrepare, throw('uexpected problem with the connection'); end;
    disp('Prepare');
    
    jtcp('write', tcpObj, int8(mssgReady));

    mssg = jtcp('read', tcpObj);
    if mssg ~= mssgStart, throw('uexpected problem with the connection'); end;
    disp('Start');
    
    format short
    clock
    
    jtcp('close', tcpObj);
    tcpObj = [];
catch
    disp('Unexpected problems with connection');
    if ~isempty(tcpObj), jtcp('close', tcpObj); end;
    return;
end