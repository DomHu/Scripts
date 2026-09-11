% This Script plots seafloor anoxia maps for all experiment folders present in cgenie_output

% save all names of folder starting with 1e14.co2 or np14.co2 or pp14.co2 in the folder cgenie_output

d = dir('cgenie_output');

idx = [d.isdir] & ...
      (startsWith({d.name}, '1e14.co2') | ...
       startsWith({d.name}, 'np14.co2') | ...
       startsWith({d.name}, 'pp14.co2'));

Exps = {d(idx).name}';

for i=1:length(Exps)
    plot_fields_biogem_2d(Exps{i},'','ocn_ben_O2','',9999.5,-1,'','',1.0E-6,0.0,300.0,20,'','plot_fields_settings_GEO','000_LABEL')
    
end