%% ============================================================
% PO4 sensitivity: mean anoxia vs PO4 for each world
% Lines = atmospheric pO2
% Averaged across sinking rate and pCO2
% ============================================================

clear
close all
clc

%% ------------------------------------------------------------
% Paths
% ------------------------------------------------------------

PLOT_DIR = ...
    '/home/domhu/Documents/Projects/07_Sherry_FakeWorlds/MATLAB_FromSherryGoogle/muffinplot/PLOTS';

FILE = fullfile(PLOT_DIR,'BWanox_PO4ensemble_540.csv');

T = readtable(FILE);

%% ------------------------------------------------------------
% Clean world names
% ------------------------------------------------------------

world_names = string(T.World);

% Excel/readtable may interpret 1e14 as a number
world_names(world_names == "100000000000000") = "equator";
world_names(world_names == "1e14")             = "equator";
world_names(world_names == "np14")             = "polar";
world_names(world_names == "pp14")             = "meridional";

T.world = categorical(world_names);

%% ------------------------------------------------------------
% Parameter levels
% ------------------------------------------------------------

PO4_levels = sort(unique(T.PO4_xPOL));
pO2_levels = sort(unique(T.pO2_PAL));

worlds = {'meridional','equator','polar'};

world_titles = { ...
    '''meridional'' world', ...
    '''equator'' world', ...
    '''polar'' world'};

%% ------------------------------------------------------------
% Colours
%
% Similar progression to your existing figures:
% low pO2 = warm colour
% high pO2 = purple
% ------------------------------------------------------------

cols = [ ...
    0.90 0.30 0.10;   % 0.2 PAL
    0.95 0.55 0.10;   % 0.3 PAL
    0.55 0.70 0.20;   % 0.4 PAL
    0.15 0.60 0.75;   % 0.5 PAL
    0.20 0.40 0.80;   % 0.75 PAL
    0.55 0.25 0.65];  % 1 PAL

%% ------------------------------------------------------------
% Use log2 spacing for PO4
% but retain actual PO4 values as tick labels
% ------------------------------------------------------------

x = log2(PO4_levels);

%% ============================================================
% FIGURE
% ============================================================

figure('Units','centimeters', ...
       'Position',[2 2 24 7], ...
       'Color','w');

tiledlayout(1,3, ...
    'TileSpacing','compact', ...
    'Padding','compact');

for w = 1:length(worlds)

    nexttile
    hold on

    %% --------------------------------------------------------
    % Select world
    % ---------------------------------------------------------

    idx_world = string(T.world) == worlds{w};

    %% --------------------------------------------------------
    % Plot one curve for each pO2 level
    % ---------------------------------------------------------

    for j = 1:length(pO2_levels)

        ymean = nan(size(PO4_levels));

        for i = 1:length(PO4_levels)

            idx = idx_world & ...
                  T.pO2_PAL == pO2_levels(j) & ...
                  T.PO4_xPOL == PO4_levels(i);

            % Average across:
            % 3 sinking rates x 2 pCO2 levels = 6 simulations
            ymean(i) = mean(T.BWanox(idx),'omitnan');

        end

        plot(x, ymean, ...
            '-o', ...
            'Color',cols(j,:), ...
            'LineWidth',1.5, ...
            'MarkerSize',4, ...
            'MarkerFaceColor',cols(j,:), ...
            'DisplayName',sprintf('%.2g PAL pO_2',pO2_levels(j)));

    end

    %% --------------------------------------------------------
    % Axes formatting
    % ---------------------------------------------------------

    xlim([min(x) max(x)])
    ylim([0 100])

    xticks(x)
    xticklabels({'0.1','0.25','0.5','1','2'})

    yticks(0:20:100)

    xlabel('PO_4 inventory (POL)')
    ylabel('% Anoxic Shelf (by area)')

    title(world_titles{w}, ...
        'FontWeight','normal', ...
        'FontSize',15)

    box on

    ax = gca;
    ax.FontSize = 9;
    ax.LineWidth = 0.75;
    ax.TickDir = 'out';
    ax.Layer = 'top';

    %% --------------------------------------------------------
    % Panel labels
    % ---------------------------------------------------------

    panel_labels = {'(a)','(b)','(c)'};

    text(-0.22,1.04,panel_labels{w}, ...
        'Units','normalized', ...
        'FontSize',13, ...
        'FontWeight','normal');

end

%% ------------------------------------------------------------
% Legend
% ------------------------------------------------------------

lgd = legend( ...
    '0.2 PAL pO_2', ...
    '0.3 PAL pO_2', ...
    '0.4 PAL pO_2', ...
    '0.5 PAL pO_2', ...
    '0.75 PAL pO_2', ...
    '1 PAL pO_2', ...
    'FontSize',6);
lgd.Location = 'northwest';

%% ------------------------------------------------------------
% Export
% ------------------------------------------------------------
print('-depsc', fullfile(PLOT_DIR,'PO4_anoxia_by_world_pO2_mean.pdf'));
print('-dpng', fullfile(PLOT_DIR,'PO4_anoxia_by_world_pO2_mean.png'));

% exportgraphics(gcf, ...
%     fullfile(PLOT_DIR,'PO4_anoxia_by_world_pO2_mean.png'), ...
%     'Resolution',300);
% 
% exportgraphics(gcf, ...
%     fullfile(PLOT_DIR,'PO4_anoxia_by_world_pO2_mean.pdf'), ...
%     'ContentType','vector');
% 
