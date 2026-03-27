%% EEG Preprocessing Pipeline: Stage 3 (Current Source Density - CSD)
% Purpose: Transform scalp EEG potentials to CSD to minimize volume conduction.
% Need CSD Toolbox

clear; clc;

%% 1. Environment initialization
[ALLEEG, EEG, CURRENTSET, ALLCOM] = eeglab; close; 

% Import data
data_dir = uigetdir(pwd, 'Select the folder containing Stage 2 (.set) files');
if data_dir == 0, return; end

save_dir = uigetdir(pwd, 'Select the folder to save CSD datasets');
if save_dir == 0, return; end

file_struct = dir(fullfile(data_dir, '*.set'));
file_names = {file_struct.name};
n_files = length(file_names);

%% 2. Obtain electrode arrangement and calculate G/H matrix
% Load the first file to obtain the channel information
EEG_template = pop_loadset('filename', file_names{1}, 'filepath', data_dir);
electrodes = {EEG_template.chanlocs.labels}';

% Extract the mask coordinates from the CSD toolbox
try
    montage = ExtractMontage('10-5-System_Mastoids_EGI129.csd', electrodes);
    [G, H] = GetGH(montage);
catch ME
    error('CSD Montage error: Ensure electrodes match the .csd mapping file.');
end

%% 3. Parallel main processing loop
for f = 1:n_files
    % Load data
    EEG = pop_loadset('filename', file_names{f}, 'filepath', data_dir);
    EEG = eeg_checkset( EEG );
    [n_chan, n_time, n_epochs] = size(EEG.data);
     
    for i = 1:n_epochs
        D = squeeze(EEG.data(:,:,i));
        X = CSD (D, G, H); 
        CSDdata(:,:,i) = X;
    end
    EEG.data = CSDdata; 
    EEG = eeg_checkset( EEG );
    
end
