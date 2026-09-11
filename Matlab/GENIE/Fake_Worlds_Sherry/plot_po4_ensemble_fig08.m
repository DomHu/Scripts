%% ============================================================
% PO4 ensemble figure
%
% TOP:
%   (a) meridional world
%   (b) equator world
%   (c) polar world
%
%   x = PO4 inventory
%   lines = atmospheric pO2
%   each point averaged across sinking rate and pCO2
%
% BOTTOM:
%   (d) variance decomposition for 540-member PO4 ensemble
%
% No sensitivity analysis is run here.
% All variance results are read from saved CSV files.
% ============================================================

clear
close all
clc


%% ============================================================
% PATHS
% ============================================================

PLOT_DIR = ...
    '/home/domhu/Documents/Projects/07_Sherry_FakeWorlds/MATLAB_FromSherryGoogle/muffinplot/PLOTS';

FILE_DATA = fullfile(PLOT_DIR, ...
    'BWanox_PO4ensemble_540.csv');

FILE_VAR = fullfile(PLOT_DIR, ...
    'PO4_GlobalVarianceContributions_260904.csv');

FILE_SUMMARY = fullfile(PLOT_DIR, ...
    'PO4_ParameterSummary_260904.csv');


%% ============================================================
% READ DATA
% ============================================================

T = readtable(FILE_DATA);

V = readtable(FILE_VAR);
S = readtable(FILE_SUMMARY);


%% ============================================================
% CLEAN WORLD NAMES
% ============================================================

world_names = string(T.World);

world_names(world_names == "100000000000000") = "equator";
world_names(world_names == "1e14")             = "equator";
world_names(world_names == "np14")             = "polar";
world_names(world_names == "pp14")             = "meridional";

T.world = categorical(world_names);


%% ============================================================
% PARAMETER LEVELS
% ============================================================

PO4_levels = sort(unique(T.PO4_xPOL));
pO2_levels = sort(unique(T.pO2_PAL));

worlds = {'meridional','equator','polar'};

world_titles = { ...
    '''meridional'' world', ...
    '''equator'' world', ...
    '''polar'' world'};


%% ============================================================
% COLOURS FOR pO2 CURVES
% Similar progression to current manuscript figures
% ============================================================

cols = [ ...
    0.90 0.25 0.07;   % 0.2 PAL
    0.95 0.50 0.05;   % 0.3 PAL
    0.55 0.68 0.16;   % 0.4 PAL
    0.10 0.58 0.72;   % 0.5 PAL
    0.18 0.38 0.78;   % 0.75 PAL
    0.55 0.23 0.65];  % 1 PAL


%% ============================================================
% LOG2-SPACED PO4 AXIS
% ============================================================

x = log2(PO4_levels);


%% ============================================================
% FIGURE
% ============================================================

figure('Units','centimeters', ...
       'Position',[2 2 24 15], ...
       'Color','w');


%% ------------------------------------------------------------
% Manual axes positions
%
% [left bottom width height]
% ------------------------------------------------------------

axpos = [ ...
    0.07  0.57  0.245  0.34;   % a
    0.375 0.57  0.245  0.34;   % b
    0.680 0.57  0.245  0.34];  % c

panel_labels = {'(a)','(b)','(c)'};


%% ============================================================
% TOP THREE PANELS
% ============================================================

for w = 1:3

    ax = axes('Position',axpos(w,:));
    hold(ax,'on');


    %% --------------------------------------------------------
    % Select world
    % ---------------------------------------------------------

    idx_world = string(T.world) == worlds{w};


    %% --------------------------------------------------------
    % Plot one mean curve per pO2 level
    % ---------------------------------------------------------

    for j = 1:length(pO2_levels)

        ymean = nan(size(PO4_levels));

        for i = 1:length(PO4_levels)

            idx = idx_world & ...
                  T.pO2_PAL  == pO2_levels(j) & ...
                  T.PO4_xPOL == PO4_levels(i);

            % Average over:
            % 3 sinking rates x 2 pCO2 levels = 6 simulations
            ymean(i) = mean(T.BWanox(idx),'omitnan');

        end

        plot(ax,x,ymean, ...
            '-o', ...
            'Color',cols(j,:), ...
            'LineWidth',1.6, ...
            'MarkerSize',5, ...
            'MarkerFaceColor',cols(j,:));

    end


    %% --------------------------------------------------------
    % Formatting
    % ---------------------------------------------------------

    xlim(ax,[min(x) max(x)])
    ylim(ax,[0 100])

    xticks(ax,x)
    xticklabels(ax,{'0.1','0.25','0.5','1','2'})

    yticks(ax,0:20:100)

    xlabel(ax,'PO_4 inventory (POL)', ...
        'FontSize',11)
    if(w == 1)
        ylabel(ax,'% Anoxic Shelf (by area)', ...
            'FontSize',11)
    end
    title(ax,world_titles{w}, ...
        'FontWeight','normal', ...
        'FontSize',13)

    box(ax,'on')

    ax.FontSize = 9;
    ax.LineWidth = 0.75;
    ax.TickDir = 'out';
    ax.Layer = 'top';


    %% --------------------------------------------------------
    % Panel label
    % ---------------------------------------------------------

    text(ax,-0.20,1.10,panel_labels{w}, ...
        'Units','normalized', ...
        'FontSize',14, ...
        'FontWeight','normal');

end


%% ============================================================
% LEGEND
% Put legend inside polar panel, as in current draft
% ============================================================

axes(findobj(gcf,'Type','axes','-and', ...
    'Position',axpos(3,:)));

legend({ ...
    '0.2 PAL pO_2', ...
    '0.3 PAL pO_2', ...
    '0.4 PAL pO_2', ...
    '0.5 PAL pO_2', ...
    '0.75 PAL pO_2', ...
    '1 PAL pO_2'}, ...
    'Location','northwest', ...
    'Box','on', ...
    'FontSize',6);


%% ============================================================
% PANEL D
% Variance decomposition for 540-member PO4 ensemble
% ============================================================

ax4 = axes('Position',[0.22 0.10 0.56 0.31]);
hold(ax4,'on');


%% ------------------------------------------------------------
% Extract main effects, interaction contributions,
% and total importance from ParameterSummary
% ------------------------------------------------------------

summary_params = string(S.Parameter);

plot_order = ["world","logpCO2","pO2","sink","logPO4"];

main_values        = nan(1,5);
interaction_values = nan(1,5);
total_values       = nan(1,5);

for i = 1:5

    idx = summary_params == plot_order(i);

    main_values(i)        = S.MainEffect_pct(idx);
    interaction_values(i) = S.Interactions_pct(idx);
    total_values(i)       = S.TotalImportance_pct(idx);

end


%% ------------------------------------------------------------
% Total contribution of ALL interaction terms
%
% This must come from GlobalVarianceContributions, because
% summing Interactions_pct above would count each pairwise
% interaction twice.
% ------------------------------------------------------------

terms = string(V.Term);

is_interaction = contains(terms,':');

interaction_total = ...
    sum(V.PercentContribution(is_interaction));


%% ------------------------------------------------------------
% Final bar heights
% ------------------------------------------------------------

bar_values = [main_values interaction_total];


%% ------------------------------------------------------------
% Colours
% Similar to Figure 7
% ------------------------------------------------------------

bar_cols = [ ...
    0.93 0.60 0.05;   % World
    0.00 0.45 0.70;   % CO2
    0.75 0.40 0.62;   % O2
    0.00 0.60 0.45;   % Sink
    0.50 0.30 0.70;   % PO4
    0.35 0.35 0.35];  % Interactions


%% ------------------------------------------------------------
% Plot bars
% ------------------------------------------------------------

for i = 1:length(bar_values)

    b = bar(ax4,i,bar_values(i),0.60);

    b.FaceColor = bar_cols(i,:);
    b.EdgeColor = [0.25 0.25 0.25];

end


%% ------------------------------------------------------------
% Add upper error bars representing interaction contribution
%
% Error bar top =
% MainEffect_pct + Interactions_pct =
% TotalImportance_pct
%
% Only for the five individual drivers.
% ------------------------------------------------------------

errorbar(ax4, ...
    1:5, ...
    main_values, ...
    zeros(1,5), ...
    interaction_values, ...
    'k', ...
    'LineStyle','none', ...
    'LineWidth',1.2, ...
    'CapSize',8);


%% ------------------------------------------------------------
% Put MAIN-EFFECT values on/in bars
% Use two decimals for very small contributions (<0.1%)
% ------------------------------------------------------------

for i = 1:length(bar_values)

    % Number format
    if bar_values(i) < 0.1
        label_str = sprintf('%.2f',bar_values(i));
    else
        label_str = sprintf('%.1f',bar_values(i));
    end

    % Label position
    if bar_values(i) > 3

        text(ax4,i,bar_values(i)-1.5, ...
            label_str, ...
            'HorizontalAlignment','center', ...
            'VerticalAlignment','top', ...
            'FontSize',8);

    else

        text(ax4,i,bar_values(i)+0.5, ...
            label_str, ...
            'HorizontalAlignment','center', ...
            'VerticalAlignment','bottom', ...
            'FontSize',8);

    end

end


%% ------------------------------------------------------------
% Put TOTAL-IMPORTANCE values above error bars
% ------------------------------------------------------------

for i = 1:5

    text(ax4,i, ...
        total_values(i) + 1.5, ...
        sprintf('%.1f',total_values(i)), ...
        'HorizontalAlignment','center', ...
        'VerticalAlignment','bottom', ...
        'FontSize',8, ...
        'Color',[0.35 0.35 0.35]);

end


%% ------------------------------------------------------------
% Axis formatting
% ------------------------------------------------------------

xlim(ax4,[0.4 6.6])

xticks(ax4,1:6)

xticklabels(ax4,{ ...
    'World', ...
    'CO_2', ...
    'O_2', ...
    'Sink', ...
    'PO_4', ...
    'Interactions'})

ylabel(ax4,'% variance explained', ...
    'FontSize',11)

ylim(ax4,[0 60])

box(ax4,'on')

ax4.FontSize = 9;
ax4.LineWidth = 0.75;
ax4.TickDir = 'out';
ax4.Layer = 'top';


%% ------------------------------------------------------------
% Panel label
% ------------------------------------------------------------

text(ax4,-0.12,1.04,'(d)', ...
    'Units','normalized', ...
    'FontSize',14, ...
    'FontWeight','normal');


%% ============================================================
% EXPORT
% ============================================================

print('-depsc', fullfile(PLOT_DIR,'Fig08_PO4_anoxia_by_world_and_variance.eps'));
print('-dpng', fullfile(PLOT_DIR,'Fig08_PO4_anoxia_by_world_and_variance.png'));

% exportgraphics(gcf, ...
%     fullfile(PLOT_DIR, ...
%     'PO4_anoxia_by_world_and_variance.png'), ...
%     'Resolution',300);
% 
% exportgraphics(gcf, ...
%     fullfile(PLOT_DIR, ...
%     'PO4_anoxia_by_world_and_variance.pdf'), ...
%     'ContentType','vector');