%% PO4 ensemble sensitivity analysis
%
% 540-member ensemble:
%   3 worlds
%   2 pCO2 levels
%   6 pO2 levels
%   3 sinking rates
%   5 PO4 inventories
%
% Formal variance decomposition analogous to the original 360-member
% ensemble analysis, but including marine PO4 inventory.
%
% Model:
% BWanox ~ World + log2CO2 + pO2 + SR + log2PO4
%          + all pairwise interactions

clear
clc

str_date = [datestr(date,11), datestr(date,5), datestr(date,7)];

%% ------------------------------------------------------------------------
% PATHS
% -------------------------------------------------------------------------

PLOT_DIR = '/home/domhu/Documents/Projects/07_Sherry_FakeWorlds/MATLAB_FromSherryGoogle/muffinplot/PLOTS';

input_file = fullfile(PLOT_DIR, 'BWanox_PO4ensemble_540.csv');

%% ------------------------------------------------------------------------
% LOAD DATA
% -------------------------------------------------------------------------

T = readtable(input_file);

fprintf('\nLoaded %d experiments from:\n%s\n\n', height(T), input_file);

disp(T(1:10,:))
summary(T)

%% ------------------------------------------------------------------------
% CHECK DATASET
% -------------------------------------------------------------------------

fprintf('Number of rows: %d\n', height(T));
fprintf('Number of NaN BWanox values: %d\n', sum(isnan(T.BWanox)));

if height(T) ~= 540
    warning('Expected 540 experiments, but table contains %d.', height(T));
end

if any(isnan(T.BWanox))
    warning('%d experiments have NaN BWanox values.', sum(isnan(T.BWanox)));
end

%% ------------------------------------------------------------------------
% PREPARE VARIABLES FOR ANALYSIS
% -------------------------------------------------------------------------

% Rename variables to parallel original 360-member analysis
% was T.world  = categorical(T.World);
% Convert cGENIE world codes to descriptive world names
world_names = string(T.World);

world_names(world_names == "100000000000000") = "equator";
world_names(world_names == "np14") = "polar";
world_names(world_names == "pp14") = "meridional";

T.world = categorical(world_names);

T.pCO2   = T.CO2_xPI;
T.pO2    = T.pO2_PAL;
T.sink   = T.SR_xModern;
T.PO4    = T.PO4_xPOL;
T.PO4cat = categorical(T.PO4);

T.anoxia = T.BWanox;

% Log2 transforms for multiplicative forcing variables
T.logpCO2 = log2(T.pCO2);
T.logPO4  = log2(T.PO4);

%% ------------------------------------------------------------------------
% CHECK FACTOR LEVELS
% -------------------------------------------------------------------------

fprintf('\nFactor levels:\n');

disp('World:')
disp(categories(T.world))

disp('pCO2:')
disp(unique(T.pCO2)')

disp('pO2:')
disp(unique(T.pO2)')

disp('Sinking:')
disp(unique(T.sink)')

disp('PO4:')
disp(unique(T.PO4)')

disp('PO4 categorical:')
disp(unique(categories(T.PO4cat))')

%% ------------------------------------------------------------------------
% FORMAL VARIANCE DECOMPOSITION
% -------------------------------------------------------------------------

results = anoxia_sensitivity_PO4(T);
results_lin = anoxia_sensitivity_PO4_linear(T);
results_cat = anoxia_sensitivity_PO4_categorical(T);

%% ------------------------------------------------------------------------
% DISPLAY MAIN RESULTS
% -------------------------------------------------------------------------

% Compare categorical with log2
disp('=== LINEAR PO4 ===')
disp(results_lin.model_stats)
disp(results_lin.parameter_summary)

disp('=== LOG2 PO4 ===')
disp(results.model_stats)
disp(results.parameter_summary)

disp('=== CATEGORICAL PO4 ===')
disp(results_cat.model_stats)
disp(results_cat.parameter_summary)



fprintf('\n============================================================\n');
fprintf('GLOBAL MODEL\n');
fprintf('============================================================\n');

disp(results.model_stats)

fprintf('\nVariance contributions by model term:\n');
disp(results.global)

fprintf('\nParameter importance (main effect + interactions):\n');
disp(results.parameter_importance)

fprintf('\n============================================================\n');
fprintf('PER-WORLD ANALYSIS\n');
fprintf('============================================================\n');

worlds = fieldnames(results.per_world);

for w = 1:length(worlds)

    fprintf('\n%s\n', upper(worlds{w}));
    disp(results.per_world.(worlds{w}));

end

%% ------------------------------------------------------------------------
% SAVE ALL NUMERICAL OUTPUT
% -------------------------------------------------------------------------

% 1. Model statistics: R2, adjusted R2, N
writetable(results.model_stats, ...
    fullfile(PLOT_DIR, ...
    ['PO4_ModelStatistics_' str_date '.csv']));

% 2. ANOVA / variance contribution of every model term
writetable(results.global, ...
    fullfile(PLOT_DIR, ...
    ['PO4_GlobalVarianceContributions_' str_date '.csv']));

% 3. Parameter importance = main effect + all interactions involving driver
writetable(results.parameter_importance, ...
    fullfile(PLOT_DIR, ...
    ['PO4_ParameterImportance_' str_date '.csv']));

% 4. Regression coefficients
writetable(results.coefficients, ...
    fullfile(PLOT_DIR, ...
    ['PO4_RegressionCoefficients_' str_date '.csv']));

% 5. Per-world results
for w = 1:length(worlds)

    writetable(results.per_world.(worlds{w}), ...
        fullfile(PLOT_DIR, ...
        ['PO4_PerWorld_' worlds{w} '_' str_date '.csv']));

end

% 6. Save complete MATLAB results structure
save(fullfile(PLOT_DIR, ...
    ['PO4_SensitivityResults_' str_date '.mat']), ...
    'results', 'T');

% 7. Parameter summary
writetable(results.parameter_summary, ...
    fullfile(PLOT_DIR, ...
    ['PO4_ParameterSummary_' str_date '.csv']));

fprintf('\nAll results saved in:\n%s\n', PLOT_DIR);