% For the revision load seafloor anoxia values from cGENIE runs with new code
% and run on the Bremen cluster 
% files are in the same folder, have the same name just end in _Bremen.dat

str_date = [datestr(date,11), datestr(date,5), datestr(date,7)];

%% Read shelf seafloor anoxia fractions from files

% -----------------------------
% Define parameter grids
% -----------------------------
pO2_vals  = [20 30 40 50 75 100];   % rows
sink_vals = [20 40 60 80 100];      % columns
pCO2_vals = [1 2 4 8];              % multipliers

% Worlds and file prefixes
worlds = {'equator','polar','meridional'};
prefix = {'1e14','np14','pp14'};

% Preallocate storage
world_all = {};
pCO2_all  = [];
pO2_all   = [];
sink_all  = [];
anox_all  = [];

% -----------------------------
% Loop over worlds and pCO2
% -----------------------------
for w = 1:length(worlds)
    
    for c = 1:length(pCO2_vals)
        
        % Construct filename
        fname = sprintf(['PLOTS/POINTS_anox_shelf_05/POINTS_anoxSHELF_%s_%dxCO2_anox05_Bremen.dat'], ...
                        prefix{w}, pCO2_vals(c));
        
        % Load data (6x5 matrix)
        A = load(fname);
        
        % Safety check
        if ~isequal(size(A), [6 5])
            error('Unexpected size in file: %s', fname);
        end
        
        % Expand matrix into vectors
        for i = 1:6      % pO2 rows
            for j = 1:5  % sinking columns
                
                world_all{end+1,1} = worlds{w};
                pCO2_all(end+1,1)  = pCO2_vals(c);
                pO2_all(end+1,1)   = pO2_vals(i);
                sink_all(end+1,1)  = sink_vals(j);
                anox_all(end+1,1)  = A(i,j);
                
            end
        end
    end
end

% -----------------------------
% Create table
% -----------------------------
T = table(world_all, pCO2_all, pO2_all, sink_all, anox_all, ...
    'VariableNames', {'world','pCO2','pO2','sink','anoxia'});

% Convert world to categorical
T.world = categorical(T.world);

% -----------------------------
% Quick check
% -----------------------------
disp(T(1:10,:))
summary(T)

% Normalize to fractions

T.pO2  = T.pO2 / 100;
T.sink = T.sink / 100;

% T.logpCO2 = log2(T.pCO2);

% quick plot of data - to check vs Fig. 3
if false
    figure
    gscatter(T.pO2, T.anoxia, T.world)
    xlabel('pO2'); ylabel('Anoxic fraction')
    print('-dpng', ['PLOTS/01_Scatter_Plot_ANOXIA_' str_date '.png']);

end

%% perform a variance decomposition (ANOVA-based sensitivity analysis) on your dataset.

results = anoxia_sensitivity(T, true);


results.global % global contributions
global_results = results.global;
writetable(results.global, ...
    ['PLOTS/Table_S3_GLOBAL_RESULTS_' str_date '.csv']);
save(['PLOTS/Table_S3_GLOBAL_RESULTS_' str_date '.mat'], 'global_results');

results.parameter_importance    % Parameter ranking

% Per world
results.per_world.equator
results.per_world.polar
results.per_world.meridional

% Most sensitive world
results.most_sensitive_world


%% plot results

%% Mean ± std vs pO₂ (per world)

%% Assumes table T with:
% T.world, T.pO2, T.anoxia

worlds = categories(T.world);
pO2_vals = unique(T.pO2);

nW = length(worlds);
nO2 = length(pO2_vals);

% Preallocate
meanA = zeros(nW, nO2);
stdA  = zeros(nW, nO2);

%% -----------------------------
% CALCULATE STATS
% ------------------------------
for w = 1:nW
    Tw = T(T.world == worlds{w}, :);
    
    for i = 1:nO2
        idx = Tw.pO2 == pO2_vals(i);
        
        meanA(w,i) = mean(Tw.anoxia(idx));
        stdA(w,i)  = std(Tw.anoxia(idx));
    end
end

%% -----------------------------
% SAVE SUPPLEMENTARY TABLE 4
% Standard deviation of shelf anoxia by world and pO2
% ------------------------------

% Convert matrix to long-format table
World_S4 = strings(nW*nO2,1);
pO2_S4   = zeros(nW*nO2,1);
SD_S4    = zeros(nW*nO2,1);

k = 0;

for w = 1:nW
    for i = 1:nO2

        k = k + 1;

        World_S4(k) = string(worlds{w});
        pO2_S4(k)   = pO2_vals(i);
        SD_S4(k)    = stdA(w,i);

    end
end

SMTable4 = table( ...
    World_S4, ...
    pO2_S4, ...
    SD_S4, ...
    'VariableNames', { ...
        'World', ...
        'pO2_PAL', ...
        'Anoxia_SD_pct'});

writetable(SMTable4, ...
    ['PLOTS/Table_S4_AnoxiaSD_by_pO2_' str_date '.csv']);

disp(SMTable4)

%% -----------------------------
% PLOT
% ------------------------------
figure; hold on

% Color-blind friendly colors for worlds
colors = [
    0.0 0.45 0.7;   % blue → equator
    0.0 0.6 0.5;    % green → meridional
    0.8 0.2 0.2     % red → polar
];

for w = 1:nW
    
    errorbar(pO2_vals, meanA(w,:), stdA(w,:), 'o-', ...
        'Color', colors(w,:), ...
        'MarkerFaceColor', colors(w,:), ...
        'LineWidth', 1.5, ...
        'MarkerSize', 6);
end

% Formatting
xlabel('pO_2 (% PAL)')
ylabel('Shelf anoxia (%)')
title('Mean and variability of shelf anoxia vs pO_2')

legend(worlds, 'Location', 'northeast')
box on
set(gca, 'FontSize', 12)

xlim([min(pO2_vals) max(pO2_vals)])
ylim([0 100])


%% -----------------------------
% GLOBAL PARAMETER IMPORTANCE
% (main effects + interaction error bars + total interaction bar)
% ------------------------------

terms = results.global.Term;
perc  = results.global.PercentContribution;

% Parameters
params = ["world","logpCO2","pO2","sink"];
labels = {'World','CO_2','O_2','Sink','Interactions'};

nP = length(params);

main_vals  = zeros(nP,1);
total_vals = zeros(nP,1);

for i = 1:nP
    
    % Main effect
    idx_main = strcmp(terms, params(i));
    main_vals(i) = sum(perc(idx_main));
    
    % Total effect (main + interactions)
    idx_total = contains(terms, params(i));
    total_vals(i) = sum(perc(idx_total));
end

% Interaction-only contribution per parameter (for error bars)
err = total_vals - main_vals;

% Total interaction contribution (5th bar)
is_interaction = contains(terms, ':');
interaction_val = sum(perc(is_interaction));

% Combine values
vals = [main_vals; interaction_val];

%% -----------------------------
% PLOT
% ------------------------------

fig01 = figure;
b = bar(vals);
hold on

% Color-blind friendly palette
b.CData = [
    0.9 0.6 0.0;    % orange → world
    0.0 0.45 0.7;   % blue → CO2
    0.8 0.47 0.65;  % purple/pink → O2
    0.0 0.6 0.5;    % bluish green → sinking
    0.35 0.35 0.35  % dark grey → interactions
];

% ---- Error bars (ONLY for first 4 parameters)
er = errorbar(1:nP, main_vals, zeros(size(err)), err, ...
    'k.', 'LineWidth', 1.5);

% Axis formatting
set(gca, 'XTick', 1:length(vals), 'XTickLabel', labels)
ylabel('% variance explained')
%title('Global parameter importance')
box on
set(gca, 'FontSize', 12)
b.FaceColor = 'flat';   % enable per-bar coloring

% ---- Labels ----
for i = 1:nP
    
    % Main effect (bar)
    text(i, main_vals(i) - 3, sprintf('%.1f', main_vals(i)), ...
        'HorizontalAlignment', 'center', 'FontSize', 10);
    
    % Total effect (top of error bar)
    text(i, total_vals(i) + 2, sprintf('%.1f', total_vals(i)), ...
        'HorizontalAlignment', 'center', ...
        'FontSize', 10, 'Color', [0.3 0.3 0.3]);
end

% Label for interaction bar
text(nP+1, interaction_val - 3, sprintf('%.1f', interaction_val), ...
    'HorizontalAlignment', 'center', 'FontSize', 10, 'Color', 'white');

% ylim([0 max([total_vals; interaction_val])*1.25])
ylim([0 72])
print(fig01,'-dpdf', ['PLOTS/01_GLOBAL_PARAMETER_IMPORTANCE_interactions_' str_date '.pdf']);
print(fig01, '-dsvg', ['PLOTS/01_GLOBAL_PARAMETER_IMPORTANCE_interactions_' str_date '.svg']);




%% -----------------------------
% GROUPED BAR PLOT PER WORLD
% ------------------------------

worlds = fieldnames(results.per_world);
% Swap 1st and 2nd
temp = worlds{1};
worlds{1} = worlds{2};
worlds{2} = temp;

% Extract parameter names (assumed same for all worlds)
param_names = results.per_world.(worlds{1}).Parameter;

% Build data matrix: rows = worlds, columns = parameters
data = zeros(length(worlds), length(param_names));

for w = 1:length(worlds)
    tbl = results.per_world.(worlds{w});
    data(w, :) = tbl.PercentContribution';
end

fig02 = figure;
b = bar(data, 'grouped');
b(1).FaceColor = [0.0 0.45 0.7]; % pCO2
b(2).FaceColor = [0.8 0.47 0.65]; % pO2
b(3).FaceColor = [0.0 0.6 0.5]; % sink


% Axis formatting
set(gca, 'XTick', 1:length(worlds), 'XTickLabel', worlds)
ylabel('% variance explained')
% title('Parameter importance by world')
legend(param_names, 'Location', 'northwest', 'Orientation', 'horizontal')
box on
set(gca, 'FontSize', 12)

% Add value labels (1 decimal)
for p = 1:length(b)
    x = b(p).XEndPoints;
    y = b(p).YEndPoints;
    
    for i = 1:length(y)
        if y(i) > 0.5   % avoid clutter for tiny values
            text(x(i), y(i) + 2.5, sprintf('%.1f', y(i)), ...
                'HorizontalAlignment', 'center', ...
                'FontSize', 9);
        end
    end
end

ylim([0 max(data(:))*1.2])
print(fig02, '-dsvg', ['PLOTS/02_GROUPED_BAR_PLOT_PER_WORLD_' str_date '.svg']);
print(fig02,'-dpdf', ['PLOTS/02_GROUPED_BAR_PLOT_PER_WORLD_' str_date '.pdf']);

%% -----------------------------
% SENSITIVITY METRICS PER WORLD
% ------------------------------

worlds = categories(T.world);

nW = length(worlds);

minA   = zeros(nW,1);
maxA   = zeros(nW,1);
rangeA = zeros(nW,1);
CV     = zeros(nW,1);

pO2_importance     = zeros(nW,1);
sink_importance    = zeros(nW,1);
pCO2_importance    = zeros(nW,1);

for w = 1:nW

    % ---------------------------------------------------------
    % Anoxia range and coefficient of variation
    % ---------------------------------------------------------

    Tw = T(T.world == worlds{w}, :);

    minA(w)   = min(Tw.anoxia);
    maxA(w)   = max(Tw.anoxia);
    rangeA(w) = maxA(w) - minA(w);
    CV(w)     = std(Tw.anoxia) / mean(Tw.anoxia);

    % ---------------------------------------------------------
    % Parameter importance from sensitivity analysis
    % ---------------------------------------------------------

    tbl = results.per_world.(worlds{w});

    pO2_importance(w) = ...
        tbl.PercentContribution(strcmp(tbl.Parameter,'pO2'));

    sink_importance(w) = ...
        tbl.PercentContribution(strcmp(tbl.Parameter,'sink'));

    pCO2_importance(w) = ...
        tbl.PercentContribution(strcmp(tbl.Parameter,'logpCO2'));

end

%% -----------------------------
% SAVE MANUSCRIPT TABLE 1
% ------------------------------

Table1 = table( ...
    string(worlds), ...
    minA, ...
    maxA, ...
    rangeA, ...
    CV, ...
    pO2_importance, ...
    sink_importance, ...
    pCO2_importance, ...
    'VariableNames', { ...
        'World', ...
        'Min_Anoxia_pct', ...
        'Max_Anoxia_pct', ...
        'Anoxia_Range_pct', ...
        'Coefficient_of_Variation', ...
        'pO2_importance_pct', ...
        'Sinking_importance_pct', ...
        'pCO2_importance_pct'});

writetable(Table1, ...
    ['PLOTS/Table1_PerWorldSensitivity_' str_date '.csv']);

disp(Table1)

%% -----------------------------
% PLOT
% ------------------------------

fig03 = figure;

% ---- Panel 1: Range ----
subplot(1,2,1)
b1 = bar(rangeA);

set(gca, 'XTick', 1:nW, 'XTickLabel', worlds)
ylabel('\Delta Anoxia')
title('Sensitivity (Range)')
box on
set(gca, 'FontSize', 12)

% Labels
for i = 1:nW
    text(i, rangeA(i) + max(rangeA)*0.03, sprintf('%.2f', rangeA(i)), ...
        'HorizontalAlignment', 'center', 'FontSize', 10);
end

ylim([0 max(rangeA)*1.2])

% ---- Panel 2: CV ----
subplot(1,2,2)
b2 = bar(CV);

set(gca, 'XTick', 1:nW, 'XTickLabel', worlds)
ylabel('Coefficient of Variation (CV)')
title('Normalized Sensitivity')
box on
set(gca, 'FontSize', 12)

% Labels
for i = 1:nW
    text(i, CV(i) + max(CV)*0.03, sprintf('%.2f', CV(i)), ...
        'HorizontalAlignment', 'center', 'FontSize', 10);
end


ylim([0 max(CV)*1.2])

%% -----------------------------
% Optional: highlight polar world
% ------------------------------
[~, idx_polar] = ismember('polar', worlds);

b1.FaceColor = 'flat';
b1.CData(idx_polar,:) = [0.8 0.2 0.2];

b2.FaceColor = 'flat';
b2.CData(idx_polar,:) = [0.8 0.2 0.2];

% print(fig03,'-dpdf', ['PLOTS/03_SENSITIVITY_METRICS_PER_WORLD_' str_date '.pdf'], '-painters');


if false
    
    

%% Anoxia vs sinking rate (per world)
%% Assumes table T with columns:
% T.world  (categorical or string)
% T.pO2    (numeric: 20,30,40,50,75,100)
% T.pCO2   (numeric: 1,2,4,8)
% T.sink   (numeric: 20,40,60,80,100)
% T.anoxia (%)

worlds = categories(T.world);

pO2_vals  = unique(T.pO2);
pCO2_vals = unique(T.pCO2);

%% Base colors for pO2 (color-blind friendly)
base_colors = [
    0.0 0.45 0.7;   % blue
    0.8 0.47 0.65;  % purple
    0.9 0.6 0.0;    % orange
    0.0 0.6 0.5;    % green
    0.35 0.7 0.9;   % light blue
    0.95 0.9 0.25   % yellow
];

%% Lightness scaling for pCO2 (1 → dark, 8 → light)
light_factors = linspace(1.0, 0.4, length(pCO2_vals));

%% -----------------------------
% LOOP OVER WORLDS
% ------------------------------
for w = 1:length(worlds)
    
    figure;
    hold on
    
    Tw = T(T.world == worlds{w}, :);
    
    for i = 1:length(pO2_vals)
        for j = 1:length(pCO2_vals)
            
            % Subset
            idx = Tw.pO2 == pO2_vals(i) & Tw.pCO2 == pCO2_vals(j);
            data = Tw(idx,:);
            
            % Sort by sinking rate (important for lines)
            [sink_sorted, sort_idx] = sort(data.sink);
            anox_sorted = data.anoxia(sort_idx);
            
            % Color: base color modified by pCO2
            c = base_colors(i,:) * light_factors(j);
            
            % Plot
            plot(sink_sorted, anox_sorted, '-o', ...
                'Color', c, ...
                'LineWidth', 1.2, ...
                'MarkerSize', 4, ...
                'MarkerFaceColor', c);
        end
    end
    
    % Formatting
    xlabel('Sinking rate (%)')
    ylabel('Shelf anoxia (%)')
    title(sprintf('World: %s', worlds{w}))
    
    box on
    set(gca, 'FontSize', 12)
    
    % Optional: consistent axes
    xlim([min(T.sink) max(T.sink)])
    ylim([0 100])
end


%% -----------------------------
% WORLD SENSITIVITY COMPARISON
% ------------------------------

worlds = fieldnames(results.world_variance);

vals = zeros(length(worlds),1);

for w = 1:length(worlds)
    vals(w) = results.world_variance.(worlds{w});
end

figure;
bar(vals)

% Axis formatting
set(gca, 'XTick', 1:length(worlds), 'XTickLabel', worlds)
ylabel('Variance of anoxia')
title('Sensitivity of benthic anoxia by world')
box on
set(gca, 'FontSize', 12)

% Add value labels
for i = 1:length(vals)
    text(i, vals(i) + max(vals)*0.02, sprintf('%.2f', vals(i)), ...
        'HorizontalAlignment', 'center', ...
        'FontSize', 10);
end

ylim([0 max(vals)*1.2])




    
    %% -----------------------------
    % GLOBAL PARAMETER IMPORTANCE
    % ------------------------------

    params = results.parameter_importance.Parameter;
    vals   = results.parameter_importance.PercentContribution;

    figure;
    bar(vals)

    % Axis formatting
    set(gca, 'XTick', 1:length(params), 'XTickLabel', params)
    ylabel('% variance explained')
    title('Global parameter importance')
    box on

    % Add value labels (1 decimal)
    for i = 1:length(vals)
        text(i, vals(i) + 1, sprintf('%.1f', vals(i)), ...
            'HorizontalAlignment', 'center', ...
            'FontSize', 10);
    end

    ylim([0 max(vals)*1.2])

    %% -----------------------------
    % STACKED BAR PLOT PER WORLD
    % ------------------------------

    worlds = fieldnames(results.per_world);

    % Extract values in consistent order
    param_names = results.per_world.(worlds{1}).Parameter;

    data = zeros(length(worlds), length(param_names));

    for w = 1:length(worlds)
        tbl = results.per_world.(worlds{w});
        data(w, :) = tbl.PercentContribution';
    end

    figure;
    b = bar(data, 'stacked');

    % Axis formatting
    set(gca, 'XTick', 1:length(worlds), 'XTickLabel', worlds)
    ylabel('% variance explained')
    title('Parameter importance by world')
    legend(param_names, 'Location', 'northoutside', 'Orientation', 'horizontal')
    box on

    % Add labels inside stacks
    for w = 1:size(data,1)
        cumulative = 0;
        for p = 1:size(data,2)
            val = data(w,p);

            if val > 1   % avoid cluttering tiny values
                y_pos = cumulative + val/2;
                text(w, y_pos, sprintf('%.1f', val), ...
                    'HorizontalAlignment', 'center', ...
                    'FontSize', 9, 'Color', 'k');
            end

            cumulative = cumulative + val;
        end
    end

    ylim([0 100])
end