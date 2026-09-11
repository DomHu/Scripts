
Exps = ["e3_10_worjh2_280ppm_m6_5permil_BASES.SPIN"; "muffin.CB.fkh_1e14.FeWard.BASES.SPIN.pHTremin.co2_100.o2_100.sr_100.test"; ...
    "muffin.CB.fkh_np14.FeWard.BASES.SPIN.pHTremin.co2_100.o2_100.sr_100.test"; "muffin.CB.fkh_pp14.FeWard.BASES.SPIN.pHTremin.co2_100.o2_100.sr_100.test"];

for i=1:size(Exps)
    plot_fields_biogem_2d(char(Exps(i)),'','grid_topo','',9999.5,-1,'','',1,0.0,2000.0,10,'','plot_fields_SETTINGS_topo','')
    plot_fields_biogem_2d(char(Exps(i)),'','ocn_sur_PO4','',9999.5,-1,'','',1e-6,0.0,2.0,10,'','plot_fields_SETTINGS_biogeochem','')
    plot_fields_biogem_2d(char(Exps(i)),'','bio_export_POC','',9999.5,-1,'','',1,0.0,4.0,10,'','plot_fields_SETTINGS_biogeochem','')
    
    plot_fields_biogem_2d(char(Exps(i)),'','ocn_sur_temp','',9999.5,-1,'','',1,0.0,30.0,15,'','plot_fields_SETTINGS_SST','')

%     % OPSI (global zonal mean / meridional overturning circulation)
%     fields_biogem_3d.nc does not exist for modern config
%     plot_fields_biogem_3d_i(char(Exps(i)),'','ocn_temp','',9999.5,-1,0,'',1.0,-30.0,30.0,30,'','plot_fields_SETTINGS_OPSI','');
end