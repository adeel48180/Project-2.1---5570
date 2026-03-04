% THIS CODE PROVIDES A TEMPLATE FOR LOADING IN INVERSE KINEMATICS (.MOT),
% INVERSE DYNAMICS (.STO), GROUND REACTION FORCE (.MOT), AND PROCESSED EMG 
% (.MAT) DATA. IT ALSO OUTLINES STEPS FOR SEGMENTING AND ENSEMBLE AVERAGING
% DATA.

close all;
clc;
clear;

%% LOAD IN DATA
% Run this section of the script to load in your data. It will prompt you
% to navigate to where your data is saved and select the file to process.
% Alter this section as necessary to load in data of interest.

%GRF data
GRFPath=uigetdir('','Please select the folder where the GRF data is located.');
GRF_fn=uigetfile('.mot','Please select the GRF data for your trial.','MultiSelect','off',GRFPath);

cd(GRFPath);

GRFData = dlmread([GRFPath filesep GRF_fn],'\t',6,0);

zeroCols = find(all(GRFData==0)); %This line removes an extra column of zeros

if (zeroCols(end)==size(GRFData,2))
    GRFData = GRFData(:,1:(end-1));
end

%IK data
IKPath=uigetdir('','Please select the folder where the IK data is located.');
IK_fn=uigetfile('.mot','Please select the IK data for your trial.','MultiSelect','off',IKPath);

cd(IKPath);

IKData = dlmread([IKPath filesep IK_fn],'\t',11,0);

%EMG data
EMGPath=uigetdir('','Please select the folder where the EMG data is located.');
EMG_fn=uigetfile('.mat','Please select the EMG data for your trial.','MultiSelect','off',EMGPath);

cd(EMGPath)

EMGDataStruct = load(EMG_fn);
EMGvars = fieldnames(EMGDataStruct);
EMGData = EMGDataStruct.(EMGvars{1});

%ID data
IDPath=uigetdir('','Please select the folder where the ID data is located.');
ID_fn=uigetfile('.sto','Please select the ID data for your trial.','MultiSelect','off',IDPath);

cd(IDPath)

IDData = dlmread([IDPath filesep ID_fn],'\t',7,0);

%% ENSEMBLE AVERAGE DATA
% Taking the ensemble average of data allows us to examine a specific
% parameter (e.g., knee angle, muscle activation) averaged across multiple 
% strides. To do this, we segment the data into strides, resize the data 
% for each stride to be 101 points, and then take the average across all 
% strides.

VGRF = GRFData(:,3);

% Start by identifying all heel strike occurrences. This is done by 
% identifying the indexes of your vertical ground reaction force data at 
% which the rising edge of the force passes 20N. Create a matrix that 
% contains the indexes of all heel strike events that occur during your 
% walking trial.


%   (WRITE YOUR CODE HERE)

heelStrike = find(VGRF(1:end-1) < 20 & VGRF(2:end) >= 20);
heelStrikeMatrix = heelStrike(:);

% Next, resample the data associated with each stride to 101 points. One
% stride is defined as the occurrence of one heel strike to the occurrence 
% of the next heel strike. You can resample your data using the "interp1" 
% function with the "pchip" method.


%   (WRITE YOUR CODE HERE)


% Finally, average your data across all strides using the "mean" function.


%   (WRITE YOUR CODE HERE)


% It is recommended that you adapt your code from this section into a 
% function for ease of processing.