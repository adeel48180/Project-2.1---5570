function write_motFile(forData, copData, torData, forLabelsMOT, torLabelsMOT, ...
                            copLabelsMOT, times, motFile)
% Purpose:  Writes force and COP data to a *.mot file for input 
%           into OpenSim.
%
% Input:    forData is a structure with the following fields:
%               *.one = [nr x 3] matrix of plate one forces
%               *.two = [nr x 3] matrix of plate two forces
%           copData is a structure with the following fields:
%               *.one = [nr x 3] matrix of plate one COP coordinates
%               *.two = [nr x 3] matrix of plate tqo COP coordinates
%           torData is a structure with the following fields:
%               *.one = [nr x 3] matrix of plate one torques
%               *.two = [nr x 3] matrix of plate two torques
%           forLabelsMOT specify the OpenSim column labels for force data
%           torLabelsMOT specify the OpenSim column labels for torque data
%           copLabelsMOT specify the OpenSim column labels for COP data
%           info.for.time specifies the sample times
%
% Output:   The file 'motFile' is written to the current directory.
%
% ASA, updated July 2015


%% DEFINE PARAMETERS
nr = length(times);
nc = 1 + length(forLabelsMOT) + ...           % 1st column is 'time'
         length(torLabelsMOT) + ...
         length(copLabelsMOT);            


%% OPEN FILE FOR WRITING
fid = fopen(motFile, 'w');
if fid == -1
    error(['unable to open ', motfile])
end


%% WRITE FILE HEADERS
fprintf(fid,'name %s\n' ,motFile);
fprintf(fid,'datacolumns %d\n', nc);  
fprintf(fid,'datarows %d\n', nr); 
fprintf(fid,'range %f %f\n', times(1) , times(end)); 
fprintf(fid,'endheader\n');


%% CREATE DATA HEADERS
dataHeader = 'time\t';
for i = 1:3
    dataHeader = [dataHeader, forLabelsMOT{i} '\t'];   %#ok<*AGROW>
end
for i = 1:3
    dataHeader = [dataHeader, copLabelsMOT{i} '\t'];
end
for i = 1:3
    dataHeader = [dataHeader, torLabelsMOT{i} '\t'];
end
for i = 4:6
    dataHeader = [dataHeader, forLabelsMOT{i} '\t'];   %#ok<*AGROW>
end
for i = 4:6
    dataHeader = [dataHeader, copLabelsMOT{i} '\t'];
end
for i = 4:6
    dataHeader = [dataHeader, torLabelsMOT{i} '\t'];
end
dataHeader = [dataHeader '\n'];
fprintf(fid, dataHeader);


%% STORE DATA MATRIX
dataOut = times;
formatString = '%f\t';  

% Force data for plate one
dataOut = [dataOut, forData.one];
formatString = [formatString '%f\t%f\t%f\t']; 

% COP data for plate one
dataOut = [dataOut, copData.one];
formatString = [formatString '%f\t%f\t%f\t'];

% Torque data for plate one
dataOut = [dataOut, torData.one];
formatString = [formatString '%f\t%f\t%f\t']; 

% Force data for plate two
dataOut = [dataOut, forData.two];
formatString = [formatString '%f\t%f\t%f\t']; 

% COP data for plate two
dataOut = [dataOut, copData.two];
formatString = [formatString '%f\t%f\t%f\t'];   

% Torque data for plate two
dataOut = [dataOut, torData.two];
formatString = [formatString '%f\t%f\t%f\t']; 
formatString = [formatString '\n'];
   


%% WRITE DATA TO FILE
fprintf(fid, formatString, dataOut');
dispString = ['Wrote MOT file ... ', motFile];
disp(dispString) 

% Close the file.
fclose(fid);
return
