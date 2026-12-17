function fig = plot_spinup(expname, savePDF)
% PLOT_SPINUP Plot cGENIE SPIN0 convergence diagnostics.
% Accepts an experiment name or a .tar.gz archive:
%
%   plot_spinup('EXAMPLE.p0251b.PO4.SPIN0')
%   plot_spinup('EXAMPLE.p0251b.PO4.SPIN0.tar.gz')
%   plot_spinup('cgenie_archive/EXAMPLE.p0251b.PO4.SPIN0.tar.gz')
%
% Searches the current directory, cgenie_output and cgenie_archive.
% For archives, extracts only BIOGEM series files into a temporary folder.
% Saves PLOTS/<experiment>_YYYY-MM-DD.pdf by default.
% Use plot_spinup(expname,false) to plot without saving.
%
% MATLAB R2019b on Linux with GNU tar.
% Model time coordinates are retained, converted from years to kyr.

if nargin < 2
    savePDF = true;
end

inputName = char(expname);
[~,base,ext] = fileparts(inputName);
expname = regexprep([base ext], '\.tar\.gz$', '');
archiveRequested = endsWith(inputName,'.tar.gz');

% Prefer unpacked output if an archive was not explicitly requested.
if ~archiveRequested && isfolder(fullfile(inputName,'biogem'))
    dataDir = fullfile(inputName,'biogem');
elseif ~archiveRequested && isfolder(fullfile('cgenie_output',expname,'biogem'))
    dataDir = fullfile('cgenie_output',expname,'biogem');
else
    % Locate the .tar.gz archive.
    archiveName = [expname '.tar.gz'];
    candidates = {fullfile(pwd,archiveName), ...
                  fullfile('cgenie_archive',archiveName), ...
                  fullfile('cgenie_output',archiveName)};
    if archiveRequested
        candidates = [{inputName}, candidates];
    end
    found = find(cellfun(@isfile,candidates),1,'first');
    if isempty(found)
        error('Cannot find unpacked BIOGEM output or archive for %s.',expname);
    end
    archive = candidates{found};
    fprintf('Reading archive: %s\n',archive);

    % Extract only the required type of output files (not restart files,
    % sediment cores, or netCDF output). GNU tar is available on Linux.
    tempDir = tempname;
    mkdir(tempDir);
    cleanupObj = onCleanup(@() rmdir(tempDir,'s')); %#ok<NASGU>
    cmd = ['tar -xzf ' shellquote(archive) ' -C ' shellquote(tempDir) ...
           ' --wildcards --no-anchored -- ' ...
           shellquote('biogem/biogem_series_*.res')];
    [status,msg] = system(cmd);
    if status ~= 0
        error('Could not extract BIOGEM series from %s:\n%s',archive,msg);
    end

    % Handle archives with different enclosing directory structures.
    files = dir(fullfile(tempDir,'**','biogem_series_*.res'));
    dirs = unique({files.folder});
    if numel(dirs) ~= 1
        error('Expected one BIOGEM time-series folder in archive %s; found %d.', ...
              archive,numel(dirs));
    end
    dataDir = dirs{1};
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
    plotDir = 'PLOTS';
    if ~isfolder(plotDir)
        mkdir(plotDir);
    end
    pdfName = sprintf('%s_%s.pdf',expname,datestr(now,'yyyy-mm-dd'));
    pdfFile = fullfile(plotDir,pdfName);

    set(fig,'PaperOrientation','landscape');
    set(fig,'PaperUnits','centimeters','PaperSize',[36 22], ...
        'PaperPosition',[0 0 36 22]);
    print(fig,pdfFile,'-dpdf','-painters');
    fprintf('Saved: %s\n',pdfFile);
end

end

function q = shellquote(s)
% Safely quote a filename or pattern for the Linux shell.
sq = char(39);
dq = char(34);
q = [sq strrep(char(s),sq,[sq dq sq dq sq]) sq];
end
