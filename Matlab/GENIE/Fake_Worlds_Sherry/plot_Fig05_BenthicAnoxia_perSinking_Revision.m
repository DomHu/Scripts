%% ============================================================
% Recreate Figure 5 from the 360-member ensemble
%
% Columns:
%   meridional | equator | polar
%
% Rows:
%   0.2x | 0.4x | 0.6x | 0.8x | 1x sinking rate
%
% Within each panel:
%   four lines = 1x, 2x, 4x, 8x pCO2
%
% Grey shaded polygon:
%   full min-max range of all 120 experiments in that world
%   at each atmospheric pO2 level
%
% Input files:
%   POINTS_anoxSHELF_[world]_[CO2]xCO2_anox05_Bremen.dat
%
% Each file:
%   rows    = pO2:    0.2, 0.3, 0.4, 0.5, 0.75, 1.0 PAL
%   columns = sinking 0.2, 0.4, 0.6, 0.8, 1.0 x modern
% ============================================================

clear
close all
clc


%% ============================================================
% DATA DIRECTORY
% ============================================================

DATA_DIR = ...
    '/home/domhu/Documents/Projects/07_Sherry_FakeWorlds/Manuscript/02_1stRevision/Tables_Matlab_output/360_ensemble/Anoxic_shelf_05';
PLOT_DIR = '/home/domhu/Documents/Projects/07_Sherry_FakeWorlds/figures/1st_Revision';


%% ============================================================
% PARAMETER LEVELS
% ============================================================

world_codes = {'pp14','1e14','np14'};

world_titles = { ...
    '''meridional'' world', ...
    '''equator'' world', ...
    '''polar'' world'};

co2_levels = [1 2 4 8];

pO2_levels = [0.2 0.3 0.4 0.5 0.75 1.0];

sink_levels = [0.2 0.4 0.6 0.8 1.0];


%% ============================================================
% SINKING-RATE COLOURS
%
% Same colours as Fig. 4
% ============================================================

sink_cols = [ ...
    0.8500 0.3250 0.0980;   % 0.2x
    0.9290 0.6940 0.1250;   % 0.4x
    0.4660 0.6740 0.1880;   % 0.6x
    0.0000 0.4470 0.7410;   % 0.8x
    0.4940 0.1840 0.5560];  % 1.0x


%% ============================================================
% pCO2 LIGHTNESS
%
% Darkest = 1x pCO2
% Lightest = 8x pCO2
% ============================================================

co2_alpha = [1.0 0.75 0.50 0.30];


%% ============================================================
% READ ALL 12 MATRICES FIRST
%
% DATA{world,CO2} is 6 x 5:
% rows = pO2
% cols = sinking rate
% ============================================================

DATA = cell(3,4);

for w = 1:3

    for c = 1:4

        fname = sprintf( ...
            'POINTS_anoxSHELF_%s_%dxCO2_anox05_Bremen.dat', ...
            world_codes{w}, ...
            co2_levels(c));

        fpath = fullfile(DATA_DIR,fname);


        if ~isfile(fpath)

            error('Could not find file:\n%s',fpath);

        end


        %% ----------------------------------------------------
        % Read file
        % -----------------------------------------------------

        fid = fopen(fpath,'r');

        if fid == -1
            error('Could not open file:\n%s',fpath);
        end

        % Skip first three header lines
        fgetl(fid);
        fgetl(fid);
        fgetl(fid);

        % Five numerical columns.
        % % is treated as comment marker.
        C = textscan(fid, ...
            '%f %f %f %f %f', ...
            'CommentStyle','%');

        fclose(fid);

        A = [C{1} C{2} C{3} C{4} C{5}];


        %% ----------------------------------------------------
        % Sanity check
        % -----------------------------------------------------

        if ~isequal(size(A),[6 5])

            error(['Unexpected matrix size in:\n%s\n' ...
                   'Expected 6x5, got %dx%d.'], ...
                   fpath,size(A,1),size(A,2));

        end

        DATA{w,c} = A;

    end

end


%% ============================================================
% CALCULATE FULL RANGE FOR EACH WORLD
%
% At each pO2:
% min/max across:
%   5 sinking rates x 4 pCO2 levels = 20 experiments
% ============================================================

world_min = nan(6,3);
world_max = nan(6,3);

for w = 1:3

    % Stack all four 6x5 CO2 matrices horizontally:
    %
    % 6 rows x 20 experiments
    %
    ALL = [];

    for c = 1:4
        ALL = [ALL DATA{w,c}];
    end

    world_min(:,w) = min(ALL,[],2);
    world_max(:,w) = max(ALL,[],2);

end


%% ============================================================
% FIGURE
% ============================================================

figure('Units','centimeters', ...
       'Position',[2 1 22 29], ...
       'Color','w');


%% ============================================================
% MANUAL PANEL POSITIONS
% ============================================================

lefts = [0.07 0.375 0.68];

bottoms = [ ...
    0.815 ...
    0.625 ...
    0.435 ...
    0.245 ...
    0.055];

panel_width  = 0.255;
panel_height = 0.155;


panel_labels = { ...
    '(a)','(b)','(c)', ...
    '(d)','(e)','(f)', ...
    '(g)','(h)','(i)', ...
    '(j)','(k)','(l)', ...
    '(m)','(n)','(o)'};

panel_count = 0;


%% ============================================================
% LOOP OVER SINKING RATE ROWS AND WORLD COLUMNS
% ============================================================

for s = 1:5

    for w = 1:3

        panel_count = panel_count + 1;


        %% ----------------------------------------------------
        % Create axes
        % -----------------------------------------------------

        ax = axes('Position',[ ...
            lefts(w), ...
            bottoms(s), ...
            panel_width, ...
            panel_height]);

        hold(ax,'on');


        %% ====================================================
        % SHADED FULL-RANGE POLYGON
        % =====================================================

        xx = [ ...
            pO2_levels ...
            fliplr(pO2_levels)];

        yy = [ ...
            world_max(:,w)' ...
            fliplr(world_min(:,w)')];

        fill(ax, ...
            xx, ...
            yy, ...
            [0.90 0.90 0.90], ...
            'EdgeColor','none', ...
            'FaceAlpha',0.55);


        %% ====================================================
        % PLOT FOUR pCO2 LINES
        % =====================================================

        for c = 1:4

            A = DATA{w,c};

            % Column s = this sinking rate
            y = A(:,s);


            %% ------------------------------------------------
            % Shade sinking-rate colour according to pCO2
            % -------------------------------------------------

            alpha = co2_alpha(c);

            this_col = ...
                alpha .* sink_cols(s,:) + ...
                (1-alpha) .* [1 1 1];


            %% ------------------------------------------------
            % Plot line + marker
            % -------------------------------------------------

            plot(ax, ...
                pO2_levels, ...
                y, ...
                '-o', ...
                'Color',this_col, ...
                'LineWidth',1.15, ...
                'MarkerSize',2.8, ...
                'MarkerFaceColor',this_col, ...
                'MarkerEdgeColor',this_col);

        end


        %% ====================================================
        % AXIS FORMATTING
        % =====================================================

        xlim(ax,[0.15 1.05])
        ylim(ax,[0 100])

        xticks(ax,pO2_levels)

        xticklabels(ax,{ ...
            '0.2','0.3','0.4','0.5','0.75','1.0'})

        yticks(ax,0:20:100)

        box(ax,'on')

        ax.FontSize  = 8;
        ax.LineWidth = 0.6;
        ax.TickDir   = 'out';
        ax.Layer     = 'top';


        %% ----------------------------------------------------
        % Only bottom row gets x-axis label
        % -----------------------------------------------------

        if s == 5

            xlabel(ax, ...
                'Atmospheric pO_2 (PAL)', ...
                'FontSize',9);

        end


        %% ----------------------------------------------------
        % Left-column y-axis label
        % -----------------------------------------------------

        if w == 1

            ylabel(ax, ...
                '% Anoxic Shelf (by area)', ...
                'FontSize',9);

        end


        %% ----------------------------------------------------
        % World titles only on top row
        % -----------------------------------------------------

        if s == 1

            title(ax, ...
                world_titles{w}, ...
                'FontWeight','normal', ...
                'FontSize',15);

        end


        %% ----------------------------------------------------
        % Panel label
        % -----------------------------------------------------
        
        text(ax,-0.20,1.04, ...
            panel_labels{panel_count}, ...
            'Units','normalized', ...
            'FontSize',11, ...
            'FontWeight','normal');
        
        %% ----------------------------------------------------
        % Sinking-rate row label on right side
        % -----------------------------------------------------
        
        if w == 3
            
            if sink_levels(s) == 1
                sink_label = '1.0 x sinking';
            else
                sink_label = sprintf('%.1f x sinking',sink_levels(s));
            end
            
            text(ax,1.08,0.5,sink_label, ...
                'Units','normalized', ...
                'Rotation',90, ...
                'HorizontalAlignment','center', ...
                'VerticalAlignment','middle', ...
                'FontSize',9);
            
        end
        
        %% ----------------------------------------------------
        % pCO2 shade legend only in panel (a)
        % -----------------------------------------------------
        
        if s == 1 && w == 1
            
            hco2 = gobjects(4,1);
            
            for cleg = 1:4
                
                alpha = co2_alpha(cleg);
                
                this_col = ...
                    alpha .* sink_cols(s,:) + ...
                    (1-alpha) .* [1 1 1];
                
                hco2(cleg) = plot(ax,nan,nan,'-', ...
                    'Color',this_col, ...
                    'LineWidth',1.5);
                
            end
            
            legend(ax,hco2, ...
                {'1 x pCO_2','2 x pCO_2','4 x pCO_2','8 x pCO_2'}, ...
                'Location','northeast', ...
                'Box','off', ...
                'FontSize',7);
            
        end
        
    end
    
end


%% ============================================================
% EXPORT
% ============================================================

set(gcf,'Renderer','painters');

print(gcf, '-depsc', '-painters', ...
    fullfile(PLOT_DIR,'Fig05_BenthicAnoxia_by_Sinking.eps'));

print(gcf, '-dpng', '-r600', ...
    fullfile(PLOT_DIR,'Fig05_BenthicAnoxia_by_Sinking.png'));
