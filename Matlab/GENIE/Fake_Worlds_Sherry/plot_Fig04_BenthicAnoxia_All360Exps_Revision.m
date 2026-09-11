%% ============================================================
% Recreate Figure 4 from the 360-member ensemble
%
% Input:
% 12 files:
%   POINTS_anoxSHELF_[world]_[CO2]xCO2_anox05_Bremen.dat
%
% Each file is:
%   rows    = pO2:    0.2, 0.3, 0.4, 0.5, 0.75, 1.0 PAL
%   columns = sinking 0.2, 0.4, 0.6, 0.8, 1.0 x modern
%
% Colours = sinking rate
% Shade   = pCO2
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
% COLOURS
%
% Same sinking-rate colours as original Figure 4
% ============================================================

sink_cols = [ ...
    0.8500 0.3250 0.0980;   % 0.2x
    0.9290 0.6940 0.1250;   % 0.4x
    0.4660 0.6740 0.1880;   % 0.6x
    0.0000 0.4470 0.7410;   % 0.8x
    0.4940 0.1840 0.5560];  % 1x


%% ============================================================
% CO2 LIGHTNESS
%
% Original figure used alpha values approximately:
% 1x = darkest
% 2x = 0.7
% 4x = 0.4
% 8x = lightest
%
% Here colours are blended toward white instead of using
% transparency. This behaves better in PDF/vector output.
% ============================================================

co2_alpha = [1.0 0.75 0.50 0.30];

%% ============================================================
% FIGURE
% ============================================================

%% Figure
figure('Units','centimeters', ...
       'Position',[2 2 32 10], ...
       'Color','w');

%% Panel positions
lefts = [0.055 0.335 0.615];

bottom = 0.18;

panel_width  = 0.235;
panel_height = 0.72;

panel_labels = {'(a)','(b)','(c)'};


%% ============================================================
% LOOP OVER WORLDS
% ============================================================

for w = 1:3

    ax = axes('Position',[ ...
        lefts(w), ...
        bottom, ...
        panel_width, ...
        panel_height]);

    hold(ax,'on');


    %% ========================================================
    % LOOP OVER pCO2
    % ========================================================

    for c = 1:length(co2_levels)

        %% ----------------------------------------------------
        % Read corresponding 6x5 data matrix
        % -----------------------------------------------------

        fname = sprintf( ...
            'POINTS_anoxSHELF_%s_%dxCO2_anox05_Bremen.dat', ...
            world_codes{w}, ...
            co2_levels(c));

        fpath = fullfile(DATA_DIR,fname);

        if ~isfile(fpath)
            
            error('Could not find file:\n%s',fpath);
            
        end
        
        %% ----------------------------------------------------
        % Read 6x5 data matrix
        % Skip the three header lines and ignore trailing %
        % -----------------------------------------------------
        
        fid = fopen(fpath,'r');
        
        if fid == -1
            error('Could not open file:\n%s',fpath);
        end
        
        % Skip first three header lines
        fgetl(fid);
        fgetl(fid);
        fgetl(fid);
        
        % Read five numerical columns; ignore everything after %
        C = textscan(fid, ...
            '%f %f %f %f %f', ...
            'CommentStyle','%');
        
        fclose(fid);
        
        % Convert cell array to 6x5 numerical matrix
        A = [C{1} C{2} C{3} C{4} C{5}];
        
        
        %% ----------------------------------------------------
        % Sanity check
        % -----------------------------------------------------
        
        if ~isequal(size(A),[6 5])
            
            error(['Unexpected matrix size in:\n%s\n' ...
                'Expected 6x5, got %dx%d.'], ...
                fpath,size(A,1),size(A,2));
            
        end
        %% ====================================================
        % LOOP OVER SINKING RATES
        % =====================================================

        for s = 1:length(sink_levels)

            %% ------------------------------------------------
            % Create pCO2 shade
            % -------------------------------------------------

            alpha = co2_alpha(c);

            this_col = ...
                alpha .* sink_cols(s,:) + ...
                (1-alpha) .* [1 1 1];


            %% ------------------------------------------------
            % Column s gives response across all pO2 levels
            % -------------------------------------------------

            y = A(:,s);


            %% ------------------------------------------------
            % Plot line + markers
            % -------------------------------------------------

            plot(ax, ...
                pO2_levels, ...
                y, ...
                '-o', ...
                'Color',this_col, ...
                'LineWidth',1.4, ...
                'MarkerSize',3.5, ...
                'MarkerFaceColor',this_col, ...
                'MarkerEdgeColor',this_col);

        end

    end


    %% ========================================================
    % AXIS FORMATTING
    % ========================================================

    xlim(ax,[0.15 1.05])
    ylim(ax,[0 100])

    xticks(ax,pO2_levels)

    xticklabels(ax,{ ...
        '0.2','0.3','0.4','0.5','0.75','1.0'})

    yticks(ax,0:20:100)

    xlabel(ax,'Atmospheric pO_2 (PAL)', ...
        'FontSize',10);
    if w ==1
        ylabel(ax,'% Anoxic Shelf (by area)', ...
            'FontSize',10);
    end

    box(ax,'on')

    ax.FontSize  = 9;
    ax.LineWidth = 0.7;
    ax.TickDir   = 'out';
    ax.Layer     = 'top';

    title(ax,world_titles{w}, ...
        'FontWeight','normal', ...
        'FontSize',16);

    %% --------------------------------------------------------
    % Panel label
    % ---------------------------------------------------------
    
    text(ax,-0.14,1.06,panel_labels{w}, ...
        'Units','normalized', ...
        'FontSize',12, ...
        'FontWeight','normal');

end


%% ============================================================
% LEGEND
%
% Separate sinking-rate colours from pCO2 shades
% ============================================================

%% Legend axes
axL = axes('Position',[0.865 0.25 0.13 0.55], ...
           'Visible','off');

hold(axL,'on');


%% ------------------------------------------------------------
% Sinking-rate handles
% ------------------------------------------------------------

hSink = gobjects(5,1);

for s = 1:5

    hSink(s) = plot(axL,nan,nan, ...
        '-', ...
        'Color',sink_cols(s,:), ...
        'LineWidth',2);

end


%% ------------------------------------------------------------
% pCO2 shade handles
%
% Black -> light grey
% ------------------------------------------------------------

hCO2 = gobjects(4,1);

for c = 1:4

    alpha = co2_alpha(c);

    grey_col = ...
        alpha .* [0 0 0] + ...
        (1-alpha) .* [1 1 1];

    hCO2(c) = plot(axL,nan,nan, ...
        '-', ...
        'Color',grey_col, ...
        'LineWidth',2);

end


%% ------------------------------------------------------------
% Legend
% ------------------------------------------------------------

legend(axL, ...
    [hSink; hCO2], ...
    { ...
    '0.2x sinking rate', ...
    '0.4x sinking rate', ...
    '0.6x sinking rate', ...
    '0.8x sinking rate', ...
    '1x sinking rate', ...
    '1x pCO_2', ...
    '2x pCO_2', ...
    '4x pCO_2', ...
    '8x pCO_2'}, ...
    'Location','northwest', ...
    'Box','off', ...
    'FontSize',8);


%% ============================================================
% EXPORT
% ============================================================

print('-depsc', fullfile(PLOT_DIR,'Fig04_BenthicAnoxia_All360Exps.eps'));
print('-dpng', fullfile(PLOT_DIR,'Fig04_BenthicAnoxia_All360Exps.png'));

