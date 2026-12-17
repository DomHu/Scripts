function fig = plot_spinup(expname, savePDF)
% PLOT_SPINUP Plot the main cGENIE SPIN0 convergence diagnostics.
% Run from the directory containing cgenie_output, e.g.
%
%   plot_spinup('EXAMPLE.p0251b.PO4.SPIN0')
%   plot_spinup('EXAMPLE.p0251b.PO4.SPIN0', true)  % also save PDF
%
% Compatible with MATLAB R2019b. Missing output files are skipped.
% The time coordinate follows the original cGENIE output, in kyr.

if nargin < 2
    savePDF = false;
end

outDir = fullfile('cgenie_output', expname);
dataDir = fullfile(outDir, 'biogem');

if ~isfolder(dataDir)
    error('BIOGEM output directory not found: %s', dataDir);
end

% File suffix, title, data column, unit conversion, y-axis label
% For dissolved tracers, col. 3 = global mean concentration.
% For atmospheric gases, col. 3 = partial pressure (atm).
% For sediment burial and restoring fluxes, col. 2 = mol/yr.
vars = {
    'atm_pCO2',                       'Atmospheric pCO_{2}',  3, 1e6,   'ppm';
    'carb_sur_ohm_cal',                'Surface \Omega_{calcite}', 2, 1, '-';
    'ocn_DIC',                        'Ocean DIC',             3, 1e3,   'mmol kg^{-1}';
    'ocn_ALK',                        'Ocean alkalinity',      3, 1e3,   'mmol eq kg^{-1}';
    'misc_surpH',                     'Surface pH',            2, 1,     '-';
    'ocn_O2',                         'Ocean O_{2}',           3, 1e6,   '\mumol kg^{-1}';
    'ocn_PO4',                        'Ocean PO_{4}',          3, 1e6,   '\mumol kg^{-1}';
    'atm_pO2',                        'Atmospheric pO_{2}',    3, 1,     'atm';
    'misc_fsed_CaCO3',                'CaCO_{3} burial',       2, 1e-12, 'Tmol yr^{-1}';
    'misc_fsed_POC',                  'C_{org} burial',       2, 1e-12, 'Tmol C yr^{-1}';
    'misc_fsed_POP',                  'P_{org} burial',       2, 1e-12, 'Tmol P yr^{-1}';
    'ocn_T',                          'Ocean temperature',     2, 1,     '^{\circ}C';
    'misc_SLT',                       'Land air temperature',  2, 1,     '^{\circ}C';
    'diag_misc_specified_forcing_pCO2','CO_{2} restoring flux',2, 1e-12, 'Tmol C yr^{-1}';
    'diag_fluxforcing_ocn_ALK',        'ALK restoring flux',    2, 1e-12, 'Tmol eq yr^{-1}';
    'diag_fluxforcing_ocn_DIC',        'DIC restoring flux',    2, 1e-12, 'Tmol C yr^{-1}';
};

fig = figure('Color','w', 'Position',[50 50 1500 900]);
ax = gobjects(size(vars,1),1);
hasData = false(size(vars,1),1);

for i = 1:size(vars,1)
    ax(i) = subplot(4,4,i);
    filename = fullfile(dataDir, ['biogem_series_' vars{i,1} '.res']);
    col = vars{i,3};

    % cGENIE .res files are numeric ASCII with a %-comment header.
    if isfile(filename)
        try
            A = load(filename,'-ascii');
            if isempty(A) || size(A,2) < col
                warning('Empty or incomplete file: %s', filename);
            else
                ok = isfinite(A(:,1)) & isfinite(A(:,col));
                if any(ok)
                    t = A(ok,1)/1000;           % yr -> kyr
                    y = A(ok,col)*vars{i,4};     % convert units
                    plot(t,y,'LineWidth',1.5,'Color',[0.1 0.35 0.6]);
                    if numel(t) == 1
                        hold on
                        plot(t,y,'.','MarkerSize',12,'Color',[0.1 0.35 0.6]);
                        hold off
                    end
                    hasData(i) = true;
                    if i >= 14
                        yline(0,'k:');
                    end
                end
            end
        catch ME
            warning('Cannot read %s: %s', filename, ME.message);
        end
    else
        warning('File not found: %s', filename);
    end

    if ~hasData(i)
        text(0.5,0.5,'No data available','Units','normalized', ...
            'HorizontalAlignment','center','Color',[0.4 0.4 0.4]);
    end

    title(vars{i,2});
    ylabel(vars{i,5});
    xlabel('Model time (kyr)');
    grid on
    box on
    set(ax(i),'FontSize',10,'Layer','top');
end

% Link time axes so zooming into the last 2 kyr affects all populated panels.
if nnz(hasData) > 1
    linkaxes(ax(hasData),'x');
end
sgtitle(expname,'Interpreter','none');

if savePDF
    set(fig,'PaperOrientation','landscape');
    set(fig,'PaperUnits','centimeters','PaperSize',[36 22], ...
        'PaperPosition',[0 0 36 22]);
    print(fig,fullfile(outDir,'spinup_timeseries.pdf'),'-dpdf','-painters');
end

end
