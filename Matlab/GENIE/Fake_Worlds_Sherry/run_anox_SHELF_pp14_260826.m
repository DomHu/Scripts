function [] = run_anox_SHELF_pp14_260826(PANOX,PANOX_LABEL)

global C1 C2 C4 C8  

C1 = zeros(6,5); % 6 rows, 5 columns
C2 = zeros(6,5);
C4 = zeros(6,5);
C8 = zeros(6,5);

a = ["10" "20" "30" "40" "50" "75" "100"]; % o2 options (%)
b = ["20" "40" "60" "80" "100"]; % sinking rate options (%)


C1(1,1) = calc_BWanox_shelf_220305('pp14.co2_100.o2_20.sr_20_260824.user',9999.5,PANOX);
C1(1,2) = calc_BWanox_shelf_220305('pp14.co2_100.o2_20.sr_40_260824.user',9999.5,PANOX);
C1(1,3) = calc_BWanox_shelf_220305('pp14.co2_100.o2_20.sr_60_260824.user',9999.5,PANOX);
C1(1,4) = calc_BWanox_shelf_220305('pp14.co2_100.o2_20.sr_80_260824.user',9999.5,PANOX);
C1(1,5) = calc_BWanox_shelf_220305('pp14.co2_100.o2_20.sr_100_260824.user',9999.5,PANOX);

C1(2,1) = calc_BWanox_shelf_220305('pp14.co2_100.o2_30.sr_20_260824.user',9999.5,PANOX);
C1(2,2) = calc_BWanox_shelf_220305('pp14.co2_100.o2_30.sr_40_260824.user',9999.5,PANOX);
C1(2,3) = calc_BWanox_shelf_220305('pp14.co2_100.o2_30.sr_60_260824.user',9999.5,PANOX);
C1(2,4) = calc_BWanox_shelf_220305('pp14.co2_100.o2_30.sr_80_260824.user',9999.5,PANOX);
C1(2,5) = calc_BWanox_shelf_220305('pp14.co2_100.o2_30.sr_100_260824.user',9999.5,PANOX);

C1(3,1) = calc_BWanox_shelf_220305('pp14.co2_100.o2_40.sr_20_260824.user',9999.5,PANOX);
C1(3,2) = calc_BWanox_shelf_220305('pp14.co2_100.o2_40.sr_40_260824.user',9999.5,PANOX);
C1(3,3) = calc_BWanox_shelf_220305('pp14.co2_100.o2_40.sr_60_260824.user',9999.5,PANOX);
C1(3,4) = calc_BWanox_shelf_220305('pp14.co2_100.o2_40.sr_80_260824.user',9999.5,PANOX);
C1(3,5) = calc_BWanox_shelf_220305('pp14.co2_100.o2_40.sr_100_260824.user',9999.5,PANOX);

C1(4,1) = calc_BWanox_shelf_220305('pp14.co2_100.o2_50.sr_20_260824.user',9999.5,PANOX);
C1(4,2) = calc_BWanox_shelf_220305('pp14.co2_100.o2_50.sr_40_260824.user',9999.5,PANOX);
C1(4,3) = calc_BWanox_shelf_220305('pp14.co2_100.o2_50.sr_60_260824.user',9999.5,PANOX);
C1(4,4) = calc_BWanox_shelf_220305('pp14.co2_100.o2_50.sr_80_260824.user',9999.5,PANOX);
C1(4,5) = calc_BWanox_shelf_220305('pp14.co2_100.o2_50.sr_100_260824.user',9999.5,PANOX);

C1(5,1) = calc_BWanox_shelf_220305('pp14.co2_100.o2_75.sr_20_260824.user',9999.5,PANOX);
C1(5,2) = calc_BWanox_shelf_220305('pp14.co2_100.o2_75.sr_40_260824.user',9999.5,PANOX);
C1(5,3) = calc_BWanox_shelf_220305('pp14.co2_100.o2_75.sr_60_260824.user',9999.5,PANOX);
C1(5,4) = calc_BWanox_shelf_220305('pp14.co2_100.o2_75.sr_80_260824.user',9999.5,PANOX);
C1(5,5) = calc_BWanox_shelf_220305('pp14.co2_100.o2_75.sr_100_260824.user',9999.5,PANOX);

C1(6,1) = calc_BWanox_shelf_220305('pp14.co2_100.o2_100.sr_20_260824.user',9999.5,PANOX);
C1(6,2) = calc_BWanox_shelf_220305('pp14.co2_100.o2_100.sr_40_260824.user',9999.5,PANOX);
C1(6,3) = calc_BWanox_shelf_220305('pp14.co2_100.o2_100.sr_60_260824.user',9999.5,PANOX);
C1(6,4) = calc_BWanox_shelf_220305('pp14.co2_100.o2_100.sr_80_260824.user',9999.5,PANOX);
C1(6,5) = calc_BWanox_shelf_220305('pp14.co2_100.o2_100.sr_100_260824.user',9999.5,PANOX);

fid = fopen(['PLOTS/POINTS_anox_shelf_05/POINTS_anoxSHELF_pp14_1xCO2_' PANOX_LABEL '_Bremen.dat'], 'wt');
        fprintf(fid, '%% Model value at all pp14_1xCO2 locations');
        fprintf(fid, '\n');
        fprintf(fid, '%% Format: 20, 30, 40, 50, 75, 100 O2 (up to down)');
        fprintf(fid, '\n');
        fprintf(fid, '%% Format: 20, 40, 60, 80, 100 sinking rate (left to right)');
        fprintf(fid, '\n');
        for i = 1:size(C1,1) % # of oxygen options (6) 
            sr_20 = C1(i,1);
            sr_40 = C1(i,2);
            sr_60 = C1(i,3);
            sr_80 = C1(i,4);
            sr_100 = C1(i,5);
            fprintf(fid, '%8.4f %8.4f %8.4f %8.4f %8.4f %s \n', sr_20, sr_40, sr_60, sr_80, sr_100, '%');
        end

% plot_CONTOUR_anox(['CONT_anoxSHELF_pp14_1xCO2_' PANOX_LABEL],C1);


C2(1,1) = calc_BWanox_shelf_220305('pp14.co2_200.o2_20.sr_20_260824.user',9999.5,PANOX);
C2(1,2) = calc_BWanox_shelf_220305('pp14.co2_200.o2_20.sr_40_260824.user',9999.5,PANOX);
C2(1,3) = calc_BWanox_shelf_220305('pp14.co2_200.o2_20.sr_60_260824.user',9999.5,PANOX);
C2(1,4) = calc_BWanox_shelf_220305('pp14.co2_200.o2_20.sr_80_260824.user',9999.5,PANOX);
C2(1,5) = calc_BWanox_shelf_220305('pp14.co2_200.o2_20.sr_100_260824.user',9999.5,PANOX);

C2(2,1) = calc_BWanox_shelf_220305('pp14.co2_200.o2_30.sr_20_260824.user',9999.5,PANOX);
C2(2,2) = calc_BWanox_shelf_220305('pp14.co2_200.o2_30.sr_40_260824.user',9999.5,PANOX);
C2(2,3) = calc_BWanox_shelf_220305('pp14.co2_200.o2_30.sr_60_260824.user',9999.5,PANOX);
C2(2,4) = calc_BWanox_shelf_220305('pp14.co2_200.o2_30.sr_80_260824.user',9999.5,PANOX);
C2(2,5) = calc_BWanox_shelf_220305('pp14.co2_200.o2_30.sr_100_260824.user',9999.5,PANOX);

C2(3,1) = calc_BWanox_shelf_220305('pp14.co2_200.o2_40.sr_20_260824.user',9999.5,PANOX);
C2(3,2) = calc_BWanox_shelf_220305('pp14.co2_200.o2_40.sr_40_260824.user',9999.5,PANOX);
C2(3,3) = calc_BWanox_shelf_220305('pp14.co2_200.o2_40.sr_60_260824.user',9999.5,PANOX);
C2(3,4) = calc_BWanox_shelf_220305('pp14.co2_200.o2_40.sr_80_260824.user',9999.5,PANOX);
C2(3,5) = calc_BWanox_shelf_220305('pp14.co2_200.o2_40.sr_100_260824.user',9999.5,PANOX);

C2(4,1) = calc_BWanox_shelf_220305('pp14.co2_200.o2_50.sr_20_260824.user',9999.5,PANOX);
C2(4,2) = calc_BWanox_shelf_220305('pp14.co2_200.o2_50.sr_40_260824.user',9999.5,PANOX);
C2(4,3) = calc_BWanox_shelf_220305('pp14.co2_200.o2_50.sr_60_260824.user',9999.5,PANOX);
C2(4,4) = calc_BWanox_shelf_220305('pp14.co2_200.o2_50.sr_80_260824.user',9999.5,PANOX);
C2(4,5) = calc_BWanox_shelf_220305('pp14.co2_200.o2_50.sr_100_260824.user',9999.5,PANOX);

C2(5,1) = calc_BWanox_shelf_220305('pp14.co2_200.o2_75.sr_20_260824.user',9999.5,PANOX);
C2(5,2) = calc_BWanox_shelf_220305('pp14.co2_200.o2_75.sr_40_260824.user',9999.5,PANOX);
C2(5,3) = calc_BWanox_shelf_220305('pp14.co2_200.o2_75.sr_60_260824.user',9999.5,PANOX);
C2(5,4) = calc_BWanox_shelf_220305('pp14.co2_200.o2_75.sr_80_260824.user',9999.5,PANOX);
C2(5,5) = calc_BWanox_shelf_220305('pp14.co2_200.o2_75.sr_100_260824.user',9999.5,PANOX);

C2(6,1) = calc_BWanox_shelf_220305('pp14.co2_200.o2_100.sr_20_260824.user',9999.5,PANOX);
C2(6,2) = calc_BWanox_shelf_220305('pp14.co2_200.o2_100.sr_40_260824.user',9999.5,PANOX);
C2(6,3) = calc_BWanox_shelf_220305('pp14.co2_200.o2_100.sr_60_260824.user',9999.5,PANOX);
C2(6,4) = calc_BWanox_shelf_220305('pp14.co2_200.o2_100.sr_80_260824.user',9999.5,PANOX);
C2(6,5) = calc_BWanox_shelf_220305('pp14.co2_200.o2_100.sr_100_260824.user',9999.5,PANOX);

fid = fopen(['PLOTS/POINTS_anox_shelf_05/POINTS_anoxSHELF_pp14_2xCO2_' PANOX_LABEL '_Bremen.dat'], 'wt');
        fprintf(fid, '%% Model value at all pp14_2xCO2 locations');
        fprintf(fid, '\n');
        fprintf(fid, '%% Format: 20, 30, 40, 50, 75, 100 O2 (up to down)');
        fprintf(fid, '\n');
        fprintf(fid, '%% Format: 20, 40, 60, 80, 100 sinking rate (left to right)');
        fprintf(fid, '\n');
        for i = 1:size(C2,1) % # of oxygen options (6) 
            sr_20 = C2(i,1);
            sr_40 = C2(i,2);
            sr_60 = C2(i,3);
            sr_80 = C2(i,4);
            sr_100 = C2(i,5);
            fprintf(fid, '%8.4f %8.4f %8.4f %8.4f %8.4f %s \n', sr_20, sr_40, sr_60, sr_80, sr_100, '%');
        end
        fclose(fid);

% plot_CONTOUR_anox(['CONT_anoxSHELF_pp14_2xCO2_' PANOX_LABEL],C2);


C4(1,1) = calc_BWanox_shelf_220305('pp14.co2_400.o2_20.sr_20_260824.user',9999.5,PANOX);
C4(1,2) = calc_BWanox_shelf_220305('pp14.co2_400.o2_20.sr_40_260824.user',9999.5,PANOX);
C4(1,3) = calc_BWanox_shelf_220305('pp14.co2_400.o2_20.sr_60_260824.user',9999.5,PANOX);
C4(1,4) = calc_BWanox_shelf_220305('pp14.co2_400.o2_20.sr_80_260824.user',9999.5,PANOX);
C4(1,5) = calc_BWanox_shelf_220305('pp14.co2_400.o2_20.sr_100_260824.user',9999.5,PANOX);

C4(2,1) = calc_BWanox_shelf_220305('pp14.co2_400.o2_30.sr_20_260824.user',9999.5,PANOX);
C4(2,2) = calc_BWanox_shelf_220305('pp14.co2_400.o2_30.sr_40_260824.user',9999.5,PANOX);
C4(2,3) = calc_BWanox_shelf_220305('pp14.co2_400.o2_30.sr_60_260824.user',9999.5,PANOX);
C4(2,4) = calc_BWanox_shelf_220305('pp14.co2_400.o2_30.sr_80_260824.user',9999.5,PANOX);
C4(2,5) = calc_BWanox_shelf_220305('pp14.co2_400.o2_30.sr_100_260824.user',9999.5,PANOX);

C4(3,1) = calc_BWanox_shelf_220305('pp14.co2_400.o2_40.sr_20_260824.user',9999.5,PANOX);
C4(3,2) = calc_BWanox_shelf_220305('pp14.co2_400.o2_40.sr_40_260824.user',9999.5,PANOX);
C4(3,3) = calc_BWanox_shelf_220305('pp14.co2_400.o2_40.sr_60_260824.user',9999.5,PANOX);
C4(3,4) = calc_BWanox_shelf_220305('pp14.co2_400.o2_40.sr_80_260824.user',9999.5,PANOX);
C4(3,5) = calc_BWanox_shelf_220305('pp14.co2_400.o2_40.sr_100_260824.user',9999.5,PANOX);

C4(4,1) = calc_BWanox_shelf_220305('pp14.co2_400.o2_50.sr_20_260824.user',9999.5,PANOX);
C4(4,2) = calc_BWanox_shelf_220305('pp14.co2_400.o2_50.sr_40_260824.user',9999.5,PANOX);
C4(4,3) = calc_BWanox_shelf_220305('pp14.co2_400.o2_50.sr_60_260824.user',9999.5,PANOX);
C4(4,4) = calc_BWanox_shelf_220305('pp14.co2_400.o2_50.sr_80_260824.user',9999.5,PANOX);
C4(4,5) = calc_BWanox_shelf_220305('pp14.co2_400.o2_50.sr_100_260824.user',9999.5,PANOX);

C4(5,1) = calc_BWanox_shelf_220305('pp14.co2_400.o2_75.sr_20_260824.user',9999.5,PANOX);
C4(5,2) = calc_BWanox_shelf_220305('pp14.co2_400.o2_75.sr_40_260824.user',9999.5,PANOX);
C4(5,3) = calc_BWanox_shelf_220305('pp14.co2_400.o2_75.sr_60_260824.user',9999.5,PANOX);
C4(5,4) = calc_BWanox_shelf_220305('pp14.co2_400.o2_75.sr_80_260824.user',9999.5,PANOX);
C4(5,5) = calc_BWanox_shelf_220305('pp14.co2_400.o2_75.sr_100_260824.user',9999.5,PANOX);

C4(6,1) = calc_BWanox_shelf_220305('pp14.co2_400.o2_100.sr_20_260824.user',9999.5,PANOX);
C4(6,2) = calc_BWanox_shelf_220305('pp14.co2_400.o2_100.sr_40_260824.user',9999.5,PANOX);
C4(6,3) = calc_BWanox_shelf_220305('pp14.co2_400.o2_100.sr_60_260824.user',9999.5,PANOX);
C4(6,4) = calc_BWanox_shelf_220305('pp14.co2_400.o2_100.sr_80_260824.user',9999.5,PANOX);
C4(6,5) = calc_BWanox_shelf_220305('pp14.co2_400.o2_100.sr_100_260824.user',9999.5,PANOX);

fid = fopen(['PLOTS/POINTS_anox_shelf_05/POINTS_anoxSHELF_pp14_4xCO2_' PANOX_LABEL '_Bremen.dat'], 'wt');
        fprintf(fid, '%% Model value at all pp14_4xCO2 locations');
        fprintf(fid, '\n');
        fprintf(fid, '%% Format: 20, 30, 40, 50, 75, 100 O2 (up to down)');
        fprintf(fid, '\n');
        fprintf(fid, '%% Format: 20, 40, 60, 80, 100 sinking rate (left to right)');
        fprintf(fid, '\n');
        for i = 1:size(C4,1) % # of oxygen options (6) 
            sr_20 = C4(i,1);
            sr_40 = C4(i,2);
            sr_60 = C4(i,3);
            sr_80 = C4(i,4);
            sr_100 = C4(i,5);
            fprintf(fid, '%8.4f %8.4f %8.4f %8.4f %8.4f %s \n', sr_20, sr_40, sr_60, sr_80, sr_100, '%');
        end

% plot_CONTOUR_anox(['CONT_anoxSHELF_pp14_1xCO2_' PANOX_LABEL],C4);


C8(1,1) = calc_BWanox_shelf_220305('pp14.co2_800.o2_20.sr_20_260824.user',9999.5,PANOX);
C8(1,2) = calc_BWanox_shelf_220305('pp14.co2_800.o2_20.sr_40_260824.user',9999.5,PANOX);
C8(1,3) = calc_BWanox_shelf_220305('pp14.co2_800.o2_20.sr_60_260824.user',9999.5,PANOX);
C8(1,4) = calc_BWanox_shelf_220305('pp14.co2_800.o2_20.sr_80_260824.user',9999.5,PANOX);
C8(1,5) = calc_BWanox_shelf_220305('pp14.co2_800.o2_20.sr_100_260824.user',9999.5,PANOX);

C8(2,1) = calc_BWanox_shelf_220305('pp14.co2_800.o2_30.sr_20_260824.user',9999.5,PANOX);
C8(2,2) = calc_BWanox_shelf_220305('pp14.co2_800.o2_30.sr_40_260824.user',9999.5,PANOX);
C8(2,3) = calc_BWanox_shelf_220305('pp14.co2_800.o2_30.sr_60_260824.user',9999.5,PANOX);
C8(2,4) = calc_BWanox_shelf_220305('pp14.co2_800.o2_30.sr_80_260824.user',9999.5,PANOX);
C8(2,5) = calc_BWanox_shelf_220305('pp14.co2_800.o2_30.sr_100_260824.user',9999.5,PANOX);

C8(3,1) = calc_BWanox_shelf_220305('pp14.co2_800.o2_40.sr_20_260824.user',9999.5,PANOX);
C8(3,2) = calc_BWanox_shelf_220305('pp14.co2_800.o2_40.sr_40_260824.user',9999.5,PANOX);
C8(3,3) = calc_BWanox_shelf_220305('pp14.co2_800.o2_40.sr_60_260824.user',9999.5,PANOX);
C8(3,4) = calc_BWanox_shelf_220305('pp14.co2_800.o2_40.sr_80_260824.user',9999.5,PANOX);
C8(3,5) = calc_BWanox_shelf_220305('pp14.co2_800.o2_40.sr_100_260824.user',9999.5,PANOX);

C8(4,1) = calc_BWanox_shelf_220305('pp14.co2_800.o2_50.sr_20_260824.user',9999.5,PANOX);
C8(4,2) = calc_BWanox_shelf_220305('pp14.co2_800.o2_50.sr_40_260824.user',9999.5,PANOX);
C8(4,3) = calc_BWanox_shelf_220305('pp14.co2_800.o2_50.sr_60_260824.user',9999.5,PANOX);
C8(4,4) = calc_BWanox_shelf_220305('pp14.co2_800.o2_50.sr_80_260824.user',9999.5,PANOX);
C8(4,5) = calc_BWanox_shelf_220305('pp14.co2_800.o2_50.sr_100_260824.user',9999.5,PANOX);

C8(5,1) = calc_BWanox_shelf_220305('pp14.co2_800.o2_75.sr_20_260824.user',9999.5,PANOX);
C8(5,2) = calc_BWanox_shelf_220305('pp14.co2_800.o2_75.sr_40_260824.user',9999.5,PANOX);
C8(5,3) = calc_BWanox_shelf_220305('pp14.co2_800.o2_75.sr_60_260824.user',9999.5,PANOX);
C8(5,4) = calc_BWanox_shelf_220305('pp14.co2_800.o2_75.sr_80_260824.user',9999.5,PANOX);
C8(5,5) = calc_BWanox_shelf_220305('pp14.co2_800.o2_75.sr_100_260824.user',9999.5,PANOX);

C8(6,1) = calc_BWanox_shelf_220305('pp14.co2_800.o2_100.sr_20_260824.user',9999.5,PANOX);
C8(6,2) = calc_BWanox_shelf_220305('pp14.co2_800.o2_100.sr_40_260824.user',9999.5,PANOX);
C8(6,3) = calc_BWanox_shelf_220305('pp14.co2_800.o2_100.sr_60_260824.user',9999.5,PANOX);
C8(6,4) = calc_BWanox_shelf_220305('pp14.co2_800.o2_100.sr_80_260824.user',9999.5,PANOX);
C8(6,5) = calc_BWanox_shelf_220305('pp14.co2_800.o2_100.sr_100_260824.user',9999.5,PANOX);

fid = fopen(['PLOTS/POINTS_anox_shelf_05/POINTS_anoxSHELF_pp14_8xCO2_' PANOX_LABEL '_Bremen.dat'], 'wt');
        fprintf(fid, '%% Model value at all pp14_8xCO2 locations');
        fprintf(fid, '\n');
        fprintf(fid, '%% Format: 20, 30, 40, 50, 75, 100 O2 (up to down)');
        fprintf(fid, '\n');
        fprintf(fid, '%% Format: 20, 40, 60, 80, 100 sinking rate (left to right)');
        fprintf(fid, '\n');
        for i = 1:size(C8,1) % # of oxygen options (6) 
            sr_20 = C8(i,1);
            sr_40 = C8(i,2);
            sr_60 = C8(i,3);
            sr_80 = C8(i,4);
            sr_100 = C8(i,5);
            fprintf(fid, '%8.4f %8.4f %8.4f %8.4f %8.4f %s \n', sr_20, sr_40, sr_60, sr_80, sr_100, '%');
        end
        fclose(fid);

% plot_CONTOUR_anox(['CONT_anoxSHELF_pp14_2xCO2_' PANOX_LABEL],C8);

