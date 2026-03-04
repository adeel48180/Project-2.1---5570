function grfStruct = filter_and_transform_GRF_MOT_file(inptPath,inpt_fn,correction,outptPath)

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% filter_and_transform_GRF_MOT_files(inpt_fn,correction)
% The purpose of this function is to filter GRF data (at 20Hz lowpass) and
% transform the GRF data to the OpenSim frame.
%
% Inputs:
% inputPath - path to the input GRF MOT file.
% input_fn - complete filename of the .mot file, including the file
%   extension.
% correction - 1x2 vector containing shifts necessary to correctly place
%   the force plates in the capture volume, in the form 
%   [direction of travel shift (mm), transverse shift (mm)].
%   The shifts are assumed symmetrical for each plate. [0, 0] implies that 
%   no shift is necessary.
% outptPath - path in which to save the filtered and transformed .mot.
%
% Output:
% grfStruct - a struct with information about the filtered and transformed
%   GRF .mot file. grfStruct contains the following fields:
%   .fname - the filename of the filtered/transformed file.
%   .timeRange - beginning and end times for the trial.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

downsample = 20; %factor by which to downsample data (ideally forceplate sample rate divided by Vicon sample rate).

disp('Step 1/4: Loading File')
if exist('fid')
    fclose(fid);
    clear fid;
end

full_inpt_fn = [inptPath inpt_fn];
fid = fopen(full_inpt_fn);
for i = 1:6
    firstlines{i}= fgetl(fid);       
end

rowline = firstlines{3};
splitrowline = strsplit(rowline,'=');
numFrames = str2double(splitrowline{2});

colline = firstlines{4};
splitcolline = strsplit(colline,'=');
numCols = str2double(splitcolline{2});

labelline = fgetl(fid);
splitlabs = strsplit(labelline,'\t');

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

% Filter and assign variable names
disp('Step 2/4: Filtering Data')
fc = 15; %20 Hz lowpass
fs = 1000; %1 kHz sampling frequency (force plates)
Wn = fc/(fs/2);
[b,a] = butter(3,Wn,'low'); 

for col = 1:numCols
    if col == 1
        curfilted = data(:,col); %time column
    else
        curfilted = filtfilt(b,a,data(:,col)); %data
    end
    downSampled = curfilted(1:downsample:end);
    eval([splitlabs{col} ' = downSampled;']);
end

%% Transform to OSim Frame
% Prep data for file
disp('Step 3/4: Transforming Data')
correctionMeters = correction/1000;

forData.one = [ground_force1_vx ground_force1_vy ground_force1_vz];
forData.two = [ground_force2_vx ground_force2_vy ground_force2_vz];

copData.one = [ground_force1_px-correctionMeters(2) ground_force1_py ground_force1_pz+correctionMeters(1)]; 
copData.two = [ground_force2_px+correctionMeters(2) ground_force2_py ground_force2_pz+correctionMeters(1)];

torData.one = [ground_torque1_x ground_torque1_y ground_torque1_z];
torData.two = [ground_torque2_x ground_torque2_y ground_torque2_z];

% The frame in which the data are output from Vicon has z as direction of
% travel, x as the transverse direction, and y as vertical. 
T_lab_in_Osim = [1 0 0;
                 0 1 0;
                 0 0 1];
             
vars = {'forData.one','forData.two','copData.one','copData.two','torData.one','torData.two'};

% Transform the data to OpenSim frame
fixed_data = zeros(length(ground_force1_vx),3);
for i = 1:length(vars)
    eval(['cur_data = ' vars{i} ';'])
    
    for j = 1:length(cur_data(:,1))
            cur_coords = cur_data(j,:);
            new_coords = T_lab_in_Osim*cur_coords';
            fixed_data(j,:) = new_coords';
    end

    for j = 1:length(fixed_data(:,1))
        for k = 1:length(fixed_data(i,:))
            if isnan(fixed_data(j,k))
                fixed_data(j,k) = 0;
            end
        end
    end
    
    eval([vars{i} '= fixed_data;'])
end

%% Write to .MOT file
disp('Step 4/4: Writing File')
forLabelsMOT = {'ground_force1_vx', 'ground_force1_vy', 'ground_force1_vz','ground_force2_vx', 'ground_force2_vy', 'ground_force2_vz'};
copLabelsMOT = {'ground_force1_px', 'ground_force1_py', 'ground_force1_pz','ground_force2_px', 'ground_force2_py', 'ground_force2_pz'};
torLabelsMOT = {'ground_torque1_x', 'ground_torque1_y', 'ground_torque1_z','ground_torque2_x', 'ground_torque2_y', 'ground_torque2_z'};

% Write the file
motFile = [inpt_fn(1:end-4) '_GRF_OS.mot'];
savePath = [outptPath motFile];

write_motFile(forData, copData, torData, forLabelsMOT, torLabelsMOT, ...
                            copLabelsMOT, time, savePath);

% Build a struct to pass information about new GRF file.
grfStruct.fname = motFile;
grfStruct.timeRange = [time(1) time(end)];
