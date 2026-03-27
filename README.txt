# EEG Feature Extraction Pipeline

This repository contains the MATLAB source code for EEG preprocessing, functional connectivity (FC), and minimum spanning tree (MST) feature extraction used in our study on Spike-and-Wave Activation in Sleep (SWAS).

##  Prerequisites & Dependencies
To run this pipeline, you need the following software and toolboxes installed:
MATLAB: Recommended version R2020a or later.
EEGLAB: Version 2023.1 (for EEG preprocessing and artifact removal).
REST Plugin: Reference Electrode Standardization Technique plugin for EEGLAB (Available via EEGLAB Extension Manager as REST_cmd).
ICLabel: Available via EEGLAB Extension Manager as ICLabel.
CSD Toolbox (http://psychophysiology.cpmc.columbia.edu/Software/CSDtoolbox): Current Source Density toolbox (to minimize volume conduction effects before connectivity analysis). 

## 🚀 How to Use
1.  Add Toolboxes to Path: Ensure EEGLAB, CSD toolbox, and all subfolders of this repository are added to your MATLAB path.
2. EEG Preprocessing：
(1) preprocess_basic.m
    Input: Raw ".edf" files.
    Function: Channel selection, Detrending, Filtering, and Resampling.
    Output: Saves as EEGLAB ".set" format.
(2) compute_ICA.m
    Input/Output: ".set" format.
    Function: Runs Independent Component Analysis (ICA) for artifact rejection.
(3) compute_CSD.m
    Input/Output: ".set" format.
    Function: Computes Current Source Density (CSD) to reduce volume conduction effects.
3. Feature Extraction
(1) compute_wPLI.m
    Input: Preprocessed ".set" files.
    Function: Calculates weighted Phase Lag Index (wPLI) connectivity matrices.
(2) compute_mst_features.m
    Input: Connectivity matrices

## ✉️ Contact
For any questions regarding the code, please open an issue in this repository or contact: hanr23@mail2.sysu.edu.cn.