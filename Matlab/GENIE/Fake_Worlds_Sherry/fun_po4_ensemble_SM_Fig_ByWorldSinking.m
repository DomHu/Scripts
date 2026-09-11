%% ============================================================
% SM FIGURE:
% PO4 response separated by world and sinking rate
%
% Columns:
%   meridional | equator | polar
%
% Rows:
%   0.2x | 0.6x | 1x modern sinking rate
%
% Lines:
%   atmospheric pO2
%
% Each point is averaged across the two pCO2 levels.
% ============================================================

clear
close all
clc


%% ============================================================
% PATH
% ============================================================

PLOT_DIR = ...
    '/home/domhu/Documents/Projects/07_Sherry_FakeWorlds/MATLAB_FromSherryGoogle/muffinplot/PLOTS';

FILE = fullfile(PLOT_DIR, ...
    'BWanox_PO4ensemble_540.csv');

T = readtable(FILE);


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

PO4_levels  = sort(unique(T.PO4_xPOL));
pO2_levels  = sort(unique(T.pO2_PAL));

% Only the three sinking rates used in the PO4 ensemble
sink_levels = [0.2 0.6 1.0];

worlds = {'meridional','equator','polar'};

world_titles = { ...
    '''meridional'' world', ...
    '''equator'' world', ...
    '''polar'' world'};


%% ============================================================
% COLOURS FOR pO2
% Same colour progression as main PO4 figure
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
       'Position',[2 2 19 20], ...
       'Color','w');


%% ------------------------------------------------------------
% Manual subplot positions
%
% [left bottom width height]
% ------------------------------------------------------------

lefts   = [0.08 0.375 0.67];
bottoms = [0.69 0.385 0.08];

panel_width  = 0.245;
panel_height = 0.225;

panel_labels = { ...
    '(a)','(b)','(c)', ...
    '(d)','(e)','(f)', ...
    '(g)','(h)','(i)'};

panel_count = 0;


%% ============================================================
% LOOP OVER SINKING RATE AND WORLD
% ============================================================

for r = 1:length(sink_levels)

    for w = 1:length(worlds)

        panel_count = panel_count + 1;

        ax = axes('Position',[ ...
            lefts(w), ...
            bottoms(r), ...
            panel_width, ...
            panel_height]);

        hold(ax,'on');


        %% ----------------------------------------------------
        % Select world + sinking rate
        % -----------------------------------------------------

        idx_base = ...
            string(T.world) == worlds{w} & ...
            T.SR_xModern == sink_levels(r);


        %% ----------------------------------------------------
        % Plot one line for each pO2 level
        % -----------------------------------------------------

        for j = 1:length(pO2_levels)

            ymean = nan(size(PO4_levels));

            for i = 1:length(PO4_levels)

                idx = idx_base & ...
                      T.pO2_PAL  == pO2_levels(j) & ...
                      T.PO4_xPOL == PO4_levels(i);

                % Average across the two pCO2 levels
                ymean(i) = mean(T.BWanox(idx),'omitnan');

            end

            plot(ax,x,ymean, ...
                '-o', ...
                'Color',cols(j,:), ...
                'LineWidth',1.3, ...
                'MarkerSize',3.5, ...
                'MarkerFaceColor',cols(j,:));

        end


        %% ----------------------------------------------------
        % AXIS FORMATTING
        % -----------------------------------------------------

        xlim(ax,[min(x) max(x)])
        ylim(ax,[0 100])

        xticks(ax,x)
        xticklabels(ax,{'0.1','0.25','0.5','1','2'})

        yticks(ax,0:20:100)

        box(ax,'on')

        ax.FontSize = 8;
        ax.LineWidth = 0.65;
        ax.TickDir = 'out';
        ax.Layer = 'top';


        %% ----------------------------------------------------
        % X labels only on bottom row
        % -----------------------------------------------------

        if r == length(sink_levels)

            xlabel(ax,'PO_4 inventory (POL)', ...
                'FontSize',9);

        end


        %% ----------------------------------------------------
        % Y labels only on left column
        % -----------------------------------------------------

        if w == 1

            ylabel(ax,'% Anoxic Shelf (by area)', ...
                'FontSize',9);

        end


        %% ----------------------------------------------------
        % WORLD TITLES only above top row
        % -----------------------------------------------------

        if r == 1

            title(ax,world_titles{w}, ...
                'FontWeight','normal', ...
                'FontSize',12);

        end


        %% ----------------------------------------------------
        % PANEL LABEL
        % -----------------------------------------------------

        text(ax,-0.20,1.1,panel_labels{panel_count}, ...
            'Units','normalized', ...
            'FontSize',11, ...
            'FontWeight','normal');


        %% ----------------------------------------------------
        % SINKING-RATE LABEL
        %
        % Put on right side of each row
        % -----------------------------------------------------

        if w == 3

            if sink_levels(r) == 1
                sink_label = '1x sinking rate';
            else
                sink_label = ...
                    sprintf('%.1fx sinking rate',sink_levels(r));
            end

            text(ax,1.07,0.5,sink_label, ...
                'Units','normalized', ...
                'Rotation',90, ...
                'HorizontalAlignment','center', ...
                'VerticalAlignment','middle', ...
                'FontSize',10);
            
        end
        
        %% ----------------------------------------------------
        % LEGEND only in top-left panel
        % -----------------------------------------------------
        
        if r == 1 && w == 1
            
            legend(ax,{ ...
                '0.2 PAL pO_2', ...
                '0.3 PAL pO_2', ...
                '0.4 PAL pO_2', ...
                '0.5 PAL pO_2', ...
                '0.75 PAL pO_2', ...
                '1 PAL pO_2'}, ...
                'Location','northwest', ...
                'Box','on', ...
                'FontSize',6);
            
        end

    end
end



%% ============================================================
% EXPORT
% ============================================================

print('-depsc', fullfile(PLOT_DIR,'SM_Fig_PO4_anoxia_by_world_and_sinking.eps'));
print('-dpng', fullfile(PLOT_DIR,'SM_Fig_PO4_anoxia_by_world_and_sinking.png'));

