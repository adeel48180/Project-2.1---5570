% THIS CODE MODIFIES EXTERNAL LOADS .XML FILES TO HAVE UPDATED GRF 
% .MOT FILES. THE RESULTING EXTERNAL LOADS FILE IS TO BE USED WITH ID AND 
% POINT KINEMATICS

clear all; close all; clc;
    
%% LOAD IN FILES

%GRF
GRFPath=uigetdir('','Please select the folder where the filtered and transformed GRF MOT is located.');
cd(GRFPath);
[GRFMOT_fn,GRFPath]=uigetfile('.mot','Please select the GRF file for the trial.','MultiSelect','off',GRFPath);

%External loads
subjectSpecificExternalLoadsFolder=uigetdir('','Please select the folder where the externalLoadsSetupFile.xml is located.');
ExternalLoadsFileName = 'externalLoadsSetupFile.xml';

trial = erase(GRFMOT_fn,"_GRF_OS.mot");

%Identify the path to the GRF data
subjectSpecificGRFFullPath = fullfile(GRFPath,GRFMOT_fn);

%% ADJUST .XML FILE

%Load the external loads .xml file
xmlText = fileread(fullfile(subjectSpecificExternalLoadsFolder,ExternalLoadsFileName));

cd(subjectSpecificExternalLoadsFolder);

subjectSpecificExternalLoadsFileName = append(trial,'_ExternalLoads.xml');
copyfile(ExternalLoadsFileName,subjectSpecificExternalLoadsFileName,'f');

%Replace the data file
oldPath = ['Unassigned'];
xmlText = strrep(xmlText,oldPath,subjectSpecificGRFFullPath);

%Write to .xml
fid = fopen(fullfile(subjectSpecificExternalLoadsFolder, subjectSpecificExternalLoadsFileName), 'w');
fwrite(fid, xmlText);
fclose(fid);