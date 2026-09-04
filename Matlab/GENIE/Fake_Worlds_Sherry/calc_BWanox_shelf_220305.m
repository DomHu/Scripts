function[BWanox]=calc_BWanox_shelf_220305(PEXP1, PTIME, PANOX)
%% calculate anoxia values global ocean volume and fraction of ocean floor
% PTIME: time-slice of interest

% Example call: 
% [Global_vol, BW_frac] = Sherry_calculate_anoxia('cgenie_output/experiment1', 9999.5, 'mask_np14')

exp_1 = PEXP1; 
timesliceid_1 = PTIME;
% mask = PMASK;
% timesliceid_1 = 9999.5;

PANOXIA = true; % true to calculate anoxia;  FALSE = to calculate Euxinia

if(PANOXIA)
    dataid_1 = 'ocn_O2';
    dataid_2 = 'ocn_ben_O2';
    anoxthr = PANOX;
    % anoxthr = 5e-6; % euxina: 10e-6; anoxia: 5e-6
else
    dataid_1 = 'ocn_H2S';
    dataid_2 = 'ocn_ben_H2S';
    anoxthr = 10e-6; % euxina: 10e-6; anoxia: 5e-6

end

lat_min = -090;
lat_max = +090;
lon_min = -180;%0; %-260;%        % STARTING LONGITUDE FOR X-AXIS
lon_max = lon_min+360;

%%% check if netcdf exists - otherwise return NaN
filename_1 = ['cgenie_output/Bremen_cluster/' exp_1 '/biogem/fields_biogem_3d.nc'];
filename_2 = ['cgenie_output/Bremen_cluster/' exp_1 '/biogem/fields_biogem_2d.nc'];
% filename_1 = ['cgenie_output/Sherry_Orig_Exps/' exp_1 '/biogem/fields_biogem_3d.nc'];
% filename_2 = ['cgenie_output/Sherry_Orig_Exps/' exp_1 '/biogem/fields_biogem_2d.nc'];

if ~isfile(filename_1) || ~isfile(filename_2)
    fprintf('Missing output file(s) for experiment: %s\n', exp_1);
    BWanox = NaN;
    return
end


%%% open netCDF file
ncid_1=netcdf.open(['cgenie_output/Bremen_cluster/' exp_1 '/biogem/fields_biogem_3d.nc'],'nowrite');
ncid_2=netcdf.open(['cgenie_output/Bremen_cluster/' exp_1 '/biogem/fields_biogem_2d.nc'],'nowrite');
% ncid_1=netcdf.open(['cgenie_output/Sherry_Orig_Exps/' exp_1 '/biogem/fields_biogem_3d.nc'],'nowrite');
% ncid_2=netcdf.open(['cgenie_output/Sherry_Orig_Exps/' exp_1 '/biogem/fields_biogem_2d.nc'],'nowrite');
% read netCDf information
[ndims,nvars,ngatts,unlimdimid] = netcdf.inq(ncid_1);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% SET UP GRID
% load grid data
varid  = netcdf.inqVarID(ncid_1,'grid_level');
grid_k1 = netcdf.getVar(ncid_1,varid);
% flip array around diagonal to give (j,i) array orientation
grid_k1 = grid_k1';
% calculate grid dimensions
varid  = netcdf.inqVarID(ncid_1,'lat');
[dimname, dimlen] = netcdf.inqDim(ncid_1,varid);
jmax = dimlen;
varid  = netcdf.inqVarID(ncid_1,'lon');
[dimname, dimlen] = netcdf.inqDim(ncid_1,varid);
imax = dimlen;
varid  = netcdf.inqVarID(ncid_1,'zt');
[dimname, dimlen] = netcdf.inqDim(ncid_1,varid);
kmax = dimlen;
% load remaining grid information
varid  = netcdf.inqVarID(ncid_1,'zt');
grid_zt = netcdf.getVar(ncid_1,varid);
grid_zt = flipud(grid_zt);
varid  = netcdf.inqVarID(ncid_1,'zt_edges');
grid_zt_edges = netcdf.getVar(ncid_1,varid);
grid_zt_edges = flipud(grid_zt_edges);
% calculate topography
for i = 1:imax,
    for j = 1:jmax,
        if grid_k1(j,i) <= kmax          
            topo(j,i) = -grid_zt_edges(grid_k1(j,i));
        else
            topo(j,i) = 0.0;
        end
    end
end
% load and calculate remaining grid information
varid  = netcdf.inqVarID(ncid_1,'lat');
grid_lat = netcdf.getVar(ncid_1,varid);
varid  = netcdf.inqVarID(ncid_1,'lon');
grid_lon = netcdf.getVar(ncid_1,varid);
[latm laym] = meshgrid(grid_lat,-grid_zt);
varid  = netcdf.inqVarID(ncid_1,'lat_edges');
grid_lat_edges = netcdf.getVar(ncid_1,varid);
varid  = netcdf.inqVarID(ncid_1,'lon_edges');
grid_lon_edges = netcdf.getVar(ncid_1,varid);
[lats layb] = meshgrid(grid_lat_edges(1:jmax),-grid_zt_edges(1:kmax));
[latn layt] = meshgrid(grid_lat_edges(2:jmax+1),-grid_zt_edges(2:kmax+1));
% calculate cell volumes SX: edited
% NOTE: assume equal area grid, normalized area
data_V = zeros(kmax,jmax,imax);     % DH: calculates ocean volume
for i = 1:imax     % DH: runs through the whole ocean
  for j = 1:jmax   %  DH: runs through the whole ocean
    for k = 1:kmax     % DH: could start from a kmin here?
        data_V(k,:,:) = (grid_zt_edges(k) - grid_zt_edges(k+1))*(grid_lat_edges(j) - grid_lat_edges(j+1))*(grid_lon_edges(i) - grid_lon_edges(i+1));
    end
  end
end

% LOAD DATA
% check that the year exists
varid  = netcdf.inqVarID(ncid_1,'time');
timeslices = netcdf.getVar(ncid_1,varid);
[dimname, dimlen] = netcdf.inqDim(ncid_1,varid);
clear time;
while exist('time','var') == 0
    for n = 1:dimlen,
        if double(int32(100*timeslices(n)))/100 == timesliceid_1
            time = timesliceid_1;
            tid = n;
        end
    end
    if exist('time','var') == 0
        disp('   > WARNING: Year must be one of the following;');
        format long g;
        double(int32(100*timeslices(:)))/100
        format;
        timesliceid_1 = input('   > Time-slice year: ');
    end
end
% check that the variable name exists
varid = [];
while isempty(varid)
    for n = 0:nvars-1,
        [varname,xtype,dimids,natts] = netcdf.inqVar(ncid_1,n);
        if strcmp(varname,dataid_1)
            varid = n;
        end
    end
    if isempty(varid)
        disp('   > WARNING: Variable name must be one of the following;');
        for n = 0:nvars-1,
            [varname,xtype,dimids,natts] = netcdf.inqVar(ncid_1,n);
            varname
        end
        dataid_1 = input('   > Variable name: ','s');
    end
end
% load data DH, e.g. O2
% flip array around diagonal to give (j,i) array orientation
[varname,xtype,dimids,natts] = netcdf.inqVar(ncid_1,varid);
rawdata = netcdf.getVar(ncid_1,varid);
if length(dimids) == 4
    rawdata(1:imax,1:jmax,1:kmax) = rawdata(1:imax,1:jmax,1:kmax,tid);
    for n = 1:kmax,     % DH: start from a kmin?
        data_1(kmax - n + 1,1:jmax,1:imax) = rawdata(1:imax,1:jmax,n)';
    end
elseif length(dimids) == 3
    rawdata(1:imax,1:jmax,1:kmax) = rawdata(1:imax,1:jmax,1:kmax);
    for n = 1:kmax,     % DH: start from a kmin?
        data_1(kmax - n + 1,1:jmax,1:imax) = rawdata(1:imax,1:jmax,n)';
    end
elseif length(dimids) == 2     % DH: not sure what this is doing?
    rawdata(1:imax,1:jmax) = rawdata(1:imax,1:jmax);
    data_1(1:jmax,1:imax) = rawdata(1:imax,1:jmax)';
else
    data_1(:,:,:) = NaN;
end

% read netCDf information
[ndims,nvars,ngatts,unlimdimid] = netcdf.inq(ncid_2);


% *** SET UP GRID FOR SEAFLOOR ****************************************** %
%   DH: 
%   bit more tricky to restrict to shelfs 
%   idea: you need to provide a 2D array (36x36, e.g. created from grid_k1) 
%   1: grid_k1 >= the depth you want
%   0: deeper lat-lon ocean areas
%   then just calculate anoxia for area where 2D array is 1
% *********************************************************************** %
%
% load grid data
varid  = netcdf.inqVarID(ncid_2,'grid_level');
grid_k1(:,:) = netcdf.getVar(ncid_2,varid);
% flip array around diagonal to give (j,i) array orientation
grid_k1 = grid_k1';
% load and calculate remaining grid information
% calculate grid dimensions
varid  = netcdf.inqVarID(ncid_2,'lat');
[dimname, dimlen] = netcdf.inqDim(ncid_2,varid);
jmax = dimlen;
grid_lat = netcdf.getVar(ncid_2,varid);
varid  = netcdf.inqVarID(ncid_2,'lon');
[dimname, dimlen] = netcdf.inqDim(ncid_2,varid);
imax = dimlen;
grid_lon = netcdf.getVar(ncid_2,varid);
[lonm latm] = meshgrid(grid_lon,grid_lat);
varid  = netcdf.inqVarID(ncid_2,'lat_edges');
grid_lat_edges = netcdf.getVar(ncid_2,varid);
varid  = netcdf.inqVarID(ncid_2,'lon_edges');
grid_lon_edges = netcdf.getVar(ncid_2,varid);
[lonw lats] = meshgrid(grid_lon_edges(1:imax),grid_lat_edges(1:jmax));
[lone latn] = meshgrid(grid_lon_edges(2:imax+1),grid_lat_edges(2:jmax+1));
% Non-uniform grid
lat_max = sin(pi*lat_max/180.0);
lat_min = sin(pi*lat_min/180.0);
latn = sin(pi*latn/180.0);
lats = sin(pi*lats/180.0);
%initialize dummy topography
topo = zeros(jmax,imax);
layb = zeros(jmax,imax);
%i=1 longitude grid origin
grid_lon_origin = grid_lon_edges(1);

% *** SET PRIMARY GRIDDED DATASET *************************************** %
%
% *********************************************************************** %
%
% check that the year exists
varid  = netcdf.inqVarID(ncid_2,'time');
timeslices = netcdf.getVar(ncid_2,varid);
[dimname, dimlen] = netcdf.inqDim(ncid_2,varid);
clear time;
while exist('time','var') == 0
    for n = 1:dimlen,
        if double(int32(100*timeslices(n)))/100 == timesliceid_1
            time = timesliceid_1;
            tid = n;
        end
    end
    if exist('time','var') == 0
        disp('   > WARNING: Year must be one of the following;');
        format long g;
        double(int32(100*timeslices(:)))/100
        format;
        timesliceid_1 = input('   > Time-slice year: ');
    end
end
% check that the variable name exists
varid = [];
while isempty(varid)
    for n = 0:nvars-1,
        [varname,xtype,dimids,natts] = netcdf.inqVar(ncid_2,n);
        if strcmp(varname,dataid_2)
            varid = n;
        end
    end
    if isempty(varid)
        disp('   > WARNING: Variable name must be one of the following;');
        for n = 0:nvars-1,
            [varname,xtype,dimids,natts] = netcdf.inqVar(ncid_2,n);
            varname
        end
        dataid_2 = input('   > Variable name: ','s');
    end
end
% load data, DH: e.g. O2
% flip array around diagonal to give (j,i) array orientation
[varname,xtype,dimids,natts] = netcdf.inqVar(ncid_2,varid);
rawdata = netcdf.getVar(ncid_2,varid);
if length(dimids) == 3
    rawdata(1:imax,1:jmax) = rawdata(1:imax,1:jmax,tid);
    data_2(1:jmax,1:imax) = rawdata(1:imax,1:jmax)';
elseif length(dimids) == 2
    rawdata(1:imax,1:jmax) = rawdata(1:imax,1:jmax);
    data_2(1:jmax,1:imax) = rawdata(1:imax,1:jmax)';
else
    data_2(:,:) = NaN;
end

% SX: make masks for data_1 and data_2
mask_1 = zeros(kmax,jmax,imax);
for i = 1:imax
    for j = 1:jmax
        temp_k = grid_k1(j,i);
        flag = temp_k >=9 && temp_k <=15; % the 4 shelves are at depths 9, 11, 13, & 15 in all 3 worlds
        if flag
            for k = temp_k:kmax
                mask_1(k,j,i) = 1;
            end
        else
            for k = temp_k:kmax
                mask_1(k,j,i) = 0;
            end
        end
    end
end

mask_2 = zeros(jmax,imax);
for i = 1:imax
    for j = 1:jmax
        temp_k = grid_k1(j,i);
        flag = temp_k >=9 && temp_k <=15; % the 4 shelves are at depths 9, 11, 13, & 15 in all 3 worlds
        if flag
            mask_2(j,i) = 1;
        else
            mask_2(j,i) = 0;
        end
    end
end
        
% calculate anoxia percentage
clear anoxid
data_1(data_1<=-0.9E19 | data_1>= 0.9E36)=NaN;
data_1(data_1<0)=0;
%data_1(data_1<0 | data_1>= 0.9E36)=NaN;
oceanid = find(data_1>=0 & mask_1 == 1);
anoxid = find(data_1<=anoxthr & data_1>=0 & mask_1 == 1);
% Dom
Globalanox = sum(data_V(anoxid))/sum(data_V(oceanid))*100;
% GlobalH2S = 100- sum(data_V(anoxid))/sum(data_V(oceanid))*100

clear anoxid
data_2(data_2<=-0.9E19 | data_2>= 0.9E36)=NaN;
data_2(data_2<0)=0;
% data_2(data_2<0 | data_2>= 0.9E36)=NaN;
oceanid = find(data_2>=0 & mask_2 == 1);     % DH: This should work to check where mask == 1 (just check that mask has the correct orientation)
anoxid = find(data_2<=anoxthr & data_2>=0 & mask_2 == 1);     % DH: This should work to check where mask == 1
% BWanox = sum(anoxid)/sum(oceanid)*100; % SX: commented out
anoxid_size = size(anoxid,1);
oceanid_size = size(oceanid,1);
BWanox = size(anoxid,1)/size(oceanid,1)*100; % SX: added
% BWH2S = 100-sum(anoxid)/sum(oceanid)*100

netcdf.close(ncid_1);
netcdf.close(ncid_2);
