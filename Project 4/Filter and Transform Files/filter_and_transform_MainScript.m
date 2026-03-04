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

inputPath=uigetdir('','Please select the folder where your dynamic GRF .mot data is located.');
[input_fn,inputPath]=uigetfile('.mot','Please select the GRF .mot files for all trials.','Multiselect','on',inputPath);
correction = [0,0];
outputPath = inputPath;

input_fn = string(input_fn);

for i = 1:length(input_fn)
    filter_and_transform_GRF_MOT_file(inputPath,input_fn{i},correction,outputPath);
end

%% MARKER TRC
%Use this section to filter and transform your marker .trc file(s) from
%Vicon. This should include both your static and dynamic trials.

%inputPath - path to the folder of raw static .trc
%input_fn - complete filename of the .trc file, including the file extension
%outputPath - path in which to save the filtered and transformed .trc

inputPath=uigetdir('','Please select the folder where your marker .trc data is located.');
[input_fn,inputPath]=uigetfile('.trc','Please select the marker .trc files for all trials.','Multiselect','on',inputPath);
outputPath = inputPath;

input_fn = string(input_fn);

for j = 1:length(input_fn)
    filter_and_transform_TRC_file(inputPath,input_fn{j},outputPath);
end
