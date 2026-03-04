function trcStruct = filter_and_transform_TRC_file(inptPath,inpt_fn,outptPath)

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% filter_and_transform_TRC_files(inputPath,inpt_fn,outptPath)
% The purpose of this function is to filter TRC data (at 15Hz lowpass) and
% transform the TRC data to the OpenSim frame.
%
% Inputs:
% inputPath - path in which the raw static .trc is found.
% input_fn - complete filename of the .trc file, including the file
%    extension.
% outptPath - path in which to save the filtered and transformed .trc.
% 
% Output:
% trcStruct - a struct with information about the filtered and transformed
%   static pose or gait .trc file. grfStruct contains the following fields:
%   .fname - the filename of the filtered/transformed file.
%   .timeRange - beginning and end times for the trial.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%


%% Select the file
disp('Step 1/4: Loading File')
if exist('fid')
    fclose(fid);
    clear fid;
end

% Get Column Names
full_inpt_fn = [inptPath inpt_fn];
fid = fopen(full_inpt_fn);
for i = 1:3
    firstlines{i}= fgetl(fid);
end
firstlines{1} = 'PathFileType	4	(X/Y/Z)';
dataInfo = textscan(firstlines{3},'%s','delimiter','\t');
numFrames = str2double(dataInfo{1}{3});
numCols = str2double(dataInfo{1}{4})*3+2;
sampFreq = str2double(dataInfo{1}{1});
fixedlab = {};
labelline = fgetl(fid);
splitlabs = strsplit(labelline,'\t');
for i = 1:length(splitlabs)
    cur_lab = strsplit(splitlabs{i},':');
    if i < 4
        fixedlab = [fixedlab cur_lab{end}];
    else
        fixedlab = [fixedlab '\t' cur_lab{end}];
    end
end
fixedline = strjoin(fixedlab,'\t');
XYZline = fgetl(fid);

% Slurp up all the data
slurp=fscanf(fid,'%c');
M=textscan(slurp,'%s','delimiter','\n');
data = zeros(numFrames,numCols);
for i=1:length(M{1})
    temp=textscan(M{1}{i},'%s','delimiter','\t');
    for j=1:length(temp{1})
        data(i,j)=str2double(temp{1}{j});
    end
end

fclose(fid);

%% Transform from MIT frame to OpenSIM frame
disp('Step 2/4: Transforming Data')

% The frame in which the data are output from Vicon has z as direction of
% travel, x as the transverse direction, and y as vertical. 
T_lab_in_Osim = [1 0 0; 
                 0 1 0; 
                 0 0 1];
fixed_data = data;

for j = 1:length(data(:,1))
    for k = 1:(length(data(j,:))-2)/3
        cur_coords = data(j,3*k:3*k+2);
        new_coords = T_lab_in_Osim*cur_coords';
        fixed_data(j,3*k:3*k+2) = new_coords;
    end
end


%% Smooth angles
disp('Step 3/4: Filtering Data')

% Initial coordinates
x_coords = fixed_data(:,(1:3:length(data(1,:))-2)+2);
y_coords = fixed_data(:,(2:3:length(data(1,:))-2)+2);
z_coords = fixed_data(:,(3:3:length(data(1,:))-2)+2);

% Filter marker trajectories
marker_coords_size = size(x_coords);
num_markers = marker_coords_size(2);

fc = 15;
fs = sampFreq;
Wn = fc/(fs/2);
[b,a] = butter(3,Wn,'low');

for i = 1:num_markers
    
    nanInds = isnan(x_coords(:,i));
    
    if sum(nanInds) > 0
        switchNansUp = find(diff(nanInds) == 1)+1;
        switchNansDown = find(diff(nanInds) == 1)+1;
        
        if ~isempty(switchNansDown)
            if switchNansDown(1)<switchNansUp(1) %are we starting with Nans?
                x_coords(1:switchNansDown(1),i) = x_coords(switchNansDown(1)+1,i);
                y_coords(1:switchNansDown(1),i) = y_coords(switchNansDown(1)+1,i);
                z_coords(1:switchNansDown(1),i) = z_coords(switchNansDown(1)+1,i);
                if length(switchNansDown(1))>1
                    switchNansDown = switchNansDown(2:end);
                else
                    switchNansDown = [];
                end
            end
        end
        
        for nansDown = 1:length(switchNansDown) %Nans in the middle?
            x_coords(switchNansUp(nansDown):switchNansDown(nansDown),i) = x_coords(switchNansDown(nansDown)+1,i);
            y_coords(switchNansUp(nansDown):switchNansDown(nansDown),i) = y_coords(switchNansDown(nansDown)+1,i);
            z_coords(switchNansUp(nansDown):switchNansDown(nansDown),i) = z_coords(switchNansDown(nansDown)+1,i);
        end
        
        if ~isempty(switchNansDown)
            if switchNansUp(end)>switchNansDown(end) %are we ending with Nans?
                x_coords(switchNansUp(end):end,i) = x_coords(switchNansUp(end)-1,i);
                y_coords(switchNansUp(end):end,i) = y_coords(switchNansUp(end)-1,i);
                z_coords(switchNansUp(end):end,i) = z_coords(switchNansUp(end)-1,i);
            end
        elseif ~isempty(switchNansUp)
            x_coords(switchNansUp(end):end,i) = x_coords(switchNansUp(end)-1,i);
            y_coords(switchNansUp(end):end,i) = y_coords(switchNansUp(end)-1,i);
            z_coords(switchNansUp(end):end,i) = z_coords(switchNansUp(end)-1,i);
        end
    end

    x_smoothed(:,i) = filtfilt(b,a,x_coords(:,i));
    y_smoothed(:,i) = filtfilt(b,a,y_coords(:,i));
    z_smoothed(:,i) = filtfilt(b,a,z_coords(:,i));
    
    
    x_coords(nanInds,i) = NaN;
    y_coords(nanInds,i) = NaN;
    z_coords(nanInds,i) = NaN;

    x_smoothed(nanInds,i) = NaN;
    y_smoothed(nanInds,i) = NaN;
    z_smoothed(nanInds,i) = NaN;
    
end

%% Write New TRC
disp('Step 4/4: Writing File')
smoothed_coords = kron(x_coords,[1,0,0])+kron(y_coords,[0,1,0])+kron(z_coords,[0,0,1]);
smoothed_data = [fixed_data(:,[1,2]) smoothed_coords];
outpt_fn = [inpt_fn(1:end-4) '_OS.trc'];
outptPath = [outptPath outpt_fn];
fid = fopen(outptPath,'w');

% Convert data to a string
smoothed_data_str = cell(size(smoothed_data));
for j = 1:length(smoothed_data(:,1))
    for k = 1:length(smoothed_data(1,:))
        if isnan(smoothed_data(j,k))
            smoothed_data_str{j,k} = '';
        else
            smoothed_data_str{j,k} = num2str(fixed_data(j,k));
        end
    end
end

% Write the new file
formatstring = '';
for i = 1:length(fixed_data(1,:))
    if i<length(fixed_data(1,:))
        formatstring = [formatstring '%s\t'];
    else
        formatstring = [formatstring '%s'];
    end
end

fprintf(fid,[firstlines{1,1} '\n']);
fprintf(fid,[firstlines{1,2} '\n']);
fprintf(fid,[firstlines{1,3} '\n']);
fprintf(fid,[fixedline '\n']);
fprintf(fid,[XYZline '\n']);
[nrows,ncols] = size(smoothed_data_str);
for col = 1:ncols+1
    fprintf(fid,'\t');
end
fprintf(fid,'\n');

for row = 1:nrows
    cur_line = smoothed_data_str(row,:);
    cur_print = sprintf(formatstring,cur_line{:});
    fprintf(fid,cur_print);
    fprintf(fid,'\n');
end

fclose(fid);

% Build a struct to pass information about new TRC file.
trcStruct.fname = outpt_fn;
trcStruct.timeRange = [data(1,2) data(end,2)];

disp('Done')