%% EEG Preprocessing Pipeline
% Purpose: Channel selection, Detrending, Filtering, and Resampling

clear; clc;

%% 1. Environment initialization
[ALLEEG, EEG, CURRENTSET, ALLCOM] = eeglab; close; 

% Import data
data_dir = uigetdir(pwd, 'Select the folder containing Raw .EDF files');
if data_dir == 0, return; end 

save_dir = uigetdir(pwd, 'Select the folder to save Preprocessed .SET files');
if save_dir == 0, return; end

% Location of the channel configuration file
[chan_name, chan_path] = uigetfile('*.elp;*.sfp;*.ced', 'Select Channel Location File');
if chan_name == 0, return; end
chan_loc_full = fullfile(chan_path, chan_name);

%% 2. Configuration parameters
target_chans = {'Fp1', 'Fp2', 'F3', 'F4', 'C3', 'C4', ...
                'P3', 'P4', 'O1', 'O2', 'F7', 'F8', 'T3', ...
                'T4', 'T5', 'T6', 'Fz', 'Cz', 'Pz'};
fs_target = 512;

file_struct = dir(fullfile(data_dir, '*.edf'));
file_names = {file_struct.name};
n_files = length(file_names);

if n_files == 0
    error('No .edf files found in the selected directory.');
end

%% 3. Parallel computing settings
pool = gcp('nocreate');
if isempty(pool)
    parpool('local', 4); % Number of threads
end

%% 4. Main preprocessing loop
parfor i = 1:n_files

    %% A. Load data
    full_input_path = fullfile(data_dir, current_file);
    EEG_raw = pop_biosig(full_input_path);
    
    % Digital-to-Microvolt Conversion
    [~, h] = sload(full_input_path); 
    gain = (h.PhysMax(1) - h.PhysMin(1)) ./ (h.DigMax(1) - h.DigMin(1));
    EEG_raw.data = double(EEG_raw.data) * gain; 

    %% B. Channel positioning
    for j = 1:length(EEG_raw.chanlocs)
        EEG_raw.chanlocs(j).labels = erase(EEG_raw.chanlocs(j).labels, '-Ref');
    end
    
    EEG_raw = pop_chanedit(EEG_raw, 'lookup', chan_loc_full);
    EEG_raw = pop_select(EEG_raw, 'channel', target_chans);

    %% C. Decomposition + Filtering
    for m = 1:size(EEG_raw.data,1)
        EEG_raw.data(m,:) = detrend(EEG_raw.data(m,:));
    end
    
    % Band-pass filtering (0.5 - 100 Hz) and notch filtering (50 Hz)
    EEG_raw = pop_eegfiltnew(EEG_raw, 'locutoff', 0.5, 'hicutoff', 100);
    EEG_raw = pop_eegfiltnew(EEG_raw, 'locutoff', 48, 'hicutoff', 52, ...
                     'revfilt', 1, 'plotfreqz', 0);

    %% D. Downsampling and Storage
    EEG_processed = pop_resample(EEG_raw, fs_target);
    
    [~, base_name, ~] = fileparts(current_file);
    pop_saveset(EEG_processed, 'filename', [base_name '_pre'], 'filepath', save_dir);
    
end
