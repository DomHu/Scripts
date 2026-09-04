function results = anoxia_sensitivity(T, useLogCO2)
% ANOXIA_SENSITIVITY
% Performs variance decomposition and sensitivity analysis
% for benthic anoxia experiments.
%
% INPUT:
%   T            - table with variables:
%                  world (categorical), pCO2, pO2, sink, anoxia
%   useLogCO2    - true/false (use log2(pCO2))
%
% OUTPUT:
%   results - struct containing all results

str_date = [datestr(date,11), datestr(date,5), datestr(date,7)];

if nargin < 2
    useLogCO2 = true;
end

% -----------------------------
% Prepare variables
% -----------------------------
if useLogCO2
    T.logpCO2 = log2(T.pCO2);
    CO2var = 'logpCO2';
else
    CO2var = 'pCO2';
end

% -----------------------------
% GLOBAL MODEL
% -----------------------------
formula = sprintf(['anoxia ~ world + %s + pO2 + sink + ', ...
    '%s:pO2 + %s:sink + pO2:sink + ', ...
    'world:%s + world:pO2 + world:sink'], ...
    CO2var, CO2var, CO2var, CO2var);

mdl = fitlm(T, formula);
results.Rsquared = mdl.Rsquared;

% Save model-level statistics
ModelStats = table( ...
    mdl.Rsquared.Ordinary, ...
    mdl.Rsquared.Adjusted, ...
    mdl.NumObservations, ...
    'VariableNames', {'R2','Adjusted_R2','N'});

writetable(ModelStats, ...
    fullfile('PLOTS',['Table_ModelStatistics_' str_date '.csv']));

anova_tbl_summary = anova(mdl, 'summary');
anova_tbl = anova(mdl);

% Extract terms (R2019b compatible)
terms = string(anova_tbl.Properties.RowNames);
SS = anova_tbl.SumSq;

% Remove residual/error
idx_valid = ~(terms == "Error" | terms == "Residual");
terms = terms(idx_valid);
SS = SS(idx_valid);

% Percent contribution
perc = 100 * SS / sum(SS);

results.global = table(terms, SS, perc, ...
    'VariableNames', {'Term','SumSq','PercentContribution'});



%% Extract coefficient table
coefTbl = mdl.Coefficients;

% Convert to a clean table
TableS2 = table;
TableS2.Term        = coefTbl.Properties.RowNames;
TableS2.Estimate    = coefTbl.Estimate;
TableS2.StdError    = coefTbl.SE;
TableS2.tStatistic  = coefTbl.tStat;
TableS2.pValue      = coefTbl.pValue;

%% Optional: round values for publication
TableS2.Estimate   = round(TableS2.Estimate, 4);
TableS2.StdError   = round(TableS2.StdError, 4);
TableS2.tStatistic = round(TableS2.tStatistic, 2);
TableS2.pValue     = round(TableS2.pValue, 4);

%% Export to CSV
writetable(TableS2, ['PLOTS/Table_S2_RegressionCoefficients_' str_date '.csv']);

%% Export to Excel (recommended for SI)
writetable(TableS2, ['PLOTS/Table_S2_RegressionCoefficients_ ' str_date '.xlsx']);


% -----------------------------
% PARAMETER IMPORTANCE
% -----------------------------
params = ["world", CO2var, "pO2", "sink"];
param_SS = zeros(length(params),1);

for i = 1:length(params)
    idx = contains(terms, params(i));
    param_SS(i) = sum(SS(idx));
end

param_perc = 100 * param_SS / sum(SS);

results.parameter_importance = table(params', param_SS, param_perc, ...
    'VariableNames', {'Parameter','SumSq','PercentContribution'});

% -----------------------------
% PER-WORLD ANALYSIS
% -----------------------------
worlds = categories(T.world);

results.per_world = struct();

for w = 1:length(worlds)
    
    Tw = T(T.world == worlds{w}, :);
    
    formula_w = sprintf(['anoxia ~ %s + pO2 + sink + ', ...
        '%s:pO2 + %s:sink + pO2:sink'], ...
        CO2var, CO2var, CO2var);
    
    mdl_w = fitlm(Tw, formula_w);
    anova_w = anova(mdl_w);
    
    terms_w = string(anova_w.Properties.RowNames);
    SS_w = anova_w.SumSq;
    
    idx_valid = ~(terms_w == "Error" | terms_w == "Residual");
    terms_w = terms_w(idx_valid);
    SS_w = SS_w(idx_valid);
    
    % Parameter contributions
    params_w = [CO2var, "pO2", "sink"];
    param_SS_w = zeros(length(params_w),1);
    
    for i = 1:length(params_w)
        idx = contains(terms_w, params_w(i));
        param_SS_w(i) = sum(SS_w(idx));
    end
    
    param_perc_w = 100 * param_SS_w / sum(SS_w);
    
    results.per_world.(worlds{w}) = table(params_w', param_perc_w, ...
        'VariableNames', {'Parameter','PercentContribution'});
    
    % Variance (sensitivity metric)
    results.world_variance.(worlds{w}) = var(Tw.anoxia);
end

% -----------------------------
% MOST SENSITIVE WORLD
% -----------------------------
vars = struct2array(results.world_variance);
[~, idx] = max(vars);

results.most_sensitive_world = worlds{idx};

end