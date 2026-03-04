% THIS CODE LOADS IN EMG DATA (.CSV) AND GRF DATA (.MOT) AND OUTLINES
% STEPS FOR PROCESSING EMG.

close all;
clc;
clear;

%% LOAD IN DATA
% Run this section of the script to load in your data. It will prompt you
% to navigate to where your data is saved and select the file to process.

%EMG data
EMGPath=uigetdir('','Please select the folder where the EMG data is located.');
EMG_fn=uigetfile('.csv','Please select the EMG data for your trial.','MultiSelect','off',EMGPath);

cd(EMGPath);

EMGDataTable = readtable(EMG_fn,'PreserveVariableNames',true);
EMGDataHeaders={'Frame','Subframe','EMG1','EMG2','EMG3','EMG4','EMG5','EMG6','EMG7','EMG8','EMG9','EMG10','EMG11','EMG12','EMG13','EMG14','EMG15','EMG16'};
EMGDataTable.Properties.VariableNames = EMGDataHeaders;

EMGData = table2array(EMGDataTable(2:end,:));

%GRF data
GRFPath=uigetdir('','Please select the folder where the GRF data is located.');
GRF_fn=uigetfile('.mot','Please select the GRF data for your trial.','MultiSelect','off',GRFPath);

cd(GRFPath);

GRFData = dlmread([GRFPath filesep GRF_fn],'\t',6,0);

zeroCols = find(all(GRFData==0)); %This line removes an extra column of zeros

if (zeroCols(end)==size(GRFData,2))
    GRFData = GRFData(:,1:(end-1));
end

% All data follows the header names provided in your EMG and GRF data 
% files.

%% PROCESS EMG DATA
% To begin, start by zeroing your EMG data. To do this, subtract the 
% average voltage of each EMG channel from the data for that channel. 
% This ensures that the voltage fluctuations are centered around zero.


%   (WRITE YOUR CODE HERE)

   heelStrike = find(VGRF(1:end-1) < 20 & VGRF(2:end) >= 20);
   heelStrikeMatrix = heelStrike(:);


% You can now process your zeroed EMG data. This should be done in three steps,
% (1) using a bandpass filter, (2) rectifying the data, and (3) 
% using a lowpass filter.

fs = 2000; %EMG data was sampled at a frequency of 2000 Hz

% Define your high and low cutoff frequencies for your bandpass
% filter and the order of your filter.


%   (WRITE YOUR CODE HERE)


% MATLAB must take in your cutoff frequencies as a fraction of the Nyquist
% frequency (your sampling frequency divided by 2). Therefore, you must
% normalize your cutoff frequencies to this value.

Wn = [lowCut highCut]/(fs/2);

% Now you can design your bandpass filter. Start by using the "butter"
% function to create a Butterworth filter. This will give you two
% outputs mathematically characterizing the filter: numerator and 
% denominator coefficients.


%   (WRITE YOUR CODE HERE)


% You can now apply this filter to your data using the "filtfilt" function.


%   (WRITE YOUR CODE HERE)


% Next, rectify your data. You can do this using the "abs" function.


%   (WRITE YOUR CODE HERE)


% Finally, create and apply a lowpass filter to your data. You can do this 
% with a similar process as your bandpass filter, but create a lowpass 
% filter instead.


%   (WRITE YOUR CODE HERE)


Wn2 = [lowCut2]/(fs/2);


%   (WRITE YOUR CODE HERE)


% You have now fully processed your EMG data. Create a variable called
% "processedEMG" with this data.


%   (WRITE YOUR CODE HERE)


%% RESAMPLE EMG DATA
% Your GRF data has already been downsampled to match the 100 Hz sampling 
% frequency of the motion capture system. However, your EMG data has a 
% sampling frequency of 2000 Hz. Run this section to downsample your EMG 
% data to a sampling frequency of 100 Hz to match your GRF data.

% Define the times associated with your current EMG data. This is obtained 
% from the frame numbers.

EMGtime = ((1:size(EMGData,1))'/2000)+((EMGData(1,1)-1)/100);

% Define the times that you want to sample your data to.

GRFtime = GRFData(:,1);

% Use the "interp1" function with the "pchip" method to resample your
% data.

resEMGData = zeros(length(GRFtime),size(processedEMG,2)-1);
resEMGData(:,1) = GRFtime;
for i = 2:size(resEMGData,2)
    resEMGData(:,i) = interp1(EMGtime,processedEMG(:,i+2),GRFtime,'pchip');
end

% The first column of resEMGData corresponds to time. All other columns 
% contain resized data from the EMG channels.
