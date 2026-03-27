%% EEG Preprocessing Pipeline: Stage 2 (ICA & REST Re-referencing)
% Purpose: Artifact rejection via ICLabel and Zero-potential Re-referencing (REST).

clear; clc;

%% 1. Environment initialization
[ALLEEG, EEG, CURRENTSET, ALLCOM] = eeglab; close; 

% Import data
data_dir = uigetdir(pwd, 'Select the folder containing .set files');
if data_dir == 0, return; end

save_dir = uigetdir(pwd, 'Select the folder to save ICA+REST results');
if save_dir == 0, return; end

file_struct = dir(fullfile(data_dir, '*.set'));
file_names = {file_struct.name};
n_files = length(file_names);

%% 2. Parallel computing settings
pool = gcp('nocreate');
if isempty(pool)
    parpool('local', 4); % Number of threads
end

%% 3. Main processing loop
parfor i = 1:n_files
    %% A. Load data
    EEG = pop_loadset('filename', current_file, 'filepath', data_dir);
    %% B. Independent Component Analysis (ICA)
    n_chans = EEG.nbchan;
    EEG = pop_runica(EEG, 'extended', 1, 'pca', n_chans, 'interrupt', 'on');

    %% C. Automatic artifact identification and elimination (ICLabel)
    EEG = pop_iclabel(EEG, 'default');
   
    % Marking channel：[Brain, Muscle, Eye, Heart, Line Noise, Channel Noise, Other]
    EEG = pop_icflag(EEG, [0 0.2; 0.9 1; 0.9 1; NaN NaN; NaN NaN; NaN NaN; NaN NaN]);
    
    % Perform component deletion
    EEG = pop_subcomp(EEG, [], 0);
    EEG = eeg_checkset(EEG);

    %% D. REST Re-reference (Reference Electrode Standardization Technique)
    EEG = ref_infinity(EEG);
    EEG = eeg_checkset(EEG);

    %% E. Save
    [~, base_name, ~] = fileparts(current_file);
    pop_saveset(EEG, 'filename', [base_name '_ica_rest'], 'filepath', save_dir);
end
