%% Calculate benthic shelf anoxia for 540 PO4 experiments

clearvars -except PANOX

% -------------------------------------------------------------------------
% Settings
% -------------------------------------------------------------------------

PTIME = 9999.5;

% Define this before running, e.g.
PANOX = 5e-6;

worlds = {'1e14','np14','pp14'};

co2_vals = [100 800];                 % 1x and 8x PI CO2
o2_vals  = [20 30 40 50 75 100];     % 0.2-1.0 PAL O2
sr_vals  = [20 60 100];               % 0.2x, 0.6x, 1.0x modern sinking
po4_vals = [10 25 50 100 200];        % 0.1x-2.0x present-ocean PO4

date_tag = '';
% date_tag = '_260824';

% Total number of experiments
N = numel(worlds) * numel(co2_vals) * numel(o2_vals) * ...
    numel(sr_vals) * numel(po4_vals);

fprintf('Expected number of experiments: %d\n\n', N);

% -------------------------------------------------------------------------
% Preallocate output arrays
% -------------------------------------------------------------------------

World       = strings(N,1);

CO2_code    = nan(N,1);
pO2_code    = nan(N,1);
SR_code     = nan(N,1);
PO4_code    = nan(N,1);

CO2_xPI     = nan(N,1);
pO2_PAL     = nan(N,1);
SR_xModern  = nan(N,1);
PO4_xPOL    = nan(N,1);

Experiment  = strings(N,1);
BWanox      = nan(N,1);

% -------------------------------------------------------------------------
% Loop through all experiments
% -------------------------------------------------------------------------

n = 0;

for iw = 1:numel(worlds)

    world = worlds{iw};

    for ico2 = 1:numel(co2_vals)

        for io2 = 1:numel(o2_vals)

            for isr = 1:numel(sr_vals)

                for ipo4 = 1:numel(po4_vals)

                    n = n + 1;

                    co2 = co2_vals(ico2);
                    o2  = o2_vals(io2);
                    sr  = sr_vals(isr);
                    po4 = po4_vals(ipo4);

                    % -----------------------------------------------------
                    % Construct experiment name
                    % -----------------------------------------------------

                    expname = sprintf( ...
                        '%s.co2_%d.o2_%d.sr_%d.po4_%d%s.user', ...
                        world, co2, o2, sr, po4, date_tag);

                    fprintf('[%3d/%3d] %s\n', n, N, expname);

                    % -----------------------------------------------------
                    % Store experimental parameters
                    % -----------------------------------------------------

                    World(n)       = world;

                    CO2_code(n)    = co2;
                    pO2_code(n)    = o2;
                    SR_code(n)     = sr;
                    PO4_code(n)    = po4;

                    CO2_xPI(n)     = co2 / 100;
                    pO2_PAL(n)     = o2  / 100;
                    SR_xModern(n)  = sr  / 100;
                    PO4_xPOL(n)    = po4 / 100;

                    Experiment(n)  = expname;

                    % -----------------------------------------------------
                    % Calculate fraction of benthic shelf anoxia
                    %
                    % calc_BWanox_shelf_220305 already checks whether
                    % fields_biogem_3d.nc and fields_biogem_2d.nc exist.
                    % If not, it returns NaN.
                    % -----------------------------------------------------

                    try

                        BWanox(n) = calc_BWanox_shelf_220305( ...
                            expname, PTIME, PANOX);

                    catch ME

                        fprintf(2, ...
                            'ERROR processing %s:\n%s\n', ...
                            expname, ME.message);

                        BWanox(n) = NaN;

                    end

                end
            end
        end
    end
end

% -------------------------------------------------------------------------
% Create output table
% -------------------------------------------------------------------------

T = table( ...
    World, ...
    CO2_code, ...
    pO2_code, ...
    SR_code, ...
    PO4_code, ...
    CO2_xPI, ...
    pO2_PAL, ...
    SR_xModern, ...
    PO4_xPOL, ...
    Experiment, ...
    BWanox);

% -------------------------------------------------------------------------
% Add transformed variables that will be useful later for regression
% -------------------------------------------------------------------------

T.log2CO2 = log2(T.CO2_xPI);
T.log2PO4 = log2(T.PO4_xPOL);

% -------------------------------------------------------------------------
% Save results
% -------------------------------------------------------------------------

OUTPUT_DIR = 'PLOTS';

% Create PLOTS directory if it does not exist
if ~exist(OUTPUT_DIR, 'dir')
    mkdir(OUTPUT_DIR);
end

outfile_csv = fullfile(OUTPUT_DIR, 'BWanox_PO4ensemble_540.csv');
outfile_mat = fullfile(OUTPUT_DIR, 'BWanox_PO4ensemble_540.mat');

writetable(T, outfile_csv);
save(outfile_mat, 'T', 'PTIME', 'PANOX');

% -------------------------------------------------------------------------
% Summary
% -------------------------------------------------------------------------

n_success = sum(~isnan(T.BWanox));
n_failed  = sum(isnan(T.BWanox));

fprintf('\n----------------------------------------\n');
fprintf('Finished processing PO4 ensemble\n');
fprintf('----------------------------------------\n');
fprintf('Expected experiments : %d\n', N);
fprintf('Successful          : %d\n', n_success);
fprintf('Missing/failed      : %d\n', n_failed);
fprintf('\nSaved:\n');
fprintf('  %s\n', outfile_csv);
fprintf('  %s\n', outfile_mat);

if n_failed > 0
    fprintf('\nExperiments with NaN BWanox:\n');

    bad = find(isnan(T.BWanox));

    for i = 1:numel(bad)
        fprintf('  %s\n', T.Experiment(bad(i)));
    end
end