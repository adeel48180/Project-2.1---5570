% THIS SCRIPT UTILIZES THE FILTER AND TRANSFORM FUNCTIONS TO FILTER AND
% TRANSFORM GRF MOTs AND MARKER TRCs

%% GRF MOT
%Use this section to filter and transform your GRF .mot file(s) from Vicon.

%inputPath - path to the folder of input GRF .mot file
%input_fn - complete filename of the .mot file, including the file extension
%correction - 1x2 vector containing shifts necessary to correctly place 
% the force plates in the capture volume, in the form [direction of travel 
% shift (mm), transverse shift (mm)]
%outputPath - path in which to save the filtered and transformed .mot

inputPath = '/Users/mimitarter/Downloads/Project 2/Filter and Transform Files/';
input_fn = 'HealthyWalk.mot';
correction = [0,0];
outputPath = '/Users/mimitarter/Downloads/Project 2/Filter and Transform Files/';

filter_and_transform_GRF_MOT_file(inputPath,input_fn,correction,outputPath);

%% MARKER TRC
%Use this section to filter and transform your marker .trc file(s) from
%Vicon. This should include both your static and dynamic trials.

%inputPath - path to the folder of raw static .trc
%input_fn - complete filename of the .trc file, including the file extension
%outputPath - path in which to save the filtered and transformed .trc

inputPath = '/Users/mimitarter/Downloads/Project 2/Filter and Transform Files/';
input_fn = 'Static.trc';
outputPath = '/Users/mimitarter/Downloads/Project 2/Filter and Transform Files/';

filter_and_transform_TRC_file(inputPath,input_fn,outputPath);
