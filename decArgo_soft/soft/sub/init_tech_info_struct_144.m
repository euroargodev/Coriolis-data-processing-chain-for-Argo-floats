% ------------------------------------------------------------------------------
% Get the basic structure to read CTS5-USEA technical data.
%
% SYNTAX :
%  [o_techSectionList, o_techInfoStruct] = init_tech_info_struct_144
%
% INPUT PARAMETERS :
%
% OUTPUT PARAMETERS :
%   o_techSectionList : list of sections
%   o_techInfoStruct  : information on each section
%
% EXAMPLES :
%
% SEE ALSO : 
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   06/17/2022 - RNU - creation
% ------------------------------------------------------------------------------
function [o_techSectionList, o_techInfoStruct] = init_tech_info_struct_144

% output parameters initialization
o_techSectionList = [];
o_techInfoStruct = [];

% number used to group traj information
global g_decArgo_trajItemGroupNum;

% global measurement codes
global g_MC_CycleStart;
global g_MC_DST;
global g_MC_FST;
global g_MC_PST;
global g_MC_MinPresInDriftAtPark;
global g_MC_MaxPresInDriftAtPark;
global g_MC_PET;
global g_MC_MaxPresInDescToProf;
global g_MC_DPST;
global g_MC_MinPresInDriftAtProf;
global g_MC_MaxPresInDriftAtProf;
global g_MC_AST;
global g_MC_IceAscentAbort;
global g_MC_AET;
global g_MC_SpyAtSurface;
global g_MC_Surface;
global g_MC_InAirSingleMeasRelativeToTET;
global g_MC_Grounded;

% list of expected sections
o_techSectionList = [ ...
   {'SYSTEM'} ...
   {'GPS'} ...
   {'USER'} ...
   {'ACTIVATION'} ...
   {'PROFILE'} ...
   {'DATA'} ...
   {'POWER'} ...
   {'ALARM'} ...
   {'SENSOR_SUNA'} ...
   {'SENSOR_UVP6'} ...
   {'SENSOR_RAMSES'} ...
   {'SENSOR_SBEPH'} ...
   {'SENSOR_FLTRIDER'} ...
   {'ENERGY'} ...
   ];

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
presOffset = init_basic_struct;
presOffset.pattern = 'Pe offset=%f dbar';
presOffset.count = 1;

presOffset.id{end+1} = 1;
presOffset.name{end+1} = 'external pressure offset (dbar)';
presOffset.fmt{end+1} = '%g';
presOffset.tech{end+1} = get_cts5_tech_data_init_struct(102, 'External pressure offset (dbar)');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
intPres = init_basic_struct;
intPres.pattern = 'Pi=%f mbar';
intPres.count = 1;

intPres.id{end+1} = 1;
intPres.name{end+1} = 'internal pressure (mbar)';
intPres.fmt{end+1} = '%g';
intPres.tech{end+1} = get_cts5_tech_data_init_struct(103, 'Internal pressure (mbar)');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
intPresTempComp = init_basic_struct;
intPresTempComp.pattern = 'Pi temp=%f mbar';
intPresTempComp.count = 1;

intPresTempComp.id{end+1} = 1;
intPresTempComp.name{end+1} = 'internal pressure compensated in temperature (mbar)';
intPresTempComp.fmt{end+1} = '%g';
intPresTempComp.tech{end+1} = get_cts5_tech_data_init_struct(271, 'Internal pressure compensated in temperature (mbar)');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
battVolt = init_basic_struct;
battVolt.pattern = 'Vbatt=%f V';
battVolt.count = 1;

battVolt.id{end+1} = 1;
battVolt.name{end+1} = 'no_load battery voltage (V)';
battVolt.fmt{end+1} = '%g';
battVolt.tech{end+1} = get_cts5_tech_data_init_struct(104, 'No-load battery voltage (V)');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
minBattVolt = init_basic_struct;
minBattVolt.pattern = 'Vbatt peak min=%f V (%u dbar)';
minBattVolt.count = 2;

minBattVolt.id{end+1} = 1;
minBattVolt.name{end+1} = 'min battery voltage under load (V)';
minBattVolt.fmt{end+1} = '%g';
minBattVolt.tech{end+1} = get_cts5_tech_data_init_struct(105, 'Min battery voltage under load (V)');

minBattVolt.id{end+1} = 2;
minBattVolt.name{end+1} = 'pressure of min battery voltage under load (dbar)';
minBattVolt.fmt{end+1} = '%d';
minBattVolt.tech{end+1} = get_cts5_tech_data_init_struct(210, 'Pressure of min battery voltage under load (dbar)');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
externalTemp = init_basic_struct;
externalTemp.pattern = 'Te air=%f degC';
externalTemp.count = 1;

externalTemp.id{end+1} = 1;
externalTemp.name{end+1} = 'external temperature (air) (degC)';
externalTemp.fmt{end+1} = '%g';
externalTemp.traj{end+1} = get_cts5_traj_data_init_struct(...
   g_MC_InAirSingleMeasRelativeToTET, 'TEMP', ...
   'External temperature (air) (degC)');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
externalPres = init_basic_struct;
externalPres.pattern = 'Pe air=%f dbar';
externalPres.count = 1;

externalPres.id{end+1} = 1;
externalPres.name{end+1} = 'external pressure (air) (dbar)';
externalPres.fmt{end+1} = '%g';
externalPres.traj{end+1} = get_cts5_traj_data_init_struct(...
   g_MC_InAirSingleMeasRelativeToTET, 'PRES', ...
   'External pressure (air) (dbar)');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
internalTemp = init_basic_struct;
internalTemp.pattern = 'Ti=%f degC';
internalTemp.count = 1;

internalTemp.id{end+1} = 1;
internalTemp.name{end+1} = 'internal temperature (degC)';
internalTemp.fmt{end+1} = '%g';
internalTemp.tech{end+1} = get_cts5_tech_data_init_struct(206, 'Internal temperature (degC)');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
o_techInfoStruct.SYSTEM = [];
o_techInfoStruct.SYSTEM{end+1} = presOffset;
o_techInfoStruct.SYSTEM{end+1} = intPres;
o_techInfoStruct.SYSTEM{end+1} = intPresTempComp;
o_techInfoStruct.SYSTEM{end+1} = battVolt;
o_techInfoStruct.SYSTEM{end+1} = minBattVolt;
o_techInfoStruct.SYSTEM{end+1} = externalTemp;
o_techInfoStruct.SYSTEM{end+1} = externalPres;
o_techInfoStruct.SYSTEM{end+1} = internalTemp;
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
gpsLoc = init_basic_struct;
gpsLoc.pattern = 'UTC=%u-%u-%u %u:%u:%u Lat=%f%c Long=%f%c Clock drift=%f s';
gpsLoc.count = 11;

gpsLoc.id{end+1} = 1:6;
gpsLoc.func{end+1} = '@(x) datenum(sprintf(''%02d%02d%02d%02d%02d%02d'', x(1), x(2), x(3), x(4), x(5), x(6)), ''yymmddHHMMSS'') - g_decArgo_janFirst1950InMatlab';
gpsLoc.func1{end+1} = '@(x) adjust_time_cts5(x)';
gpsLoc.func2{end+1} = '@(x) julian_2_gregorian_dec_argo(x)';
gpsLoc.name{end+1} = 'GPS location date';
gpsLoc.fmt{end+1} = '%g';
gpsLoc.time{end+1} = get_cts5_time_data_init_struct(...
   'GPS LOCATION TIME', 'JULD');
gpsLoc.traj{end+1} = get_cts5_traj_data_init_struct(...
   g_MC_Surface, 'JULD', ...
   'GPS location date');
gpsLoc.traj{end}.group = g_decArgo_trajItemGroupNum;

gpsLoc.id{end+1} = 7:8;
gpsLoc.func{end+1} = '@(x) compute_latitude(x(1), x(2))';
gpsLoc.func1{end+1} = [];
gpsLoc.func2{end+1} = [];
gpsLoc.name{end+1} = 'GPS location latitude';
gpsLoc.fmt{end+1} = '%g';
gpsLoc.time{end+1} = [];
gpsLoc.traj{end+1} = get_cts5_traj_data_init_struct(...
   g_MC_Surface, 'LATITUDE', ...
   'GPS location latitude');
gpsLoc.traj{end}.group = g_decArgo_trajItemGroupNum;

gpsLoc.id{end+1} = 9:10;
gpsLoc.func{end+1} = '@(x) compute_longitude(x(1), x(2))';
gpsLoc.func1{end+1} = [];
gpsLoc.func2{end+1} = [];
gpsLoc.name{end+1} = 'GPS location longitude';
gpsLoc.fmt{end+1} = '%g';
gpsLoc.time{end+1} = [];
gpsLoc.traj{end+1} = get_cts5_traj_data_init_struct(...
   g_MC_Surface, 'LONGITUDE', ...
   'GPS location longitude');
gpsLoc.traj{end}.group = g_decArgo_trajItemGroupNum;
g_decArgo_trajItemGroupNum = g_decArgo_trajItemGroupNum + 1;

gpsLoc.id{end+1} = 11;
gpsLoc.func{end+1} = [];
gpsLoc.func1{end+1} = [];
gpsLoc.func2{end+1} = [];
gpsLoc.name{end+1} = 'Clock offset';
gpsLoc.fmt{end+1} = '%g';
gpsLoc.time{end+1} = [];
gpsLoc.traj{end+1} = [];

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
o_techInfoStruct.GPS = [];
o_techInfoStruct.GPS{end+1} = gpsLoc;
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
nkeId = init_basic_struct;
nkeId.pattern = 'WC=%s';
nkeId.count = 1;

nkeId.id{end+1} = 1;
nkeId.name{end+1} = 'NKE ID';
nkeId.fmt{end+1} = '%s';
nkeId.meta{end+1} = get_cts5_meta_data_init_struct(303, 'NKE ID');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
o_techInfoStruct.USER = [];
o_techInfoStruct.USER{end+1} = nkeId;
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
presActStart = init_basic_struct;
presActStart.pattern = 'UTC=%u-%u-%u %u:%u:%u Pressure Detection start';
presActStart.count = 6;

presActStart.id{end+1} = 1:6;
presActStart.func{end+1} = '@(x) datenum(sprintf(''%02d%02d%02d%02d%02d%02d'', x(1), x(2), x(3), x(4), x(5), x(6)), ''yymmddHHMMSS'') - g_decArgo_janFirst1950InMatlab';
presActStart.func1{end+1} = '@(x) adjust_time_cts5(x)';
presActStart.func2{end+1} = '@(x) julian_2_gregorian_dec_argo(x)';
presActStart.name{end+1} = 'pressure activation start';
presActStart.fmt{end+1} = '%g';
presActStart.tech{end+1} = get_cts5_tech_data_init_struct(207, 'Pressure activation start');
presActStart.tech{end}.func = '@(x) format_date_yyyymmddhhmiss_dec_argo(x)';
presActStart.tech{end}.func1 = '@(x) adjust_time_cts5(x)';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
presActStop = init_basic_struct;
presActStop.pattern = 'UTC=%u-%u-%u %u:%u:%u Pressure Detection stop';
presActStop.count = 6;

presActStop.id{end+1} = 1:6;
presActStop.func{end+1} = '@(x) datenum(sprintf(''%02d%02d%02d%02d%02d%02d'', x(1), x(2), x(3), x(4), x(5), x(6)), ''yymmddHHMMSS'') - g_decArgo_janFirst1950InMatlab';
presActStop.func1{end+1} = '@(x) adjust_time_cts5(x)';
presActStop.func2{end+1} = '@(x) julian_2_gregorian_dec_argo(x)';
presActStop.name{end+1} = 'pressure activation stop';
presActStop.fmt{end+1} = '%g';
presActStop.tech{end+1} = get_cts5_tech_data_init_struct(208, 'Pressure activation stop');
presActStop.tech{end}.func = '@(x) format_date_yyyymmddhhmiss_dec_argo(x)';
presActStop.tech{end}.func1 = '@(x) adjust_time_cts5(x)';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
o_techInfoStruct.ACTIVATION = [];
o_techInfoStruct.ACTIVATION{end+1} = presActStart;
o_techInfoStruct.ACTIVATION{end+1} = presActStop;
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
buoyancyReduction = init_basic_struct;
buoyancyReduction.pattern = 'UTC=%u-%u-%u %u:%u:%u Flotation=%f cm3 (%u)';
buoyancyReduction.count = 8;

buoyancyReduction.id{end+1} = 1:6;
buoyancyReduction.func{end+1} = '@(x) datenum(sprintf(''%02d%02d%02d%02d%02d%02d'', x(1), x(2), x(3), x(4), x(5), x(6)), ''yymmddHHMMSS'') - g_decArgo_janFirst1950InMatlab';
buoyancyReduction.func1{end+1} = '@(x) adjust_time_cts5(x)';
buoyancyReduction.func2{end+1} = '@(x) julian_2_gregorian_dec_argo(x)';
buoyancyReduction.name{end+1} = 'buoyancy reduction start date';
buoyancyReduction.fmt{end+1} = '%g';
buoyancyReduction.tech{end+1} = [];
buoyancyReduction.time{end+1} = get_cts5_time_data_init_struct(...
   'CYCLE START TIME', 'JULD');
buoyancyReduction.traj{end+1} = get_cts5_traj_data_init_struct(...
   g_MC_CycleStart, 'JULD', ...
   'Buoyancy reduction start date');

buoyancyReduction.id{end+1} = 7;
buoyancyReduction.func{end+1} = [];
buoyancyReduction.func1{end+1} = [];
buoyancyReduction.func2{end+1} = [];
buoyancyReduction.name{end+1} = 'volume of transfered oil during buoyancy reduction (cm3)';
buoyancyReduction.fmt{end+1} = '%g';
buoyancyReduction.tech{end+1} = get_cts5_tech_data_init_struct(106, 'Volume of transfered oil during buoyancy reduction (cm3)');
buoyancyReduction.time{end+1} = [];
buoyancyReduction.traj{end+1} = [];

buoyancyReduction.id{end+1} = 8;
buoyancyReduction.func{end+1} = [];
buoyancyReduction.func1{end+1} = [];
buoyancyReduction.func2{end+1} = [];
buoyancyReduction.name{end+1} = 'number of valve actions during buoyancy reduction';
buoyancyReduction.fmt{end+1} = '%d';
buoyancyReduction.tech{end+1} = get_cts5_tech_data_init_struct(107, 'Number of valve actions during buoyancy reduction');
buoyancyReduction.time{end+1} = [];
buoyancyReduction.traj{end+1} = [];

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
firstStabilization = init_basic_struct;
firstStabilization.pattern = 'UTC=%u-%u-%u %u:%u:%u First stabilization=%u dbar';
firstStabilization.count = 7;

firstStabilization.id{end+1} = 1:6;
firstStabilization.func{end+1} = '@(x) datenum(sprintf(''%02d%02d%02d%02d%02d%02d'', x(1), x(2), x(3), x(4), x(5), x(6)), ''yymmddHHMMSS'') - g_decArgo_janFirst1950InMatlab';
firstStabilization.func1{end+1} = '@(x) adjust_time_cts5(x)';
firstStabilization.func2{end+1} = '@(x) julian_2_gregorian_dec_argo(x)';
firstStabilization.name{end+1} = 'first stabilization date';
firstStabilization.fmt{end+1} = '%g';
firstStabilization.tech{end+1} = [];
firstStabilization.time{end+1} = get_cts5_time_data_init_struct(...
   'FIRST STABILIZATION TIME', 'JULD');
firstStabilization.traj{end+1} = get_cts5_traj_data_init_struct(...
   g_MC_FST, 'JULD', ...
   'First stabilization date');
firstStabilization.traj{end}.group = g_decArgo_trajItemGroupNum;

firstStabilization.id{end+1} = 7;
firstStabilization.func{end+1} = [];
firstStabilization.func1{end+1} = [];
firstStabilization.func2{end+1} = [];
firstStabilization.name{end+1} = 'first stabilization pressure';
firstStabilization.fmt{end+1} = '%d';
firstStabilization.tech{end+1} = [];
firstStabilization.time{end+1} = [];
firstStabilization.traj{end+1} = get_cts5_traj_data_init_struct(...
   g_MC_FST, 'PRES', ...
   'First stabilization pressure (dbar)');
firstStabilization.traj{end}.group = g_decArgo_trajItemGroupNum;
g_decArgo_trajItemGroupNum = g_decArgo_trajItemGroupNum + 1;

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
descentToParkingDepth = init_basic_struct;
descentToParkingDepth.pattern = 'UTC=%u-%u-%u %u:%u:%u Descent=%f cm3 (%u)';
descentToParkingDepth.count = 8;

descentToParkingDepth.id{end+1} = 1:6;
descentToParkingDepth.func{end+1} = '@(x) datenum(sprintf(''%02d%02d%02d%02d%02d%02d'', x(1), x(2), x(3), x(4), x(5), x(6)), ''yymmddHHMMSS'') - g_decArgo_janFirst1950InMatlab';
descentToParkingDepth.func1{end+1} = '@(x) adjust_time_cts5(x)';
descentToParkingDepth.func2{end+1} = '@(x) julian_2_gregorian_dec_argo(x)';
descentToParkingDepth.name{end+1} = 'descent to parking depth start date';
descentToParkingDepth.fmt{end+1} = '%g';
descentToParkingDepth.tech{end+1} = [];
descentToParkingDepth.time{end+1} = get_cts5_time_data_init_struct(...
   'DESCENT TO PARK START TIME', 'JULD');
descentToParkingDepth.traj{end+1} = get_cts5_traj_data_init_struct(...
   g_MC_DST, 'JULD', ...
   'Descent to parking depth start date');

descentToParkingDepth.id{end+1} = 7;
descentToParkingDepth.func{end+1} = [];
descentToParkingDepth.func1{end+1} = [];
descentToParkingDepth.func2{end+1} = [];
descentToParkingDepth.name{end+1} = 'volume of transfered oil during descent to parking depth (cm3)';
descentToParkingDepth.fmt{end+1} = '%g';
descentToParkingDepth.tech{end+1} = get_cts5_tech_data_init_struct(108, 'Volume of transfered oil during descent to parking depth (cm3)');
descentToParkingDepth.time{end+1} = [];
descentToParkingDepth.traj{end+1} = [];

descentToParkingDepth.id{end+1} = 8;
descentToParkingDepth.func{end+1} = [];
descentToParkingDepth.func1{end+1} = [];
descentToParkingDepth.func2{end+1} = [];
descentToParkingDepth.name{end+1} = 'number of valve actions during descent to parking depth';
descentToParkingDepth.fmt{end+1} = '%d';
descentToParkingDepth.tech{end+1} = get_cts5_tech_data_init_struct(109, 'Number of valve actions during descent to parking depth');
descentToParkingDepth.time{end+1} = [];
descentToParkingDepth.traj{end+1} = [];

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
descentToParkingIDepth = init_basic_struct;
descentToParkingIDepth.pattern = 'UTC=%u-%u-%u %u:%u:%u Descent_%u=%f cm3 (%u)';
descentToParkingIDepth.count = 9;

descentToParkingIDepth.id{end+1} = 7;
descentToParkingIDepth.func{end+1} = [];
descentToParkingIDepth.func1{end+1} = [];
descentToParkingIDepth.func2{end+1} = [];
descentToParkingIDepth.name{end+1} = 'parking number'; % used to manage multi-parking
descentToParkingIDepth.fmt{end+1} = '%d';
descentToParkingIDepth.tech{end+1} = [];
descentToParkingIDepth.time{end+1} = [];
descentToParkingIDepth.traj{end+1} = [];

descentToParkingIDepth.id{end+1} = 1:6;
descentToParkingIDepth.func{end+1} = '@(x) datenum(sprintf(''%02d%02d%02d%02d%02d%02d'', x(1), x(2), x(3), x(4), x(5), x(6)), ''yymmddHHMMSS'') - g_decArgo_janFirst1950InMatlab';
descentToParkingIDepth.func1{end+1} = '@(x) adjust_time_cts5(x)';
descentToParkingIDepth.func2{end+1} = '@(x) julian_2_gregorian_dec_argo(x)';
descentToParkingIDepth.name{end+1} = 'descent to parking #I depth start date';
descentToParkingIDepth.fmt{end+1} = '%g';
descentToParkingIDepth.tech{end+1} = [];
descentToParkingIDepth.time{end+1} = get_cts5_time_data_init_struct(...
   'DESCENT TO PARK START TIME', 'JULD');
descentToParkingIDepth.traj{end+1} = get_cts5_traj_data_init_struct(...
   g_MC_DST, 'JULD', ...
   'Descent to parking depth start date');

descentToParkingIDepth.id{end+1} = 8;
descentToParkingIDepth.func{end+1} = [];
descentToParkingIDepth.func1{end+1} = [];
descentToParkingIDepth.func2{end+1} = [];
descentToParkingIDepth.name{end+1} = 'volume of transfered oil during descent to parking #I depth (cm3)';
descentToParkingIDepth.fmt{end+1} = '%g';
descentToParkingIDepth.tech{end+1} = get_cts5_tech_data_init_struct(196, 'Volume of transfered oil during descent to parking #I depth (cm3)');
descentToParkingIDepth.time{end+1} = [];
descentToParkingIDepth.traj{end+1} = [];

descentToParkingIDepth.id{end+1} = 9;
descentToParkingIDepth.func{end+1} = [];
descentToParkingIDepth.func1{end+1} = [];
descentToParkingIDepth.func2{end+1} = [];
descentToParkingIDepth.name{end+1} = 'number of valve actions during descent to parking #I depth';
descentToParkingIDepth.fmt{end+1} = '%d';
descentToParkingIDepth.tech{end+1} = get_cts5_tech_data_init_struct(197, 'Number of valve actions during descent to parking #I depth');
descentToParkingIDepth.time{end+1} = [];
descentToParkingIDepth.traj{end+1} = [];

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% grounding information reported in CSV file only because in TECH information
% only one is reported => retrieved from events #35 and #36 where all are reported
groundingDescToPark = init_basic_struct;
groundingDescToPark.pattern = 'UTC=%u-%u-%u %u:%u:%u Grounding Descent=%u dbar';
groundingDescToPark.count = 7;

groundingDescToPark.id{end+1} = 1:6;
groundingDescToPark.func{end+1} = '@(x) datenum(sprintf(''%02d%02d%02d%02d%02d%02d'', x(1), x(2), x(3), x(4), x(5), x(6)), ''yymmddHHMMSS'') - g_decArgo_janFirst1950InMatlab';
groundingDescToPark.func1{end+1} = '@(x) adjust_time_cts5(x)';
groundingDescToPark.func2{end+1} = '@(x) julian_2_gregorian_dec_argo(x)';
groundingDescToPark.name{end+1} = 'grounding (during descent to park) start date';
groundingDescToPark.fmt{end+1} = '%g';

groundingDescToPark.id{end+1} = 7;
groundingDescToPark.func{end+1} = [];
groundingDescToPark.func1{end+1} = [];
groundingDescToPark.func2{end+1} = [];
groundingDescToPark.name{end+1} = 'grounding (during descent to park) pressure (dbar)';
groundingDescToPark.fmt{end+1} = '%g';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% grounding information reported in CSV file only because in TECH information
% only one is reported => retrieved from events #35 and #36 where all are reported
groundingDescToParkI = init_basic_struct;
groundingDescToParkI.pattern = 'UTC=%u-%u-%u %u:%u:%u Grounding Descent_%u=%u dbar';
groundingDescToParkI.count = 8;

groundingDescToParkI.id{end+1} = 7;
groundingDescToParkI.func{end+1} = [];
groundingDescToParkI.func1{end+1} = [];
groundingDescToParkI.func2{end+1} = [];
groundingDescToParkI.name{end+1} = 'parking number'; % used to manage multi-parking
groundingDescToParkI.fmt{end+1} = '%d';

groundingDescToParkI.id{end+1} = 1:6;
groundingDescToParkI.func{end+1} = '@(x) datenum(sprintf(''%02d%02d%02d%02d%02d%02d'', x(1), x(2), x(3), x(4), x(5), x(6)), ''yymmddHHMMSS'') - g_decArgo_janFirst1950InMatlab';
groundingDescToParkI.func1{end+1} = '@(x) adjust_time_cts5(x)';
groundingDescToParkI.func2{end+1} = '@(x) julian_2_gregorian_dec_argo(x)';
groundingDescToParkI.name{end+1} = 'grounding (during descent to park #I) start date';
groundingDescToParkI.fmt{end+1} = '%g';

groundingDescToParkI.id{end+1} = 8;
groundingDescToParkI.func{end+1} = [];
groundingDescToParkI.func1{end+1} = [];
groundingDescToParkI.func2{end+1} = [];
groundingDescToParkI.name{end+1} = 'grounding (during descent to park #I) pressure (dbar)';
groundingDescToParkI.fmt{end+1} = '%g';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
groundingDescToParkEscape = init_basic_struct;
groundingDescToParkEscape.pattern = 'UTC=%u-%u-%u %u:%u:%u Grounding Descent escape=%f cm3';
groundingDescToParkEscape.count = 7;

groundingDescToParkEscape.id{end+1} = 1:6;
groundingDescToParkEscape.func{end+1} = '@(x) datenum(sprintf(''%02d%02d%02d%02d%02d%02d'', x(1), x(2), x(3), x(4), x(5), x(6)), ''yymmddHHMMSS'') - g_decArgo_janFirst1950InMatlab';
groundingDescToParkEscape.func1{end+1} = '@(x) adjust_time_cts5(x)';
groundingDescToParkEscape.func2{end+1} = '@(x) julian_2_gregorian_dec_argo(x)';
groundingDescToParkEscape.name{end+1} = 'grounding (during descent to park) end date';
groundingDescToParkEscape.fmt{end+1} = '%g';
groundingDescToParkEscape.tech{end+1} = get_cts5_tech_data_init_struct(110, 'Grounding (during descent to park) end date');
groundingDescToParkEscape.tech{end}.func = '@(x) format_date_yyyymmddhhmiss_dec_argo(x)';
groundingDescToParkEscape.tech{end}.func1 = '@(x) adjust_time_cts5(x)';

groundingDescToParkEscape.id{end+1} = 7;
groundingDescToParkEscape.func{end+1} = [];
groundingDescToParkEscape.func1{end+1} = [];
groundingDescToParkEscape.func2{end+1} = [];
groundingDescToParkEscape.name{end+1} = 'volume of transfered oil to escape from grounding (during descent to park) (cm3)';
groundingDescToParkEscape.fmt{end+1} = '%g';
groundingDescToParkEscape.tech{end+1} = get_cts5_tech_data_init_struct(111, 'Volume of transfered oil to escape from grounding (during descent to park) (cm3)');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
driftAtParkingDepth = init_basic_struct;
driftAtParkingDepth.pattern = 'UTC=%u-%u-%u %u:%u:%u Park=%u/%u dbar (%u/%u) stability=%u/%u';
driftAtParkingDepth.count = 12;

driftAtParkingDepth.id{end+1} = 1:6;
driftAtParkingDepth.func{end+1} = '@(x) datenum(sprintf(''%02d%02d%02d%02d%02d%02d'', x(1), x(2), x(3), x(4), x(5), x(6)), ''yymmddHHMMSS'') - g_decArgo_janFirst1950InMatlab';
driftAtParkingDepth.func1{end+1} = '@(x) adjust_time_cts5(x)';
driftAtParkingDepth.func2{end+1} = '@(x) julian_2_gregorian_dec_argo(x)';
driftAtParkingDepth.name{end+1} = 'drift at parking depth start date';
driftAtParkingDepth.fmt{end+1} = '%g';
driftAtParkingDepth.tech{end+1} = [];
driftAtParkingDepth.time{end+1} = get_cts5_time_data_init_struct(...
   'PARK START TIME', 'JULD');
driftAtParkingDepth.traj{end+1} = get_cts5_traj_data_init_struct(...
   g_MC_PST, 'JULD', ...
   'Drift at parking depth start date');

driftAtParkingDepth.id{end+1} = 7;
driftAtParkingDepth.func{end+1} = [];
driftAtParkingDepth.func1{end+1} = [];
driftAtParkingDepth.func2{end+1} = [];
driftAtParkingDepth.name{end+1} = 'min pressure during drift at parking depth (dbar)';
driftAtParkingDepth.fmt{end+1} = '%d';
driftAtParkingDepth.tech{end+1} = [];
driftAtParkingDepth.time{end+1} = [];
driftAtParkingDepth.traj{end+1} = get_cts5_traj_data_init_struct(...
   g_MC_MinPresInDriftAtPark, 'PRES', ...
   'Min pressure during drift at parking depth (dbar)');

driftAtParkingDepth.id{end+1} = 8;
driftAtParkingDepth.func{end+1} = [];
driftAtParkingDepth.func1{end+1} = [];
driftAtParkingDepth.func2{end+1} = [];
driftAtParkingDepth.name{end+1} = 'max pressure during drift at parking depth (dbar)';
driftAtParkingDepth.fmt{end+1} = '%d';
driftAtParkingDepth.tech{end+1} = [];
driftAtParkingDepth.time{end+1} = [];
driftAtParkingDepth.traj{end+1} = get_cts5_traj_data_init_struct(...
   g_MC_MaxPresInDriftAtPark, 'PRES', ...
   'Max pressure during drift at parking depth (dbar)');

driftAtParkingDepth.id{end+1} = 9;
driftAtParkingDepth.func{end+1} = [];
driftAtParkingDepth.func1{end+1} = [];
driftAtParkingDepth.func2{end+1} = [];
driftAtParkingDepth.name{end+1} = 'number of valve actions during drift at parking depth';
driftAtParkingDepth.fmt{end+1} = '%d';
driftAtParkingDepth.tech{end+1} = get_cts5_tech_data_init_struct(112, 'Number of valve actions during drift at parking depth');
driftAtParkingDepth.time{end+1} = [];
driftAtParkingDepth.traj{end+1} = [];

driftAtParkingDepth.id{end+1} = 10;
driftAtParkingDepth.func{end+1} = [];
driftAtParkingDepth.func1{end+1} = [];
driftAtParkingDepth.func2{end+1} = [];
driftAtParkingDepth.name{end+1} = 'number of pump actions during drift at parking depth';
driftAtParkingDepth.fmt{end+1} = '%d';
driftAtParkingDepth.tech{end+1} = get_cts5_tech_data_init_struct(113, 'Number of pump actions during drift at parking depth');
driftAtParkingDepth.time{end+1} = [];
driftAtParkingDepth.traj{end+1} = [];

driftAtParkingDepth.id{end+1} = 11;
driftAtParkingDepth.func{end+1} = [];
driftAtParkingDepth.func1{end+1} = [];
driftAtParkingDepth.func2{end+1} = [];
driftAtParkingDepth.name{end+1} = 'number of entries in park margin during drift at parking depth';
driftAtParkingDepth.fmt{end+1} = '%d';
driftAtParkingDepth.tech{end+1} = get_cts5_tech_data_init_struct(114, 'Number of entries in park margin during drift at parking depth');
driftAtParkingDepth.time{end+1} = [];
driftAtParkingDepth.traj{end+1} = [];

driftAtParkingDepth.id{end+1} = 12;
driftAtParkingDepth.func{end+1} = [];
driftAtParkingDepth.func1{end+1} = [];
driftAtParkingDepth.func2{end+1} = [];
driftAtParkingDepth.name{end+1} = 'number of exit from park margin during drift at parking depth';
driftAtParkingDepth.fmt{end+1} = '%d';
driftAtParkingDepth.tech{end+1} = get_cts5_tech_data_init_struct(115, 'Number of exit from park margin during drift at parking depth');
driftAtParkingDepth.time{end+1} = [];
driftAtParkingDepth.traj{end+1} = [];

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
driftAtParkingIDepth = init_basic_struct;
driftAtParkingIDepth.pattern = 'UTC=%u-%u-%u %u:%u:%u Park_%u=%u/%u dbar (%u/%u) stability=%u/%u';
driftAtParkingIDepth.count = 13;

driftAtParkingIDepth.id{end+1} = 7;
driftAtParkingIDepth.func{end+1} = [];
driftAtParkingIDepth.func1{end+1} = [];
driftAtParkingIDepth.func2{end+1} = [];
driftAtParkingIDepth.name{end+1} = 'parking number'; % used to manage multi-parking
driftAtParkingIDepth.fmt{end+1} = '%d';
driftAtParkingIDepth.tech{end+1} = [];
driftAtParkingIDepth.time{end+1} = [];
driftAtParkingIDepth.traj{end+1} = [];

driftAtParkingIDepth.id{end+1} = 1:6;
driftAtParkingIDepth.func{end+1} = '@(x) datenum(sprintf(''%02d%02d%02d%02d%02d%02d'', x(1), x(2), x(3), x(4), x(5), x(6)), ''yymmddHHMMSS'') - g_decArgo_janFirst1950InMatlab';
driftAtParkingIDepth.func1{end+1} = '@(x) adjust_time_cts5(x)';
driftAtParkingIDepth.func2{end+1} = '@(x) julian_2_gregorian_dec_argo(x)';
driftAtParkingIDepth.name{end+1} = 'drift at parking #I depth start date';
driftAtParkingIDepth.fmt{end+1} = '%g';
driftAtParkingIDepth.tech{end+1} = [];
driftAtParkingIDepth.time{end+1} = get_cts5_time_data_init_struct(...
   'PARK START TIME', 'JULD');
driftAtParkingIDepth.traj{end+1} = get_cts5_traj_data_init_struct(...
   g_MC_PST, 'JULD', ...
   'Drift at parking depth start date');

driftAtParkingIDepth.id{end+1} = 8;
driftAtParkingIDepth.func{end+1} = [];
driftAtParkingIDepth.func1{end+1} = [];
driftAtParkingIDepth.func2{end+1} = [];
driftAtParkingIDepth.name{end+1} = 'min pressure during drift at parking #I depth (dbar)';
driftAtParkingIDepth.fmt{end+1} = '%d';
driftAtParkingIDepth.tech{end+1} = [];
driftAtParkingIDepth.time{end+1} = [];
driftAtParkingIDepth.traj{end+1} = get_cts5_traj_data_init_struct(...
   g_MC_MinPresInDriftAtPark, 'PRES', ...
   'Min pressure during drift at parking depth (dbar)');

driftAtParkingIDepth.id{end+1} = 9;
driftAtParkingIDepth.func{end+1} = [];
driftAtParkingIDepth.func1{end+1} = [];
driftAtParkingIDepth.func2{end+1} = [];
driftAtParkingIDepth.name{end+1} = 'max pressure during drift at parking #I depth (dbar)';
driftAtParkingIDepth.fmt{end+1} = '%d';
driftAtParkingIDepth.tech{end+1} = [];
driftAtParkingIDepth.time{end+1} = [];
driftAtParkingIDepth.traj{end+1} = get_cts5_traj_data_init_struct(...
   g_MC_MaxPresInDriftAtPark, 'PRES', ...
   'Max pressure during drift at parking depth (dbar)');

driftAtParkingIDepth.id{end+1} = 10;
driftAtParkingIDepth.func{end+1} = [];
driftAtParkingIDepth.func1{end+1} = [];
driftAtParkingIDepth.func2{end+1} = [];
driftAtParkingIDepth.name{end+1} = 'number of valve actions during drift at parking #I depth';
driftAtParkingIDepth.fmt{end+1} = '%d';
driftAtParkingIDepth.tech{end+1} = get_cts5_tech_data_init_struct(254, 'Number of valve actions during drift at parking #I depth');
driftAtParkingIDepth.time{end+1} = [];
driftAtParkingIDepth.traj{end+1} = [];

driftAtParkingIDepth.id{end+1} = 11;
driftAtParkingIDepth.func{end+1} = [];
driftAtParkingIDepth.func1{end+1} = [];
driftAtParkingIDepth.func2{end+1} = [];
driftAtParkingIDepth.name{end+1} = 'number of pump actions during drift at parking #I depth';
driftAtParkingIDepth.fmt{end+1} = '%d';
driftAtParkingIDepth.tech{end+1} = get_cts5_tech_data_init_struct(255, 'Number of pump actions during drift at parking #I depth');
driftAtParkingIDepth.time{end+1} = [];
driftAtParkingIDepth.traj{end+1} = [];

driftAtParkingIDepth.id{end+1} = 12;
driftAtParkingIDepth.func{end+1} = [];
driftAtParkingIDepth.func1{end+1} = [];
driftAtParkingIDepth.func2{end+1} = [];
driftAtParkingIDepth.name{end+1} = 'number of entries in park margin during drift at parking #I depth';
driftAtParkingIDepth.fmt{end+1} = '%d';
driftAtParkingIDepth.tech{end+1} = get_cts5_tech_data_init_struct(256, 'Number of entries in park margin during drift at parking #I depth');
driftAtParkingIDepth.time{end+1} = [];
driftAtParkingIDepth.traj{end+1} = [];

driftAtParkingIDepth.id{end+1} = 13;
driftAtParkingIDepth.func{end+1} = [];
driftAtParkingIDepth.func1{end+1} = [];
driftAtParkingIDepth.func2{end+1} = [];
driftAtParkingIDepth.name{end+1} = 'number of exit from park margin during drift at parking #I depth';
driftAtParkingIDepth.fmt{end+1} = '%d';
driftAtParkingIDepth.tech{end+1} = get_cts5_tech_data_init_struct(257, 'Number of exit from park margin during drift at parking #I depth');
driftAtParkingIDepth.time{end+1} = [];
driftAtParkingIDepth.traj{end+1} = [];

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
stabilizedDriftAtParkingDepth = init_basic_struct;
stabilizedDriftAtParkingDepth.pattern = 'UTC=%u-%u-%u %u:%u:%u Park stabilization=%u dbar';
stabilizedDriftAtParkingDepth.count = 7;

stabilizedDriftAtParkingDepth.id{end+1} = 1:6;
stabilizedDriftAtParkingDepth.func{end+1} = '@(x) datenum(sprintf(''%02d%02d%02d%02d%02d%02d'', x(1), x(2), x(3), x(4), x(5), x(6)), ''yymmddHHMMSS'') - g_decArgo_janFirst1950InMatlab';
stabilizedDriftAtParkingDepth.func1{end+1} = '@(x) adjust_time_cts5(x)';
stabilizedDriftAtParkingDepth.func2{end+1} = '@(x) julian_2_gregorian_dec_argo(x)';
stabilizedDriftAtParkingDepth.name{end+1} = 'stabilized drift at parking depth start date';
stabilizedDriftAtParkingDepth.fmt{end+1} = '%g';
stabilizedDriftAtParkingDepth.tech{end+1} = get_cts5_tech_data_init_struct(184, 'Stabilized park start time');
stabilizedDriftAtParkingDepth.tech{end}.func = '@(x) format_date_yyyymmddhhmiss_dec_argo(x)';
stabilizedDriftAtParkingDepth.tech{end}.func1 = '@(x) adjust_time_cts5(x)';
stabilizedDriftAtParkingDepth.time{end+1} = get_cts5_time_data_init_struct(...
   'STABILIZED PARK START TIME', 'JULD');
stabilizedDriftAtParkingDepth.traj{end+1} = [];

stabilizedDriftAtParkingDepth.id{end+1} = 7;
stabilizedDriftAtParkingDepth.func{end+1} = [];
stabilizedDriftAtParkingDepth.func1{end+1} = [];
stabilizedDriftAtParkingDepth.func2{end+1} = [];
stabilizedDriftAtParkingDepth.name{end+1} = 'stabilized pressure during drift at parking depth (dbar)';
stabilizedDriftAtParkingDepth.fmt{end+1} = '%d';
stabilizedDriftAtParkingDepth.tech{end+1} = get_cts5_tech_data_init_struct(185, 'Stabilized park pressure (dbar)');
stabilizedDriftAtParkingDepth.time{end+1} = [];
stabilizedDriftAtParkingDepth.traj{end+1} = [];

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
stabilizedDriftAtParkingIDepth = init_basic_struct;
stabilizedDriftAtParkingIDepth.pattern = 'UTC=%u-%u-%u %u:%u:%u Park_%u stabilization=%u dbar';
stabilizedDriftAtParkingIDepth.count = 8;

stabilizedDriftAtParkingIDepth.id{end+1} = 7;
stabilizedDriftAtParkingIDepth.func{end+1} = [];
stabilizedDriftAtParkingIDepth.func1{end+1} = [];
stabilizedDriftAtParkingIDepth.func2{end+1} = [];
stabilizedDriftAtParkingIDepth.name{end+1} = 'parking number'; % used to manage multi-parking
stabilizedDriftAtParkingIDepth.fmt{end+1} = '%d';
stabilizedDriftAtParkingIDepth.tech{end+1} = [];
stabilizedDriftAtParkingIDepth.time{end+1} = [];
stabilizedDriftAtParkingIDepth.traj{end+1} = [];

stabilizedDriftAtParkingIDepth.id{end+1} = 1:6;
stabilizedDriftAtParkingIDepth.func{end+1} = '@(x) datenum(sprintf(''%02d%02d%02d%02d%02d%02d'', x(1), x(2), x(3), x(4), x(5), x(6)), ''yymmddHHMMSS'') - g_decArgo_janFirst1950InMatlab';
stabilizedDriftAtParkingIDepth.func1{end+1} = '@(x) adjust_time_cts5(x)';
stabilizedDriftAtParkingIDepth.func2{end+1} = '@(x) julian_2_gregorian_dec_argo(x)';
stabilizedDriftAtParkingIDepth.name{end+1} = 'stabilized drift at parking #I depth start date';
stabilizedDriftAtParkingIDepth.fmt{end+1} = '%g';
stabilizedDriftAtParkingIDepth.tech{end+1} = get_cts5_tech_data_init_struct(258, 'Stabilized park #I start time');
stabilizedDriftAtParkingIDepth.tech{end}.func = '@(x) format_date_yyyymmddhhmiss_dec_argo(x)';
stabilizedDriftAtParkingIDepth.tech{end}.func1 = '@(x) adjust_time_cts5(x)';
stabilizedDriftAtParkingIDepth.time{end+1} = get_cts5_time_data_init_struct(...
   'STABILIZED PARK START TIME', 'JULD');
stabilizedDriftAtParkingIDepth.traj{end+1} = [];

stabilizedDriftAtParkingIDepth.id{end+1} = 8;
stabilizedDriftAtParkingIDepth.func{end+1} = [];
stabilizedDriftAtParkingIDepth.func1{end+1} = [];
stabilizedDriftAtParkingIDepth.func2{end+1} = [];
stabilizedDriftAtParkingIDepth.name{end+1} = 'stabilized pressure during drift at parking #I depth (dbar)';
stabilizedDriftAtParkingIDepth.fmt{end+1} = '%d';
stabilizedDriftAtParkingIDepth.tech{end+1} = get_cts5_tech_data_init_struct(259, 'Stabilized park #I pressure (dbar)');
stabilizedDriftAtParkingIDepth.time{end+1} = [];
stabilizedDriftAtParkingIDepth.traj{end+1} = [];

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
groundingDriftPark = init_basic_struct;
groundingDriftPark.pattern = 'UTC=%u-%u-%u %u:%u:%u Grounding Park %u=%u dbar';
groundingDriftPark.count = 8;

groundingDriftPark.id{end+1} = 1:6;
groundingDriftPark.func{end+1} = '@(x) datenum(sprintf(''%02d%02d%02d%02d%02d%02d'', x(1), x(2), x(3), x(4), x(5), x(6)), ''yymmddHHMMSS'') - g_decArgo_janFirst1950InMatlab';
groundingDriftPark.func1{end+1} = '@(x) adjust_time_cts5(x)';
groundingDriftPark.func2{end+1} = '@(x) julian_2_gregorian_dec_argo(x)';
groundingDriftPark.name{end+1} = 'grounding (during drift at park) start date';
groundingDriftPark.fmt{end+1} = '%g';

groundingDriftPark.id{end+1} = 7;
groundingDriftPark.func{end+1} = [];
groundingDriftPark.func1{end+1} = [];
groundingDriftPark.func2{end+1} = [];
groundingDriftPark.name{end+1} = 'grounding (during drift at park) number';
groundingDriftPark.fmt{end+1} = '%g';

groundingDriftPark.id{end+1} = 8;
groundingDriftPark.func{end+1} = [];
groundingDriftPark.func1{end+1} = [];
groundingDriftPark.func2{end+1} = [];
groundingDriftPark.name{end+1} = 'grounding (during drift at park) pressure (dbar)';
groundingDriftPark.fmt{end+1} = '%g';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
groundingDriftParkEscape = init_basic_struct;
groundingDriftParkEscape.pattern = 'UTC=%u-%u-%u %u:%u:%u Grounding Park %u escape=%f cm3';
groundingDriftParkEscape.count = 8;

groundingDriftParkEscape.id{end+1} = 1:6;
groundingDriftParkEscape.func{end+1} = '@(x) datenum(sprintf(''%02d%02d%02d%02d%02d%02d'', x(1), x(2), x(3), x(4), x(5), x(6)), ''yymmddHHMMSS'') - g_decArgo_janFirst1950InMatlab';
groundingDriftParkEscape.func1{end+1} = '@(x) adjust_time_cts5(x)';
groundingDriftParkEscape.func2{end+1} = '@(x) julian_2_gregorian_dec_argo(x)';
groundingDriftParkEscape.name{end+1} = 'grounding (during drift at park) end date';
groundingDriftParkEscape.fmt{end+1} = '%g';
groundingDriftParkEscape.tech{end+1} = get_cts5_tech_data_init_struct(110, 'Grounding (during drift at park) end date');
groundingDriftParkEscape.tech{end}.func = '@(x) format_date_yyyymmddhhmiss_dec_argo(x)';
groundingDriftParkEscape.tech{end}.func1 = '@(x) adjust_time_cts5(x)';

groundingDriftParkEscape.id{end+1} = 7;
groundingDriftParkEscape.func{end+1} = [];
groundingDriftParkEscape.func1{end+1} = [];
groundingDriftParkEscape.func2{end+1} = [];
groundingDriftParkEscape.name{end+1} = 'grounding (during drift at park) number';
groundingDriftParkEscape.fmt{end+1} = '%g';
groundingDriftParkEscape.tech{end+1} = [];

groundingDriftParkEscape.id{end+1} = 8;
groundingDriftParkEscape.func{end+1} = [];
groundingDriftParkEscape.func1{end+1} = [];
groundingDriftParkEscape.func2{end+1} = [];
groundingDriftParkEscape.name{end+1} = 'volume of transfered oil to escape from grounding (during drift at park) (cm3)';
groundingDriftParkEscape.fmt{end+1} = '%g';
groundingDriftParkEscape.tech{end+1} = get_cts5_tech_data_init_struct(111, 'Volume of transfered oil to escape from grounding (during drift at park) (cm3)');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
descentToProfileDepth = init_basic_struct;
descentToProfileDepth.pattern = 'UTC=%u-%u-%u %u:%u:%u Deep profile=%f cm3 (%u)';
descentToProfileDepth.count = 8;

descentToProfileDepth.id{end+1} = 1:6;
descentToProfileDepth.func{end+1} = '@(x) datenum(sprintf(''%02d%02d%02d%02d%02d%02d'', x(1), x(2), x(3), x(4), x(5), x(6)), ''yymmddHHMMSS'') - g_decArgo_janFirst1950InMatlab';
descentToProfileDepth.func1{end+1} = '@(x) adjust_time_cts5(x)';
descentToProfileDepth.func2{end+1} = '@(x) julian_2_gregorian_dec_argo(x)';
descentToProfileDepth.name{end+1} = 'descent to profile depth start date';
descentToProfileDepth.fmt{end+1} = '%g';
descentToProfileDepth.tech{end+1} = [];
descentToProfileDepth.time{end+1} = get_cts5_time_data_init_struct(...
   'PARK END TIME', 'JULD');
descentToProfileDepth.traj{end+1} = get_cts5_traj_data_init_struct(...
   g_MC_PET, 'JULD', ...
   'Descent to profile depth start date');

descentToProfileDepth.id{end+1} = 7;
descentToProfileDepth.func{end+1} = [];
descentToProfileDepth.func1{end+1} = [];
descentToProfileDepth.func2{end+1} = [];
descentToProfileDepth.name{end+1} = 'volume of transfered oil during descent to profile depth (cm3)';
descentToProfileDepth.fmt{end+1} = '%g';
descentToProfileDepth.tech{end+1} = get_cts5_tech_data_init_struct(116, 'Volume of transfered oil during descent to profile depth (cm3)');
descentToProfileDepth.time{end+1} = [];
descentToProfileDepth.traj{end+1} = [];

descentToProfileDepth.id{end+1} = 8;
descentToProfileDepth.func{end+1} = [];
descentToProfileDepth.func1{end+1} = [];
descentToProfileDepth.func2{end+1} = [];
descentToProfileDepth.name{end+1} = 'number of valve actions during descent to profile depth';
descentToProfileDepth.fmt{end+1} = '%d';
descentToProfileDepth.tech{end+1} = get_cts5_tech_data_init_struct(117, 'Number of valve actions during descent to profile depth');
descentToProfileDepth.time{end+1} = [];
descentToProfileDepth.traj{end+1} = [];

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
groundingDescToProf = init_basic_struct;
groundingDescToProf.pattern = 'UTC=%u-%u-%u %u:%u:%u Grounding Deep profile=%u dbar';
groundingDescToProf.count = 7;

groundingDescToProf.id{end+1} = 1:6;
groundingDescToProf.func{end+1} = '@(x) datenum(sprintf(''%02d%02d%02d%02d%02d%02d'', x(1), x(2), x(3), x(4), x(5), x(6)), ''yymmddHHMMSS'') - g_decArgo_janFirst1950InMatlab';
groundingDescToProf.func1{end+1} = '@(x) adjust_time_cts5(x)';
groundingDescToProf.func2{end+1} = '@(x) julian_2_gregorian_dec_argo(x)';
groundingDescToProf.name{end+1} = 'grounding (during descent to prof) start date';
groundingDescToProf.fmt{end+1} = '%g';

groundingDescToProf.id{end+1} = 7;
groundingDescToProf.func{end+1} = [];
groundingDescToProf.func1{end+1} = [];
groundingDescToProf.func2{end+1} = [];
groundingDescToProf.name{end+1} = 'grounding (during descent to prof) pressure (dbar)';
groundingDescToProf.fmt{end+1} = '%g';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
groundingDescToProfEscape = init_basic_struct;
groundingDescToProfEscape.pattern = 'UTC=%u-%u-%u %u:%u:%u Grounding Deep profile escape=%f cm3';
groundingDescToProfEscape.count = 7;

groundingDescToProfEscape.id{end+1} = 1:6;
groundingDescToProfEscape.func{end+1} = '@(x) datenum(sprintf(''%02d%02d%02d%02d%02d%02d'', x(1), x(2), x(3), x(4), x(5), x(6)), ''yymmddHHMMSS'') - g_decArgo_janFirst1950InMatlab';
groundingDescToProfEscape.func1{end+1} = '@(x) adjust_time_cts5(x)';
groundingDescToProfEscape.func2{end+1} = '@(x) julian_2_gregorian_dec_argo(x)';
groundingDescToProfEscape.name{end+1} = 'grounding (during descent to prof) end date';
groundingDescToProfEscape.fmt{end+1} = '%g';
groundingDescToProfEscape.tech{end+1} = get_cts5_tech_data_init_struct(110, 'Grounding (during descent to prof) end date');
groundingDescToProfEscape.tech{end}.func = '@(x) format_date_yyyymmddhhmiss_dec_argo(x)';
groundingDescToProfEscape.tech{end}.func1 = '@(x) adjust_time_cts5(x)';

groundingDescToProfEscape.id{end+1} = 7;
groundingDescToProfEscape.func{end+1} = [];
groundingDescToProfEscape.func1{end+1} = [];
groundingDescToProfEscape.func2{end+1} = [];
groundingDescToProfEscape.name{end+1} = 'volume of transfered oil to escape from grounding (during descent to prof) (cm3)';
groundingDescToProfEscape.fmt{end+1} = '%g';
groundingDescToProfEscape.tech{end+1} = get_cts5_tech_data_init_struct(111, 'Volume of transfered oil to escape from grounding (during descent to prof) (cm3)');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
driftAtProfileDepth = init_basic_struct;
driftAtProfileDepth.pattern = 'UTC=%u-%u-%u %u:%u:%u Short Park=%u/%u dbar (%u/%u) stability=%u/%u';
driftAtProfileDepth.count = 12;

driftAtProfileDepth.id{end+1} = 1:6;
driftAtProfileDepth.func{end+1} = '@(x) datenum(sprintf(''%02d%02d%02d%02d%02d%02d'', x(1), x(2), x(3), x(4), x(5), x(6)), ''yymmddHHMMSS'') - g_decArgo_janFirst1950InMatlab';
driftAtProfileDepth.func1{end+1} = '@(x) adjust_time_cts5(x)';
driftAtProfileDepth.func2{end+1} = '@(x) julian_2_gregorian_dec_argo(x)';
driftAtProfileDepth.name{end+1} = 'drift at profile depth start date';
driftAtProfileDepth.fmt{end+1} = '%g';
driftAtProfileDepth.tech{end+1} = [];
driftAtProfileDepth.time{end+1} = get_cts5_time_data_init_struct(...
   'DEEP PARK START TIME', 'JULD');
driftAtProfileDepth.traj{end+1} = get_cts5_traj_data_init_struct(...
   g_MC_DPST, 'JULD', ...
   'Drift at profile depth start date');

driftAtProfileDepth.id{end+1} = 7;
driftAtProfileDepth.func{end+1} = [];
driftAtProfileDepth.func1{end+1} = [];
driftAtProfileDepth.func2{end+1} = [];
driftAtProfileDepth.name{end+1} = 'min pressure during drift at profile depth (dbar)';
driftAtProfileDepth.fmt{end+1} = '%d';
driftAtProfileDepth.tech{end+1} = [];
driftAtProfileDepth.time{end+1} = [];
driftAtProfileDepth.traj{end+1} = get_cts5_traj_data_init_struct(...
   g_MC_MinPresInDriftAtProf, 'PRES', ...
   'Min pressure during drift at parking depth (dbar)');

driftAtProfileDepth.id{end+1} = 8;
driftAtProfileDepth.func{end+1} = [];
driftAtProfileDepth.func1{end+1} = [];
driftAtProfileDepth.func2{end+1} = [];
driftAtProfileDepth.name{end+1} = 'max pressure during drift at profile depth (dbar)';
driftAtProfileDepth.fmt{end+1} = '%d';
driftAtProfileDepth.tech{end+1} = [];
driftAtProfileDepth.time{end+1} = [];
driftAtProfileDepth.traj{end+1} = get_cts5_traj_data_init_struct(...
   g_MC_MaxPresInDriftAtProf, 'PRES', ...
   'Max pressure during drift at profile depth (dbar)');

driftAtProfileDepth.id{end+1} = 9;
driftAtProfileDepth.func{end+1} = [];
driftAtProfileDepth.func1{end+1} = [];
driftAtProfileDepth.func2{end+1} = [];
driftAtProfileDepth.name{end+1} = 'number of valve actions during drift at profile depth';
driftAtProfileDepth.fmt{end+1} = '%d';
driftAtProfileDepth.tech{end+1} = get_cts5_tech_data_init_struct(186, 'Number of valve actions during drift at profile depth');
driftAtProfileDepth.time{end+1} = [];
driftAtProfileDepth.traj{end+1} = [];

driftAtProfileDepth.id{end+1} = 10;
driftAtProfileDepth.func{end+1} = [];
driftAtProfileDepth.func1{end+1} = [];
driftAtProfileDepth.func2{end+1} = [];
driftAtProfileDepth.name{end+1} = 'number of pump actions during drift at profile depth';
driftAtProfileDepth.fmt{end+1} = '%d';
driftAtProfileDepth.tech{end+1} = get_cts5_tech_data_init_struct(187, 'Number of pump actions during drift at profile depth');
driftAtProfileDepth.time{end+1} = [];
driftAtProfileDepth.traj{end+1} = [];

driftAtProfileDepth.id{end+1} = 11;
driftAtProfileDepth.func{end+1} = [];
driftAtProfileDepth.func1{end+1} = [];
driftAtProfileDepth.func2{end+1} = [];
driftAtProfileDepth.name{end+1} = 'number of entries in prof margin during drift at profile depth';
driftAtProfileDepth.fmt{end+1} = '%d';
driftAtProfileDepth.tech{end+1} = get_cts5_tech_data_init_struct(188, 'Number of entries in prof margin during drift at profile depth');
driftAtProfileDepth.time{end+1} = [];
driftAtProfileDepth.traj{end+1} = [];

driftAtProfileDepth.id{end+1} = 12;
driftAtProfileDepth.func{end+1} = [];
driftAtProfileDepth.func1{end+1} = [];
driftAtProfileDepth.func2{end+1} = [];
driftAtProfileDepth.name{end+1} = 'number of exit from prof margin during drift at profile depth';
driftAtProfileDepth.fmt{end+1} = '%d';
driftAtProfileDepth.tech{end+1} = get_cts5_tech_data_init_struct(189, 'Number of exits from prof margin during drift at profile depth');
driftAtProfileDepth.time{end+1} = [];
driftAtProfileDepth.traj{end+1} = [];

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
groundingDriftProf = init_basic_struct;
groundingDriftProf.pattern = 'UTC=%u-%u-%u %u:%u:%u Grounding Short park %u=%u dbar';
groundingDriftProf.count = 8;

groundingDriftProf.id{end+1} = 1:6;
groundingDriftProf.func{end+1} = '@(x) datenum(sprintf(''%02d%02d%02d%02d%02d%02d'', x(1), x(2), x(3), x(4), x(5), x(6)), ''yymmddHHMMSS'') - g_decArgo_janFirst1950InMatlab';
groundingDriftProf.func1{end+1} = '@(x) adjust_time_cts5(x)';
groundingDriftProf.func2{end+1} = '@(x) julian_2_gregorian_dec_argo(x)';
groundingDriftProf.name{end+1} = 'grounding (during drift at prof) start date';
groundingDriftProf.fmt{end+1} = '%g';

groundingDriftProf.id{end+1} = 7;
groundingDriftProf.func{end+1} = [];
groundingDriftProf.func1{end+1} = [];
groundingDriftProf.func2{end+1} = [];
groundingDriftProf.name{end+1} = 'grounding (during drift at prof) number';
groundingDriftProf.fmt{end+1} = '%g';

groundingDriftProf.id{end+1} = 8;
groundingDriftProf.func{end+1} = [];
groundingDriftProf.func1{end+1} = [];
groundingDriftProf.func2{end+1} = [];
groundingDriftProf.name{end+1} = 'grounding (during drift at prof) pressure (dbar)';
groundingDriftProf.fmt{end+1} = '%g';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
groundingDriftProfEscape = init_basic_struct;
groundingDriftProfEscape.pattern = 'UTC=%u-%u-%u %u:%u:%u Grounding Short park %u escape=%f cm3';
groundingDriftProfEscape.count = 8;

groundingDriftProfEscape.id{end+1} = 1:6;
groundingDriftProfEscape.func{end+1} = '@(x) datenum(sprintf(''%02d%02d%02d%02d%02d%02d'', x(1), x(2), x(3), x(4), x(5), x(6)), ''yymmddHHMMSS'') - g_decArgo_janFirst1950InMatlab';
groundingDriftProfEscape.func1{end+1} = '@(x) adjust_time_cts5(x)';
groundingDriftProfEscape.func2{end+1} = '@(x) julian_2_gregorian_dec_argo(x)';
groundingDriftProfEscape.name{end+1} = 'grounding (during drift at prof) end date';
groundingDriftProfEscape.fmt{end+1} = '%g';
groundingDriftProfEscape.tech{end+1} = get_cts5_tech_data_init_struct(110, 'Grounding (during drift at prof) end date');
groundingDriftProfEscape.tech{end}.func = '@(x) format_date_yyyymmddhhmiss_dec_argo(x)';
groundingDriftProfEscape.tech{end}.func1 = '@(x) adjust_time_cts5(x)';

groundingDriftProfEscape.id{end+1} = 7;
groundingDriftProfEscape.func{end+1} = [];
groundingDriftProfEscape.func1{end+1} = [];
groundingDriftProfEscape.func2{end+1} = [];
groundingDriftProfEscape.name{end+1} = 'grounding (during drift at prof) number';
groundingDriftProfEscape.fmt{end+1} = '%g';
groundingDriftProfEscape.tech{end+1} = [];

groundingDriftProfEscape.id{end+1} = 8;
groundingDriftProfEscape.func{end+1} = [];
groundingDriftProfEscape.func1{end+1} = [];
groundingDriftProfEscape.func2{end+1} = [];
groundingDriftProfEscape.name{end+1} = 'volume of transfered oil to escape from grounding (during drift at prof) (cm3)';
groundingDriftProfEscape.fmt{end+1} = '%g';
groundingDriftProfEscape.tech{end+1} = get_cts5_tech_data_init_struct(111, 'Volume of transfered oil to escape from grounding (during drift at prof) (cm3)');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
standardAscent = init_basic_struct;
standardAscent.pattern = 'UTC=%u-%u-%u %u:%u:%u Ascent=%f cm3 (%u/%u) from %u dbar';
standardAscent.count = 10;

standardAscent.id{end+1} = 1:6;
standardAscent.func{end+1} = '@(x) datenum(sprintf(''%02d%02d%02d%02d%02d%02d'', x(1), x(2), x(3), x(4), x(5), x(6)), ''yymmddHHMMSS'') - g_decArgo_janFirst1950InMatlab';
standardAscent.func1{end+1} = '@(x) adjust_time_cts5(x)';
standardAscent.func2{end+1} = '@(x) julian_2_gregorian_dec_argo(x)';
standardAscent.name{end+1} = 'standard ascent start date';
standardAscent.fmt{end+1} = '%g';
standardAscent.tech{end+1} = [];
standardAscent.time{end+1} = get_cts5_time_data_init_struct(...
   'ASCENT START TIME', 'JULD');
standardAscent.traj{end+1} = get_cts5_traj_data_init_struct(...
   g_MC_AST, 'JULD', ...
   'Standard ascent start date');

standardAscent.id{end+1} = 7;
standardAscent.func{end+1} = [];
standardAscent.func1{end+1} = [];
standardAscent.func2{end+1} = [];
standardAscent.name{end+1} = 'volume of transfered oil during standard ascent (cm3)';
standardAscent.fmt{end+1} = '%g';
standardAscent.tech{end+1} = get_cts5_tech_data_init_struct(118, 'Volume of transfered oil during standard ascent (cm3)');
standardAscent.time{end+1} = [];
standardAscent.traj{end+1} = [];

standardAscent.id{end+1} = 8;
standardAscent.func{end+1} = [];
standardAscent.func1{end+1} = [];
standardAscent.func2{end+1} = [];
standardAscent.name{end+1} = 'total number of pump actions during standard ascent';
standardAscent.fmt{end+1} = '%d';
standardAscent.tech{end+1} = get_cts5_tech_data_init_struct(119, 'Total number of pump actions during standard ascent');
standardAscent.time{end+1} = [];
standardAscent.traj{end+1} = [];

standardAscent.id{end+1} = 9;
standardAscent.func{end+1} = [];
standardAscent.func1{end+1} = [];
standardAscent.func2{end+1} = [];
standardAscent.name{end+1} = 'number of pump actions to initiate standard ascent';
standardAscent.fmt{end+1} = '%d';
standardAscent.tech{end+1} = get_cts5_tech_data_init_struct(120, 'Number of pump actions to initiate standard ascent');
standardAscent.time{end+1} = [];
standardAscent.traj{end+1} = [];

standardAscent.id{end+1} = 10;
standardAscent.func{end+1} = [];
standardAscent.func1{end+1} = [];
standardAscent.func2{end+1} = [];
standardAscent.name{end+1} = 'max pressure sampled during standard ascent';
standardAscent.fmt{end+1} = '%d';
standardAscent.tech{end+1} = [];
standardAscent.time{end+1} = [];
standardAscent.traj{end+1} = get_cts5_traj_data_init_struct(...
   g_MC_MaxPresInDescToProf, 'PRES', ...
   'Max pressure sampled during standard ascent');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
slowAscent = init_basic_struct;
slowAscent.pattern = 'UTC=%u-%u-%u %u:%u:%u Ascent (slowly)=%f cm3 (%u)';
slowAscent.count = 8;

slowAscent.id{end+1} = 1:6;
slowAscent.func{end+1} = '@(x) datenum(sprintf(''%02d%02d%02d%02d%02d%02d'', x(1), x(2), x(3), x(4), x(5), x(6)), ''yymmddHHMMSS'') - g_decArgo_janFirst1950InMatlab';
slowAscent.func1{end+1} = '@(x) adjust_time_cts5(x)';
slowAscent.func2{end+1} = '@(x) julian_2_gregorian_dec_argo(x)';
slowAscent.name{end+1} = 'slow ascent start date';
slowAscent.fmt{end+1} = '%g';
slowAscent.tech{end+1} = get_cts5_tech_data_init_struct(121, 'Slow ascent start date');
slowAscent.tech{end}.func = '@(x) format_date_yyyymmddhhmiss_dec_argo(x)';
slowAscent.tech{end}.func1 = '@(x) adjust_time_cts5(x)';
slowAscent.time{end+1} = get_cts5_time_data_init_struct(...
   'SLOW ASCENT START TIME', 'JULD');

slowAscent.id{end+1} = 7;
slowAscent.func{end+1} = [];
slowAscent.func1{end+1} = [];
slowAscent.func2{end+1} = [];
slowAscent.name{end+1} = 'volume of transfered oil during slow ascent (cm3)';
slowAscent.fmt{end+1} = '%g';
slowAscent.tech{end+1} = get_cts5_tech_data_init_struct(122, 'Volume of transfered oil during slow ascent (cm3)');
slowAscent.time{end+1} = [];

slowAscent.id{end+1} = 8;
slowAscent.func{end+1} = [];
slowAscent.func1{end+1} = [];
slowAscent.func2{end+1} = [];
slowAscent.name{end+1} = 'total number of valve actions during slow ascent';
slowAscent.fmt{end+1} = '%d';
slowAscent.tech{end+1} = get_cts5_tech_data_init_struct(123, 'Total number of valve actions during slow ascent');
slowAscent.time{end+1} = [];

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
resumedAscent = init_basic_struct;
resumedAscent.pattern = 'UTC=%u-%u-%u %u:%u:%u Ascent (resume)=%f cm3 (%u)';
resumedAscent.count = 8;

resumedAscent.id{end+1} = 1:6;
resumedAscent.func{end+1} = '@(x) datenum(sprintf(''%02d%02d%02d%02d%02d%02d'', x(1), x(2), x(3), x(4), x(5), x(6)), ''yymmddHHMMSS'') - g_decArgo_janFirst1950InMatlab';
resumedAscent.func1{end+1} = '@(x) adjust_time_cts5(x)';
resumedAscent.func2{end+1} = '@(x) julian_2_gregorian_dec_argo(x)';
resumedAscent.name{end+1} = 'resumed ascent start date';
resumedAscent.fmt{end+1} = '%g';
resumedAscent.tech{end+1} = get_cts5_tech_data_init_struct(124, 'Resumed ascent start date');
resumedAscent.tech{end}.func = '@(x) format_date_yyyymmddhhmiss_dec_argo(x)';
resumedAscent.tech{end}.func1 = '@(x) adjust_time_cts5(x)';
resumedAscent.time{end+1} = get_cts5_time_data_init_struct(...
   'RESUMED ASCENT START TIME', 'JULD');

resumedAscent.id{end+1} = 7;
resumedAscent.func{end+1} = [];
resumedAscent.func1{end+1} = [];
resumedAscent.func2{end+1} = [];
resumedAscent.name{end+1} = 'volume of transfered oil during resumed ascent (cm3)';
resumedAscent.fmt{end+1} = '%g';
resumedAscent.tech{end+1} = get_cts5_tech_data_init_struct(125, 'Volume of transfered oil during resumed ascent (cm3)');
resumedAscent.time{end+1} = [];

resumedAscent.id{end+1} = 8;
resumedAscent.func{end+1} = [];
resumedAscent.func1{end+1} = [];
resumedAscent.func2{end+1} = [];
resumedAscent.name{end+1} = 'total number of valve actions during resumed ascent';
resumedAscent.fmt{end+1} = '%d';
resumedAscent.tech{end+1} = get_cts5_tech_data_init_struct(126, 'Total number of valve actions during resumed ascent');
resumedAscent.time{end+1} = [];

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
endAscent = init_basic_struct;
endAscent.pattern = 'UTC=%u-%u-%u %u:%u:%u Ascent end';
endAscent.count = 6;

endAscent.id{end+1} = 1:6;
endAscent.func{end+1} = '@(x) datenum(sprintf(''%02d%02d%02d%02d%02d%02d'', x(1), x(2), x(3), x(4), x(5), x(6)), ''yymmddHHMMSS'') - g_decArgo_janFirst1950InMatlab';
endAscent.func1{end+1} = '@(x) adjust_time_cts5(x)';
endAscent.func2{end+1} = '@(x) julian_2_gregorian_dec_argo(x)';
endAscent.name{end+1} = 'ascent end date';
endAscent.fmt{end+1} = '%g';
endAscent.time{end+1} = get_cts5_time_data_init_struct(...
   'ASCENT END TIME', 'JULD');
endAscent.traj{end+1} = get_cts5_traj_data_init_struct(...
   g_MC_AET, 'JULD', ...
   'Ascent end date');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
iceAbort = init_basic_struct;
iceAbort.pattern = 'UTC=%u-%u-%u %u:%u:%u Abort=%f cm3 at %u dbar';
iceAbort.count = 8;

iceAbort.id{end+1} = 1:6;
iceAbort.func{end+1} = '@(x) datenum(sprintf(''%02d%02d%02d%02d%02d%02d'', x(1), x(2), x(3), x(4), x(5), x(6)), ''yymmddHHMMSS'') - g_decArgo_janFirst1950InMatlab';
iceAbort.func1{end+1} = '@(x) adjust_time_cts5(x)';
iceAbort.func2{end+1} = '@(x) julian_2_gregorian_dec_argo(x)';
iceAbort.name{end+1} = 'ice abort date';
iceAbort.fmt{end+1} = '%g';
iceAbort.tech{end+1} = get_cts5_tech_data_init_struct(211, 'Ice abort date');
iceAbort.tech{end}.func = '@(x) format_date_yyyymmddhhmiss_dec_argo(x)';
iceAbort.tech{end}.func1 = '@(x) adjust_time_cts5(x)';
iceAbort.time{end+1} = [];
iceAbort.traj{end+1} = get_cts5_traj_data_init_struct(...
   g_MC_IceAscentAbort, 'JULD', ...
   'Ice abort date');
iceAbort.traj{end}.group = g_decArgo_trajItemGroupNum;

iceAbort.id{end+1} = 7;
iceAbort.func{end+1} = [];
iceAbort.func1{end+1} = [];
iceAbort.func2{end+1} = [];
iceAbort.name{end+1} = 'volume of transfered oil during Ice abort (cm3)';
iceAbort.fmt{end+1} = '%g';
iceAbort.tech{end+1} = get_cts5_tech_data_init_struct(212, 'Volume of transfered oil during Ice abort (cm3)');
iceAbort.time{end+1} = [];
iceAbort.traj{end+1} = [];

iceAbort.id{end+1} = 8;
iceAbort.func{end+1} = [];
iceAbort.func1{end+1} = [];
iceAbort.func2{end+1} = [];
iceAbort.name{end+1} = 'pressure of Ice abort';
iceAbort.fmt{end+1} = '%d';
iceAbort.tech{end+1} = get_cts5_tech_data_init_struct(213, 'Pressure of Ice abort');
iceAbort.time{end+1} = [];
iceAbort.traj{end+1} = get_cts5_traj_data_init_struct(...
   g_MC_IceAscentAbort, 'PRES', ...
   'Pressure of Ice abort');
iceAbort.traj{end}.group = g_decArgo_trajItemGroupNum;
g_decArgo_trajItemGroupNum = g_decArgo_trajItemGroupNum + 1;

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
icePerigee = init_basic_struct;
icePerigee.pattern = 'UTC=%u-%u-%u %u:%u:%u Perigee=%u dbar';
icePerigee.count = 7;

icePerigee.id{end+1} = 1:6;
icePerigee.func{end+1} = '@(x) datenum(sprintf(''%02d%02d%02d%02d%02d%02d'', x(1), x(2), x(3), x(4), x(5), x(6)), ''yymmddHHMMSS'') - g_decArgo_janFirst1950InMatlab';
icePerigee.func1{end+1} = '@(x) adjust_time_cts5(x)';
icePerigee.func2{end+1} = '@(x) julian_2_gregorian_dec_argo(x)';
icePerigee.name{end+1} = 'Ice perigee start date';
icePerigee.fmt{end+1} = '%g';
icePerigee.tech{end+1} = get_cts5_tech_data_init_struct(214, 'Ice perigee start date');
icePerigee.tech{end}.func = '@(x) format_date_yyyymmddhhmiss_dec_argo(x)';
icePerigee.tech{end}.func1 = '@(x) adjust_time_cts5(x)';

icePerigee.id{end+1} = 7;
icePerigee.func{end+1} = [];
icePerigee.func1{end+1} = [];
icePerigee.func2{end+1} = [];
icePerigee.name{end+1} = 'Ice perigee pressure (dbar)';
icePerigee.fmt{end+1} = '%d';
icePerigee.tech{end+1} = get_cts5_tech_data_init_struct(215, 'Ice perigee pressure (dbar)');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
surface = init_basic_struct;
surface.pattern = 'UTC=%u-%u-%u %u:%u:%u Surface';
surface.count = 6;

surface.id{end+1} = 1:6;
surface.func{end+1} = '@(x) datenum(sprintf(''%02d%02d%02d%02d%02d%02d'', x(1), x(2), x(3), x(4), x(5), x(6)), ''yymmddHHMMSS'') - g_decArgo_janFirst1950InMatlab';
surface.func1{end+1} = '@(x) adjust_time_cts5(x)';
surface.func2{end+1} = '@(x) julian_2_gregorian_dec_argo(x)';
surface.name{end+1} = 'final pump action start date';
surface.fmt{end+1} = '%g';
surface.time{end+1} = get_cts5_time_data_init_struct(...
   'FINAL PUMP ACTION START TIME', 'JULD');
surface.traj{end+1} = get_cts5_traj_data_init_struct(...
   g_MC_SpyAtSurface, 'JULD', ...
   'Final pump action start date');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
hanging = init_basic_struct;
hanging.pattern = 'UTC=%u-%u-%u %u:%u:%u Hanging=%u dbar';
hanging.count = 7;

hanging.id{end+1} = 1:6;
hanging.func{end+1} = '@(x) datenum(sprintf(''%02d%02d%02d%02d%02d%02d'', x(1), x(2), x(3), x(4), x(5), x(6)), ''yymmddHHMMSS'') - g_decArgo_janFirst1950InMatlab';
hanging.func1{end+1} = '@(x) adjust_time_cts5(x)';
hanging.func2{end+1} = '@(x) julian_2_gregorian_dec_argo(x)';
hanging.name{end+1} = 'hanging start date';
hanging.fmt{end+1} = '%g';
hanging.tech{end+1} = get_cts5_tech_data_init_struct(190, 'Hanging start date');
hanging.tech{end}.func = '@(x) format_date_yyyymmddhhmiss_dec_argo(x)';
hanging.tech{end}.func1 = '@(x) adjust_time_cts5(x)';

hanging.id{end+1} = 7;
hanging.func{end+1} = [];
hanging.func1{end+1} = [];
hanging.func2{end+1} = [];
hanging.name{end+1} = 'hanging pressure (dbar)';
hanging.fmt{end+1} = '%d';
hanging.tech{end+1} = get_cts5_tech_data_init_struct(191, 'Hanging pressure (dbar)');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
hangingEscape = init_basic_struct;
hangingEscape.pattern = 'UTC=%u-%u-%u %u:%u:%u Hanging escape';
hangingEscape.count = 6;

hangingEscape.id{end+1} = 1:6;
hangingEscape.func{end+1} = '@(x) datenum(sprintf(''%02d%02d%02d%02d%02d%02d'', x(1), x(2), x(3), x(4), x(5), x(6)), ''yymmddHHMMSS'') - g_decArgo_janFirst1950InMatlab';
hangingEscape.func1{end+1} = '@(x) adjust_time_cts5(x)';
hangingEscape.func2{end+1} = '@(x) julian_2_gregorian_dec_argo(x)';
hangingEscape.name{end+1} = 'hanging end date';
hangingEscape.fmt{end+1} = '%g';
hangingEscape.tech{end+1} = get_cts5_tech_data_init_struct(192, 'Hanging end date');
hangingEscape.tech{end}.func = '@(x) format_date_yyyymmddhhmiss_dec_argo(x)';
hangingEscape.tech{end}.func1 = '@(x) adjust_time_cts5(x)';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
iceDriftAtParkingDepth = init_basic_struct;
iceDriftAtParkingDepth.pattern = 'UTC=%u-%u-%u %u:%u:%u Ice Park=%u/%u dbar (%u/%u) stability=%u/%u';
iceDriftAtParkingDepth.count = 12;

iceDriftAtParkingDepth.id{end+1} = 1:6;
iceDriftAtParkingDepth.func{end+1} = '@(x) datenum(sprintf(''%02d%02d%02d%02d%02d%02d'', x(1), x(2), x(3), x(4), x(5), x(6)), ''yymmddHHMMSS'') - g_decArgo_janFirst1950InMatlab';
iceDriftAtParkingDepth.func1{end+1} = '@(x) adjust_time_cts5(x)';
iceDriftAtParkingDepth.func2{end+1} = '@(x) julian_2_gregorian_dec_argo(x)';
iceDriftAtParkingDepth.name{end+1} = 'drift at parking depth start date (ice mode)';
iceDriftAtParkingDepth.fmt{end+1} = '%g';
iceDriftAtParkingDepth.tech{end+1} = [];
iceDriftAtParkingDepth.time{end+1} = get_cts5_time_data_init_struct(...
   'PARK START TIME', 'JULD');
iceDriftAtParkingDepth.traj{end+1} = get_cts5_traj_data_init_struct(...
   g_MC_PST, 'JULD', ...
   'Drift at parking depth start date (ice mode)');

iceDriftAtParkingDepth.id{end+1} = 7;
iceDriftAtParkingDepth.func{end+1} = [];
iceDriftAtParkingDepth.func1{end+1} = [];
iceDriftAtParkingDepth.func2{end+1} = [];
iceDriftAtParkingDepth.name{end+1} = 'min pressure during drift at parking depth (ice mode) (dbar)';
iceDriftAtParkingDepth.fmt{end+1} = '%d';
iceDriftAtParkingDepth.tech{end+1} = [];
iceDriftAtParkingDepth.time{end+1} = [];
iceDriftAtParkingDepth.traj{end+1} = get_cts5_traj_data_init_struct(...
   g_MC_MinPresInDriftAtPark, 'PRES', ...
   'Min pressure during drift at parking depth (ice mode) (dbar)');

iceDriftAtParkingDepth.id{end+1} = 8;
iceDriftAtParkingDepth.func{end+1} = [];
iceDriftAtParkingDepth.func1{end+1} = [];
iceDriftAtParkingDepth.func2{end+1} = [];
iceDriftAtParkingDepth.name{end+1} = 'max pressure during drift at parking depth (ice mode) (dbar)';
iceDriftAtParkingDepth.fmt{end+1} = '%d';
iceDriftAtParkingDepth.tech{end+1} = [];
iceDriftAtParkingDepth.time{end+1} = [];
iceDriftAtParkingDepth.traj{end+1} = get_cts5_traj_data_init_struct(...
   g_MC_MaxPresInDriftAtPark, 'PRES', ...
   'Max pressure during drift at parking depth (ice mode) (dbar)');

iceDriftAtParkingDepth.id{end+1} = 9;
iceDriftAtParkingDepth.func{end+1} = [];
iceDriftAtParkingDepth.func1{end+1} = [];
iceDriftAtParkingDepth.func2{end+1} = [];
iceDriftAtParkingDepth.name{end+1} = 'number of valve actions during drift at parking depth (ice mode)';
iceDriftAtParkingDepth.fmt{end+1} = '%d';
iceDriftAtParkingDepth.tech{end+1} = get_cts5_tech_data_init_struct(127, 'Number of valve actions during drift at parking depth (ice mode)');
iceDriftAtParkingDepth.time{end+1} = [];
iceDriftAtParkingDepth.traj{end+1} = [];

iceDriftAtParkingDepth.id{end+1} = 10;
iceDriftAtParkingDepth.func{end+1} = [];
iceDriftAtParkingDepth.func1{end+1} = [];
iceDriftAtParkingDepth.func2{end+1} = [];
iceDriftAtParkingDepth.name{end+1} = 'number of pump actions during drift at parking depth (ice mode)';
iceDriftAtParkingDepth.fmt{end+1} = '%d';
iceDriftAtParkingDepth.tech{end+1} = get_cts5_tech_data_init_struct(128, 'Number of pump actions during drift at parking depth (ice mode)');
iceDriftAtParkingDepth.time{end+1} = [];
iceDriftAtParkingDepth.traj{end+1} = [];

iceDriftAtParkingDepth.id{end+1} = 11;
iceDriftAtParkingDepth.func{end+1} = [];
iceDriftAtParkingDepth.func1{end+1} = [];
iceDriftAtParkingDepth.func2{end+1} = [];
iceDriftAtParkingDepth.name{end+1} = 'number of entries in park margin during drift at parking depth (ice mode)';
iceDriftAtParkingDepth.fmt{end+1} = '%d';
iceDriftAtParkingDepth.tech{end+1} = get_cts5_tech_data_init_struct(129, 'Number of entries in park margin during drift at parking depth (ice mode)');
iceDriftAtParkingDepth.time{end+1} = [];
iceDriftAtParkingDepth.traj{end+1} = [];

iceDriftAtParkingDepth.id{end+1} = 12;
iceDriftAtParkingDepth.func{end+1} = [];
iceDriftAtParkingDepth.func1{end+1} = [];
iceDriftAtParkingDepth.func2{end+1} = [];
iceDriftAtParkingDepth.name{end+1} = 'number of exit from park margin during drift at parking depth (ice mode)';
iceDriftAtParkingDepth.fmt{end+1} = '%d';
iceDriftAtParkingDepth.tech{end+1} = get_cts5_tech_data_init_struct(130, 'Number of exit from park margin during drift at parking depth (ice mode)');
iceDriftAtParkingDepth.time{end+1} = [];
iceDriftAtParkingDepth.traj{end+1} = [];

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
iceStabilizedDriftAtParkingDepth = init_basic_struct;
iceStabilizedDriftAtParkingDepth.pattern = 'UTC=%u-%u-%u %u:%u:%u Ice Park stabilization=%u dbar';
iceStabilizedDriftAtParkingDepth.count = 7;

iceStabilizedDriftAtParkingDepth.id{end+1} = 1:6;
iceStabilizedDriftAtParkingDepth.func{end+1} = '@(x) datenum(sprintf(''%02d%02d%02d%02d%02d%02d'', x(1), x(2), x(3), x(4), x(5), x(6)), ''yymmddHHMMSS'') - g_decArgo_janFirst1950InMatlab';
iceStabilizedDriftAtParkingDepth.func1{end+1} = '@(x) adjust_time_cts5(x)';
iceStabilizedDriftAtParkingDepth.func2{end+1} = '@(x) julian_2_gregorian_dec_argo(x)';
iceStabilizedDriftAtParkingDepth.name{end+1} = 'stabilized drift at parking depth start date (ice mode)';
iceStabilizedDriftAtParkingDepth.fmt{end+1} = '%g';
iceStabilizedDriftAtParkingDepth.time{end+1} = get_cts5_time_data_init_struct(...
   'STABILIZED PARK START TIME', 'JULD');
iceStabilizedDriftAtParkingDepth.traj{end+1} = [];

iceStabilizedDriftAtParkingDepth.id{end+1} = 7;
iceStabilizedDriftAtParkingDepth.func{end+1} = [];
iceStabilizedDriftAtParkingDepth.func1{end+1} = [];
iceStabilizedDriftAtParkingDepth.func2{end+1} = [];
iceStabilizedDriftAtParkingDepth.name{end+1} = 'stabilized pressure during drift at parking depth (ice mode) (dbar)';
iceStabilizedDriftAtParkingDepth.fmt{end+1} = '%d';
iceStabilizedDriftAtParkingDepth.tech{end+1} = get_cts5_tech_data_init_struct(185, 'Stabilized park pressure (dbar)');
iceStabilizedDriftAtParkingDepth.time{end+1} = [];
iceStabilizedDriftAtParkingDepth.traj{end+1} = [];

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
presSwitchAct = init_basic_struct;
presSwitchAct.pattern = 'UTC=%u-%u-%u %u:%u:%u Pressure switch activation';
presSwitchAct.count = 6;

presSwitchAct.id{end+1} = 1:6;
presSwitchAct.func{end+1} = '@(x) datenum(sprintf(''%02d%02d%02d%02d%02d%02d'', x(1), x(2), x(3), x(4), x(5), x(6)), ''yymmddHHMMSS'') - g_decArgo_janFirst1950InMatlab';
presSwitchAct.func1{end+1} = '@(x) adjust_time_cts5(x)';
presSwitchAct.func2{end+1} = '@(x) julian_2_gregorian_dec_argo(x)';
presSwitchAct.name{end+1} = 'pressure switch activation';
presSwitchAct.fmt{end+1} = '%g';
presSwitchAct.tech{end+1} = get_cts5_tech_data_init_struct(131, 'Pressure switch activation');
presSwitchAct.tech{end}.func = '@(x) format_date_yyyymmddhhmiss_dec_argo(x)';
presSwitchAct.tech{end}.func1 = '@(x) adjust_time_cts5(x)';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
emergencyAscent = init_basic_struct;
emergencyAscent.pattern = 'UTC=%u-%u-%u %u:%u:%u Emergency ascent';
emergencyAscent.count = 6;

emergencyAscent.id{end+1} = 1:6;
emergencyAscent.func{end+1} = '@(x) datenum(sprintf(''%02d%02d%02d%02d%02d%02d'', x(1), x(2), x(3), x(4), x(5), x(6)), ''yymmddHHMMSS'') - g_decArgo_janFirst1950InMatlab';
emergencyAscent.func1{end+1} = '@(x) adjust_time_cts5(x)';
emergencyAscent.func2{end+1} = '@(x) julian_2_gregorian_dec_argo(x)';
emergencyAscent.name{end+1} = 'emergency ascent start date';
emergencyAscent.fmt{end+1} = '%g';
emergencyAscent.tech{end+1} = get_cts5_tech_data_init_struct(193, 'Emergency ascent start date');
emergencyAscent.tech{end}.func = '@(x) format_date_yyyymmddhhmiss_dec_argo(x)';
emergencyAscent.tech{end}.func1 = '@(x) adjust_time_cts5(x)';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
o_techInfoStruct.PROFILE = [];
o_techInfoStruct.PROFILE{end+1} = buoyancyReduction;
o_techInfoStruct.PROFILE{end+1} = firstStabilization;
o_techInfoStruct.PROFILE{end+1} = descentToParkingDepth;
o_techInfoStruct.PROFILE{end+1} = descentToParkingIDepth;
o_techInfoStruct.PROFILE{end+1} = groundingDescToPark;
o_techInfoStruct.PROFILE{end+1} = groundingDescToParkI;
o_techInfoStruct.PROFILE{end+1} = groundingDescToParkEscape;
o_techInfoStruct.PROFILE{end+1} = driftAtParkingDepth;
o_techInfoStruct.PROFILE{end+1} = driftAtParkingIDepth;
o_techInfoStruct.PROFILE{end+1} = stabilizedDriftAtParkingDepth;
o_techInfoStruct.PROFILE{end+1} = stabilizedDriftAtParkingIDepth;
o_techInfoStruct.PROFILE{end+1} = groundingDriftPark;
o_techInfoStruct.PROFILE{end+1} = groundingDriftParkEscape;
o_techInfoStruct.PROFILE{end+1} = descentToProfileDepth;
o_techInfoStruct.PROFILE{end+1} = groundingDescToProf;
o_techInfoStruct.PROFILE{end+1} = groundingDescToProfEscape;
o_techInfoStruct.PROFILE{end+1} = driftAtProfileDepth;
o_techInfoStruct.PROFILE{end+1} = groundingDriftProf;
o_techInfoStruct.PROFILE{end+1} = groundingDriftProfEscape;
o_techInfoStruct.PROFILE{end+1} = standardAscent;
o_techInfoStruct.PROFILE{end+1} = slowAscent;
o_techInfoStruct.PROFILE{end+1} = resumedAscent;
o_techInfoStruct.PROFILE{end+1} = endAscent;
o_techInfoStruct.PROFILE{end+1} = iceAbort;
o_techInfoStruct.PROFILE{end+1} = icePerigee;
o_techInfoStruct.PROFILE{end+1} = surface;
o_techInfoStruct.PROFILE{end+1} = hanging;
o_techInfoStruct.PROFILE{end+1} = hangingEscape;
o_techInfoStruct.PROFILE{end+1} = iceDriftAtParkingDepth;
o_techInfoStruct.PROFILE{end+1} = iceStabilizedDriftAtParkingDepth;
o_techInfoStruct.PROFILE{end+1} = presSwitchAct;
o_techInfoStruct.PROFILE{end+1} = emergencyAscent;
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
dataTransmission = init_basic_struct;
dataTransmission.pattern = 'Upload=%f kB of %u file(s) at %f kB/min in %u session(s)';
dataTransmission.count = 4;

dataTransmission.id{end+1} = 1;
dataTransmission.name{end+1} = 'size of the transmitted data (kB) (for the previous pattern)';
dataTransmission.fmt{end+1} = '%g';
dataTransmission.tech{end+1} = get_cts5_tech_data_init_struct(132, 'Size of the transmitted data (kB) (for the previous pattern)');

dataTransmission.id{end+1} = 2;
dataTransmission.name{end+1} = 'number of transmitted files (for the previous pattern)';
dataTransmission.fmt{end+1} = '%d';
dataTransmission.tech{end+1} = get_cts5_tech_data_init_struct(133, 'Number of transmitted files (for the previous pattern)');

dataTransmission.id{end+1} = 3;
dataTransmission.name{end+1} = 'mean flow rate (kB/min) (for the previous pattern)';
dataTransmission.fmt{end+1} = '%d';
dataTransmission.tech{end+1} = get_cts5_tech_data_init_struct(134, 'Mean flow rate (kB/min) (for the previous pattern)');

dataTransmission.id{end+1} = 4;
dataTransmission.name{end+1} = 'number of transmission sessions (for the previous pattern)';
dataTransmission.fmt{end+1} = '%d';
dataTransmission.tech{end+1} = get_cts5_tech_data_init_struct(135, 'Number of transmission sessions (for the previous pattern)');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
remoteControl = init_basic_struct;
remoteControl.pattern = 'Download=command file (%u accepted, %u refused, %u unknown)';
remoteControl.count = 3;

remoteControl.id{end+1} = 1;
remoteControl.name{end+1} = 'number of accepted remote commands (for the previous pattern)';
remoteControl.fmt{end+1} = '%d';
remoteControl.tech{end+1} = get_cts5_tech_data_init_struct(136, 'Number of accepted remote commands (for the previous pattern)');

remoteControl.id{end+1} = 2;
remoteControl.name{end+1} = 'number of refused remote commands (for the previous pattern)';
remoteControl.fmt{end+1} = '%d';
remoteControl.tech{end+1} = get_cts5_tech_data_init_struct(137, 'Number of refused remote commands (for the previous pattern)');

remoteControl.id{end+1} = 3;
remoteControl.name{end+1} = 'number of unknown remote commands (for the previous pattern)';
remoteControl.fmt{end+1} = '%d';
remoteControl.tech{end+1} = get_cts5_tech_data_init_struct(138, 'Number of unknown remote commands (for the previous pattern)');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
payloadConfigFileReceived = init_basic_struct;
payloadConfigFileReceived.pattern = 'Download=configuration file';
payloadConfigFileReceived.count = 0;

payloadConfigFileReceived.id{end+1} = 1;
payloadConfigFileReceived.name{end+1} = 'payload configuration file received';
payloadConfigFileReceived.tech{end+1} = get_cts5_tech_data_init_struct(139, 'Payload configuration file received');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
scriptFileReceived = init_basic_struct;
scriptFileReceived.pattern = 'Download=script file';
scriptFileReceived.count = 0;

scriptFileReceived.id{end+1} = 1;
scriptFileReceived.name{end+1} = 'script file received';
scriptFileReceived.tech{end+1} = get_cts5_tech_data_init_struct(140, 'Script file received');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
eventFileReceived = init_basic_struct;
eventFileReceived.pattern = 'Download=event file';
eventFileReceived.count = 0;

eventFileReceived.id{end+1} = 1;
eventFileReceived.name{end+1} = 'event file received';
eventFileReceived.tech{end+1} = get_cts5_tech_data_init_struct(272, 'Event file received');

% removed because it seems to be an error in the manual (NKE information)
% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% payloadFileReceived = init_basic_struct;
% payloadFileReceived.pattern = 'Download=payload file';
% payloadFileReceived.count = 0;
% 
% payloadFileReceived.id{end+1} = 1;
% payloadFileReceived.name{end+1} = 'payload file received';
% payloadFileReceived.tech{end+1} = get_cts5_tech_data_init_struct(273, 'Payload file received');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
numberOfFiles = init_basic_struct;
numberOfFiles.pattern = 'Pattern=%u files';
numberOfFiles.count = 1;

numberOfFiles.id{end+1} = 1;
numberOfFiles.name{end+1} = 'number of files transmitted for the current pattern';
numberOfFiles.fmt{end+1} = '%d';
numberOfFiles.tech{end+1} = get_cts5_tech_data_init_struct(194, 'Number of files transmitted for the current pattern');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
numberOfSamplesSBE41 = init_basic_struct;
numberOfSamplesSBE41.pattern = 'SBE41=%u/%u/%u/%u/%u/%u/%u points (%u/%u)';
numberOfSamplesSBE41.count = 9;

numberOfSamplesSBE41.id{end+1} = 1;
numberOfSamplesSBE41.name{end+1} = 'number of SBE41 samples during descent to parking depth';
numberOfSamplesSBE41.fmt{end+1} = '%d';
numberOfSamplesSBE41.tech{end+1} = get_cts5_tech_data_init_struct(216, 'Number of SBE41 samples during descent to parking depth');
numberOfSamplesSBE41.tech{end}.shortSensorName = 'Ctd';

numberOfSamplesSBE41.id{end+1} = 2;
numberOfSamplesSBE41.name{end+1} = 'number of SBE41 samples during drift at parking depth';
numberOfSamplesSBE41.fmt{end+1} = '%d';
numberOfSamplesSBE41.tech{end+1} = get_cts5_tech_data_init_struct(217, 'Number of SBE41 samples during drift at parking depth');
numberOfSamplesSBE41.tech{end}.shortSensorName = 'Ctd';

numberOfSamplesSBE41.id{end+1} = 3;
numberOfSamplesSBE41.name{end+1} = 'number of SBE41 samples during descent to profile depth';
numberOfSamplesSBE41.fmt{end+1} = '%d';
numberOfSamplesSBE41.tech{end+1} = get_cts5_tech_data_init_struct(218, 'Number of SBE41 samples during descent to profile depth');
numberOfSamplesSBE41.tech{end}.shortSensorName = 'Ctd';

numberOfSamplesSBE41.id{end+1} = 4;
numberOfSamplesSBE41.name{end+1} = 'number of SBE41 samples during drift at profile depth';
numberOfSamplesSBE41.fmt{end+1} = '%d';
numberOfSamplesSBE41.tech{end+1} = get_cts5_tech_data_init_struct(219, 'Number of SBE41 samples during drift at profile depth');
numberOfSamplesSBE41.tech{end}.shortSensorName = 'Ctd';

numberOfSamplesSBE41.id{end+1} = 5;
numberOfSamplesSBE41.name{end+1} = 'number of SBE41 samples during ascent to surface';
numberOfSamplesSBE41.fmt{end+1} = '%d';
numberOfSamplesSBE41.tech{end+1} = get_cts5_tech_data_init_struct(220, 'Number of SBE41 samples during ascent to surface');
numberOfSamplesSBE41.tech{end}.shortSensorName = 'Ctd';

numberOfSamplesSBE41.id{end+1} = 6;
numberOfSamplesSBE41.name{end+1} = 'number of SBE41 surface samples';
numberOfSamplesSBE41.fmt{end+1} = '%d';
numberOfSamplesSBE41.tech{end+1} = get_cts5_tech_data_init_struct(221, 'Number of SBE41 surface samples');
numberOfSamplesSBE41.tech{end}.shortSensorName = 'Ctd';

numberOfSamplesSBE41.id{end+1} = 7;
numberOfSamplesSBE41.name{end+1} = 'number of SBE41 sub-surface samples';
numberOfSamplesSBE41.fmt{end+1} = '%d';
numberOfSamplesSBE41.tech{end+1} = get_cts5_tech_data_init_struct(200, 'Number of SBE41 sub-surface samples');

numberOfSamplesSBE41.id{end+1} = 8;
numberOfSamplesSBE41.name{end+1} = 'number of SBE41 samples removed by the decimation process';
numberOfSamplesSBE41.fmt{end+1} = '%d';
numberOfSamplesSBE41.tech{end+1} = get_cts5_tech_data_init_struct(274, 'Number of SBE41 samples removed by the decimation process');
numberOfSamplesSBE41.tech{end}.shortSensorName = 'Ctd';

numberOfSamplesSBE41.id{end+1} = 9;
numberOfSamplesSBE41.name{end+1} = 'total number of SBE41 samples acquired';
numberOfSamplesSBE41.fmt{end+1} = '%d';
numberOfSamplesSBE41.tech{end+1} = get_cts5_tech_data_init_struct(275, 'Total number of SBE41 samples acquired');
numberOfSamplesSBE41.tech{end}.shortSensorName = 'Ctd';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
numberOfSamplesDO = init_basic_struct;
numberOfSamplesDO.pattern = 'DO=%u/%u/%u/%u/%u/%u points (%u/%u)';
numberOfSamplesDO.count = 8;

numberOfSamplesDO.id{end+1} = 1;
numberOfSamplesDO.name{end+1} = 'number of DO samples during descent to parking depth';
numberOfSamplesDO.fmt{end+1} = '%d';
numberOfSamplesDO.tech{end+1} = get_cts5_tech_data_init_struct(216, 'Number of DO samples during descent to parking depth');
numberOfSamplesDO.tech{end}.shortSensorName = 'Optode';

numberOfSamplesDO.id{end+1} = 2;
numberOfSamplesDO.name{end+1} = 'number of DO samples during drift at parking depth';
numberOfSamplesDO.fmt{end+1} = '%d';
numberOfSamplesDO.tech{end+1} = get_cts5_tech_data_init_struct(217, 'Number of DO samples during drift at parking depth');
numberOfSamplesDO.tech{end}.shortSensorName = 'Optode';

numberOfSamplesDO.id{end+1} = 3;
numberOfSamplesDO.name{end+1} = 'number of DO samples during descent to profile depth';
numberOfSamplesDO.fmt{end+1} = '%d';
numberOfSamplesDO.tech{end+1} = get_cts5_tech_data_init_struct(218, 'Number of DO samples during descent to profile depth');
numberOfSamplesDO.tech{end}.shortSensorName = 'Optode';

numberOfSamplesDO.id{end+1} = 4;
numberOfSamplesDO.name{end+1} = 'number of DO samples during drift at profile depth';
numberOfSamplesDO.fmt{end+1} = '%d';
numberOfSamplesDO.tech{end+1} = get_cts5_tech_data_init_struct(219, 'Number of DO samples during drift at profile depth');
numberOfSamplesDO.tech{end}.shortSensorName = 'Optode';

numberOfSamplesDO.id{end+1} = 5;
numberOfSamplesDO.name{end+1} = 'number of DO samples during ascent to surface';
numberOfSamplesDO.fmt{end+1} = '%d';
numberOfSamplesDO.tech{end+1} = get_cts5_tech_data_init_struct(220, 'Number of DO samples during ascent to surface');
numberOfSamplesDO.tech{end}.shortSensorName = 'Optode';

numberOfSamplesDO.id{end+1} = 6;
numberOfSamplesDO.name{end+1} = 'number of DO surface samples';
numberOfSamplesDO.fmt{end+1} = '%d';
numberOfSamplesDO.tech{end+1} = get_cts5_tech_data_init_struct(221, 'Number of DO surface samples');
numberOfSamplesDO.tech{end}.shortSensorName = 'Optode';

numberOfSamplesDO.id{end+1} = 7;
numberOfSamplesDO.name{end+1} = 'number of DO samples removed by the decimation process';
numberOfSamplesDO.fmt{end+1} = '%d';
numberOfSamplesDO.tech{end+1} = get_cts5_tech_data_init_struct(274, 'Number of DO samples removed by the decimation process');
numberOfSamplesDO.tech{end}.shortSensorName = 'Optode';

numberOfSamplesDO.id{end+1} = 8;
numberOfSamplesDO.name{end+1} = 'total number of DO samples acquired';
numberOfSamplesDO.fmt{end+1} = '%d';
numberOfSamplesDO.tech{end+1} = get_cts5_tech_data_init_struct(275, 'Total number of DO samples acquired');
numberOfSamplesDO.tech{end}.shortSensorName = 'Optode';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
numberOfSamplesOCR = init_basic_struct;
numberOfSamplesOCR.pattern = 'OCR=%u/%u/%u/%u/%u/%u points (%u/%u)';
numberOfSamplesOCR.count = 8;

numberOfSamplesOCR.id{end+1} = 1;
numberOfSamplesOCR.name{end+1} = 'number of OCR samples during descent to parking depth';
numberOfSamplesOCR.fmt{end+1} = '%d';
numberOfSamplesOCR.tech{end+1} = get_cts5_tech_data_init_struct(216, 'Number of OCR samples during descent to parking depth');
numberOfSamplesOCR.tech{end}.shortSensorName = 'Ocr';

numberOfSamplesOCR.id{end+1} = 2;
numberOfSamplesOCR.name{end+1} = 'number of OCR samples during drift at parking depth';
numberOfSamplesOCR.fmt{end+1} = '%d';
numberOfSamplesOCR.tech{end+1} = get_cts5_tech_data_init_struct(217, 'Number of OCR samples during drift at parking depth');
numberOfSamplesOCR.tech{end}.shortSensorName = 'Ocr';

numberOfSamplesOCR.id{end+1} = 3;
numberOfSamplesOCR.name{end+1} = 'number of OCR samples during descent to profile depth';
numberOfSamplesOCR.fmt{end+1} = '%d';
numberOfSamplesOCR.tech{end+1} = get_cts5_tech_data_init_struct(218, 'Number of OCR samples during descent to profile depth');
numberOfSamplesOCR.tech{end}.shortSensorName = 'Ocr';

numberOfSamplesOCR.id{end+1} = 4;
numberOfSamplesOCR.name{end+1} = 'number of OCR samples during drift at profile depth';
numberOfSamplesOCR.fmt{end+1} = '%d';
numberOfSamplesOCR.tech{end+1} = get_cts5_tech_data_init_struct(219, 'Number of OCR samples during drift at profile depth');
numberOfSamplesOCR.tech{end}.shortSensorName = 'Ocr';

numberOfSamplesOCR.id{end+1} = 5;
numberOfSamplesOCR.name{end+1} = 'number of OCR samples during ascent to surface';
numberOfSamplesOCR.fmt{end+1} = '%d';
numberOfSamplesOCR.tech{end+1} = get_cts5_tech_data_init_struct(220, 'Number of OCR samples during ascent to surface');
numberOfSamplesOCR.tech{end}.shortSensorName = 'Ocr';

numberOfSamplesOCR.id{end+1} = 6;
numberOfSamplesOCR.name{end+1} = 'number of OCR surface samples';
numberOfSamplesOCR.fmt{end+1} = '%d';
numberOfSamplesOCR.tech{end+1} = get_cts5_tech_data_init_struct(221, 'Number of OCR surface samples');
numberOfSamplesOCR.tech{end}.shortSensorName = 'Ocr';

numberOfSamplesOCR.id{end+1} = 7;
numberOfSamplesOCR.name{end+1} = 'number of OCR samples removed by the decimation process';
numberOfSamplesOCR.fmt{end+1} = '%d';
numberOfSamplesOCR.tech{end+1} = get_cts5_tech_data_init_struct(274, 'Number of OCR samples removed by the decimation process');
numberOfSamplesOCR.tech{end}.shortSensorName = 'Ocr';

numberOfSamplesOCR.id{end+1} = 8;
numberOfSamplesOCR.name{end+1} = 'total number of OCR samples acquired';
numberOfSamplesOCR.fmt{end+1} = '%d';
numberOfSamplesOCR.tech{end+1} = get_cts5_tech_data_init_struct(275, 'Total number of OCR samples acquired');
numberOfSamplesOCR.tech{end}.shortSensorName = 'Ocr';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
numberOfSamplesECO = init_basic_struct;
numberOfSamplesECO.pattern = 'ECO=%u/%u/%u/%u/%u/%u points (%u/%u)';
numberOfSamplesECO.count = 8;

numberOfSamplesECO.id{end+1} = 1;
numberOfSamplesECO.name{end+1} = 'number of ECO samples during descent to parking depth';
numberOfSamplesECO.fmt{end+1} = '%d';
numberOfSamplesECO.tech{end+1} = get_cts5_tech_data_init_struct(216, 'Number of ECO samples during descent to parking depth');
numberOfSamplesECO.tech{end}.shortSensorName = 'Eco';

numberOfSamplesECO.id{end+1} = 2;
numberOfSamplesECO.name{end+1} = 'number of ECO samples during drift at parking depth';
numberOfSamplesECO.fmt{end+1} = '%d';
numberOfSamplesECO.tech{end+1} = get_cts5_tech_data_init_struct(217, 'Number of ECO samples during drift at parking depth');
numberOfSamplesECO.tech{end}.shortSensorName = 'Eco';

numberOfSamplesECO.id{end+1} = 3;
numberOfSamplesECO.name{end+1} = 'number of ECO samples during descent to profile depth';
numberOfSamplesECO.fmt{end+1} = '%d';
numberOfSamplesECO.tech{end+1} = get_cts5_tech_data_init_struct(218, 'Number of ECO samples during descent to profile depth');
numberOfSamplesECO.tech{end}.shortSensorName = 'Eco';

numberOfSamplesECO.id{end+1} = 4;
numberOfSamplesECO.name{end+1} = 'number of ECO samples during drift at profile depth';
numberOfSamplesECO.fmt{end+1} = '%d';
numberOfSamplesECO.tech{end+1} = get_cts5_tech_data_init_struct(219, 'Number of ECO samples during drift at profile depth');
numberOfSamplesECO.tech{end}.shortSensorName = 'Eco';

numberOfSamplesECO.id{end+1} = 5;
numberOfSamplesECO.name{end+1} = 'number of ECO samples during ascent to surface';
numberOfSamplesECO.fmt{end+1} = '%d';
numberOfSamplesECO.tech{end+1} = get_cts5_tech_data_init_struct(220, 'Number of ECO samples during ascent to surface');
numberOfSamplesECO.tech{end}.shortSensorName = 'Eco';

numberOfSamplesECO.id{end+1} = 6;
numberOfSamplesECO.name{end+1} = 'number of ECO surface samples';
numberOfSamplesECO.fmt{end+1} = '%d';
numberOfSamplesECO.tech{end+1} = get_cts5_tech_data_init_struct(221, 'Number of ECO surface samples');
numberOfSamplesECO.tech{end}.shortSensorName = 'Eco';

numberOfSamplesECO.id{end+1} = 7;
numberOfSamplesECO.name{end+1} = 'number of ECO samples removed by the decimation process';
numberOfSamplesECO.fmt{end+1} = '%d';
numberOfSamplesECO.tech{end+1} = get_cts5_tech_data_init_struct(274, 'Number of ECO samples removed by the decimation process');
numberOfSamplesECO.tech{end}.shortSensorName = 'Eco';

numberOfSamplesECO.id{end+1} = 8;
numberOfSamplesECO.name{end+1} = 'total number of ECO samples acquired';
numberOfSamplesECO.fmt{end+1} = '%d';
numberOfSamplesECO.tech{end+1} = get_cts5_tech_data_init_struct(275, 'Total number of ECO samples acquired');
numberOfSamplesECO.tech{end}.shortSensorName = 'Eco';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
numberOfSamplesCROVER = init_basic_struct;
numberOfSamplesCROVER.pattern = 'CROVER=%u/%u/%u/%u/%u/%u points (%u/%u)';
numberOfSamplesCROVER.count = 8;

numberOfSamplesCROVER.id{end+1} = 1;
numberOfSamplesCROVER.name{end+1} = 'number of CROVER samples during descent to parking depth';
numberOfSamplesCROVER.fmt{end+1} = '%d';
numberOfSamplesCROVER.tech{end+1} = get_cts5_tech_data_init_struct(216, 'Number of CROVER samples during descent to parking depth');
numberOfSamplesCROVER.tech{end}.shortSensorName = 'Crover';

numberOfSamplesCROVER.id{end+1} = 2;
numberOfSamplesCROVER.name{end+1} = 'number of CROVER samples during drift at parking depth';
numberOfSamplesCROVER.fmt{end+1} = '%d';
numberOfSamplesCROVER.tech{end+1} = get_cts5_tech_data_init_struct(217, 'Number of CROVER samples during drift at parking depth');
numberOfSamplesCROVER.tech{end}.shortSensorName = 'Crover';

numberOfSamplesCROVER.id{end+1} = 3;
numberOfSamplesCROVER.name{end+1} = 'number of CROVER samples during descent to profile depth';
numberOfSamplesCROVER.fmt{end+1} = '%d';
numberOfSamplesCROVER.tech{end+1} = get_cts5_tech_data_init_struct(218, 'Number of CROVER samples during descent to profile depth');
numberOfSamplesCROVER.tech{end}.shortSensorName = 'Crover';

numberOfSamplesCROVER.id{end+1} = 4;
numberOfSamplesCROVER.name{end+1} = 'number of CROVER samples during drift at profile depth';
numberOfSamplesCROVER.fmt{end+1} = '%d';
numberOfSamplesCROVER.tech{end+1} = get_cts5_tech_data_init_struct(219, 'Number of CROVER samples during drift at profile depth');
numberOfSamplesCROVER.tech{end}.shortSensorName = 'Crover';

numberOfSamplesCROVER.id{end+1} = 5;
numberOfSamplesCROVER.name{end+1} = 'number of CROVER samples during ascent to surface';
numberOfSamplesCROVER.fmt{end+1} = '%d';
numberOfSamplesCROVER.tech{end+1} = get_cts5_tech_data_init_struct(220, 'Number of CROVER samples during ascent to surface');
numberOfSamplesCROVER.tech{end}.shortSensorName = 'Crover';

numberOfSamplesCROVER.id{end+1} = 6;
numberOfSamplesCROVER.name{end+1} = 'number of CROVER surface samples';
numberOfSamplesCROVER.fmt{end+1} = '%d';
numberOfSamplesCROVER.tech{end+1} = get_cts5_tech_data_init_struct(221, 'Number of CROVER surface samples');
numberOfSamplesCROVER.tech{end}.shortSensorName = 'Crover';

numberOfSamplesCROVER.id{end+1} = 7;
numberOfSamplesCROVER.name{end+1} = 'number of CROVER samples removed by the decimation process';
numberOfSamplesCROVER.fmt{end+1} = '%d';
numberOfSamplesCROVER.tech{end+1} = get_cts5_tech_data_init_struct(274, 'Number of CROVER samples removed by the decimation process');
numberOfSamplesCROVER.tech{end}.shortSensorName = 'Crover';

numberOfSamplesCROVER.id{end+1} = 8;
numberOfSamplesCROVER.name{end+1} = 'total number of CROVER samples acquired';
numberOfSamplesCROVER.fmt{end+1} = '%d';
numberOfSamplesCROVER.tech{end+1} = get_cts5_tech_data_init_struct(275, 'Total number of CROVER samples acquired');
numberOfSamplesCROVER.tech{end}.shortSensorName = 'Crover';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
numberOfSamplesSBEPH = init_basic_struct;
numberOfSamplesSBEPH.pattern = 'SBEPH=%u/%u/%u/%u/%u/%u points (%u/%u)';
numberOfSamplesSBEPH.count = 8;

numberOfSamplesSBEPH.id{end+1} = 1;
numberOfSamplesSBEPH.name{end+1} = 'number of SBEPH samples during descent to parking depth';
numberOfSamplesSBEPH.fmt{end+1} = '%d';
numberOfSamplesSBEPH.tech{end+1} = get_cts5_tech_data_init_struct(216, 'Number of SBEPH samples during descent to parking depth');
numberOfSamplesSBEPH.tech{end}.shortSensorName = 'Sfet';

numberOfSamplesSBEPH.id{end+1} = 2;
numberOfSamplesSBEPH.name{end+1} = 'number of SBEPH samples during drift at parking depth';
numberOfSamplesSBEPH.fmt{end+1} = '%d';
numberOfSamplesSBEPH.tech{end+1} = get_cts5_tech_data_init_struct(217, 'Number of SBEPH samples during drift at parking depth');
numberOfSamplesSBEPH.tech{end}.shortSensorName = 'Sfet';

numberOfSamplesSBEPH.id{end+1} = 3;
numberOfSamplesSBEPH.name{end+1} = 'number of SBEPH samples during descent to profile depth';
numberOfSamplesSBEPH.fmt{end+1} = '%d';
numberOfSamplesSBEPH.tech{end+1} = get_cts5_tech_data_init_struct(218, 'Number of SBEPH samples during descent to profile depth');
numberOfSamplesSBEPH.tech{end}.shortSensorName = 'Sfet';

numberOfSamplesSBEPH.id{end+1} = 4;
numberOfSamplesSBEPH.name{end+1} = 'number of SBEPH samples during drift at profile depth';
numberOfSamplesSBEPH.fmt{end+1} = '%d';
numberOfSamplesSBEPH.tech{end+1} = get_cts5_tech_data_init_struct(219, 'Number of SBEPH samples during drift at profile depth');
numberOfSamplesSBEPH.tech{end}.shortSensorName = 'Sfet';

numberOfSamplesSBEPH.id{end+1} = 5;
numberOfSamplesSBEPH.name{end+1} = 'number of SBEPH samples during ascent to surface';
numberOfSamplesSBEPH.fmt{end+1} = '%d';
numberOfSamplesSBEPH.tech{end+1} = get_cts5_tech_data_init_struct(220, 'Number of SBEPH samples during ascent to surface');
numberOfSamplesSBEPH.tech{end}.shortSensorName = 'Sfet';

numberOfSamplesSBEPH.id{end+1} = 6;
numberOfSamplesSBEPH.name{end+1} = 'number of SBEPH surface samples';
numberOfSamplesSBEPH.fmt{end+1} = '%d';
numberOfSamplesSBEPH.tech{end+1} = get_cts5_tech_data_init_struct(221, 'Number of SBEPH surface samples');
numberOfSamplesSBEPH.tech{end}.shortSensorName = 'Sfet';

numberOfSamplesSBEPH.id{end+1} = 7;
numberOfSamplesSBEPH.name{end+1} = 'number of SBEPH samples removed by the decimation process';
numberOfSamplesSBEPH.fmt{end+1} = '%d';
numberOfSamplesSBEPH.tech{end+1} = get_cts5_tech_data_init_struct(274, 'Number of SBEPH samples removed by the decimation process');
numberOfSamplesSBEPH.tech{end}.shortSensorName = 'Sfet';

numberOfSamplesSBEPH.id{end+1} = 8;
numberOfSamplesSBEPH.name{end+1} = 'total number of SBEPH samples acquired';
numberOfSamplesSBEPH.fmt{end+1} = '%d';
numberOfSamplesSBEPH.tech{end+1} = get_cts5_tech_data_init_struct(275, 'Total number of SBEPH samples acquired');
numberOfSamplesSBEPH.tech{end}.shortSensorName = 'Sfet';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
numberOfSamplesSUNA = init_basic_struct;
numberOfSamplesSUNA.pattern = 'SUNA=%u/%u/%u/%u/%u/%u points (%u/%u)';
numberOfSamplesSUNA.count = 8;

numberOfSamplesSUNA.id{end+1} = 1;
numberOfSamplesSUNA.name{end+1} = 'number of SUNA samples during descent to parking depth';
numberOfSamplesSUNA.fmt{end+1} = '%d';
numberOfSamplesSUNA.tech{end+1} = get_cts5_tech_data_init_struct(216, 'Number of SUNA samples during descent to parking depth');
numberOfSamplesSUNA.tech{end}.shortSensorName = 'Suna';

numberOfSamplesSUNA.id{end+1} = 2;
numberOfSamplesSUNA.name{end+1} = 'number of SUNA samples during drift at parking depth';
numberOfSamplesSUNA.fmt{end+1} = '%d';
numberOfSamplesSUNA.tech{end+1} = get_cts5_tech_data_init_struct(217, 'Number of SUNA samples during drift at parking depth');
numberOfSamplesSUNA.tech{end}.shortSensorName = 'Suna';

numberOfSamplesSUNA.id{end+1} = 3;
numberOfSamplesSUNA.name{end+1} = 'number of SUNA samples during descent to profile depth';
numberOfSamplesSUNA.fmt{end+1} = '%d';
numberOfSamplesSUNA.tech{end+1} = get_cts5_tech_data_init_struct(218, 'Number of SUNA samples during descent to profile depth');
numberOfSamplesSUNA.tech{end}.shortSensorName = 'Suna';

numberOfSamplesSUNA.id{end+1} = 4;
numberOfSamplesSUNA.name{end+1} = 'number of SUNA samples during drift at profile depth';
numberOfSamplesSUNA.fmt{end+1} = '%d';
numberOfSamplesSUNA.tech{end+1} = get_cts5_tech_data_init_struct(219, 'Number of SUNA samples during drift at profile depth');
numberOfSamplesSUNA.tech{end}.shortSensorName = 'Suna';

numberOfSamplesSUNA.id{end+1} = 5;
numberOfSamplesSUNA.name{end+1} = 'number of SUNA samples during ascent to surface';
numberOfSamplesSUNA.fmt{end+1} = '%d';
numberOfSamplesSUNA.tech{end+1} = get_cts5_tech_data_init_struct(220, 'Number of SUNA samples during ascent to surface');
numberOfSamplesSUNA.tech{end}.shortSensorName = 'Suna';

numberOfSamplesSUNA.id{end+1} = 6;
numberOfSamplesSUNA.name{end+1} = 'number of SUNA surface samples';
numberOfSamplesSUNA.fmt{end+1} = '%d';
numberOfSamplesSUNA.tech{end+1} = get_cts5_tech_data_init_struct(221, 'Number of SUNA surface samples');
numberOfSamplesSUNA.tech{end}.shortSensorName = 'Suna';

numberOfSamplesSUNA.id{end+1} = 7;
numberOfSamplesSUNA.name{end+1} = 'number of SUNA samples removed by the decimation process';
numberOfSamplesSUNA.fmt{end+1} = '%d';
numberOfSamplesSUNA.tech{end+1} = get_cts5_tech_data_init_struct(274, 'Number of SUNA samples removed by the decimation process');
numberOfSamplesSUNA.tech{end}.shortSensorName = 'Suna';

numberOfSamplesSUNA.id{end+1} = 8;
numberOfSamplesSUNA.name{end+1} = 'total number of SUNA samples acquired';
numberOfSamplesSUNA.fmt{end+1} = '%d';
numberOfSamplesSUNA.tech{end+1} = get_cts5_tech_data_init_struct(275, 'Total number of SUNA samples acquired');
numberOfSamplesSUNA.tech{end}.shortSensorName = 'Suna';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
numberOfSamplesUvp6Lpm = init_basic_struct;
numberOfSamplesUvp6Lpm.pattern = 'UVP6-LPM=%u/%u/%u/%u/%u/%u points (%u/%u)';
numberOfSamplesUvp6Lpm.count = 8;

numberOfSamplesUvp6Lpm.id{end+1} = 1;
numberOfSamplesUvp6Lpm.name{end+1} = 'number of UVP6-LPM samples during descent to parking depth';
numberOfSamplesUvp6Lpm.fmt{end+1} = '%d';
numberOfSamplesUvp6Lpm.tech{end+1} = get_cts5_tech_data_init_struct(216, 'Number of UVP6-LPM samples during descent to parking depth');
numberOfSamplesUvp6Lpm.tech{end}.shortSensorName = 'UvpLpm';

numberOfSamplesUvp6Lpm.id{end+1} = 2;
numberOfSamplesUvp6Lpm.name{end+1} = 'number of UVP6-LPM samples during drift at parking depth';
numberOfSamplesUvp6Lpm.fmt{end+1} = '%d';
numberOfSamplesUvp6Lpm.tech{end+1} = get_cts5_tech_data_init_struct(217, 'Number of UVP6-LPM samples during drift at parking depth');
numberOfSamplesUvp6Lpm.tech{end}.shortSensorName = 'UvpLpm';

numberOfSamplesUvp6Lpm.id{end+1} = 3;
numberOfSamplesUvp6Lpm.name{end+1} = 'number of UVP6-LPM samples during descent to profile depth';
numberOfSamplesUvp6Lpm.fmt{end+1} = '%d';
numberOfSamplesUvp6Lpm.tech{end+1} = get_cts5_tech_data_init_struct(218, 'Number of UVP6-LPM samples during descent to profile depth');
numberOfSamplesUvp6Lpm.tech{end}.shortSensorName = 'UvpLpm';

numberOfSamplesUvp6Lpm.id{end+1} = 4;
numberOfSamplesUvp6Lpm.name{end+1} = 'number of UVP6-LPM samples during drift at profile depth';
numberOfSamplesUvp6Lpm.fmt{end+1} = '%d';
numberOfSamplesUvp6Lpm.tech{end+1} = get_cts5_tech_data_init_struct(219, 'Number of UVP6-LPM samples during drift at profile depth');
numberOfSamplesUvp6Lpm.tech{end}.shortSensorName = 'UvpLpm';

numberOfSamplesUvp6Lpm.id{end+1} = 5;
numberOfSamplesUvp6Lpm.name{end+1} = 'number of UVP6-LPM samples during ascent to surface';
numberOfSamplesUvp6Lpm.fmt{end+1} = '%d';
numberOfSamplesUvp6Lpm.tech{end+1} = get_cts5_tech_data_init_struct(220, 'Number of UVP6-LPM samples during ascent to surface');
numberOfSamplesUvp6Lpm.tech{end}.shortSensorName = 'UvpLpm';

numberOfSamplesUvp6Lpm.id{end+1} = 6;
numberOfSamplesUvp6Lpm.name{end+1} = 'number of UVP6-LPM surface samples';
numberOfSamplesUvp6Lpm.fmt{end+1} = '%d';
numberOfSamplesUvp6Lpm.tech{end+1} = get_cts5_tech_data_init_struct(221, 'Number of UVP6-LPM surface samples');
numberOfSamplesUvp6Lpm.tech{end}.shortSensorName = 'UvpLpm';

numberOfSamplesUvp6Lpm.id{end+1} = 7;
numberOfSamplesUvp6Lpm.name{end+1} = 'number of UVP6-LPM samples removed by the decimation process';
numberOfSamplesUvp6Lpm.fmt{end+1} = '%d';
numberOfSamplesUvp6Lpm.tech{end+1} = get_cts5_tech_data_init_struct(274, 'Number of UVP6-LPM samples removed by the decimation process');
numberOfSamplesUvp6Lpm.tech{end}.shortSensorName = 'UvpLpm';

numberOfSamplesUvp6Lpm.id{end+1} = 8;
numberOfSamplesUvp6Lpm.name{end+1} = 'total number of UVP6-LPM samples acquired';
numberOfSamplesUvp6Lpm.fmt{end+1} = '%d';
numberOfSamplesUvp6Lpm.tech{end+1} = get_cts5_tech_data_init_struct(275, 'Total number of UVP6-LPM samples acquired');
numberOfSamplesUvp6Lpm.tech{end}.shortSensorName = 'UvpLpm';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
numberOfSamplesUvp6Txo = init_basic_struct;
numberOfSamplesUvp6Txo.pattern = 'UVP6-TXO=%u/%u/%u/%u/%u/%u points (%u/%u)';
numberOfSamplesUvp6Txo.count = 8;

numberOfSamplesUvp6Txo.id{end+1} = 1;
numberOfSamplesUvp6Txo.name{end+1} = 'number of UVP6-TXO samples during descent to parking depth';
numberOfSamplesUvp6Txo.fmt{end+1} = '%d';
numberOfSamplesUvp6Txo.tech{end+1} = get_cts5_tech_data_init_struct(216, 'Number of UVP6-TXO samples during descent to parking depth');
numberOfSamplesUvp6Txo.tech{end}.shortSensorName = 'UvpTxo';

numberOfSamplesUvp6Txo.id{end+1} = 2;
numberOfSamplesUvp6Txo.name{end+1} = 'number of UVP6-TXO samples during drift at parking depth';
numberOfSamplesUvp6Txo.fmt{end+1} = '%d';
numberOfSamplesUvp6Txo.tech{end+1} = get_cts5_tech_data_init_struct(217, 'Number of UVP6-TXO samples during drift at parking depth');
numberOfSamplesUvp6Txo.tech{end}.shortSensorName = 'UvpTxo';

numberOfSamplesUvp6Txo.id{end+1} = 3;
numberOfSamplesUvp6Txo.name{end+1} = 'number of UVP6-TXO samples during descent to profile depth';
numberOfSamplesUvp6Txo.fmt{end+1} = '%d';
numberOfSamplesUvp6Txo.tech{end+1} = get_cts5_tech_data_init_struct(218, 'Number of UVP6-TXO samples during descent to profile depth');
numberOfSamplesUvp6Txo.tech{end}.shortSensorName = 'UvpTxo';

numberOfSamplesUvp6Txo.id{end+1} = 4;
numberOfSamplesUvp6Txo.name{end+1} = 'number of UVP6-TXO samples during drift at profile depth';
numberOfSamplesUvp6Txo.fmt{end+1} = '%d';
numberOfSamplesUvp6Txo.tech{end+1} = get_cts5_tech_data_init_struct(219, 'Number of UVP6-TXO samples during drift at profile depth');
numberOfSamplesUvp6Txo.tech{end}.shortSensorName = 'UvpTxo';

numberOfSamplesUvp6Txo.id{end+1} = 5;
numberOfSamplesUvp6Txo.name{end+1} = 'number of UVP6-TXO samples during ascent to surface';
numberOfSamplesUvp6Txo.fmt{end+1} = '%d';
numberOfSamplesUvp6Txo.tech{end+1} = get_cts5_tech_data_init_struct(220, 'Number of UVP6-TXO samples during ascent to surface');
numberOfSamplesUvp6Txo.tech{end}.shortSensorName = 'UvpTxo';

numberOfSamplesUvp6Txo.id{end+1} = 6;
numberOfSamplesUvp6Txo.name{end+1} = 'number of UVP6-TXO surface samples';
numberOfSamplesUvp6Txo.fmt{end+1} = '%d';
numberOfSamplesUvp6Txo.tech{end+1} = get_cts5_tech_data_init_struct(221, 'Number of UVP6-TXO surface samples');
numberOfSamplesUvp6Txo.tech{end}.shortSensorName = 'UvpTxo';

numberOfSamplesUvp6Txo.id{end+1} = 7;
numberOfSamplesUvp6Txo.name{end+1} = 'number of UVP6-TXO samples removed by the decimation process';
numberOfSamplesUvp6Txo.fmt{end+1} = '%d';
numberOfSamplesUvp6Txo.tech{end+1} = get_cts5_tech_data_init_struct(274, 'Number of UVP6-TXO samples removed by the decimation process');
numberOfSamplesUvp6Txo.tech{end}.shortSensorName = 'UvpTxo';

numberOfSamplesUvp6Txo.id{end+1} = 8;
numberOfSamplesUvp6Txo.name{end+1} = 'total number of UVP6-TXO samples acquired';
numberOfSamplesUvp6Txo.fmt{end+1} = '%d';
numberOfSamplesUvp6Txo.tech{end+1} = get_cts5_tech_data_init_struct(275, 'Total number of UVP6-TXO samples acquired');
numberOfSamplesUvp6Txo.tech{end}.shortSensorName = 'UvpTxo';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
numberOfSamplesUvp6Blk = init_basic_struct;
numberOfSamplesUvp6Blk.pattern = 'UVP6-BLK=%u/%u/%u/%u/%u/%u points (%u/%u)';
numberOfSamplesUvp6Blk.count = 8;

numberOfSamplesUvp6Blk.id{end+1} = 1;
numberOfSamplesUvp6Blk.name{end+1} = 'number of UVP6-BLK samples during descent to parking depth';
numberOfSamplesUvp6Blk.fmt{end+1} = '%d';
numberOfSamplesUvp6Blk.tech{end+1} = get_cts5_tech_data_init_struct(216, 'Number of UVP6-BLK samples during descent to parking depth');
numberOfSamplesUvp6Blk.tech{end}.shortSensorName = 'UvpBlk';

numberOfSamplesUvp6Blk.id{end+1} = 2;
numberOfSamplesUvp6Blk.name{end+1} = 'number of UVP6-BLK samples during drift at parking depth';
numberOfSamplesUvp6Blk.fmt{end+1} = '%d';
numberOfSamplesUvp6Blk.tech{end+1} = get_cts5_tech_data_init_struct(217, 'Number of UVP6-BLK samples during drift at parking depth');
numberOfSamplesUvp6Blk.tech{end}.shortSensorName = 'UvpBlk';

numberOfSamplesUvp6Blk.id{end+1} = 3;
numberOfSamplesUvp6Blk.name{end+1} = 'number of UVP6-BLK samples during descent to profile depth';
numberOfSamplesUvp6Blk.fmt{end+1} = '%d';
numberOfSamplesUvp6Blk.tech{end+1} = get_cts5_tech_data_init_struct(218, 'Number of UVP6-BLK samples during descent to profile depth');
numberOfSamplesUvp6Blk.tech{end}.shortSensorName = 'UvpBlk';

numberOfSamplesUvp6Blk.id{end+1} = 4;
numberOfSamplesUvp6Blk.name{end+1} = 'number of UVP6-BLK samples during drift at profile depth';
numberOfSamplesUvp6Blk.fmt{end+1} = '%d';
numberOfSamplesUvp6Blk.tech{end+1} = get_cts5_tech_data_init_struct(219, 'Number of UVP6-BLK samples during drift at profile depth');
numberOfSamplesUvp6Blk.tech{end}.shortSensorName = 'UvpBlk';

numberOfSamplesUvp6Blk.id{end+1} = 5;
numberOfSamplesUvp6Blk.name{end+1} = 'number of UVP6-BLK samples during ascent to surface';
numberOfSamplesUvp6Blk.fmt{end+1} = '%d';
numberOfSamplesUvp6Blk.tech{end+1} = get_cts5_tech_data_init_struct(220, 'Number of UVP6-BLK samples during ascent to surface');
numberOfSamplesUvp6Blk.tech{end}.shortSensorName = 'UvpBlk';

numberOfSamplesUvp6Blk.id{end+1} = 6;
numberOfSamplesUvp6Blk.name{end+1} = 'number of UVP6-BLK surface samples';
numberOfSamplesUvp6Blk.fmt{end+1} = '%d';
numberOfSamplesUvp6Blk.tech{end+1} = get_cts5_tech_data_init_struct(221, 'Number of UVP6-BLK surface samples');
numberOfSamplesUvp6Blk.tech{end}.shortSensorName = 'UvpBlk';

numberOfSamplesUvp6Blk.id{end+1} = 7;
numberOfSamplesUvp6Blk.name{end+1} = 'number of UVP6-BLK samples removed by the decimation process';
numberOfSamplesUvp6Blk.fmt{end+1} = '%d';
numberOfSamplesUvp6Blk.tech{end+1} = get_cts5_tech_data_init_struct(274, 'Number of UVP6-BLK samples removed by the decimation process');
numberOfSamplesUvp6Blk.tech{end}.shortSensorName = 'UvpBlk';

numberOfSamplesUvp6Blk.id{end+1} = 8;
numberOfSamplesUvp6Blk.name{end+1} = 'total number of UVP6-BLK samples acquired';
numberOfSamplesUvp6Blk.fmt{end+1} = '%d';
numberOfSamplesUvp6Blk.tech{end+1} = get_cts5_tech_data_init_struct(275, 'Total number of UVP6-BLK samples acquired');
numberOfSamplesUvp6Blk.tech{end}.shortSensorName = 'UvpBlk';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
numberOfSamplesExtTrig = init_basic_struct;
numberOfSamplesExtTrig.pattern = 'EXT-TRIG=%u/%u/%u/%u/%u/%u points (%u/%u)';
numberOfSamplesExtTrig.count = 8;

numberOfSamplesExtTrig.id{end+1} = 1;
numberOfSamplesExtTrig.name{end+1} = 'number of EXT-TRIG samples during descent to parking depth';
numberOfSamplesExtTrig.fmt{end+1} = '%d';
numberOfSamplesExtTrig.tech{end+1} = get_cts5_tech_data_init_struct(216, 'Number of EXT-TRIG samples during descent to parking depth');
numberOfSamplesExtTrig.tech{end}.shortSensorName = 'ExtTrig';

numberOfSamplesExtTrig.id{end+1} = 2;
numberOfSamplesExtTrig.name{end+1} = 'number of EXT-TRIG samples during drift at parking depth';
numberOfSamplesExtTrig.fmt{end+1} = '%d';
numberOfSamplesExtTrig.tech{end+1} = get_cts5_tech_data_init_struct(217, 'Number of EXT-TRIG samples during drift at parking depth');
numberOfSamplesExtTrig.tech{end}.shortSensorName = 'ExtTrig';

numberOfSamplesExtTrig.id{end+1} = 3;
numberOfSamplesExtTrig.name{end+1} = 'number of EXT-TRIG samples during descent to profile depth';
numberOfSamplesExtTrig.fmt{end+1} = '%d';
numberOfSamplesExtTrig.tech{end+1} = get_cts5_tech_data_init_struct(218, 'Number of EXT-TRIG samples during descent to profile depth');
numberOfSamplesExtTrig.tech{end}.shortSensorName = 'ExtTrig';

numberOfSamplesExtTrig.id{end+1} = 4;
numberOfSamplesExtTrig.name{end+1} = 'number of EXT-TRIG samples during drift at profile depth';
numberOfSamplesExtTrig.fmt{end+1} = '%d';
numberOfSamplesExtTrig.tech{end+1} = get_cts5_tech_data_init_struct(219, 'Number of EXT-TRIG samples during drift at profile depth');
numberOfSamplesExtTrig.tech{end}.shortSensorName = 'ExtTrig';

numberOfSamplesExtTrig.id{end+1} = 5;
numberOfSamplesExtTrig.name{end+1} = 'number of EXT-TRIG samples during ascent to surface';
numberOfSamplesExtTrig.fmt{end+1} = '%d';
numberOfSamplesExtTrig.tech{end+1} = get_cts5_tech_data_init_struct(220, 'Number of EXT-TRIG samples during ascent to surface');
numberOfSamplesExtTrig.tech{end}.shortSensorName = 'ExtTrig';

numberOfSamplesExtTrig.id{end+1} = 6;
numberOfSamplesExtTrig.name{end+1} = 'number of EXT-TRIG surface samples';
numberOfSamplesExtTrig.fmt{end+1} = '%d';
numberOfSamplesExtTrig.tech{end+1} = get_cts5_tech_data_init_struct(221, 'Number of EXT-TRIG surface samples');
numberOfSamplesExtTrig.tech{end}.shortSensorName = 'ExtTrig';

numberOfSamplesExtTrig.id{end+1} = 7;
numberOfSamplesExtTrig.name{end+1} = 'number of EXT-TRIG samples removed by the decimation process';
numberOfSamplesExtTrig.fmt{end+1} = '%d';
numberOfSamplesExtTrig.tech{end+1} = get_cts5_tech_data_init_struct(274, 'Number of EXT-TRIG samples removed by the decimation process');
numberOfSamplesExtTrig.tech{end}.shortSensorName = 'ExtTrig';

numberOfSamplesExtTrig.id{end+1} = 8;
numberOfSamplesExtTrig.name{end+1} = 'total number of EXT-TRIG samples acquired';
numberOfSamplesExtTrig.fmt{end+1} = '%d';
numberOfSamplesExtTrig.tech{end+1} = get_cts5_tech_data_init_struct(275, 'Total number of EXT-TRIG samples acquired');
numberOfSamplesExtTrig.tech{end}.shortSensorName = 'ExtTrig';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
numberOfSamplesRAMSES = init_basic_struct;
numberOfSamplesRAMSES.pattern = 'RAMSES=%u/%u/%u/%u/%u/%u points (%u/%u)';
numberOfSamplesRAMSES.count = 8;

numberOfSamplesRAMSES.id{end+1} = 1;
numberOfSamplesRAMSES.name{end+1} = 'number of RAMSES samples during descent to parking depth';
numberOfSamplesRAMSES.fmt{end+1} = '%d';
numberOfSamplesRAMSES.tech{end+1} = get_cts5_tech_data_init_struct(216, 'Number of RAMSES samples during descent to parking depth');
numberOfSamplesRAMSES.tech{end}.shortSensorName = 'Ramses';

numberOfSamplesRAMSES.id{end+1} = 2;
numberOfSamplesRAMSES.name{end+1} = 'number of RAMSES samples during drift at parking depth';
numberOfSamplesRAMSES.fmt{end+1} = '%d';
numberOfSamplesRAMSES.tech{end+1} = get_cts5_tech_data_init_struct(217, 'Number of RAMSES samples during drift at parking depth');
numberOfSamplesRAMSES.tech{end}.shortSensorName = 'Ramses';

numberOfSamplesRAMSES.id{end+1} = 3;
numberOfSamplesRAMSES.name{end+1} = 'number of RAMSES samples during descent to profile depth';
numberOfSamplesRAMSES.fmt{end+1} = '%d';
numberOfSamplesRAMSES.tech{end+1} = get_cts5_tech_data_init_struct(218, 'Number of RAMSES samples during descent to profile depth');
numberOfSamplesRAMSES.tech{end}.shortSensorName = 'Ramses';

numberOfSamplesRAMSES.id{end+1} = 4;
numberOfSamplesRAMSES.name{end+1} = 'number of RAMSES samples during drift at profile depth';
numberOfSamplesRAMSES.fmt{end+1} = '%d';
numberOfSamplesRAMSES.tech{end+1} = get_cts5_tech_data_init_struct(219, 'Number of RAMSES samples during drift at profile depth');
numberOfSamplesRAMSES.tech{end}.shortSensorName = 'Ramses';

numberOfSamplesRAMSES.id{end+1} = 5;
numberOfSamplesRAMSES.name{end+1} = 'number of RAMSES samples during ascent to surface';
numberOfSamplesRAMSES.fmt{end+1} = '%d';
numberOfSamplesRAMSES.tech{end+1} = get_cts5_tech_data_init_struct(220, 'Number of RAMSES samples during ascent to surface');
numberOfSamplesRAMSES.tech{end}.shortSensorName = 'Ramses';

numberOfSamplesRAMSES.id{end+1} = 6;
numberOfSamplesRAMSES.name{end+1} = 'number of RAMSES surface samples';
numberOfSamplesRAMSES.fmt{end+1} = '%d';
numberOfSamplesRAMSES.tech{end+1} = get_cts5_tech_data_init_struct(221, 'Number of RAMSES surface samples');
numberOfSamplesRAMSES.tech{end}.shortSensorName = 'Ramses';

numberOfSamplesRAMSES.id{end+1} = 7;
numberOfSamplesRAMSES.name{end+1} = 'number of RAMSES samples removed by the decimation process';
numberOfSamplesRAMSES.fmt{end+1} = '%d';
numberOfSamplesRAMSES.tech{end+1} = get_cts5_tech_data_init_struct(274, 'Number of RAMSES samples removed by the decimation process');
numberOfSamplesRAMSES.tech{end}.shortSensorName = 'Ramses';

numberOfSamplesRAMSES.id{end+1} = 8;
numberOfSamplesRAMSES.name{end+1} = 'total number of RAMSES samples acquired';
numberOfSamplesRAMSES.fmt{end+1} = '%d';
numberOfSamplesRAMSES.tech{end+1} = get_cts5_tech_data_init_struct(275, 'Total number of RAMSES samples acquired');
numberOfSamplesRAMSES.tech{end}.shortSensorName = 'Ramses';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
numberOfSamplesRAMSES2 = init_basic_struct;
numberOfSamplesRAMSES2.pattern = 'RAMSES2=%u/%u/%u/%u/%u/%u points (%u/%u)';
numberOfSamplesRAMSES2.count = 8;

numberOfSamplesRAMSES2.id{end+1} = 1;
numberOfSamplesRAMSES2.name{end+1} = 'number of RAMSES2 samples during descent to parking depth';
numberOfSamplesRAMSES2.fmt{end+1} = '%d';
numberOfSamplesRAMSES2.tech{end+1} = get_cts5_tech_data_init_struct(216, 'Number of RAMSES2 samples during descent to parking depth');
numberOfSamplesRAMSES2.tech{end}.shortSensorName = 'Ramses2';

numberOfSamplesRAMSES2.id{end+1} = 2;
numberOfSamplesRAMSES2.name{end+1} = 'number of RAMSES2 samples during drift at parking depth';
numberOfSamplesRAMSES2.fmt{end+1} = '%d';
numberOfSamplesRAMSES2.tech{end+1} = get_cts5_tech_data_init_struct(217, 'Number of RAMSES2 samples during drift at parking depth');
numberOfSamplesRAMSES2.tech{end}.shortSensorName = 'Ramses2';

numberOfSamplesRAMSES2.id{end+1} = 3;
numberOfSamplesRAMSES2.name{end+1} = 'number of RAMSES2 samples during descent to profile depth';
numberOfSamplesRAMSES2.fmt{end+1} = '%d';
numberOfSamplesRAMSES2.tech{end+1} = get_cts5_tech_data_init_struct(218, 'Number of RAMSES2 samples during descent to profile depth');
numberOfSamplesRAMSES2.tech{end}.shortSensorName = 'Ramses2';

numberOfSamplesRAMSES2.id{end+1} = 4;
numberOfSamplesRAMSES2.name{end+1} = 'number of RAMSES2 samples during drift at profile depth';
numberOfSamplesRAMSES2.fmt{end+1} = '%d';
numberOfSamplesRAMSES2.tech{end+1} = get_cts5_tech_data_init_struct(219, 'Number of RAMSES2 samples during drift at profile depth');
numberOfSamplesRAMSES2.tech{end}.shortSensorName = 'Ramses2';

numberOfSamplesRAMSES2.id{end+1} = 5;
numberOfSamplesRAMSES2.name{end+1} = 'number of RAMSES2 samples during ascent to surface';
numberOfSamplesRAMSES2.fmt{end+1} = '%d';
numberOfSamplesRAMSES2.tech{end+1} = get_cts5_tech_data_init_struct(220, 'Number of RAMSES2 samples during ascent to surface');
numberOfSamplesRAMSES2.tech{end}.shortSensorName = 'Ramses2';

numberOfSamplesRAMSES2.id{end+1} = 6;
numberOfSamplesRAMSES2.name{end+1} = 'number of RAMSES2 surface samples';
numberOfSamplesRAMSES2.fmt{end+1} = '%d';
numberOfSamplesRAMSES2.tech{end+1} = get_cts5_tech_data_init_struct(221, 'Number of RAMSES2 surface samples');
numberOfSamplesRAMSES2.tech{end}.shortSensorName = 'Ramses2';

numberOfSamplesRAMSES2.id{end+1} = 7;
numberOfSamplesRAMSES2.name{end+1} = 'number of RAMSES2 samples removed by the decimation process';
numberOfSamplesRAMSES2.fmt{end+1} = '%d';
numberOfSamplesRAMSES2.tech{end+1} = get_cts5_tech_data_init_struct(274, 'Number of RAMSES2 samples removed by the decimation process');
numberOfSamplesRAMSES2.tech{end}.shortSensorName = 'Ramses2';

numberOfSamplesRAMSES2.id{end+1} = 8;
numberOfSamplesRAMSES2.name{end+1} = 'total number of RAMSES2 samples acquired';
numberOfSamplesRAMSES2.fmt{end+1} = '%d';
numberOfSamplesRAMSES2.tech{end+1} = get_cts5_tech_data_init_struct(275, 'Total number of RAMSES2 samples acquired');
numberOfSamplesRAMSES2.tech{end}.shortSensorName = 'Ramses2';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
numberOfSamplesOpusLgt = init_basic_struct;
numberOfSamplesOpusLgt.pattern = 'OPUS-LGT=%u/%u/%u/%u/%u/%u points (%u/%u)';
numberOfSamplesOpusLgt.count = 8;

numberOfSamplesOpusLgt.id{end+1} = 1;
numberOfSamplesOpusLgt.name{end+1} = 'number of OPUS-LGT samples during descent to parking depth';
numberOfSamplesOpusLgt.fmt{end+1} = '%d';
numberOfSamplesOpusLgt.tech{end+1} = get_cts5_tech_data_init_struct(216, 'Number of OPUS-LGT samples during descent to parking depth');
numberOfSamplesOpusLgt.tech{end}.shortSensorName = 'OpusLgt';

numberOfSamplesOpusLgt.id{end+1} = 2;
numberOfSamplesOpusLgt.name{end+1} = 'number of OPUS-LGT samples during drift at parking depth';
numberOfSamplesOpusLgt.fmt{end+1} = '%d';
numberOfSamplesOpusLgt.tech{end+1} = get_cts5_tech_data_init_struct(217, 'Number of OPUS-LGT samples during drift at parking depth');
numberOfSamplesOpusLgt.tech{end}.shortSensorName = 'OpusLgt';

numberOfSamplesOpusLgt.id{end+1} = 3;
numberOfSamplesOpusLgt.name{end+1} = 'number of OPUS-LGT samples during descent to profile depth';
numberOfSamplesOpusLgt.fmt{end+1} = '%d';
numberOfSamplesOpusLgt.tech{end+1} = get_cts5_tech_data_init_struct(218, 'Number of OPUS-LGT samples during descent to profile depth');
numberOfSamplesOpusLgt.tech{end}.shortSensorName = 'OpusLgt';

numberOfSamplesOpusLgt.id{end+1} = 4;
numberOfSamplesOpusLgt.name{end+1} = 'number of OPUS-LGT samples during drift at profile depth';
numberOfSamplesOpusLgt.fmt{end+1} = '%d';
numberOfSamplesOpusLgt.tech{end+1} = get_cts5_tech_data_init_struct(219, 'Number of OPUS-LGT samples during drift at profile depth');
numberOfSamplesOpusLgt.tech{end}.shortSensorName = 'OpusLgt';

numberOfSamplesOpusLgt.id{end+1} = 5;
numberOfSamplesOpusLgt.name{end+1} = 'number of OPUS-LGT samples during ascent to surface';
numberOfSamplesOpusLgt.fmt{end+1} = '%d';
numberOfSamplesOpusLgt.tech{end+1} = get_cts5_tech_data_init_struct(220, 'Number of OPUS-LGT samples during ascent to surface');
numberOfSamplesOpusLgt.tech{end}.shortSensorName = 'OpusLgt';

numberOfSamplesOpusLgt.id{end+1} = 6;
numberOfSamplesOpusLgt.name{end+1} = 'number of OPUS-LGT surface samples';
numberOfSamplesOpusLgt.fmt{end+1} = '%d';
numberOfSamplesOpusLgt.tech{end+1} = get_cts5_tech_data_init_struct(221, 'Number of OPUS-LGT surface samples');
numberOfSamplesOpusLgt.tech{end}.shortSensorName = 'OpusLgt';

numberOfSamplesOpusLgt.id{end+1} = 7;
numberOfSamplesOpusLgt.name{end+1} = 'number of OPUS-LGT samples removed by the decimation process';
numberOfSamplesOpusLgt.fmt{end+1} = '%d';
numberOfSamplesOpusLgt.tech{end+1} = get_cts5_tech_data_init_struct(274, 'Number of OPUS-LGT samples removed by the decimation process');
numberOfSamplesOpusLgt.tech{end}.shortSensorName = 'OpusLgt';

numberOfSamplesOpusLgt.id{end+1} = 8;
numberOfSamplesOpusLgt.name{end+1} = 'total number of OPUS-LGT samples acquired';
numberOfSamplesOpusLgt.fmt{end+1} = '%d';
numberOfSamplesOpusLgt.tech{end+1} = get_cts5_tech_data_init_struct(275, 'Total number of OPUS-LGT samples acquired');
numberOfSamplesOpusLgt.tech{end}.shortSensorName = 'OpusLgt';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
numberOfSamplesOpusBlk = init_basic_struct;
numberOfSamplesOpusBlk.pattern = 'OPUS-BLK=%u/%u/%u/%u/%u/%u points (%u/%u)';
numberOfSamplesOpusBlk.count = 8;

numberOfSamplesOpusBlk.id{end+1} = 1;
numberOfSamplesOpusBlk.name{end+1} = 'number of OPUS-BLK samples during descent to parking depth';
numberOfSamplesOpusBlk.fmt{end+1} = '%d';
numberOfSamplesOpusBlk.tech{end+1} = get_cts5_tech_data_init_struct(216, 'Number of OPUS-BLK samples during descent to parking depth');
numberOfSamplesOpusBlk.tech{end}.shortSensorName = 'OpusBlk';

numberOfSamplesOpusBlk.id{end+1} = 2;
numberOfSamplesOpusBlk.name{end+1} = 'number of OPUS-BLK samples during drift at parking depth';
numberOfSamplesOpusBlk.fmt{end+1} = '%d';
numberOfSamplesOpusBlk.tech{end+1} = get_cts5_tech_data_init_struct(217, 'Number of OPUS-BLK samples during drift at parking depth');
numberOfSamplesOpusBlk.tech{end}.shortSensorName = 'OpusBlk';

numberOfSamplesOpusBlk.id{end+1} = 3;
numberOfSamplesOpusBlk.name{end+1} = 'number of OPUS-BLK samples during descent to profile depth';
numberOfSamplesOpusBlk.fmt{end+1} = '%d';
numberOfSamplesOpusBlk.tech{end+1} = get_cts5_tech_data_init_struct(218, 'Number of OPUS-BLK samples during descent to profile depth');
numberOfSamplesOpusBlk.tech{end}.shortSensorName = 'OpusBlk';

numberOfSamplesOpusBlk.id{end+1} = 4;
numberOfSamplesOpusBlk.name{end+1} = 'number of OPUS-BLK samples during drift at profile depth';
numberOfSamplesOpusBlk.fmt{end+1} = '%d';
numberOfSamplesOpusBlk.tech{end+1} = get_cts5_tech_data_init_struct(219, 'Number of OPUS-BLK samples during drift at profile depth');
numberOfSamplesOpusBlk.tech{end}.shortSensorName = 'OpusBlk';

numberOfSamplesOpusBlk.id{end+1} = 5;
numberOfSamplesOpusBlk.name{end+1} = 'number of OPUS-BLK samples during ascent to surface';
numberOfSamplesOpusBlk.fmt{end+1} = '%d';
numberOfSamplesOpusBlk.tech{end+1} = get_cts5_tech_data_init_struct(220, 'Number of OPUS-BLK samples during ascent to surface');
numberOfSamplesOpusBlk.tech{end}.shortSensorName = 'OpusBlk';

numberOfSamplesOpusBlk.id{end+1} = 6;
numberOfSamplesOpusBlk.name{end+1} = 'number of OPUS-BLK surface samples';
numberOfSamplesOpusBlk.fmt{end+1} = '%d';
numberOfSamplesOpusBlk.tech{end+1} = get_cts5_tech_data_init_struct(221, 'Number of OPUS-BLK surface samples');
numberOfSamplesOpusBlk.tech{end}.shortSensorName = 'OpusBlk';

numberOfSamplesOpusBlk.id{end+1} = 7;
numberOfSamplesOpusBlk.name{end+1} = 'number of OPUS-BLK samples removed by the decimation process';
numberOfSamplesOpusBlk.fmt{end+1} = '%d';
numberOfSamplesOpusBlk.tech{end+1} = get_cts5_tech_data_init_struct(274, 'Number of OPUS-BLK samples removed by the decimation process');
numberOfSamplesOpusBlk.tech{end}.shortSensorName = 'OpusBlk';

numberOfSamplesOpusBlk.id{end+1} = 8;
numberOfSamplesOpusBlk.name{end+1} = 'total number of OPUS-BLK samples acquired';
numberOfSamplesOpusBlk.fmt{end+1} = '%d';
numberOfSamplesOpusBlk.tech{end+1} = get_cts5_tech_data_init_struct(275, 'Total number of OPUS-BLK samples acquired');
numberOfSamplesOpusBlk.tech{end}.shortSensorName = 'OpusBlk';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
numberOfSamplesMPE = init_basic_struct;
numberOfSamplesMPE.pattern = 'MPE=%u/%u/%u/%u/%u/%u points (%u/%u)';
numberOfSamplesMPE.count = 8;

numberOfSamplesMPE.id{end+1} = 1;
numberOfSamplesMPE.name{end+1} = 'number of MPE samples during descent to parking depth';
numberOfSamplesMPE.fmt{end+1} = '%d';
numberOfSamplesMPE.tech{end+1} = get_cts5_tech_data_init_struct(216, 'Number of MPE samples during descent to parking depth');
numberOfSamplesMPE.tech{end}.shortSensorName = 'Mpe';

numberOfSamplesMPE.id{end+1} = 2;
numberOfSamplesMPE.name{end+1} = 'number of MPE samples during drift at parking depth';
numberOfSamplesMPE.fmt{end+1} = '%d';
numberOfSamplesMPE.tech{end+1} = get_cts5_tech_data_init_struct(217, 'Number of MPE samples during drift at parking depth');
numberOfSamplesMPE.tech{end}.shortSensorName = 'Mpe';

numberOfSamplesMPE.id{end+1} = 3;
numberOfSamplesMPE.name{end+1} = 'number of MPE samples during descent to profile depth';
numberOfSamplesMPE.fmt{end+1} = '%d';
numberOfSamplesMPE.tech{end+1} = get_cts5_tech_data_init_struct(218, 'Number of MPE samples during descent to profile depth');
numberOfSamplesMPE.tech{end}.shortSensorName = 'Mpe';

numberOfSamplesMPE.id{end+1} = 4;
numberOfSamplesMPE.name{end+1} = 'number of MPE samples during drift at profile depth';
numberOfSamplesMPE.fmt{end+1} = '%d';
numberOfSamplesMPE.tech{end+1} = get_cts5_tech_data_init_struct(219, 'Number of MPE samples during drift at profile depth');
numberOfSamplesMPE.tech{end}.shortSensorName = 'Mpe';

numberOfSamplesMPE.id{end+1} = 5;
numberOfSamplesMPE.name{end+1} = 'number of MPE samples during ascent to surface';
numberOfSamplesMPE.fmt{end+1} = '%d';
numberOfSamplesMPE.tech{end+1} = get_cts5_tech_data_init_struct(220, 'Number of MPE samples during ascent to surface');
numberOfSamplesMPE.tech{end}.shortSensorName = 'Mpe';

numberOfSamplesMPE.id{end+1} = 6;
numberOfSamplesMPE.name{end+1} = 'number of MPE surface samples';
numberOfSamplesMPE.fmt{end+1} = '%d';
numberOfSamplesMPE.tech{end+1} = get_cts5_tech_data_init_struct(221, 'Number of MPE surface samples');
numberOfSamplesMPE.tech{end}.shortSensorName = 'Mpe';

numberOfSamplesMPE.id{end+1} = 7;
numberOfSamplesMPE.name{end+1} = 'number of MPE samples removed by the decimation process';
numberOfSamplesMPE.fmt{end+1} = '%d';
numberOfSamplesMPE.tech{end+1} = get_cts5_tech_data_init_struct(274, 'Number of MPE samples removed by the decimation process');
numberOfSamplesMPE.tech{end}.shortSensorName = 'Mpe';

numberOfSamplesMPE.id{end+1} = 8;
numberOfSamplesMPE.name{end+1} = 'total number of MPE samples acquired';
numberOfSamplesMPE.fmt{end+1} = '%d';
numberOfSamplesMPE.tech{end+1} = get_cts5_tech_data_init_struct(275, 'Total number of MPE samples acquired');
numberOfSamplesMPE.tech{end}.shortSensorName = 'Mpe';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
numberOfSamplesHydrocM = init_basic_struct;
numberOfSamplesHydrocM.pattern = 'HYDROC-M=%u/%u/%u/%u/%u/%u points (%u/%u)';
numberOfSamplesHydrocM.count = 8;

numberOfSamplesHydrocM.id{end+1} = 1;
numberOfSamplesHydrocM.name{end+1} = 'number of HYDROC-M samples during descent to parking depth';
numberOfSamplesHydrocM.fmt{end+1} = '%d';
numberOfSamplesHydrocM.tech{end+1} = get_cts5_tech_data_init_struct(216, 'Number of HYDROC-M samples during descent to parking depth');
numberOfSamplesHydrocM.tech{end}.shortSensorName = 'HydrocM';

numberOfSamplesHydrocM.id{end+1} = 2;
numberOfSamplesHydrocM.name{end+1} = 'number of HYDROC-M samples during drift at parking depth';
numberOfSamplesHydrocM.fmt{end+1} = '%d';
numberOfSamplesHydrocM.tech{end+1} = get_cts5_tech_data_init_struct(217, 'Number of HYDROC-M samples during drift at parking depth');
numberOfSamplesHydrocM.tech{end}.shortSensorName = 'HydrocM';

numberOfSamplesHydrocM.id{end+1} = 3;
numberOfSamplesHydrocM.name{end+1} = 'number of HYDROC-M samples during descent to profile depth';
numberOfSamplesHydrocM.fmt{end+1} = '%d';
numberOfSamplesHydrocM.tech{end+1} = get_cts5_tech_data_init_struct(218, 'Number of HYDROC-M samples during descent to profile depth');
numberOfSamplesHydrocM.tech{end}.shortSensorName = 'HydrocM';

numberOfSamplesHydrocM.id{end+1} = 4;
numberOfSamplesHydrocM.name{end+1} = 'number of HYDROC-M samples during drift at profile depth';
numberOfSamplesHydrocM.fmt{end+1} = '%d';
numberOfSamplesHydrocM.tech{end+1} = get_cts5_tech_data_init_struct(219, 'Number of HYDROC-M samples during drift at profile depth');
numberOfSamplesHydrocM.tech{end}.shortSensorName = 'HydrocM';

numberOfSamplesHydrocM.id{end+1} = 5;
numberOfSamplesHydrocM.name{end+1} = 'number of HYDROC-M samples during ascent to surface';
numberOfSamplesHydrocM.fmt{end+1} = '%d';
numberOfSamplesHydrocM.tech{end+1} = get_cts5_tech_data_init_struct(220, 'Number of HYDROC-M samples during ascent to surface');
numberOfSamplesHydrocM.tech{end}.shortSensorName = 'HydrocM';

numberOfSamplesHydrocM.id{end+1} = 6;
numberOfSamplesHydrocM.name{end+1} = 'number of HYDROC-M surface samples';
numberOfSamplesHydrocM.fmt{end+1} = '%d';
numberOfSamplesHydrocM.tech{end+1} = get_cts5_tech_data_init_struct(221, 'Number of HYDROC-M surface samples');
numberOfSamplesHydrocM.tech{end}.shortSensorName = 'HydrocM';

numberOfSamplesHydrocM.id{end+1} = 7;
numberOfSamplesHydrocM.name{end+1} = 'number of HYDROC-M samples removed by the decimation process';
numberOfSamplesHydrocM.fmt{end+1} = '%d';
numberOfSamplesHydrocM.tech{end+1} = get_cts5_tech_data_init_struct(274, 'Number of HYDROC-M samples removed by the decimation process');
numberOfSamplesHydrocM.tech{end}.shortSensorName = 'HydrocM';

numberOfSamplesHydrocM.id{end+1} = 8;
numberOfSamplesHydrocM.name{end+1} = 'total number of HYDROC-M samples acquired';
numberOfSamplesHydrocM.fmt{end+1} = '%d';
numberOfSamplesHydrocM.tech{end+1} = get_cts5_tech_data_init_struct(275, 'Total number of HYDROC-M samples acquired');
numberOfSamplesHydrocM.tech{end}.shortSensorName = 'HydrocM';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
numberOfSamplesHydrocC = init_basic_struct;
numberOfSamplesHydrocC.pattern = 'HYDROC-C=%u/%u/%u/%u/%u/%u points (%u/%u)';
numberOfSamplesHydrocC.count = 8;

numberOfSamplesHydrocC.id{end+1} = 1;
numberOfSamplesHydrocC.name{end+1} = 'number of HYDROC-C samples during descent to parking depth';
numberOfSamplesHydrocC.fmt{end+1} = '%d';
numberOfSamplesHydrocC.tech{end+1} = get_cts5_tech_data_init_struct(216, 'Number of HYDROC-C samples during descent to parking depth');
numberOfSamplesHydrocC.tech{end}.shortSensorName = 'HydrocC';

numberOfSamplesHydrocC.id{end+1} = 2;
numberOfSamplesHydrocC.name{end+1} = 'number of HYDROC-C samples during drift at parking depth';
numberOfSamplesHydrocC.fmt{end+1} = '%d';
numberOfSamplesHydrocC.tech{end+1} = get_cts5_tech_data_init_struct(217, 'Number of HYDROC-C samples during drift at parking depth');
numberOfSamplesHydrocC.tech{end}.shortSensorName = 'HydrocC';

numberOfSamplesHydrocC.id{end+1} = 3;
numberOfSamplesHydrocC.name{end+1} = 'number of HYDROC-C samples during descent to profile depth';
numberOfSamplesHydrocC.fmt{end+1} = '%d';
numberOfSamplesHydrocC.tech{end+1} = get_cts5_tech_data_init_struct(218, 'Number of HYDROC-C samples during descent to profile depth');
numberOfSamplesHydrocC.tech{end}.shortSensorName = 'HydrocC';

numberOfSamplesHydrocC.id{end+1} = 4;
numberOfSamplesHydrocC.name{end+1} = 'number of HYDROC-C samples during drift at profile depth';
numberOfSamplesHydrocC.fmt{end+1} = '%d';
numberOfSamplesHydrocC.tech{end+1} = get_cts5_tech_data_init_struct(219, 'Number of HYDROC-C samples during drift at profile depth');
numberOfSamplesHydrocC.tech{end}.shortSensorName = 'HydrocC';

numberOfSamplesHydrocC.id{end+1} = 5;
numberOfSamplesHydrocC.name{end+1} = 'number of HYDROC-C samples during ascent to surface';
numberOfSamplesHydrocC.fmt{end+1} = '%d';
numberOfSamplesHydrocC.tech{end+1} = get_cts5_tech_data_init_struct(220, 'Number of HYDROC-C samples during ascent to surface');
numberOfSamplesHydrocC.tech{end}.shortSensorName = 'HydrocC';

numberOfSamplesHydrocC.id{end+1} = 6;
numberOfSamplesHydrocC.name{end+1} = 'number of HYDROC-C surface samples';
numberOfSamplesHydrocC.fmt{end+1} = '%d';
numberOfSamplesHydrocC.tech{end+1} = get_cts5_tech_data_init_struct(221, 'Number of HYDROC-C surface samples');
numberOfSamplesHydrocC.tech{end}.shortSensorName = 'HydrocC';

numberOfSamplesHydrocC.id{end+1} = 7;
numberOfSamplesHydrocC.name{end+1} = 'number of HYDROC-C samples removed by the decimation process';
numberOfSamplesHydrocC.fmt{end+1} = '%d';
numberOfSamplesHydrocC.tech{end+1} = get_cts5_tech_data_init_struct(274, 'Number of HYDROC-C samples removed by the decimation process');
numberOfSamplesHydrocC.tech{end}.shortSensorName = 'HydrocC';

numberOfSamplesHydrocC.id{end+1} = 8;
numberOfSamplesHydrocC.name{end+1} = 'total number of HYDROC-C samples acquired';
numberOfSamplesHydrocC.fmt{end+1} = '%d';
numberOfSamplesHydrocC.tech{end+1} = get_cts5_tech_data_init_struct(275, 'Total number of HYDROC-C samples acquired');
numberOfSamplesHydrocC.tech{end}.shortSensorName = 'HydrocC';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
numberOfSamplesIMU = init_basic_struct;
numberOfSamplesIMU.pattern = 'IMU=%u/%u/%u/%u/%u/%u points (%u/%u)';
numberOfSamplesIMU.count = 8;

numberOfSamplesIMU.id{end+1} = 1;
numberOfSamplesIMU.name{end+1} = 'number of IMU samples during descent to parking depth';
numberOfSamplesIMU.fmt{end+1} = '%d';
numberOfSamplesIMU.tech{end+1} = get_cts5_tech_data_init_struct(216, 'Number of IMU samples during descent to parking depth');
numberOfSamplesIMU.tech{end}.shortSensorName = 'Imu';

numberOfSamplesIMU.id{end+1} = 2;
numberOfSamplesIMU.name{end+1} = 'number of IMU samples during drift at parking depth';
numberOfSamplesIMU.fmt{end+1} = '%d';
numberOfSamplesIMU.tech{end+1} = get_cts5_tech_data_init_struct(217, 'Number of IMU samples during drift at parking depth');
numberOfSamplesIMU.tech{end}.shortSensorName = 'Imu';

numberOfSamplesIMU.id{end+1} = 3;
numberOfSamplesIMU.name{end+1} = 'number of IMU samples during descent to profile depth';
numberOfSamplesIMU.fmt{end+1} = '%d';
numberOfSamplesIMU.tech{end+1} = get_cts5_tech_data_init_struct(218, 'Number of IMU samples during descent to profile depth');
numberOfSamplesIMU.tech{end}.shortSensorName = 'Imu';

numberOfSamplesIMU.id{end+1} = 4;
numberOfSamplesIMU.name{end+1} = 'number of IMU samples during drift at profile depth';
numberOfSamplesIMU.fmt{end+1} = '%d';
numberOfSamplesIMU.tech{end+1} = get_cts5_tech_data_init_struct(219, 'Number of IMU samples during drift at profile depth');
numberOfSamplesIMU.tech{end}.shortSensorName = 'Imu';

numberOfSamplesIMU.id{end+1} = 5;
numberOfSamplesIMU.name{end+1} = 'number of IMU samples during ascent to surface';
numberOfSamplesIMU.fmt{end+1} = '%d';
numberOfSamplesIMU.tech{end+1} = get_cts5_tech_data_init_struct(220, 'Number of IMU samples during ascent to surface');
numberOfSamplesIMU.tech{end}.shortSensorName = 'Imu';

numberOfSamplesIMU.id{end+1} = 6;
numberOfSamplesIMU.name{end+1} = 'number of IMU surface samples';
numberOfSamplesIMU.fmt{end+1} = '%d';
numberOfSamplesIMU.tech{end+1} = get_cts5_tech_data_init_struct(221, 'Number of IMU surface samples');
numberOfSamplesIMU.tech{end}.shortSensorName = 'Imu';

numberOfSamplesIMU.id{end+1} = 7;
numberOfSamplesIMU.name{end+1} = 'number of IMU samples removed by the decimation process';
numberOfSamplesIMU.fmt{end+1} = '%d';
numberOfSamplesIMU.tech{end+1} = get_cts5_tech_data_init_struct(274, 'Number of IMU samples removed by the decimation process');
numberOfSamplesIMU.tech{end}.shortSensorName = 'Imu';

numberOfSamplesIMU.id{end+1} = 8;
numberOfSamplesIMU.name{end+1} = 'total number of IMU samples acquired';
numberOfSamplesIMU.fmt{end+1} = '%d';
numberOfSamplesIMU.tech{end+1} = get_cts5_tech_data_init_struct(275, 'Total number of IMU samples acquired');
numberOfSamplesIMU.tech{end}.shortSensorName = 'Imu';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
numberOfSamplesWAVE = init_basic_struct;
numberOfSamplesWAVE.pattern = 'WAVE=%u/%u/%u/%u/%u/%u points';
numberOfSamplesWAVE.count = 6;

numberOfSamplesWAVE.id{end+1} = 1;
numberOfSamplesWAVE.name{end+1} = 'number of WAVE samples during descent to parking depth';
numberOfSamplesWAVE.fmt{end+1} = '%d';
numberOfSamplesWAVE.tech{end+1} = get_cts5_tech_data_init_struct(216, 'Number of WAVE samples during descent to parking depth');
numberOfSamplesWAVE.tech{end}.shortSensorName = 'Wave';

numberOfSamplesWAVE.id{end+1} = 2;
numberOfSamplesWAVE.name{end+1} = 'number of WAVE samples during drift at parking depth';
numberOfSamplesWAVE.fmt{end+1} = '%d';
numberOfSamplesWAVE.tech{end+1} = get_cts5_tech_data_init_struct(217, 'Number of WAVE samples during drift at parking depth');
numberOfSamplesWAVE.tech{end}.shortSensorName = 'Wave';

numberOfSamplesWAVE.id{end+1} = 3;
numberOfSamplesWAVE.name{end+1} = 'number of WAVE samples during descent to profile depth';
numberOfSamplesWAVE.fmt{end+1} = '%d';
numberOfSamplesWAVE.tech{end+1} = get_cts5_tech_data_init_struct(218, 'Number of WAVE samples during descent to profile depth');
numberOfSamplesWAVE.tech{end}.shortSensorName = 'Wave';

numberOfSamplesWAVE.id{end+1} = 4;
numberOfSamplesWAVE.name{end+1} = 'number of WAVE samples during drift at profile depth';
numberOfSamplesWAVE.fmt{end+1} = '%d';
numberOfSamplesWAVE.tech{end+1} = get_cts5_tech_data_init_struct(219, 'Number of WAVE samples during drift at profile depth');
numberOfSamplesWAVE.tech{end}.shortSensorName = 'Wave';

numberOfSamplesWAVE.id{end+1} = 5;
numberOfSamplesWAVE.name{end+1} = 'number of WAVE samples during ascent to surface';
numberOfSamplesWAVE.fmt{end+1} = '%d';
numberOfSamplesWAVE.tech{end+1} = get_cts5_tech_data_init_struct(220, 'Number of WAVE samples during ascent to surface');
numberOfSamplesWAVE.tech{end}.shortSensorName = 'Wave';

numberOfSamplesWAVE.id{end+1} = 6;
numberOfSamplesWAVE.name{end+1} = 'number of WAVE surface samples';
numberOfSamplesWAVE.fmt{end+1} = '%d';
numberOfSamplesWAVE.tech{end+1} = get_cts5_tech_data_init_struct(221, 'Number of WAVE surface samples');
numberOfSamplesWAVE.tech{end}.shortSensorName = 'Wave';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
numberOfSamplesPAL = init_basic_struct;
numberOfSamplesPAL.pattern = 'PAL=%u/%u/%u/%u/%u/%u points (%u/%u)';
numberOfSamplesPAL.count = 8;

numberOfSamplesPAL.id{end+1} = 1;
numberOfSamplesPAL.name{end+1} = 'number of PAL samples during descent to parking depth';
numberOfSamplesPAL.fmt{end+1} = '%d';
numberOfSamplesPAL.tech{end+1} = get_cts5_tech_data_init_struct(216, 'Number of PAL samples during descent to parking depth');
numberOfSamplesPAL.tech{end}.shortSensorName = 'Pal';

numberOfSamplesPAL.id{end+1} = 2;
numberOfSamplesPAL.name{end+1} = 'number of PAL samples during drift at parking depth';
numberOfSamplesPAL.fmt{end+1} = '%d';
numberOfSamplesPAL.tech{end+1} = get_cts5_tech_data_init_struct(217, 'Number of PAL samples during drift at parking depth');
numberOfSamplesPAL.tech{end}.shortSensorName = 'Pal';

numberOfSamplesPAL.id{end+1} = 3;
numberOfSamplesPAL.name{end+1} = 'number of PAL samples during descent to profile depth';
numberOfSamplesPAL.fmt{end+1} = '%d';
numberOfSamplesPAL.tech{end+1} = get_cts5_tech_data_init_struct(218, 'Number of PAL samples during descent to profile depth');
numberOfSamplesPAL.tech{end}.shortSensorName = 'Pal';

numberOfSamplesPAL.id{end+1} = 4;
numberOfSamplesPAL.name{end+1} = 'number of PAL samples during drift at profile depth';
numberOfSamplesPAL.fmt{end+1} = '%d';
numberOfSamplesPAL.tech{end+1} = get_cts5_tech_data_init_struct(219, 'Number of PAL samples during drift at profile depth');
numberOfSamplesPAL.tech{end}.shortSensorName = 'Pal';

numberOfSamplesPAL.id{end+1} = 5;
numberOfSamplesPAL.name{end+1} = 'number of PAL samples during ascent to surface';
numberOfSamplesPAL.fmt{end+1} = '%d';
numberOfSamplesPAL.tech{end+1} = get_cts5_tech_data_init_struct(220, 'Number of PAL samples during ascent to surface');
numberOfSamplesPAL.tech{end}.shortSensorName = 'Pal';

numberOfSamplesPAL.id{end+1} = 6;
numberOfSamplesPAL.name{end+1} = 'number of PAL surface samples';
numberOfSamplesPAL.fmt{end+1} = '%d';
numberOfSamplesPAL.tech{end+1} = get_cts5_tech_data_init_struct(221, 'Number of PAL surface samples');
numberOfSamplesPAL.tech{end}.shortSensorName = 'Pal';

numberOfSamplesPAL.id{end+1} = 7;
numberOfSamplesPAL.name{end+1} = 'number of PAL samples removed by the decimation process';
numberOfSamplesPAL.fmt{end+1} = '%d';
numberOfSamplesPAL.tech{end+1} = get_cts5_tech_data_init_struct(274, 'Number of PAL samples removed by the decimation process');
numberOfSamplesPAL.tech{end}.shortSensorName = 'Pal';

numberOfSamplesPAL.id{end+1} = 8;
numberOfSamplesPAL.name{end+1} = 'total number of PAL samples acquired';
numberOfSamplesPAL.fmt{end+1} = '%d';
numberOfSamplesPAL.tech{end+1} = get_cts5_tech_data_init_struct(275, 'Total number of PAL samples acquired');
numberOfSamplesPAL.tech{end}.shortSensorName = 'Pal';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
numberOfSamplesTRIDENTE = init_basic_struct;
numberOfSamplesTRIDENTE.pattern = 'TRIDENTE=%u/%u/%u/%u/%u/%u points (%u/%u)';
numberOfSamplesTRIDENTE.count = 8;

numberOfSamplesTRIDENTE.id{end+1} = 1;
numberOfSamplesTRIDENTE.name{end+1} = 'number of TRIDENTE samples during descent to parking depth';
numberOfSamplesTRIDENTE.fmt{end+1} = '%d';
numberOfSamplesTRIDENTE.tech{end+1} = get_cts5_tech_data_init_struct(216, 'Number of TRIDENTE samples during descent to parking depth');
numberOfSamplesTRIDENTE.tech{end}.shortSensorName = 'Tridente';

numberOfSamplesTRIDENTE.id{end+1} = 2;
numberOfSamplesTRIDENTE.name{end+1} = 'number of TRIDENTE samples during drift at parking depth';
numberOfSamplesTRIDENTE.fmt{end+1} = '%d';
numberOfSamplesTRIDENTE.tech{end+1} = get_cts5_tech_data_init_struct(217, 'Number of TRIDENTE samples during drift at parking depth');
numberOfSamplesTRIDENTE.tech{end}.shortSensorName = 'Tridente';

numberOfSamplesTRIDENTE.id{end+1} = 3;
numberOfSamplesTRIDENTE.name{end+1} = 'number of TRIDENTE samples during descent to profile depth';
numberOfSamplesTRIDENTE.fmt{end+1} = '%d';
numberOfSamplesTRIDENTE.tech{end+1} = get_cts5_tech_data_init_struct(218, 'Number of TRIDENTE samples during descent to profile depth');
numberOfSamplesTRIDENTE.tech{end}.shortSensorName = 'Tridente';

numberOfSamplesTRIDENTE.id{end+1} = 4;
numberOfSamplesTRIDENTE.name{end+1} = 'number of TRIDENTE samples during drift at profile depth';
numberOfSamplesTRIDENTE.fmt{end+1} = '%d';
numberOfSamplesTRIDENTE.tech{end+1} = get_cts5_tech_data_init_struct(219, 'Number of TRIDENTE samples during drift at profile depth');
numberOfSamplesTRIDENTE.tech{end}.shortSensorName = 'Tridente';

numberOfSamplesTRIDENTE.id{end+1} = 5;
numberOfSamplesTRIDENTE.name{end+1} = 'number of TRIDENTE samples during ascent to surface';
numberOfSamplesTRIDENTE.fmt{end+1} = '%d';
numberOfSamplesTRIDENTE.tech{end+1} = get_cts5_tech_data_init_struct(220, 'Number of TRIDENTE samples during ascent to surface');
numberOfSamplesTRIDENTE.tech{end}.shortSensorName = 'Tridente';

numberOfSamplesTRIDENTE.id{end+1} = 6;
numberOfSamplesTRIDENTE.name{end+1} = 'number of TRIDENTE surface samples';
numberOfSamplesTRIDENTE.fmt{end+1} = '%d';
numberOfSamplesTRIDENTE.tech{end+1} = get_cts5_tech_data_init_struct(221, 'Number of TRIDENTE surface samples');
numberOfSamplesTRIDENTE.tech{end}.shortSensorName = 'Tridente';

numberOfSamplesTRIDENTE.id{end+1} = 7;
numberOfSamplesTRIDENTE.name{end+1} = 'number of TRIDENTE samples removed by the decimation process';
numberOfSamplesTRIDENTE.fmt{end+1} = '%d';
numberOfSamplesTRIDENTE.tech{end+1} = get_cts5_tech_data_init_struct(274, 'Number of TRIDENTE samples removed by the decimation process');
numberOfSamplesTRIDENTE.tech{end}.shortSensorName = 'Tridente';

numberOfSamplesTRIDENTE.id{end+1} = 8;
numberOfSamplesTRIDENTE.name{end+1} = 'total number of TRIDENTE samples acquired';
numberOfSamplesTRIDENTE.fmt{end+1} = '%d';
numberOfSamplesTRIDENTE.tech{end+1} = get_cts5_tech_data_init_struct(275, 'Total number of TRIDENTE samples acquired');
numberOfSamplesTRIDENTE.tech{end}.shortSensorName = 'Tridente';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
transmissionQualitySurvey1 = init_basic_struct;
transmissionQualitySurvey1.pattern = 'SQ=%u sec QC=%f/%f/%f';
transmissionQualitySurvey1.count = 4;

transmissionQualitySurvey1.id{end+1} = 1;
transmissionQualitySurvey1.name{end+1} = 'signal quality (sec)';
transmissionQualitySurvey1.fmt{end+1} = '%d';
transmissionQualitySurvey1.tech{end+1} = get_cts5_tech_data_init_struct(276, 'Signal quality (sec)');

transmissionQualitySurvey1.id{end+1} = 2;
transmissionQualitySurvey1.name{end+1} = 'flow rate estimated quality #1 (kbyte/minute)';
transmissionQualitySurvey1.fmt{end+1} = '%g';
transmissionQualitySurvey1.tech{end+1} = get_cts5_tech_data_init_struct(277, 'Flow rate estimated quality #1 (kbyte/minute)');

transmissionQualitySurvey1.id{end+1} = 3;
transmissionQualitySurvey1.name{end+1} = 'flow rate estimated quality #2 (kbyte/minute)';
transmissionQualitySurvey1.fmt{end+1} = '%g';
transmissionQualitySurvey1.tech{end+1} = get_cts5_tech_data_init_struct(278, 'Flow rate estimated quality #2 (kbyte/minute)');

transmissionQualitySurvey1.id{end+1} = 4;
transmissionQualitySurvey1.name{end+1} = 'flow rate estimated quality #3 (kbyte/minute)';
transmissionQualitySurvey1.fmt{end+1} = '%g';
transmissionQualitySurvey1.tech{end+1} = get_cts5_tech_data_init_struct(279, 'Flow rate estimated quality #3 (kbyte/minute)');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
transmissionQualitySurvey2 = init_basic_struct;
transmissionQualitySurvey2.pattern = 'SQ=%u sec';
transmissionQualitySurvey2.count = 1;

transmissionQualitySurvey2.id{end+1} = 1;
transmissionQualitySurvey2.name{end+1} = 'signal quality (sec)';
transmissionQualitySurvey2.fmt{end+1} = '%d';
transmissionQualitySurvey2.tech{end+1} = get_cts5_tech_data_init_struct(276, 'Signal quality (sec)');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
o_techInfoStruct.DATA = [];
o_techInfoStruct.DATA{end+1} = dataTransmission;
o_techInfoStruct.DATA{end+1} = remoteControl;
o_techInfoStruct.DATA{end+1} = payloadConfigFileReceived;
o_techInfoStruct.DATA{end+1} = scriptFileReceived;
o_techInfoStruct.DATA{end+1} = eventFileReceived;
% o_techInfoStruct.DATA{end+1} = payloadFileReceived;
o_techInfoStruct.DATA{end+1} = numberOfFiles;
o_techInfoStruct.DATA{end+1} = numberOfSamplesSBE41;
o_techInfoStruct.DATA{end+1} = numberOfSamplesDO;
o_techInfoStruct.DATA{end+1} = numberOfSamplesOCR;
o_techInfoStruct.DATA{end+1} = numberOfSamplesECO;
o_techInfoStruct.DATA{end+1} = numberOfSamplesCROVER;
o_techInfoStruct.DATA{end+1} = numberOfSamplesSBEPH;
o_techInfoStruct.DATA{end+1} = numberOfSamplesSUNA;
o_techInfoStruct.DATA{end+1} = numberOfSamplesUvp6Lpm;
o_techInfoStruct.DATA{end+1} = numberOfSamplesUvp6Txo;
o_techInfoStruct.DATA{end+1} = numberOfSamplesUvp6Blk;
o_techInfoStruct.DATA{end+1} = numberOfSamplesExtTrig;
o_techInfoStruct.DATA{end+1} = numberOfSamplesRAMSES;
o_techInfoStruct.DATA{end+1} = numberOfSamplesRAMSES2;
o_techInfoStruct.DATA{end+1} = numberOfSamplesOpusLgt;
o_techInfoStruct.DATA{end+1} = numberOfSamplesOpusBlk;
o_techInfoStruct.DATA{end+1} = numberOfSamplesMPE;
o_techInfoStruct.DATA{end+1} = numberOfSamplesHydrocM;
o_techInfoStruct.DATA{end+1} = numberOfSamplesHydrocC;
o_techInfoStruct.DATA{end+1} = numberOfSamplesIMU;
o_techInfoStruct.DATA{end+1} = numberOfSamplesWAVE;
o_techInfoStruct.DATA{end+1} = numberOfSamplesPAL;
o_techInfoStruct.DATA{end+1} = numberOfSamplesTRIDENTE;
o_techInfoStruct.DATA{end+1} = transmissionQualitySurvey1;
o_techInfoStruct.DATA{end+1} = transmissionQualitySurvey2;
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
patternDuration = init_basic_struct;
patternDuration.pattern = 'Pattern=%u min';
patternDuration.count = 1;

patternDuration.id{end+1} = 1;
patternDuration.name{end+1} = 'pattern duration (min)';
patternDuration.fmt{end+1} = '%d';
patternDuration.tech{end+1} = get_cts5_tech_data_init_struct(141, 'Pattern duration (min)');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
processingVsStandbye = init_basic_struct;
processingVsStandbye.pattern = 'Treatment=%u %%';
processingVsStandbye.count = 1;

processingVsStandbye.id{end+1} = 1;
processingVsStandbye.name{end+1} = 'processing vs standbye ratio (%)';
processingVsStandbye.fmt{end+1} = '%d';
processingVsStandbye.tech{end+1} = get_cts5_tech_data_init_struct(142, 'Processing vs standbye ratio (%)');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
measurementVsStandbye = init_basic_struct;
measurementVsStandbye.pattern = 'Measure=%u %%';
measurementVsStandbye.count = 1;

measurementVsStandbye.id{end+1} = 1;
measurementVsStandbye.name{end+1} = 'measurement vs standbye ratio (%)';
measurementVsStandbye.fmt{end+1} = '%d';
measurementVsStandbye.tech{end+1} = get_cts5_tech_data_init_struct(195, 'Measurement vs standbye ratio (%)');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
hydraulicActions = init_basic_struct;
hydraulicActions.pattern = 'EV/Pump=%u/%u cs';
hydraulicActions.count = 2;

hydraulicActions.id{end+1} = 1;
hydraulicActions.name{end+1} = 'cumulated valve actions duration (csec)';
hydraulicActions.fmt{end+1} = '%d';
hydraulicActions.tech{end+1} = get_cts5_tech_data_init_struct(143, 'Cumulated valve actions duration (csec)');

hydraulicActions.id{end+1} = 2;
hydraulicActions.name{end+1} = 'cumulated pump actions duration (csec)';
hydraulicActions.fmt{end+1} = '%d';
hydraulicActions.tech{end+1} = get_cts5_tech_data_init_struct(144, 'Cumulated pump actions duration (csec)');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
modemActivation = init_basic_struct;
modemActivation.pattern = 'Transmission=%u min';
modemActivation.count = 1;

modemActivation.id{end+1} = 1;
modemActivation.name{end+1} = 'cumulated modem activations duration for the previous pattern (min)';
modemActivation.fmt{end+1} = '%d';
modemActivation.tech{end+1} = get_cts5_tech_data_init_struct(146, 'Cumulated modem activations duration for the previous pattern (min)');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
gpsActivation = init_basic_struct;
gpsActivation.pattern = 'GPS=%u s';
gpsActivation.count = 1;

gpsActivation.id{end+1} = 1;
gpsActivation.name{end+1} = 'cumulated GPS activations duration (sec)';
gpsActivation.fmt{end+1} = '%d';
gpsActivation.tech{end+1} = get_cts5_tech_data_init_struct(147, 'Cumulated GPS activations duration (sec)');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorActivationSBE41 = init_basic_struct;
sensorActivationSBE41.pattern = 'SBE41=%u min';
sensorActivationSBE41.count = 1;

sensorActivationSBE41.id{end+1} = 1;
sensorActivationSBE41.name{end+1} = 'cumulated SBE41 activations duration (min)';
sensorActivationSBE41.fmt{end+1} = '%d';
sensorActivationSBE41.tech{end+1} = get_cts5_tech_data_init_struct(222, 'Cumulated SBE41 activations duration (min)');
sensorActivationSBE41.tech{end}.shortSensorName = 'Ctd';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorActivationDO = init_basic_struct;
sensorActivationDO.pattern = 'DO=%u min';
sensorActivationDO.count = 1;

sensorActivationDO.id{end+1} = 1;
sensorActivationDO.name{end+1} = 'cumulated DO activations duration (min)';
sensorActivationDO.fmt{end+1} = '%d';
sensorActivationDO.tech{end+1} = get_cts5_tech_data_init_struct(222, 'Cumulated DO activations duration (min)');
sensorActivationDO.tech{end}.shortSensorName = 'Optode';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorActivationOCR = init_basic_struct;
sensorActivationOCR.pattern = 'OCR=%u min';
sensorActivationOCR.count = 1;

sensorActivationOCR.id{end+1} = 1;
sensorActivationOCR.name{end+1} = 'cumulated OCR activations duration (min)';
sensorActivationOCR.fmt{end+1} = '%d';
sensorActivationOCR.tech{end+1} = get_cts5_tech_data_init_struct(222, 'Cumulated OCR activations duration (min)');
sensorActivationOCR.tech{end}.shortSensorName = 'Ocr';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorActivationECO = init_basic_struct;
sensorActivationECO.pattern = 'ECO=%u min';
sensorActivationECO.count = 1;

sensorActivationECO.id{end+1} = 1;
sensorActivationECO.name{end+1} = 'cumulated ECO activations duration (min)';
sensorActivationECO.fmt{end+1} = '%d';
sensorActivationECO.tech{end+1} = get_cts5_tech_data_init_struct(222, 'Cumulated ECO activations duration (min)');
sensorActivationECO.tech{end}.shortSensorName = 'Eco';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorActivationCROVER = init_basic_struct;
sensorActivationCROVER.pattern = 'CROVER=%u min';
sensorActivationCROVER.count = 1;

sensorActivationCROVER.id{end+1} = 1;
sensorActivationCROVER.name{end+1} = 'cumulated CROVER activations duration (min)';
sensorActivationCROVER.fmt{end+1} = '%d';
sensorActivationCROVER.tech{end+1} = get_cts5_tech_data_init_struct(222, 'Cumulated CROVER activations duration (min)');
sensorActivationCROVER.tech{end}.shortSensorName = 'Crover';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorActivationSBEPH = init_basic_struct;
sensorActivationSBEPH.pattern = 'SBEPH=%u min';
sensorActivationSBEPH.count = 1;

sensorActivationSBEPH.id{end+1} = 1;
sensorActivationSBEPH.name{end+1} = 'cumulated SBEPH activations duration (min)';
sensorActivationSBEPH.fmt{end+1} = '%d';
sensorActivationSBEPH.tech{end+1} = get_cts5_tech_data_init_struct(222, 'Cumulated SBEPH activations duration (min)');
sensorActivationSBEPH.tech{end}.shortSensorName = 'Sfet';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorActivationSUNA = init_basic_struct;
sensorActivationSUNA.pattern = 'SUNA=%u min';
sensorActivationSUNA.count = 1;

sensorActivationSUNA.id{end+1} = 1;
sensorActivationSUNA.name{end+1} = 'cumulated SUNA activations duration (min)';
sensorActivationSUNA.fmt{end+1} = '%d';
sensorActivationSUNA.tech{end+1} = get_cts5_tech_data_init_struct(222, 'Cumulated SUNA activations duration (min)');
sensorActivationSUNA.tech{end}.shortSensorName = 'Suna';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorActivationUVP6 = init_basic_struct;
sensorActivationUVP6.pattern = 'UVP6=%u min';
sensorActivationUVP6.count = 1;

sensorActivationUVP6.id{end+1} = 1;
sensorActivationUVP6.name{end+1} = 'cumulated UVP6 activations duration (min)';
sensorActivationUVP6.fmt{end+1} = '%d';
sensorActivationUVP6.tech{end+1} = get_cts5_tech_data_init_struct(222, 'Cumulated UVP6 activations duration (min)');
sensorActivationUVP6.tech{end}.shortSensorName = 'Uvp';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorActivationExtTrig = init_basic_struct;
sensorActivationExtTrig.pattern = 'EXT-TRIG=%u min';
sensorActivationExtTrig.count = 1;

sensorActivationExtTrig.id{end+1} = 1;
sensorActivationExtTrig.name{end+1} = 'cumulated EXT-TRIG activations duration (min)';
sensorActivationExtTrig.fmt{end+1} = '%d';
sensorActivationExtTrig.tech{end+1} = get_cts5_tech_data_init_struct(222, 'Cumulated EXT-TRIG activations duration (min)');
sensorActivationExtTrig.tech{end}.shortSensorName = 'ExtTrig';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorActivationRAMSES = init_basic_struct;
sensorActivationRAMSES.pattern = 'RAMSES=%u min';
sensorActivationRAMSES.count = 1;

sensorActivationRAMSES.id{end+1} = 1;
sensorActivationRAMSES.name{end+1} = 'cumulated RAMSES activations duration (min)';
sensorActivationRAMSES.fmt{end+1} = '%d';
sensorActivationRAMSES.tech{end+1} = get_cts5_tech_data_init_struct(222, 'Cumulated RAMSES activations duration (min)');
sensorActivationRAMSES.tech{end}.shortSensorName = 'Ramses';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorActivationRAMSES2 = init_basic_struct;
sensorActivationRAMSES2.pattern = 'RAMSES2=%u min';
sensorActivationRAMSES2.count = 1;

sensorActivationRAMSES2.id{end+1} = 1;
sensorActivationRAMSES2.name{end+1} = 'cumulated RAMSES2 activations duration (min)';
sensorActivationRAMSES2.fmt{end+1} = '%d';
sensorActivationRAMSES2.tech{end+1} = get_cts5_tech_data_init_struct(222, 'Cumulated RAMSES2 activations duration (min)');
sensorActivationRAMSES2.tech{end}.shortSensorName = 'Ramses2';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorActivationOPUS = init_basic_struct;
sensorActivationOPUS.pattern = 'OPUS=%u min';
sensorActivationOPUS.count = 1;

sensorActivationOPUS.id{end+1} = 1;
sensorActivationOPUS.name{end+1} = 'cumulated OPUS activations duration (min)';
sensorActivationOPUS.fmt{end+1} = '%d';
sensorActivationOPUS.tech{end+1} = get_cts5_tech_data_init_struct(222, 'Cumulated OPUS activations duration (min)');
sensorActivationOPUS.tech{end}.shortSensorName = 'Opus';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorActivationMPE = init_basic_struct;
sensorActivationMPE.pattern = 'MPE=%u min';
sensorActivationMPE.count = 1;

sensorActivationMPE.id{end+1} = 1;
sensorActivationMPE.name{end+1} = 'cumulated MPE activations duration (min)';
sensorActivationMPE.fmt{end+1} = '%d';
sensorActivationMPE.tech{end+1} = get_cts5_tech_data_init_struct(222, 'Cumulated MPE activations duration (min)');
sensorActivationMPE.tech{end}.shortSensorName = 'Mpe';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorActivationHYDROC = init_basic_struct;
sensorActivationHYDROC.pattern = 'HYDROC=%u min';
sensorActivationHYDROC.count = 1;

sensorActivationHYDROC.id{end+1} = 1;
sensorActivationHYDROC.name{end+1} = 'cumulated HYDROC activations duration (min)';
sensorActivationHYDROC.fmt{end+1} = '%d';
sensorActivationHYDROC.tech{end+1} = get_cts5_tech_data_init_struct(222, 'Cumulated HYDROC activations duration (min)');
sensorActivationHYDROC.tech{end}.shortSensorName = 'Hydroc';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorActivationIMU = init_basic_struct;
sensorActivationIMU.pattern = 'IMU=%u min';
sensorActivationIMU.count = 1;

sensorActivationIMU.id{end+1} = 1;
sensorActivationIMU.name{end+1} = 'cumulated IMU activations duration (min)';
sensorActivationIMU.fmt{end+1} = '%d';
sensorActivationIMU.tech{end+1} = get_cts5_tech_data_init_struct(222, 'Cumulated IMU activations duration (min)');
sensorActivationIMU.tech{end}.shortSensorName = 'Imu';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorActivationFLTRIDER = init_basic_struct;
sensorActivationFLTRIDER.pattern = 'FLTRIDER=%u min';
sensorActivationFLTRIDER.count = 1;

sensorActivationFLTRIDER.id{end+1} = 1;
sensorActivationFLTRIDER.name{end+1} = 'cumulated FLTRIDER activations duration (min)';
sensorActivationFLTRIDER.fmt{end+1} = '%d';
sensorActivationFLTRIDER.tech{end+1} = get_cts5_tech_data_init_struct(222, 'Cumulated FLTRIDER activations duration (min)');
sensorActivationFLTRIDER.tech{end}.shortSensorName = 'Floatrider';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorActivationPAL = init_basic_struct;
sensorActivationPAL.pattern = 'PAL=%u min';
sensorActivationPAL.count = 1;

sensorActivationPAL.id{end+1} = 1;
sensorActivationPAL.name{end+1} = 'cumulated PAL activations duration (min)';
sensorActivationPAL.fmt{end+1} = '%d';
sensorActivationPAL.tech{end+1} = get_cts5_tech_data_init_struct(222, 'Cumulated PAL activations duration (min)');
sensorActivationPAL.tech{end}.shortSensorName = 'Pal';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorActivationTRIDENTE = init_basic_struct;
sensorActivationTRIDENTE.pattern = 'TRIDENTE=%u min';
sensorActivationTRIDENTE.count = 1;

sensorActivationTRIDENTE.id{end+1} = 1;
sensorActivationTRIDENTE.name{end+1} = 'cumulated TRIDENTE activations duration (min)';
sensorActivationTRIDENTE.fmt{end+1} = '%d';
sensorActivationTRIDENTE.tech{end+1} = get_cts5_tech_data_init_struct(222, 'Cumulated TRIDENTE activations duration (min)');
sensorActivationTRIDENTE.tech{end}.shortSensorName = 'Tridente';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
o_techInfoStruct.POWER = [];
o_techInfoStruct.POWER{end+1} = patternDuration;
o_techInfoStruct.POWER{end+1} = processingVsStandbye;
o_techInfoStruct.POWER{end+1} = measurementVsStandbye;
o_techInfoStruct.POWER{end+1} = hydraulicActions;
o_techInfoStruct.POWER{end+1} = modemActivation;
o_techInfoStruct.POWER{end+1} = gpsActivation;
o_techInfoStruct.POWER{end+1} = sensorActivationSBE41;
o_techInfoStruct.POWER{end+1} = sensorActivationDO;
o_techInfoStruct.POWER{end+1} = sensorActivationOCR;
o_techInfoStruct.POWER{end+1} = sensorActivationECO;
o_techInfoStruct.POWER{end+1} = sensorActivationCROVER;
o_techInfoStruct.POWER{end+1} = sensorActivationSBEPH;
o_techInfoStruct.POWER{end+1} = sensorActivationSUNA;
o_techInfoStruct.POWER{end+1} = sensorActivationUVP6;
o_techInfoStruct.POWER{end+1} = sensorActivationExtTrig;
o_techInfoStruct.POWER{end+1} = sensorActivationRAMSES;
o_techInfoStruct.POWER{end+1} = sensorActivationRAMSES2;
o_techInfoStruct.POWER{end+1} = sensorActivationOPUS;
o_techInfoStruct.POWER{end+1} = sensorActivationMPE;
o_techInfoStruct.POWER{end+1} = sensorActivationHYDROC;
o_techInfoStruct.POWER{end+1} = sensorActivationIMU;
o_techInfoStruct.POWER{end+1} = sensorActivationFLTRIDER;
o_techInfoStruct.POWER{end+1} = sensorActivationPAL;
o_techInfoStruct.POWER{end+1} = sensorActivationTRIDENTE;
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
alarmPowerOn = init_basic_struct;
alarmPowerOn.pattern = 'Power-on';
alarmPowerOn.count = 0;

alarmPowerOn.id{end+1} = 1;
alarmPowerOn.name{end+1} = 'power-on alarm received';
alarmPowerOn.tech{end+1} = get_cts5_tech_data_init_struct(148, 'Power-on alarm received');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
alarmInvalidConfig = init_basic_struct;
alarmInvalidConfig.pattern = 'Bad configuration';
alarmInvalidConfig.count = 0;

alarmInvalidConfig.id{end+1} = 1;
alarmInvalidConfig.name{end+1} = 'invalid configuration alarm received';
alarmInvalidConfig.tech{end+1} = get_cts5_tech_data_init_struct(149, 'Invalid configuration alarm received');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
alarmHeavyFloat = init_basic_struct;
alarmHeavyFloat.pattern = 'Flotation (heavy)';
alarmHeavyFloat.count = 0;

alarmHeavyFloat.id{end+1} = 1;
alarmHeavyFloat.name{end+1} = 'heavy float alarm received';
alarmHeavyFloat.tech{end+1} = get_cts5_tech_data_init_struct(150, 'Heavy float alarm received');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
alarmLightFloat = init_basic_struct;
alarmLightFloat.pattern = 'Flotation (light)';
alarmLightFloat.count = 0;

alarmLightFloat.id{end+1} = 1;
alarmLightFloat.name{end+1} = 'light float alarm received';
alarmLightFloat.tech{end+1} = get_cts5_tech_data_init_struct(151, 'Light float alarm received');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
alarmSelfTest = init_basic_struct;
alarmSelfTest.pattern = 'Autotest fail=%s';
alarmSelfTest.count = 1;

alarmSelfTest.id{end+1} = 1;
alarmSelfTest.name{end+1} = 'selft test alarm received';
alarmSelfTest.fmt{end+1} = '%s';
alarmSelfTest.tech{end+1} = get_cts5_tech_data_init_struct(152, 'Selft test alarm received');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
alarmLowBatt = init_basic_struct;
alarmLowBatt.pattern = 'Vbatt low';
alarmLowBatt.count = 0;

alarmLowBatt.id{end+1} = 1;
alarmLowBatt.name{end+1} = 'low battery alarm received';
alarmLowBatt.tech{end+1} = get_cts5_tech_data_init_struct(154, 'Low battery alarm received');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
alarmLowBattPeak = init_basic_struct;
alarmLowBattPeak.pattern = 'Vbatt peak low';
alarmLowBattPeak.count = 0;

alarmLowBattPeak.id{end+1} = 1;
alarmLowBattPeak.name{end+1} = 'low battery peak alarm received';
alarmLowBattPeak.tech{end+1} = get_cts5_tech_data_init_struct(155, 'Low battery peak alarm received');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
alarmLowExternalPres = init_basic_struct;
alarmLowExternalPres.pattern = 'Pe low (%u dbar)';
alarmLowExternalPres.count = 1;

alarmLowExternalPres.id{end+1} = 1;
alarmLowExternalPres.name{end+1} = 'low external pressure alarm received (dbar)';
alarmLowExternalPres.fmt{end+1} = '%d';
alarmLowExternalPres.tech{end+1} = get_cts5_tech_data_init_struct(156, 'Low external pressure alarm received (dbar)');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
alarmHighExternalPres = init_basic_struct;
alarmHighExternalPres.pattern = 'Pe high (%u dbar)';
alarmHighExternalPres.count = 1;

alarmHighExternalPres.id{end+1} = 1;
alarmHighExternalPres.name{end+1} = 'high external pressure alarm received (dbar)';
alarmHighExternalPres.fmt{end+1} = '%d';
alarmHighExternalPres.tech{end+1} = get_cts5_tech_data_init_struct(157, 'High external pressure alarm received (dbar)');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
alarmExternalPresFault = init_basic_struct;
alarmExternalPresFault.pattern = 'Pe default';
alarmExternalPresFault.count = 0;

alarmExternalPresFault.id{end+1} = 1;
alarmExternalPresFault.name{end+1} = 'external pressure sensor fault alarm received';
alarmExternalPresFault.tech{end+1} = get_cts5_tech_data_init_struct(209, 'External pressure sensor fault alarm received');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
alarmExternalPresBroken = init_basic_struct;
alarmExternalPresBroken.pattern = 'Pe broken';
alarmExternalPresBroken.count = 0;

alarmExternalPresBroken.id{end+1} = 1;
alarmExternalPresBroken.name{end+1} = 'external pressure sensor broken alarm received';
alarmExternalPresBroken.tech{end+1} = get_cts5_tech_data_init_struct(158, 'External pressure sensor broken alarm received');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
alarmFloatSpeed = init_basic_struct;
alarmFloatSpeed.pattern = 'Pe SR high';
alarmFloatSpeed.count = 0;

alarmFloatSpeed.id{end+1} = 1;
alarmFloatSpeed.name{end+1} = 'float speed alarm received';
alarmFloatSpeed.tech{end+1} = get_cts5_tech_data_init_struct(201, 'Float speed alarm received');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
alarmHighInternalPres = init_basic_struct;
alarmHighInternalPres.pattern = 'Pi high';
alarmHighInternalPres.count = 0;

alarmHighInternalPres.id{end+1} = 1;
alarmHighInternalPres.name{end+1} = 'high internal pressure alarm received';
alarmHighInternalPres.tech{end+1} = get_cts5_tech_data_init_struct(159, 'High internal pressure alarm received');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
alarmWaterInside = init_basic_struct;
alarmWaterInside.pattern = 'Water inside';
alarmWaterInside.count = 0;

alarmWaterInside.id{end+1} = 1;
alarmWaterInside.name{end+1} = 'water inside alarm received';
alarmWaterInside.tech{end+1} = get_cts5_tech_data_init_struct(160, 'Water inside alarm received');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
alarmGroundingDescToPark = init_basic_struct;
alarmGroundingDescToPark.pattern = 'Grounding Descent (%u dbar)';
alarmGroundingDescToPark.count = 1;

alarmGroundingDescToPark.id{end+1} = 1;
alarmGroundingDescToPark.name{end+1} = 'grounding (during descent to park) alarm received (dbar)';
alarmGroundingDescToPark.fmt{end+1} = '%d';
alarmGroundingDescToPark.traj{end+1} = get_cts5_traj_data_init_struct(...
   g_MC_Grounded, 'PRES', ...
   'Grounding (during descent to park) alarm received (dbar)');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
alarmGroundingDescToParkI = init_basic_struct;
alarmGroundingDescToParkI.pattern = 'Grounding Descent_%u (%u dbar)';
alarmGroundingDescToParkI.count = 2;

alarmGroundingDescToParkI.id{end+1} = 1;
alarmGroundingDescToParkI.name{end+1} = 'parking number'; % used to manage multi-parking
alarmGroundingDescToParkI.fmt{end+1} = '%d';
alarmGroundingDescToParkI.traj{end+1} = [];

alarmGroundingDescToParkI.id{end+1} = 2;
alarmGroundingDescToParkI.name{end+1} = 'grounding (during descent to park #I) alarm received (dbar)';
alarmGroundingDescToParkI.fmt{end+1} = '%d';
alarmGroundingDescToParkI.traj{end+1} = get_cts5_traj_data_init_struct(...
   g_MC_Grounded, 'PRES', ...
   'Grounding (during descent to park) alarm received (dbar)');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
alarmGroundingParkDrift = init_basic_struct;
alarmGroundingParkDrift.pattern = 'Grounding Park %u (%u dbar)';
alarmGroundingParkDrift.count = 2;

alarmGroundingParkDrift.id{end+1} = 1;
alarmGroundingParkDrift.name{end+1} = 'grounding (during park drift) alarm received (parking number)';
alarmGroundingParkDrift.fmt{end+1} = '%d';
alarmGroundingParkDrift.traj{end+1} = [];
alarmGroundingParkDrift.id{end+1} = 2;
alarmGroundingParkDrift.name{end+1} = 'grounding (during park drift) alarm received (dbar)';
alarmGroundingParkDrift.fmt{end+1} = '%d';
alarmGroundingParkDrift.traj{end+1} = get_cts5_traj_data_init_struct(...
   g_MC_Grounded, 'PRES', ...
   'Grounding (during park drift) alarm received (dbar)');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
alarmGroundingDescToProf = init_basic_struct;
alarmGroundingDescToProf.pattern = 'Grounding Deep profile (%u dbar)';
alarmGroundingDescToProf.count = 1;

alarmGroundingDescToProf.id{end+1} = 1;
alarmGroundingDescToProf.name{end+1} = 'grounding (during descent to prof) alarm received (dbar)';
alarmGroundingDescToProf.fmt{end+1} = '%d';
alarmGroundingDescToProf.traj{end+1} = get_cts5_traj_data_init_struct(...
   g_MC_Grounded, 'PRES', ...
   'Grounding (during descent to prof) alarm received (dbar)');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
alarmGroundingProfDrift = init_basic_struct;
alarmGroundingProfDrift.pattern = 'Grounding Short park %u (%u dbar)';
alarmGroundingProfDrift.count = 2;

alarmGroundingProfDrift.id{end+1} = 1;
alarmGroundingProfDrift.name{end+1} = 'grounding (during prof drift) alarm received (parking number)';
alarmGroundingProfDrift.fmt{end+1} = '%d';
alarmGroundingProfDrift.traj{end+1} = [];
alarmGroundingProfDrift.id{end+1} = 2;
alarmGroundingProfDrift.name{end+1} = 'grounding (during prof drift) alarm received (dbar)';
alarmGroundingProfDrift.fmt{end+1} = '%d';
alarmGroundingProfDrift.traj{end+1} = get_cts5_traj_data_init_struct(...
   g_MC_Grounded, 'PRES', ...
   'Grounding (during prof drift) alarm received (dbar)');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
alarmHanging = init_basic_struct;
alarmHanging.pattern = 'Hanging (%u dbar)';
alarmHanging.count = 1;

alarmHanging.id{end+1} = 1;
alarmHanging.name{end+1} = 'hanging pressure alarm received (dbar)';
alarmHanging.fmt{end+1} = '%d';
alarmHanging.tech{end+1} = get_cts5_tech_data_init_struct(161, 'Hanging pressure alarm received (dbar)');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
alarmBraking = init_basic_struct;
alarmBraking.pattern = 'Braking';
alarmBraking.count = 0;

alarmBraking.id{end+1} = 1;
alarmBraking.name{end+1} = 'braking during descent alarm received';
alarmBraking.tech{end+1} = get_cts5_tech_data_init_struct(162, 'Braking during descent alarm received');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
alarmSystem = init_basic_struct;
alarmSystem.pattern = 'System';
alarmSystem.count = 0;

alarmSystem.id{end+1} = 1;
alarmSystem.name{end+1} = 'system alarm received';
alarmSystem.tech{end+1} = get_cts5_tech_data_init_struct(163, 'System alarm received');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
alarmPayload = init_basic_struct;
alarmPayload.pattern = 'Payload';
alarmPayload.count = 0;

alarmPayload.id{end+1} = 1;
alarmPayload.name{end+1} = 'payload alarm received';
alarmPayload.tech{end+1} = get_cts5_tech_data_init_struct(164, 'Payload alarm received');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
alarmGps = init_basic_struct;
alarmGps.pattern = 'GPS';
alarmGps.count = 0;

alarmGps.id{end+1} = 1;
alarmGps.name{end+1} = 'GPS alarm received';
alarmGps.tech{end+1} = get_cts5_tech_data_init_struct(165, 'GPS alarm received');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
alarmHydraulic = init_basic_struct;
alarmHydraulic.pattern = 'Hydraulic';
alarmHydraulic.count = 0;

alarmHydraulic.id{end+1} = 1;
alarmHydraulic.name{end+1} = 'hydraulic alarm received';
alarmHydraulic.tech{end+1} = get_cts5_tech_data_init_struct(166, 'Hydraulic alarm received');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
alarmADC = init_basic_struct;
alarmADC.pattern = 'ADC';
alarmADC.count = 0;

alarmADC.id{end+1} = 1;
alarmADC.name{end+1} = 'ADC alarm received';
alarmADC.tech{end+1} = get_cts5_tech_data_init_struct(167, 'ADC alarm received');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
alarmFile = init_basic_struct;
alarmFile.pattern = 'File (skip)';
alarmFile.count = 0;

alarmFile.id{end+1} = 1;
alarmFile.name{end+1} = 'file (skip) alarm received';
alarmFile.tech{end+1} = get_cts5_tech_data_init_struct(168, 'File (skip) alarm received');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
alarmRTC = init_basic_struct;
alarmRTC.pattern = 'RTC';
alarmRTC.count = 0;

alarmRTC.id{end+1} = 1;
alarmRTC.name{end+1} = 'RTC alarm received';
alarmRTC.tech{end+1} = get_cts5_tech_data_init_struct(169, 'RTC alarm received');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
alarmPresSwitch = init_basic_struct;
alarmPresSwitch.pattern = 'Pressure switch';
alarmPresSwitch.count = 0;

alarmPresSwitch.id{end+1} = 1;
alarmPresSwitch.name{end+1} = 'pressure switch alarm received';
alarmPresSwitch.tech{end+1} = get_cts5_tech_data_init_struct(170, 'Pressure switch alarm received');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
alarmEMAP = init_basic_struct;
alarmEMAP.pattern = 'EMAP';
alarmEMAP.count = 0;

alarmEMAP.id{end+1} = 1;
alarmEMAP.name{end+1} = 'EMAP alarm received';
alarmEMAP.tech{end+1} = get_cts5_tech_data_init_struct(238, 'EMAP alarm received');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
alarmUSEA = init_basic_struct;
alarmUSEA.pattern = 'USEA';
alarmUSEA.count = 0;

alarmUSEA.id{end+1} = 1;
alarmUSEA.name{end+1} = 'USEA alarm received';
alarmUSEA.tech{end+1} = get_cts5_tech_data_init_struct(260, 'USEA alarm received');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
alarmIceIsa = init_basic_struct;
alarmIceIsa.pattern = 'Ice (ISA)';
alarmIceIsa.count = 0;

alarmIceIsa.id{end+1} = 1;
alarmIceIsa.name{end+1} = 'ice (ISA) alarm received';
alarmIceIsa.tech{end+1} = get_cts5_tech_data_init_struct(223, 'Ice (ISA) alarm received');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
alarmIceCollision = init_basic_struct;
alarmIceCollision.pattern = 'Ice (collision)';
alarmIceCollision.count = 0;

alarmIceCollision.id{end+1} = 1;
alarmIceCollision.name{end+1} = 'ice (collision) alarm received';
alarmIceCollision.tech{end+1} = get_cts5_tech_data_init_struct(224, 'Ice (collision) alarm received');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
alarmIceAbort = init_basic_struct;
alarmIceAbort.pattern = 'Ice (abort)';
alarmIceAbort.count = 0;

alarmIceAbort.id{end+1} = 1;
alarmIceAbort.name{end+1} = 'ice (abort) alarm received';
alarmIceAbort.tech{end+1} = get_cts5_tech_data_init_struct(225, 'Ice (abort) alarm received');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
alarmIceCover = init_basic_struct;
alarmIceCover.pattern = 'Ice (cover)';
alarmIceCover.count = 0;

alarmIceCover.id{end+1} = 1;
alarmIceCover.name{end+1} = 'ice (cover) alarm received';
alarmIceCover.tech{end+1} = get_cts5_tech_data_init_struct(226, 'Ice (cover) alarm received');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
alarmIcePeriod = init_basic_struct;
alarmIcePeriod.pattern = 'Ice (period)';
alarmIcePeriod.count = 0;

alarmIcePeriod.id{end+1} = 1;
alarmIcePeriod.name{end+1} = 'ice (period) alarm received';
alarmIcePeriod.tech{end+1} = get_cts5_tech_data_init_struct(227, 'Ice (period) alarm received');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
alarmEventDrivenAbort = init_basic_struct;
alarmEventDrivenAbort.pattern = 'Event (abort)';
alarmEventDrivenAbort.count = 0;

alarmEventDrivenAbort.id{end+1} = 1;
alarmEventDrivenAbort.name{end+1} = 'event (abort) alarm received';
alarmEventDrivenAbort.tech{end+1} = get_cts5_tech_data_init_struct(280, 'Event (abort) alarm received');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
alarmEventDrivenMission = init_basic_struct;
alarmEventDrivenMission.pattern = 'Event (mission)';
alarmEventDrivenMission.count = 0;

alarmEventDrivenMission.id{end+1} = 1;
alarmEventDrivenMission.name{end+1} = 'event (mission) alarm received';
alarmEventDrivenMission.tech{end+1} = get_cts5_tech_data_init_struct(281, 'Event (mission) alarm received');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
alarmEventDrivenRain = init_basic_struct;
alarmEventDrivenRain.pattern = 'Event (rain)';
alarmEventDrivenRain.count = 0;

alarmEventDrivenRain.id{end+1} = 1;
alarmEventDrivenRain.name{end+1} = 'event (rain) alarm received';
alarmEventDrivenRain.tech{end+1} = get_cts5_tech_data_init_struct(282, 'Event (rain) alarm received');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
alarmEventDrivenWind = init_basic_struct;
alarmEventDrivenWind.pattern = 'Event (wind)';
alarmEventDrivenWind.count = 0;

alarmEventDrivenWind.id{end+1} = 1;
alarmEventDrivenWind.name{end+1} = 'event (wind) alarm received';
alarmEventDrivenWind.tech{end+1} = get_cts5_tech_data_init_struct(283, 'Event (wind) alarm received');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
alarmEventDrivenBackscatter = init_basic_struct;
alarmEventDrivenBackscatter.pattern = 'Event (backscatter)';
alarmEventDrivenBackscatter.count = 0;

alarmEventDrivenBackscatter.id{end+1} = 1;
alarmEventDrivenBackscatter.name{end+1} = 'event (backscatter) alarm received';
alarmEventDrivenBackscatter.tech{end+1} = get_cts5_tech_data_init_struct(284, 'Event (backscatter) alarm received');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% the event which raised the EOL mode is not reported in this firware version
% (error in the documentation)
% alarmEOL = init_basic_struct;
% alarmEOL.patternStart = 'End of life (';
% alarmEOL.patternEnd = ')';
% alarmEOL.pattern = '';
% alarmEOL.count = 0;
% alarmEOL.id{end+1} = 0;
% alarmEOL.name{end+1} = 'EOL alarm received';
% alarmEOL.fmt{end+1} = '%s';
% alarmEOL.tech{end+1} = get_cts5_tech_data_init_struct(171, 'EOL alarm received');
alarmEOL = init_basic_struct;
alarmEOL.pattern = 'End of life';
alarmEOL.count = 0;

alarmEOL.id{end+1} = 1;
alarmEOL.name{end+1} = 'EOL alarm received';
alarmEOL.tech{end+1} = get_cts5_tech_data_init_struct(171, 'EOL alarm received');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
alarmRescue = init_basic_struct;
alarmRescue.pattern = 'Rescue';
alarmRescue.count = 0;

alarmRescue.id{end+1} = 1;
alarmRescue.name{end+1} = 'rescue alarm received';
alarmRescue.tech{end+1} = get_cts5_tech_data_init_struct(172, 'Rescue alarm received');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
alarmFeedback = init_basic_struct;
alarmFeedback.patternStart = 'Feedback=';
alarmFeedback.patternEnd = ' (';
alarmFeedback.pattern = '%u accepted, %u refused)';
alarmFeedback.count = 2;

alarmFeedback.id{end+1} = 0;
alarmFeedback.name{end+1} = 'feedback alarm received';
alarmFeedback.fmt{end+1} = '%s';
alarmFeedback.tech{end+1} = get_cts5_tech_data_init_struct(173, 'Feedback alarm received');

alarmFeedback.id{end+1} = 1;
alarmFeedback.name{end+1} = 'number of accepted feedback alarms';
alarmFeedback.fmt{end+1} = '%d';
alarmFeedback.tech{end+1} = get_cts5_tech_data_init_struct(204, 'Number of accepted feedback alarms');

alarmFeedback.id{end+1} = 2;
alarmFeedback.name{end+1} = 'number of refused feedback alarms';
alarmFeedback.fmt{end+1} = '%d';
alarmFeedback.tech{end+1} = get_cts5_tech_data_init_struct(205, 'Number of refused feedback alarms');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorBadValueSBE41 = init_basic_struct;
sensorErrorBadValueSBE41.pattern = 'SBE41 value (%u)';
sensorErrorBadValueSBE41.count = 1;

sensorErrorBadValueSBE41.id{end+1} = 1;
sensorErrorBadValueSBE41.name{end+1} = 'number of BAD VALUE errors for SBE41 sensor';
sensorErrorBadValueSBE41.fmt{end+1} = '%d';
sensorErrorBadValueSBE41.tech{end+1} = get_cts5_tech_data_init_struct(228, 'Number of BAD VALUE errors for SBE41 sensor');
sensorErrorBadValueSBE41.tech{end}.shortSensorName = 'Ctd';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorBadValueDO = init_basic_struct;
sensorErrorBadValueDO.pattern = 'DO value (%u)';
sensorErrorBadValueDO.count = 1;

sensorErrorBadValueDO.id{end+1} = 1;
sensorErrorBadValueDO.name{end+1} = 'number of BAD VALUE errors for DO sensor';
sensorErrorBadValueDO.fmt{end+1} = '%d';
sensorErrorBadValueDO.tech{end+1} = get_cts5_tech_data_init_struct(228, 'Number of BAD VALUE errors for DO sensor');
sensorErrorBadValueDO.tech{end}.shortSensorName = 'Optode';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorBadValueOCR = init_basic_struct;
sensorErrorBadValueOCR.pattern = 'OCR value (%u)';
sensorErrorBadValueOCR.count = 1;

sensorErrorBadValueOCR.id{end+1} = 1;
sensorErrorBadValueOCR.name{end+1} = 'number of BAD VALUE errors for OCR sensor';
sensorErrorBadValueOCR.fmt{end+1} = '%d';
sensorErrorBadValueOCR.tech{end+1} = get_cts5_tech_data_init_struct(228, 'Number of BAD VALUE errors for OCR sensor');
sensorErrorBadValueOCR.tech{end}.shortSensorName = 'Ocr';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorBadValueECO = init_basic_struct;
sensorErrorBadValueECO.pattern = 'ECO value (%u)';
sensorErrorBadValueECO.count = 1;

sensorErrorBadValueECO.id{end+1} = 1;
sensorErrorBadValueECO.name{end+1} = 'number of BAD VALUE errors for ECO sensor';
sensorErrorBadValueECO.fmt{end+1} = '%d';
sensorErrorBadValueECO.tech{end+1} = get_cts5_tech_data_init_struct(228, 'Number of BAD VALUE errors for ECO sensor');
sensorErrorBadValueECO.tech{end}.shortSensorName = 'Eco';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorBadValueCROVER = init_basic_struct;
sensorErrorBadValueCROVER.pattern = 'CROVER value (%u)';
sensorErrorBadValueCROVER.count = 1;

sensorErrorBadValueCROVER.id{end+1} = 1;
sensorErrorBadValueCROVER.name{end+1} = 'number of BAD VALUE errors for CROVER sensor';
sensorErrorBadValueCROVER.fmt{end+1} = '%d';
sensorErrorBadValueCROVER.tech{end+1} = get_cts5_tech_data_init_struct(228, 'Number of BAD VALUE errors for CROVER sensor');
sensorErrorBadValueCROVER.tech{end}.shortSensorName = 'Crover';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorBadValueSBEPH = init_basic_struct;
sensorErrorBadValueSBEPH.pattern = 'SBEPH value (%u)';
sensorErrorBadValueSBEPH.count = 1;

sensorErrorBadValueSBEPH.id{end+1} = 1;
sensorErrorBadValueSBEPH.name{end+1} = 'number of BAD VALUE errors for SBEPH sensor';
sensorErrorBadValueSBEPH.fmt{end+1} = '%d';
sensorErrorBadValueSBEPH.tech{end+1} = get_cts5_tech_data_init_struct(228, 'Number of BAD VALUE errors for SBEPH sensor');
sensorErrorBadValueSBEPH.tech{end}.shortSensorName = 'Sfet';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorBadValueSUNA = init_basic_struct;
sensorErrorBadValueSUNA.pattern = 'SUNA value (%u)';
sensorErrorBadValueSUNA.count = 1;

sensorErrorBadValueSUNA.id{end+1} = 1;
sensorErrorBadValueSUNA.name{end+1} = 'number of BAD VALUE errors for SUNA sensor';
sensorErrorBadValueSUNA.fmt{end+1} = '%d';
sensorErrorBadValueSUNA.tech{end+1} = get_cts5_tech_data_init_struct(228, 'Number of BAD VALUE errors for SUNA sensor');
sensorErrorBadValueSUNA.tech{end}.shortSensorName = 'Suna';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorBadValueUVP6 = init_basic_struct;
sensorErrorBadValueUVP6.pattern = 'UVP6 value (%u)';
sensorErrorBadValueUVP6.count = 1;

sensorErrorBadValueUVP6.id{end+1} = 1;
sensorErrorBadValueUVP6.name{end+1} = 'number of BAD VALUE errors for UVP6 sensor';
sensorErrorBadValueUVP6.fmt{end+1} = '%d';
sensorErrorBadValueUVP6.tech{end+1} = get_cts5_tech_data_init_struct(228, 'Number of BAD VALUE errors for UVP6 sensor');
sensorErrorBadValueUVP6.tech{end}.shortSensorName = 'Uvp';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorBadValueRAMSES = init_basic_struct;
sensorErrorBadValueRAMSES.pattern = 'RAMSES value (%u)';
sensorErrorBadValueRAMSES.count = 1;

sensorErrorBadValueRAMSES.id{end+1} = 1;
sensorErrorBadValueRAMSES.name{end+1} = 'number of BAD VALUE errors for RAMSES sensor';
sensorErrorBadValueRAMSES.fmt{end+1} = '%d';
sensorErrorBadValueRAMSES.tech{end+1} = get_cts5_tech_data_init_struct(228, 'Number of BAD VALUE errors for RAMSES sensor');
sensorErrorBadValueRAMSES.tech{end}.shortSensorName = 'Ramses';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorBadValueRAMSES2 = init_basic_struct;
sensorErrorBadValueRAMSES2.pattern = 'RAMSES2 value (%u)';
sensorErrorBadValueRAMSES2.count = 1;

sensorErrorBadValueRAMSES2.id{end+1} = 1;
sensorErrorBadValueRAMSES2.name{end+1} = 'number of BAD VALUE errors for RAMSES2 sensor';
sensorErrorBadValueRAMSES2.fmt{end+1} = '%d';
sensorErrorBadValueRAMSES2.tech{end+1} = get_cts5_tech_data_init_struct(228, 'Number of BAD VALUE errors for RAMSES2 sensor');
sensorErrorBadValueRAMSES2.tech{end}.shortSensorName = 'Ramses2';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorBadValueOPUS = init_basic_struct;
sensorErrorBadValueOPUS.pattern = 'OPUS value (%u)';
sensorErrorBadValueOPUS.count = 1;

sensorErrorBadValueOPUS.id{end+1} = 1;
sensorErrorBadValueOPUS.name{end+1} = 'number of BAD VALUE errors for OPUS sensor';
sensorErrorBadValueOPUS.fmt{end+1} = '%d';
sensorErrorBadValueOPUS.tech{end+1} = get_cts5_tech_data_init_struct(228, 'Number of BAD VALUE errors for OPUS sensor');
sensorErrorBadValueOPUS.tech{end}.shortSensorName = 'Opus';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorBadValueMPE = init_basic_struct;
sensorErrorBadValueMPE.pattern = 'MPE value (%u)';
sensorErrorBadValueMPE.count = 1;

sensorErrorBadValueMPE.id{end+1} = 1;
sensorErrorBadValueMPE.name{end+1} = 'number of BAD VALUE errors for MPE sensor';
sensorErrorBadValueMPE.fmt{end+1} = '%d';
sensorErrorBadValueMPE.tech{end+1} = get_cts5_tech_data_init_struct(228, 'Number of BAD VALUE errors for MPE sensor');
sensorErrorBadValueMPE.tech{end}.shortSensorName = 'Mpe';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorBadValueHYDROC = init_basic_struct;
sensorErrorBadValueHYDROC.pattern = 'HYDROC value (%u)';
sensorErrorBadValueHYDROC.count = 1;

sensorErrorBadValueHYDROC.id{end+1} = 1;
sensorErrorBadValueHYDROC.name{end+1} = 'number of BAD VALUE errors for HYDROC sensor';
sensorErrorBadValueHYDROC.fmt{end+1} = '%d';
sensorErrorBadValueHYDROC.tech{end+1} = get_cts5_tech_data_init_struct(228, 'Number of BAD VALUE errors for HYDROC sensor');
sensorErrorBadValueHYDROC.tech{end}.shortSensorName = 'Hydroc';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorBadValueIMU = init_basic_struct;
sensorErrorBadValueIMU.pattern = 'IMU value (%u)';
sensorErrorBadValueIMU.count = 1;

sensorErrorBadValueIMU.id{end+1} = 1;
sensorErrorBadValueIMU.name{end+1} = 'number of BAD VALUE errors for IMU sensor';
sensorErrorBadValueIMU.fmt{end+1} = '%d';
sensorErrorBadValueIMU.tech{end+1} = get_cts5_tech_data_init_struct(228, 'Number of BAD VALUE errors for IMU sensor');
sensorErrorBadValueIMU.tech{end}.shortSensorName = 'Imu';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorBadValuePAL = init_basic_struct;
sensorErrorBadValuePAL.pattern = 'PAL value (%u)';
sensorErrorBadValuePAL.count = 1;

sensorErrorBadValuePAL.id{end+1} = 1;
sensorErrorBadValuePAL.name{end+1} = 'number of BAD VALUE errors for PAL sensor';
sensorErrorBadValuePAL.fmt{end+1} = '%d';
sensorErrorBadValuePAL.tech{end+1} = get_cts5_tech_data_init_struct(228, 'Number of BAD VALUE errors for PAL sensor');
sensorErrorBadValuePAL.tech{end}.shortSensorName = 'Pal';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorBadValueTRIDENTE = init_basic_struct;
sensorErrorBadValueTRIDENTE.pattern = 'TRIDENTE value (%u)';
sensorErrorBadValueTRIDENTE.count = 1;

sensorErrorBadValueTRIDENTE.id{end+1} = 1;
sensorErrorBadValueTRIDENTE.name{end+1} = 'number of BAD VALUE errors for TRIDENTE sensor';
sensorErrorBadValueTRIDENTE.fmt{end+1} = '%d';
sensorErrorBadValueTRIDENTE.tech{end+1} = get_cts5_tech_data_init_struct(228, 'Number of BAD VALUE errors for TRIDENTE sensor');
sensorErrorBadValueTRIDENTE.tech{end}.shortSensorName = 'Tridente';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorNoReplySBE41 = init_basic_struct;
sensorErrorNoReplySBE41.pattern = 'SBE41 default (%u)';
sensorErrorNoReplySBE41.count = 1;

sensorErrorNoReplySBE41.id{end+1} = 1;
sensorErrorNoReplySBE41.name{end+1} = 'number of NO REPLY errors for SBE41 sensor';
sensorErrorNoReplySBE41.fmt{end+1} = '%d';
sensorErrorNoReplySBE41.tech{end+1} = get_cts5_tech_data_init_struct(229, 'Number of NO REPLY errors for SBE41 sensor');
sensorErrorNoReplySBE41.tech{end}.shortSensorName = 'Ctd';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorNoReplyDO = init_basic_struct;
sensorErrorNoReplyDO.pattern = 'DO default (%u)';
sensorErrorNoReplyDO.count = 1;

sensorErrorNoReplyDO.id{end+1} = 1;
sensorErrorNoReplyDO.name{end+1} = 'number of NO REPLY errors for DO sensor';
sensorErrorNoReplyDO.fmt{end+1} = '%d';
sensorErrorNoReplyDO.tech{end+1} = get_cts5_tech_data_init_struct(229, 'Number of NO REPLY errors for DO sensor');
sensorErrorNoReplyDO.tech{end}.shortSensorName = 'Optode';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorNoReplyOCR = init_basic_struct;
sensorErrorNoReplyOCR.pattern = 'OCR default (%u)';
sensorErrorNoReplyOCR.count = 1;

sensorErrorNoReplyOCR.id{end+1} = 1;
sensorErrorNoReplyOCR.name{end+1} = 'number of NO REPLY errors for OCR sensor';
sensorErrorNoReplyOCR.fmt{end+1} = '%d';
sensorErrorNoReplyOCR.tech{end+1} = get_cts5_tech_data_init_struct(229, 'Number of NO REPLY errors for OCR sensor');
sensorErrorNoReplyOCR.tech{end}.shortSensorName = 'Ocr';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorNoReplyECO = init_basic_struct;
sensorErrorNoReplyECO.pattern = 'ECO default (%u)';
sensorErrorNoReplyECO.count = 1;

sensorErrorNoReplyECO.id{end+1} = 1;
sensorErrorNoReplyECO.name{end+1} = 'number of NO REPLY errors for ECO sensor';
sensorErrorNoReplyECO.fmt{end+1} = '%d';
sensorErrorNoReplyECO.tech{end+1} = get_cts5_tech_data_init_struct(229, 'Number of NO REPLY errors for ECO sensor');
sensorErrorNoReplyECO.tech{end}.shortSensorName = 'Eco';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorNoReplyCROVER = init_basic_struct;
sensorErrorNoReplyCROVER.pattern = 'CROVER default (%u)';
sensorErrorNoReplyCROVER.count = 1;

sensorErrorNoReplyCROVER.id{end+1} = 1;
sensorErrorNoReplyCROVER.name{end+1} = 'number of NO REPLY errors for CROVER sensor';
sensorErrorNoReplyCROVER.fmt{end+1} = '%d';
sensorErrorNoReplyCROVER.tech{end+1} = get_cts5_tech_data_init_struct(229, 'Number of NO REPLY errors for CROVER sensor');
sensorErrorNoReplyCROVER.tech{end}.shortSensorName = 'Crover';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorNoReplySBEPH = init_basic_struct;
sensorErrorNoReplySBEPH.pattern = 'SBEPH default (%u)';
sensorErrorNoReplySBEPH.count = 1;

sensorErrorNoReplySBEPH.id{end+1} = 1;
sensorErrorNoReplySBEPH.name{end+1} = 'number of NO REPLY errors for SBEPH sensor';
sensorErrorNoReplySBEPH.fmt{end+1} = '%d';
sensorErrorNoReplySBEPH.tech{end+1} = get_cts5_tech_data_init_struct(229, 'Number of NO REPLY errors for SBEPH sensor');
sensorErrorNoReplySBEPH.tech{end}.shortSensorName = 'Sfet';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorNoReplySUNA = init_basic_struct;
sensorErrorNoReplySUNA.pattern = 'SUNA default (%u)';
sensorErrorNoReplySUNA.count = 1;

sensorErrorNoReplySUNA.id{end+1} = 1;
sensorErrorNoReplySUNA.name{end+1} = 'number of NO REPLY errors for SUNA sensor';
sensorErrorNoReplySUNA.fmt{end+1} = '%d';
sensorErrorNoReplySUNA.tech{end+1} = get_cts5_tech_data_init_struct(229, 'Number of NO REPLY errors for SUNA sensor');
sensorErrorNoReplySUNA.tech{end}.shortSensorName = 'Suna';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorNoReplyUVP6 = init_basic_struct;
sensorErrorNoReplyUVP6.pattern = 'UVP6 default (%u)';
sensorErrorNoReplyUVP6.count = 1;

sensorErrorNoReplyUVP6.id{end+1} = 1;
sensorErrorNoReplyUVP6.name{end+1} = 'number of NO REPLY errors for UVP6 sensor';
sensorErrorNoReplyUVP6.fmt{end+1} = '%d';
sensorErrorNoReplyUVP6.tech{end+1} = get_cts5_tech_data_init_struct(229, 'Number of NO REPLY errors for UVP6 sensor');
sensorErrorNoReplyUVP6.tech{end}.shortSensorName = 'Uvp';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorNoReplyRAMSES = init_basic_struct;
sensorErrorNoReplyRAMSES.pattern = 'RAMSES default (%u)';
sensorErrorNoReplyRAMSES.count = 1;

sensorErrorNoReplyRAMSES.id{end+1} = 1;
sensorErrorNoReplyRAMSES.name{end+1} = 'number of NO REPLY errors for RAMSES sensor';
sensorErrorNoReplyRAMSES.fmt{end+1} = '%d';
sensorErrorNoReplyRAMSES.tech{end+1} = get_cts5_tech_data_init_struct(229, 'Number of NO REPLY errors for RAMSES sensor');
sensorErrorNoReplyRAMSES.tech{end}.shortSensorName = 'Ramses';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorNoReplyRAMSES2 = init_basic_struct;
sensorErrorNoReplyRAMSES2.pattern = 'RAMSES2 default (%u)';
sensorErrorNoReplyRAMSES2.count = 1;

sensorErrorNoReplyRAMSES2.id{end+1} = 1;
sensorErrorNoReplyRAMSES2.name{end+1} = 'number of NO REPLY errors for RAMSES2 sensor';
sensorErrorNoReplyRAMSES2.fmt{end+1} = '%d';
sensorErrorNoReplyRAMSES2.tech{end+1} = get_cts5_tech_data_init_struct(229, 'Number of NO REPLY errors for RAMSES2 sensor');
sensorErrorNoReplyRAMSES2.tech{end}.shortSensorName = 'Ramses2';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorNoReplyOPUS = init_basic_struct;
sensorErrorNoReplyOPUS.pattern = 'OPUS default (%u)';
sensorErrorNoReplyOPUS.count = 1;

sensorErrorNoReplyOPUS.id{end+1} = 1;
sensorErrorNoReplyOPUS.name{end+1} = 'number of NO REPLY errors for OPUS sensor';
sensorErrorNoReplyOPUS.fmt{end+1} = '%d';
sensorErrorNoReplyOPUS.tech{end+1} = get_cts5_tech_data_init_struct(229, 'Number of NO REPLY errors for OPUS sensor');
sensorErrorNoReplyOPUS.tech{end}.shortSensorName = 'Opus';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorNoReplyMPE = init_basic_struct;
sensorErrorNoReplyMPE.pattern = 'MPE default (%u)';
sensorErrorNoReplyMPE.count = 1;

sensorErrorNoReplyMPE.id{end+1} = 1;
sensorErrorNoReplyMPE.name{end+1} = 'number of NO REPLY errors for MPE sensor';
sensorErrorNoReplyMPE.fmt{end+1} = '%d';
sensorErrorNoReplyMPE.tech{end+1} = get_cts5_tech_data_init_struct(229, 'Number of NO REPLY errors for MPE sensor');
sensorErrorNoReplyMPE.tech{end}.shortSensorName = 'Mpe';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorNoReplyHYDROC = init_basic_struct;
sensorErrorNoReplyHYDROC.pattern = 'HYDROC default (%u)';
sensorErrorNoReplyHYDROC.count = 1;

sensorErrorNoReplyHYDROC.id{end+1} = 1;
sensorErrorNoReplyHYDROC.name{end+1} = 'number of NO REPLY errors for HYDROC sensor';
sensorErrorNoReplyHYDROC.fmt{end+1} = '%d';
sensorErrorNoReplyHYDROC.tech{end+1} = get_cts5_tech_data_init_struct(229, 'Number of NO REPLY errors for HYDROC sensor');
sensorErrorNoReplyHYDROC.tech{end}.shortSensorName = 'Hydroc';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorNoReplyIMU = init_basic_struct;
sensorErrorNoReplyIMU.pattern = 'IMU default (%u)';
sensorErrorNoReplyIMU.count = 1;

sensorErrorNoReplyIMU.id{end+1} = 1;
sensorErrorNoReplyIMU.name{end+1} = 'number of NO REPLY errors for IMU sensor';
sensorErrorNoReplyIMU.fmt{end+1} = '%d';
sensorErrorNoReplyIMU.tech{end+1} = get_cts5_tech_data_init_struct(229, 'Number of NO REPLY errors for IMU sensor');
sensorErrorNoReplyIMU.tech{end}.shortSensorName = 'Imu';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorNoReplyPAL = init_basic_struct;
sensorErrorNoReplyPAL.pattern = 'PAL default (%u)';
sensorErrorNoReplyPAL.count = 1;

sensorErrorNoReplyPAL.id{end+1} = 1;
sensorErrorNoReplyPAL.name{end+1} = 'number of NO REPLY errors for PAL sensor';
sensorErrorNoReplyPAL.fmt{end+1} = '%d';
sensorErrorNoReplyPAL.tech{end+1} = get_cts5_tech_data_init_struct(229, 'Number of NO REPLY errors for PAL sensor');
sensorErrorNoReplyPAL.tech{end}.shortSensorName = 'Pal';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorNoReplyTRIDENTE = init_basic_struct;
sensorErrorNoReplyTRIDENTE.pattern = 'TRIDENTE default (%u)';
sensorErrorNoReplyTRIDENTE.count = 1;

sensorErrorNoReplyTRIDENTE.id{end+1} = 1;
sensorErrorNoReplyTRIDENTE.name{end+1} = 'number of NO REPLY errors for TRIDENTE sensor';
sensorErrorNoReplyTRIDENTE.fmt{end+1} = '%d';
sensorErrorNoReplyTRIDENTE.tech{end+1} = get_cts5_tech_data_init_struct(229, 'Number of NO REPLY errors for TRIDENTE sensor');
sensorErrorNoReplyTRIDENTE.tech{end}.shortSensorName = 'Tridente';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorBrokenSBE41 = init_basic_struct;
sensorErrorBrokenSBE41.pattern = 'SBE41 broken';
sensorErrorBrokenSBE41.count = 0;

sensorErrorBrokenSBE41.id{end+1} = 1;
sensorErrorBrokenSBE41.name{end+1} = 'BROKEN alarm for SBE41 sensor';
sensorErrorBrokenSBE41.tech{end+1} = get_cts5_tech_data_init_struct(230, 'BROKEN alarm for SBE41 sensor');
sensorErrorBrokenSBE41.tech{end}.shortSensorName = 'Ctd';
   
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorBrokenDO = init_basic_struct;
sensorErrorBrokenDO.pattern = 'DO broken';
sensorErrorBrokenDO.count = 0;

sensorErrorBrokenDO.id{end+1} = 1;
sensorErrorBrokenDO.name{end+1} = 'BROKEN alarm for DO sensor';
sensorErrorBrokenDO.tech{end+1} = get_cts5_tech_data_init_struct(230, 'BROKEN alarm for DO sensor');
sensorErrorBrokenDO.tech{end}.shortSensorName = 'Optode';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorBrokenOCR = init_basic_struct;
sensorErrorBrokenOCR.pattern = 'OCR broken';
sensorErrorBrokenOCR.count = 0;

sensorErrorBrokenOCR.id{end+1} = 1;
sensorErrorBrokenOCR.name{end+1} = 'BROKEN alarm for OCR sensor';
sensorErrorBrokenOCR.tech{end+1} = get_cts5_tech_data_init_struct(230, 'BROKEN alarm for OCR sensor');
sensorErrorBrokenOCR.tech{end}.shortSensorName = 'Ocr';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorBrokenECO = init_basic_struct;
sensorErrorBrokenECO.pattern = 'ECO broken';
sensorErrorBrokenECO.count = 0;

sensorErrorBrokenECO.id{end+1} = 1;
sensorErrorBrokenECO.name{end+1} = 'BROKEN alarm for ECO sensor';
sensorErrorBrokenECO.tech{end+1} = get_cts5_tech_data_init_struct(230, 'BROKEN alarm for ECO sensor');
sensorErrorBrokenECO.tech{end}.shortSensorName = 'Eco';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorBrokenCROVER = init_basic_struct;
sensorErrorBrokenCROVER.pattern = 'CROVER broken';
sensorErrorBrokenCROVER.count = 0;

sensorErrorBrokenCROVER.id{end+1} = 1;
sensorErrorBrokenCROVER.name{end+1} = 'BROKEN alarm for CROVER sensor';
sensorErrorBrokenCROVER.tech{end+1} = get_cts5_tech_data_init_struct(230, 'BROKEN alarm for CROVER sensor');
sensorErrorBrokenCROVER.tech{end}.shortSensorName = 'Crover';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorBrokenSBEPH = init_basic_struct;
sensorErrorBrokenSBEPH.pattern = 'SBEPH broken';
sensorErrorBrokenSBEPH.count = 0;

sensorErrorBrokenSBEPH.id{end+1} = 1;
sensorErrorBrokenSBEPH.name{end+1} = 'BROKEN alarm for SBEPH sensor';
sensorErrorBrokenSBEPH.tech{end+1} = get_cts5_tech_data_init_struct(230, 'BROKEN alarm for SBEPH sensor');
sensorErrorBrokenSBEPH.tech{end}.shortSensorName = 'Sfet';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorBrokenSUNA = init_basic_struct;
sensorErrorBrokenSUNA.pattern = 'SUNA broken';
sensorErrorBrokenSUNA.count = 0;

sensorErrorBrokenSUNA.id{end+1} = 1;
sensorErrorBrokenSUNA.name{end+1} = 'BROKEN alarm for SUNA sensor';
sensorErrorBrokenSUNA.tech{end+1} = get_cts5_tech_data_init_struct(230, 'BROKEN alarm for SUNA sensor');
sensorErrorBrokenSUNA.tech{end}.shortSensorName = 'Suna';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorBrokenUVP6 = init_basic_struct;
sensorErrorBrokenUVP6.pattern = 'UVP6 broken';
sensorErrorBrokenUVP6.count = 0;

sensorErrorBrokenUVP6.id{end+1} = 1;
sensorErrorBrokenUVP6.name{end+1} = 'BROKEN alarm for UVP6 sensor';
sensorErrorBrokenUVP6.tech{end+1} = get_cts5_tech_data_init_struct(230, 'BROKEN alarm for UVP6 sensor');
sensorErrorBrokenUVP6.tech{end}.shortSensorName = 'Uvp';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorBrokenRAMSES = init_basic_struct;
sensorErrorBrokenRAMSES.pattern = 'RAMSES broken';
sensorErrorBrokenRAMSES.count = 0;

sensorErrorBrokenRAMSES.id{end+1} = 1;
sensorErrorBrokenRAMSES.name{end+1} = 'BROKEN alarm for RAMSES sensor';
sensorErrorBrokenRAMSES.tech{end+1} = get_cts5_tech_data_init_struct(230, 'BROKEN alarm for RAMSES sensor');
sensorErrorBrokenRAMSES.tech{end}.shortSensorName = 'Ramses';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorBrokenRAMSES2 = init_basic_struct;
sensorErrorBrokenRAMSES2.pattern = 'RAMSES2 broken';
sensorErrorBrokenRAMSES2.count = 0;

sensorErrorBrokenRAMSES2.id{end+1} = 1;
sensorErrorBrokenRAMSES2.name{end+1} = 'BROKEN alarm for RAMSES2 sensor';
sensorErrorBrokenRAMSES2.tech{end+1} = get_cts5_tech_data_init_struct(230, 'BROKEN alarm for RAMSES2 sensor');
sensorErrorBrokenRAMSES2.tech{end}.shortSensorName = 'Ramses2';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorBrokenOPUS = init_basic_struct;
sensorErrorBrokenOPUS.pattern = 'OPUS broken';
sensorErrorBrokenOPUS.count = 0;

sensorErrorBrokenOPUS.id{end+1} = 1;
sensorErrorBrokenOPUS.name{end+1} = 'BROKEN alarm for OPUS sensor';
sensorErrorBrokenOPUS.tech{end+1} = get_cts5_tech_data_init_struct(230, 'BROKEN alarm for OPUS sensor');
sensorErrorBrokenOPUS.tech{end}.shortSensorName = 'Opus';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorBrokenMPE = init_basic_struct;
sensorErrorBrokenMPE.pattern = 'MPE broken';
sensorErrorBrokenMPE.count = 0;

sensorErrorBrokenMPE.id{end+1} = 1;
sensorErrorBrokenMPE.name{end+1} = 'BROKEN alarm for MPE sensor';
sensorErrorBrokenMPE.tech{end+1} = get_cts5_tech_data_init_struct(230, 'BROKEN alarm for MPE sensor');
sensorErrorBrokenMPE.tech{end}.shortSensorName = 'Mpe';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorBrokenHYDROC = init_basic_struct;
sensorErrorBrokenHYDROC.pattern = 'HYDROC broken';
sensorErrorBrokenHYDROC.count = 0;

sensorErrorBrokenHYDROC.id{end+1} = 1;
sensorErrorBrokenHYDROC.name{end+1} = 'BROKEN alarm for HYDROC sensor';
sensorErrorBrokenHYDROC.tech{end+1} = get_cts5_tech_data_init_struct(230, 'BROKEN alarm for HYDROC sensor');
sensorErrorBrokenHYDROC.tech{end}.shortSensorName = 'Hydroc';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorBrokenIMU = init_basic_struct;
sensorErrorBrokenIMU.pattern = 'IMU broken';
sensorErrorBrokenIMU.count = 0;

sensorErrorBrokenIMU.id{end+1} = 1;
sensorErrorBrokenIMU.name{end+1} = 'BROKEN alarm for IMU sensor';
sensorErrorBrokenIMU.tech{end+1} = get_cts5_tech_data_init_struct(230, 'BROKEN alarm for IMU sensor');
sensorErrorBrokenIMU.tech{end}.shortSensorName = 'Imu';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorBrokenPAL = init_basic_struct;
sensorErrorBrokenPAL.pattern = 'PAL broken';
sensorErrorBrokenPAL.count = 0;

sensorErrorBrokenPAL.id{end+1} = 1;
sensorErrorBrokenPAL.name{end+1} = 'BROKEN alarm for PAL sensor';
sensorErrorBrokenPAL.tech{end+1} = get_cts5_tech_data_init_struct(230, 'BROKEN alarm for PAL sensor');
sensorErrorBrokenPAL.tech{end}.shortSensorName = 'Pal';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorBrokenTRIDENTE = init_basic_struct;
sensorErrorBrokenTRIDENTE.pattern = 'TRIDENTE broken';
sensorErrorBrokenTRIDENTE.count = 0;

sensorErrorBrokenTRIDENTE.id{end+1} = 1;
sensorErrorBrokenTRIDENTE.name{end+1} = 'BROKEN alarm for TRIDENTE sensor';
sensorErrorBrokenTRIDENTE.tech{end+1} = get_cts5_tech_data_init_struct(230, 'BROKEN alarm for TRIDENTE sensor');
sensorErrorBrokenTRIDENTE.tech{end}.shortSensorName = 'Tridente';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% TO BE IMPLEMENT WHEN THE ALARM WILL BE RAISED
% sensorErrorSequenceHYDROC = init_basic_struct;
% sensorErrorSequenceHYDROC.pattern = 'HYDROC sequence (%x)';
% sensorErrorSequenceHYDROC.count = 1;
% sensorErrorSequenceHYDROC.id{end+1} = 1;
% sensorErrorSequenceHYDROC.name{end+1} = 'SEQUENCE ERROR alarm for HYDROC sensor (identification of failure when sending a command to HYDROC sensor)';
% sensorErrorSequenceHYDROC.fmt{end+1} = '%d';
% sensorErrorSequenceHYDROC.tech{end+1} = get_cts5_tech_data_init_struct(253, 'SEQUENCE ERROR alarm for HYDROC sensor (identification of failure when sending a command to HYDROC sensor)');
% sensorErrorSequenceHYDROC.tech{end}.shortSensorName = 'Hydroc';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorDataSizeSBE41 = init_basic_struct;
sensorErrorDataSizeSBE41.pattern = 'SBE41 size (%f KB)';
sensorErrorDataSizeSBE41.count = 1;

sensorErrorDataSizeSBE41.id{end+1} = 1;
sensorErrorDataSizeSBE41.name{end+1} = 'DATA SIZE alarm for SBE41 sensor (KB)';
sensorErrorDataSizeSBE41.fmt{end+1} = '%g';
sensorErrorDataSizeSBE41.tech{end+1} = get_cts5_tech_data_init_struct(231, 'DATA SIZE alarm for SBE41 sensor (KB)');
sensorErrorDataSizeSBE41.tech{end}.shortSensorName = 'Ctd';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorDataSizeDO = init_basic_struct;
sensorErrorDataSizeDO.pattern = 'DO size (%f KB)';
sensorErrorDataSizeDO.count = 1;

sensorErrorDataSizeDO.id{end+1} = 1;
sensorErrorDataSizeDO.name{end+1} = 'DATA SIZE alarm for DO sensor (KB)';
sensorErrorDataSizeDO.fmt{end+1} = '%g';
sensorErrorDataSizeDO.tech{end+1} = get_cts5_tech_data_init_struct(231, 'DATA SIZE alarm for DO sensor (KB)');
sensorErrorDataSizeDO.tech{end}.shortSensorName = 'Optode';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorDataSizeOCR = init_basic_struct;
sensorErrorDataSizeOCR.pattern = 'OCR size (%f KB)';
sensorErrorDataSizeOCR.count = 1;

sensorErrorDataSizeOCR.id{end+1} = 1;
sensorErrorDataSizeOCR.name{end+1} = 'DATA SIZE alarm for OCR sensor (KB)';
sensorErrorDataSizeOCR.fmt{end+1} = '%g';
sensorErrorDataSizeOCR.tech{end+1} = get_cts5_tech_data_init_struct(231, 'DATA SIZE alarm for OCR sensor (KB)');
sensorErrorDataSizeOCR.tech{end}.shortSensorName = 'Ocr';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorDataSizeECO = init_basic_struct;
sensorErrorDataSizeECO.pattern = 'ECO size (%f KB)';
sensorErrorDataSizeECO.count = 1;

sensorErrorDataSizeECO.id{end+1} = 1;
sensorErrorDataSizeECO.name{end+1} = 'DATA SIZE alarm for ECO sensor (KB)';
sensorErrorDataSizeECO.fmt{end+1} = '%g';
sensorErrorDataSizeECO.tech{end+1} = get_cts5_tech_data_init_struct(231, 'DATA SIZE alarm for ECO sensor (KB)');
sensorErrorDataSizeECO.tech{end}.shortSensorName = 'Eco';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorDataSizeCROVER = init_basic_struct;
sensorErrorDataSizeCROVER.pattern = 'CROVER size (%f KB)';
sensorErrorDataSizeCROVER.count = 1;

sensorErrorDataSizeCROVER.id{end+1} = 1;
sensorErrorDataSizeCROVER.name{end+1} = 'DATA SIZE alarm for CROVER sensor (KB)';
sensorErrorDataSizeCROVER.fmt{end+1} = '%g';
sensorErrorDataSizeCROVER.tech{end+1} = get_cts5_tech_data_init_struct(231, 'DATA SIZE alarm for CROVER sensor (KB)');
sensorErrorDataSizeCROVER.tech{end}.shortSensorName = 'Crover';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorDataSizeSBEPH = init_basic_struct;
sensorErrorDataSizeSBEPH.pattern = 'SBEPH size (%f KB)';
sensorErrorDataSizeSBEPH.count = 1;

sensorErrorDataSizeSBEPH.id{end+1} = 1;
sensorErrorDataSizeSBEPH.name{end+1} = 'DATA SIZE alarm for SBEPH sensor (KB)';
sensorErrorDataSizeSBEPH.fmt{end+1} = '%g';
sensorErrorDataSizeSBEPH.tech{end+1} = get_cts5_tech_data_init_struct(231, 'DATA SIZE alarm for SBEPH sensor (KB)');
sensorErrorDataSizeSBEPH.tech{end}.shortSensorName = 'Sfet';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorDataSizeSUNA = init_basic_struct;
sensorErrorDataSizeSUNA.pattern = 'SUNA size (%f KB)';
sensorErrorDataSizeSUNA.count = 1;

sensorErrorDataSizeSUNA.id{end+1} = 1;
sensorErrorDataSizeSUNA.name{end+1} = 'DATA SIZE alarm for SUNA sensor (KB)';
sensorErrorDataSizeSUNA.fmt{end+1} = '%g';
sensorErrorDataSizeSUNA.tech{end+1} = get_cts5_tech_data_init_struct(231, 'DATA SIZE alarm for SUNA sensor (KB)');
sensorErrorDataSizeSUNA.tech{end}.shortSensorName = 'Suna';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorDataSizeUvp6Lpm = init_basic_struct;
sensorErrorDataSizeUvp6Lpm.pattern = 'UVP6-LPM size (%f KB)';
sensorErrorDataSizeUvp6Lpm.count = 1;

sensorErrorDataSizeUvp6Lpm.id{end+1} = 1;
sensorErrorDataSizeUvp6Lpm.name{end+1} = 'DATA SIZE alarm for UVP6-LPM sensor (KB)';
sensorErrorDataSizeUvp6Lpm.fmt{end+1} = '%g';
sensorErrorDataSizeUvp6Lpm.tech{end+1} = get_cts5_tech_data_init_struct(231, 'DATA SIZE alarm for UVP6-LPM sensor (KB)');
sensorErrorDataSizeUvp6Lpm.tech{end}.shortSensorName = 'UvpLpm';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorDataSizeUvp6Txo = init_basic_struct;
sensorErrorDataSizeUvp6Txo.pattern = 'UVP6-TXO size (%f KB)';
sensorErrorDataSizeUvp6Txo.count = 1;

sensorErrorDataSizeUvp6Txo.id{end+1} = 1;
sensorErrorDataSizeUvp6Txo.name{end+1} = 'DATA SIZE alarm for UVP6-TXO sensor (KB)';
sensorErrorDataSizeUvp6Txo.fmt{end+1} = '%g';
sensorErrorDataSizeUvp6Txo.tech{end+1} = get_cts5_tech_data_init_struct(231, 'DATA SIZE alarm for UVP6-TXO sensor (KB)');
sensorErrorDataSizeUvp6Txo.tech{end}.shortSensorName = 'UvpTxo';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorDataSizeUvp6Blk = init_basic_struct;
sensorErrorDataSizeUvp6Blk.pattern = 'UVP6-BLK size (%f KB)';
sensorErrorDataSizeUvp6Blk.count = 1;

sensorErrorDataSizeUvp6Blk.id{end+1} = 1;
sensorErrorDataSizeUvp6Blk.name{end+1} = 'DATA SIZE alarm for UVP6-BLK sensor (KB)';
sensorErrorDataSizeUvp6Blk.fmt{end+1} = '%g';
sensorErrorDataSizeUvp6Blk.tech{end+1} = get_cts5_tech_data_init_struct(231, 'DATA SIZE alarm for UVP6-BLK sensor (KB)');
sensorErrorDataSizeUvp6Blk.tech{end}.shortSensorName = 'UvpBlk';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorDataSizeRAMSES = init_basic_struct;
sensorErrorDataSizeRAMSES.pattern = 'RAMSES size (%f KB)';
sensorErrorDataSizeRAMSES.count = 1;

sensorErrorDataSizeRAMSES.id{end+1} = 1;
sensorErrorDataSizeRAMSES.name{end+1} = 'DATA SIZE alarm for RAMSES sensor (KB)';
sensorErrorDataSizeRAMSES.fmt{end+1} = '%g';
sensorErrorDataSizeRAMSES.tech{end+1} = get_cts5_tech_data_init_struct(231, 'DATA SIZE alarm for RAMSES sensor (KB)');
sensorErrorDataSizeRAMSES.tech{end}.shortSensorName = 'Ramses';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorDataSizeRAMSES2 = init_basic_struct;
sensorErrorDataSizeRAMSES2.pattern = 'RAMSES2 size (%f KB)';
sensorErrorDataSizeRAMSES2.count = 1;

sensorErrorDataSizeRAMSES2.id{end+1} = 1;
sensorErrorDataSizeRAMSES2.name{end+1} = 'DATA SIZE alarm for RAMSES2 sensor (KB)';
sensorErrorDataSizeRAMSES2.fmt{end+1} = '%g';
sensorErrorDataSizeRAMSES2.tech{end+1} = get_cts5_tech_data_init_struct(231, 'DATA SIZE alarm for RAMSES2 sensor (KB)');
sensorErrorDataSizeRAMSES2.tech{end}.shortSensorName = 'Ramses2';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorDataSizeOpusLgt = init_basic_struct;
sensorErrorDataSizeOpusLgt.pattern = 'OPUS-LGT size (%f KB)';
sensorErrorDataSizeOpusLgt.count = 1;

sensorErrorDataSizeOpusLgt.id{end+1} = 1;
sensorErrorDataSizeOpusLgt.name{end+1} = 'DATA SIZE alarm for OPUS-LGT sensor (KB)';
sensorErrorDataSizeOpusLgt.fmt{end+1} = '%g';
sensorErrorDataSizeOpusLgt.tech{end+1} = get_cts5_tech_data_init_struct(231, 'DATA SIZE alarm for OPUS-LGT sensor (KB)');
sensorErrorDataSizeOpusLgt.tech{end}.shortSensorName = 'OpusLgt';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorDataSizeOpusBlk = init_basic_struct;
sensorErrorDataSizeOpusBlk.pattern = 'OPUS-BLK size (%f KB)';
sensorErrorDataSizeOpusBlk.count = 1;

sensorErrorDataSizeOpusBlk.id{end+1} = 1;
sensorErrorDataSizeOpusBlk.name{end+1} = 'DATA SIZE alarm for OPUS-BLK sensor (KB)';
sensorErrorDataSizeOpusBlk.fmt{end+1} = '%g';
sensorErrorDataSizeOpusBlk.tech{end+1} = get_cts5_tech_data_init_struct(231, 'DATA SIZE alarm for OPUS-BLK sensor (KB)');
sensorErrorDataSizeOpusBlk.tech{end}.shortSensorName = 'OpusBlk';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorDataSizeMPE = init_basic_struct;
sensorErrorDataSizeMPE.pattern = 'MPE size (%f KB)';
sensorErrorDataSizeMPE.count = 1;

sensorErrorDataSizeMPE.id{end+1} = 1;
sensorErrorDataSizeMPE.name{end+1} = 'DATA SIZE alarm for MPE sensor (KB)';
sensorErrorDataSizeMPE.fmt{end+1} = '%g';
sensorErrorDataSizeMPE.tech{end+1} = get_cts5_tech_data_init_struct(231, 'DATA SIZE alarm for MPE sensor (KB)');
sensorErrorDataSizeMPE.tech{end}.shortSensorName = 'Mpe';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorDataSizeHYDROC = init_basic_struct;
sensorErrorDataSizeHYDROC.pattern = 'HYDROC size (%f KB)';
sensorErrorDataSizeHYDROC.count = 1;

sensorErrorDataSizeHYDROC.id{end+1} = 1;
sensorErrorDataSizeHYDROC.name{end+1} = 'DATA SIZE alarm for HYDROC sensor (KB)';
sensorErrorDataSizeHYDROC.fmt{end+1} = '%g';
sensorErrorDataSizeHYDROC.tech{end+1} = get_cts5_tech_data_init_struct(231, 'DATA SIZE alarm for HYDROC sensor (KB)');
sensorErrorDataSizeHYDROC.tech{end}.shortSensorName = 'Hydroc';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorDataSizeIMU = init_basic_struct;
sensorErrorDataSizeIMU.pattern = 'IMU size (%f KB)';
sensorErrorDataSizeIMU.count = 1;

sensorErrorDataSizeIMU.id{end+1} = 1;
sensorErrorDataSizeIMU.name{end+1} = 'DATA SIZE alarm for IMU sensor (KB)';
sensorErrorDataSizeIMU.fmt{end+1} = '%g';
sensorErrorDataSizeIMU.tech{end+1} = get_cts5_tech_data_init_struct(231, 'DATA SIZE alarm for IMU sensor (KB)');
sensorErrorDataSizeIMU.tech{end}.shortSensorName = 'Imu';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorDataSizePAL = init_basic_struct;
sensorErrorDataSizePAL.pattern = 'PAL size (%f KB)';
sensorErrorDataSizePAL.count = 1;

sensorErrorDataSizePAL.id{end+1} = 1;
sensorErrorDataSizePAL.name{end+1} = 'DATA SIZE alarm for PAL sensor (KB)';
sensorErrorDataSizePAL.fmt{end+1} = '%g';
sensorErrorDataSizePAL.tech{end+1} = get_cts5_tech_data_init_struct(231, 'DATA SIZE alarm for PAL sensor (KB)');
sensorErrorDataSizePAL.tech{end}.shortSensorName = 'Pal';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sensorErrorDataSizeTRIDENTE = init_basic_struct;
sensorErrorDataSizeTRIDENTE.pattern = 'TRIDENTE size (%f KB)';
sensorErrorDataSizeTRIDENTE.count = 1;

sensorErrorDataSizeTRIDENTE.id{end+1} = 1;
sensorErrorDataSizeTRIDENTE.name{end+1} = 'DATA SIZE alarm for TRIDENTE sensor (KB)';
sensorErrorDataSizeTRIDENTE.fmt{end+1} = '%g';
sensorErrorDataSizeTRIDENTE.tech{end+1} = get_cts5_tech_data_init_struct(231, 'DATA SIZE alarm for TRIDENTE sensor (KB)');
sensorErrorDataSizeTRIDENTE.tech{end}.shortSensorName = 'Tridente';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
o_techInfoStruct.ALARM = [];
o_techInfoStruct.ALARM{end+1} = alarmPowerOn;
o_techInfoStruct.ALARM{end+1} = alarmInvalidConfig;
o_techInfoStruct.ALARM{end+1} = alarmHeavyFloat;
o_techInfoStruct.ALARM{end+1} = alarmLightFloat;
o_techInfoStruct.ALARM{end+1} = alarmSelfTest;
o_techInfoStruct.ALARM{end+1} = alarmLowBatt;
o_techInfoStruct.ALARM{end+1} = alarmLowBattPeak;
o_techInfoStruct.ALARM{end+1} = alarmLowExternalPres;
o_techInfoStruct.ALARM{end+1} = alarmHighExternalPres;
o_techInfoStruct.ALARM{end+1} = alarmExternalPresFault;
o_techInfoStruct.ALARM{end+1} = alarmExternalPresBroken;
o_techInfoStruct.ALARM{end+1} = alarmFloatSpeed;
o_techInfoStruct.ALARM{end+1} = alarmHighInternalPres;
o_techInfoStruct.ALARM{end+1} = alarmWaterInside;
o_techInfoStruct.ALARM{end+1} = alarmGroundingDescToPark;
o_techInfoStruct.ALARM{end+1} = alarmGroundingDescToParkI;
o_techInfoStruct.ALARM{end+1} = alarmGroundingParkDrift;
o_techInfoStruct.ALARM{end+1} = alarmGroundingDescToProf;
o_techInfoStruct.ALARM{end+1} = alarmGroundingProfDrift;
o_techInfoStruct.ALARM{end+1} = alarmHanging;
o_techInfoStruct.ALARM{end+1} = alarmBraking;
o_techInfoStruct.ALARM{end+1} = alarmSystem;
o_techInfoStruct.ALARM{end+1} = alarmPayload;
o_techInfoStruct.ALARM{end+1} = alarmGps;
o_techInfoStruct.ALARM{end+1} = alarmHydraulic;
o_techInfoStruct.ALARM{end+1} = alarmADC;
o_techInfoStruct.ALARM{end+1} = alarmFile;
o_techInfoStruct.ALARM{end+1} = alarmRTC;
o_techInfoStruct.ALARM{end+1} = alarmPresSwitch;
o_techInfoStruct.ALARM{end+1} = alarmEMAP;
o_techInfoStruct.ALARM{end+1} = alarmUSEA;
o_techInfoStruct.ALARM{end+1} = alarmIceIsa;
o_techInfoStruct.ALARM{end+1} = alarmIceCollision;
o_techInfoStruct.ALARM{end+1} = alarmIceAbort;
o_techInfoStruct.ALARM{end+1} = alarmIceCover;
o_techInfoStruct.ALARM{end+1} = alarmIcePeriod;
o_techInfoStruct.ALARM{end+1} = alarmEventDrivenAbort;
o_techInfoStruct.ALARM{end+1} = alarmEventDrivenMission;
o_techInfoStruct.ALARM{end+1} = alarmEventDrivenRain;
o_techInfoStruct.ALARM{end+1} = alarmEventDrivenWind;
o_techInfoStruct.ALARM{end+1} = alarmEventDrivenBackscatter;
o_techInfoStruct.ALARM{end+1} = alarmEOL;
o_techInfoStruct.ALARM{end+1} = alarmRescue;
o_techInfoStruct.ALARM{end+1} = alarmFeedback;
o_techInfoStruct.ALARM{end+1} = sensorErrorBadValueSBE41;
o_techInfoStruct.ALARM{end+1} = sensorErrorBadValueDO;
o_techInfoStruct.ALARM{end+1} = sensorErrorBadValueOCR;
o_techInfoStruct.ALARM{end+1} = sensorErrorBadValueECO;
o_techInfoStruct.ALARM{end+1} = sensorErrorBadValueCROVER;
o_techInfoStruct.ALARM{end+1} = sensorErrorBadValueSBEPH;
o_techInfoStruct.ALARM{end+1} = sensorErrorBadValueSUNA;
o_techInfoStruct.ALARM{end+1} = sensorErrorBadValueUVP6;
o_techInfoStruct.ALARM{end+1} = sensorErrorBadValueRAMSES;
o_techInfoStruct.ALARM{end+1} = sensorErrorBadValueRAMSES2;
o_techInfoStruct.ALARM{end+1} = sensorErrorBadValueOPUS;
o_techInfoStruct.ALARM{end+1} = sensorErrorBadValueMPE;
o_techInfoStruct.ALARM{end+1} = sensorErrorBadValueHYDROC;
o_techInfoStruct.ALARM{end+1} = sensorErrorBadValueIMU;
o_techInfoStruct.ALARM{end+1} = sensorErrorBadValuePAL;
o_techInfoStruct.ALARM{end+1} = sensorErrorBadValueTRIDENTE;
o_techInfoStruct.ALARM{end+1} = sensorErrorNoReplySBE41;
o_techInfoStruct.ALARM{end+1} = sensorErrorNoReplyDO;
o_techInfoStruct.ALARM{end+1} = sensorErrorNoReplyOCR;
o_techInfoStruct.ALARM{end+1} = sensorErrorNoReplyECO;
o_techInfoStruct.ALARM{end+1} = sensorErrorNoReplyCROVER;
o_techInfoStruct.ALARM{end+1} = sensorErrorNoReplySBEPH;
o_techInfoStruct.ALARM{end+1} = sensorErrorNoReplySUNA;
o_techInfoStruct.ALARM{end+1} = sensorErrorNoReplyUVP6;
o_techInfoStruct.ALARM{end+1} = sensorErrorNoReplyRAMSES;
o_techInfoStruct.ALARM{end+1} = sensorErrorNoReplyRAMSES2;
o_techInfoStruct.ALARM{end+1} = sensorErrorNoReplyOPUS;
o_techInfoStruct.ALARM{end+1} = sensorErrorNoReplyMPE;
o_techInfoStruct.ALARM{end+1} = sensorErrorNoReplyHYDROC;
o_techInfoStruct.ALARM{end+1} = sensorErrorNoReplyIMU;
o_techInfoStruct.ALARM{end+1} = sensorErrorNoReplyPAL;
o_techInfoStruct.ALARM{end+1} = sensorErrorNoReplyTRIDENTE;
o_techInfoStruct.ALARM{end+1} = sensorErrorBrokenSBE41;
o_techInfoStruct.ALARM{end+1} = sensorErrorBrokenDO;
o_techInfoStruct.ALARM{end+1} = sensorErrorBrokenOCR;
o_techInfoStruct.ALARM{end+1} = sensorErrorBrokenECO;
o_techInfoStruct.ALARM{end+1} = sensorErrorBrokenCROVER;
o_techInfoStruct.ALARM{end+1} = sensorErrorBrokenSBEPH;
o_techInfoStruct.ALARM{end+1} = sensorErrorBrokenSUNA;
o_techInfoStruct.ALARM{end+1} = sensorErrorBrokenUVP6;
o_techInfoStruct.ALARM{end+1} = sensorErrorBrokenRAMSES;
o_techInfoStruct.ALARM{end+1} = sensorErrorBrokenRAMSES2;
o_techInfoStruct.ALARM{end+1} = sensorErrorBrokenOPUS;
o_techInfoStruct.ALARM{end+1} = sensorErrorBrokenMPE;
o_techInfoStruct.ALARM{end+1} = sensorErrorBrokenHYDROC;
o_techInfoStruct.ALARM{end+1} = sensorErrorBrokenIMU;
o_techInfoStruct.ALARM{end+1} = sensorErrorBrokenPAL;
o_techInfoStruct.ALARM{end+1} = sensorErrorBrokenTRIDENTE;
% o_techInfoStruct.ALARM{end+1} = sensorErrorSequenceHYDROC;
o_techInfoStruct.ALARM{end+1} = sensorErrorDataSizeSBE41;
o_techInfoStruct.ALARM{end+1} = sensorErrorDataSizeDO;
o_techInfoStruct.ALARM{end+1} = sensorErrorDataSizeOCR;
o_techInfoStruct.ALARM{end+1} = sensorErrorDataSizeECO;
o_techInfoStruct.ALARM{end+1} = sensorErrorDataSizeCROVER;
o_techInfoStruct.ALARM{end+1} = sensorErrorDataSizeSBEPH;
o_techInfoStruct.ALARM{end+1} = sensorErrorDataSizeSUNA;
o_techInfoStruct.ALARM{end+1} = sensorErrorDataSizeUvp6Lpm;
o_techInfoStruct.ALARM{end+1} = sensorErrorDataSizeUvp6Txo;
o_techInfoStruct.ALARM{end+1} = sensorErrorDataSizeUvp6Blk;
o_techInfoStruct.ALARM{end+1} = sensorErrorDataSizeRAMSES;
o_techInfoStruct.ALARM{end+1} = sensorErrorDataSizeOpusLgt;
o_techInfoStruct.ALARM{end+1} = sensorErrorDataSizeOpusBlk;
o_techInfoStruct.ALARM{end+1} = sensorErrorDataSizeMPE;
o_techInfoStruct.ALARM{end+1} = sensorErrorDataSizeHYDROC;
o_techInfoStruct.ALARM{end+1} = sensorErrorDataSizeIMU;
o_techInfoStruct.ALARM{end+1} = sensorErrorDataSizePAL;
o_techInfoStruct.ALARM{end+1} = sensorErrorDataSizeTRIDENTE;
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
countersSUNA = init_basic_struct;
countersSUNA.pattern = 'Counters=%u/%u/%u';
countersSUNA.count = 3;

countersSUNA.id{end+1} = 1;
countersSUNA.name{end+1} = 'number of SUNA samples';
countersSUNA.fmt{end+1} = '%d';
countersSUNA.tech{end+1} = get_cts5_tech_data_init_struct(233, 'Number of SUNA samples');
countersSUNA.tech{end}.shortSensorName = 'Suna';

countersSUNA.id{end+1} = 2;
countersSUNA.name{end+1} = 'number of SUNA power cycles';
countersSUNA.fmt{end+1} = '%d';
countersSUNA.tech{end+1} = get_cts5_tech_data_init_struct(234, 'Number of SUNA power cycles');
countersSUNA.tech{end}.shortSensorName = 'Suna';

countersSUNA.id{end+1} = 3;
countersSUNA.name{end+1} = 'number of SUNA errors';
countersSUNA.fmt{end+1} = '%d';
countersSUNA.tech{end+1} = get_cts5_tech_data_init_struct(235, 'Number of SUNA errors');
countersSUNA.tech{end}.shortSensorName = 'Suna';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
powerSupplySUNA = init_basic_struct;
powerSupplySUNA.pattern = 'Power supply=%f V/%f A';
powerSupplySUNA.count = 2;

powerSupplySUNA.id{end+1} = 1;
powerSupplySUNA.name{end+1} = 'SUNA power supply voltage';
powerSupplySUNA.fmt{end+1} = '%g';
powerSupplySUNA.tech{end+1} = get_cts5_tech_data_init_struct(236, 'SUNA power supply (voltage)');
powerSupplySUNA.tech{end}.shortSensorName = 'Suna';

powerSupplySUNA.id{end+1} = 2;
powerSupplySUNA.name{end+1} = 'SUNA power supply current';
powerSupplySUNA.fmt{end+1} = '%g';
powerSupplySUNA.tech{end+1} = get_cts5_tech_data_init_struct(237, 'SUNA power supply (current)');
powerSupplySUNA.tech{end}.shortSensorName = 'Suna';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
o_techInfoStruct.SENSOR_SUNA = [];
o_techInfoStruct.SENSOR_SUNA{end+1} = countersSUNA;
o_techInfoStruct.SENSOR_SUNA{end+1} = powerSupplySUNA;
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
firstAscentFrameSBEPH = init_basic_struct;
firstAscentFrameSBEPH.pattern = 'First=%f/%f/%f/%f at %f dbar';
firstAscentFrameSBEPH.count = 5;

firstAscentFrameSBEPH.id{end+1} = 1;
firstAscentFrameSBEPH.name{end+1} = 'Vref measurement value of SBEPH first ascent frame';
firstAscentFrameSBEPH.fmt{end+1} = '%g';
firstAscentFrameSBEPH.tech{end+1} = get_cts5_tech_data_init_struct(240, 'Vref measurement value of SBEPH first ascent frame');
firstAscentFrameSBEPH.tech{end}.shortSensorName = 'Sfet';

firstAscentFrameSBEPH.id{end+1} = 2;
firstAscentFrameSBEPH.name{end+1} = 'Vk measurement value of SBEPH first ascent frame';
firstAscentFrameSBEPH.fmt{end+1} = '%g';
firstAscentFrameSBEPH.tech{end+1} = get_cts5_tech_data_init_struct(241, 'Vk measurement value of SBEPH first ascent frame');
firstAscentFrameSBEPH.tech{end}.shortSensorName = 'Sfet';

firstAscentFrameSBEPH.id{end+1} = 3;
firstAscentFrameSBEPH.name{end+1} = 'Lk measurement value of SBEPH first ascent frame';
firstAscentFrameSBEPH.fmt{end+1} = '%g';
firstAscentFrameSBEPH.tech{end+1} = get_cts5_tech_data_init_struct(242, 'Lk measurement value of SBEPH first ascent frame');
firstAscentFrameSBEPH.tech{end}.shortSensorName = 'Sfet';

firstAscentFrameSBEPH.id{end+1} = 4;
firstAscentFrameSBEPH.name{end+1} = 'Lb measurement value of SBEPH first ascent frame';
firstAscentFrameSBEPH.fmt{end+1} = '%g';
firstAscentFrameSBEPH.tech{end+1} = get_cts5_tech_data_init_struct(243, 'Lb measurement value of SBEPH first ascent frame');
firstAscentFrameSBEPH.tech{end}.shortSensorName = 'Sfet';

firstAscentFrameSBEPH.id{end+1} = 5;
firstAscentFrameSBEPH.name{end+1} = 'PRES measurement value of SBEPH first ascent frame';
firstAscentFrameSBEPH.fmt{end+1} = '%g';
firstAscentFrameSBEPH.tech{end+1} = get_cts5_tech_data_init_struct(239, 'PRES measurement value of SBEPH first ascent frame');
firstAscentFrameSBEPH.tech{end}.shortSensorName = 'Sfet';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
lastAscentFrameSBEPH = init_basic_struct;
lastAscentFrameSBEPH.pattern = 'Last=%f/%f/%f/%f at %f dbar';
lastAscentFrameSBEPH.count = 5;

lastAscentFrameSBEPH.id{end+1} = 1;
lastAscentFrameSBEPH.name{end+1} = 'Vref measurement value of SBEPH last ascent frame';
lastAscentFrameSBEPH.fmt{end+1} = '%g';
lastAscentFrameSBEPH.tech{end+1} = get_cts5_tech_data_init_struct(245, 'Vref measurement value of SBEPH last ascent frame');
lastAscentFrameSBEPH.tech{end}.shortSensorName = 'Sfet';

lastAscentFrameSBEPH.id{end+1} = 2;
lastAscentFrameSBEPH.name{end+1} = 'Vk measurement value of SBEPH last ascent frame';
lastAscentFrameSBEPH.fmt{end+1} = '%g';
lastAscentFrameSBEPH.tech{end+1} = get_cts5_tech_data_init_struct(246, 'Vk measurement value of SBEPH last ascent frame');
lastAscentFrameSBEPH.tech{end}.shortSensorName = 'Sfet';

lastAscentFrameSBEPH.id{end+1} = 3;
lastAscentFrameSBEPH.name{end+1} = 'Lk measurement value of SBEPH last ascent frame';
lastAscentFrameSBEPH.fmt{end+1} = '%g';
lastAscentFrameSBEPH.tech{end+1} = get_cts5_tech_data_init_struct(247, 'Lk measurement value of SBEPH last ascent frame');
lastAscentFrameSBEPH.tech{end}.shortSensorName = 'Sfet';

lastAscentFrameSBEPH.id{end+1} = 4;
lastAscentFrameSBEPH.name{end+1} = 'Lb measurement value of SBEPH last ascent frame';
lastAscentFrameSBEPH.fmt{end+1} = '%g';
lastAscentFrameSBEPH.tech{end+1} = get_cts5_tech_data_init_struct(248, 'Lb measurement value of SBEPH last ascent frame');
lastAscentFrameSBEPH.tech{end}.shortSensorName = 'Sfet';

lastAscentFrameSBEPH.id{end+1} = 5;
lastAscentFrameSBEPH.name{end+1} = 'PRES measurement value of SBEPH last ascent frame';
lastAscentFrameSBEPH.fmt{end+1} = '%g';
lastAscentFrameSBEPH.tech{end+1} = get_cts5_tech_data_init_struct(244, 'PRES measurement value of SBEPH last ascent frame');
lastAscentFrameSBEPH.tech{end}.shortSensorName = 'Sfet';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
o_techInfoStruct.SENSOR_SBEPH = [];
o_techInfoStruct.SENSOR_SBEPH{end+1} = firstAscentFrameSBEPH;
o_techInfoStruct.SENSOR_SBEPH{end+1} = lastAscentFrameSBEPH;
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
freeSpaceUVP6 = init_basic_struct;
freeSpaceUVP6.pattern = 'Available space=%f GB';
freeSpaceUVP6.count = 1;

freeSpaceUVP6.id{end+1} = 1;
freeSpaceUVP6.name{end+1} = 'available space for UVP6 sensor (GB)';
freeSpaceUVP6.fmt{end+1} = '%g';
freeSpaceUVP6.tech{end+1} = get_cts5_tech_data_init_struct(232, 'Available space for UVP6 sensor (GB)');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
o_techInfoStruct.SENSOR_UVP6 = [];
o_techInfoStruct.SENSOR_UVP6{end+1} = freeSpaceUVP6;
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
startFLTRIDER = init_basic_struct;
startFLTRIDER.pattern = 'UTC=%u-%u-%u %u:%u:%u Start=%f dbar';
startFLTRIDER.count = 7;

startFLTRIDER.id{end+1} = 1:6;
startFLTRIDER.func{end+1} = '@(x) datenum(sprintf(''%02d%02d%02d%02d%02d%02d'', x(1), x(2), x(3), x(4), x(5), x(6)), ''yymmddHHMMSS'') - g_decArgo_janFirst1950InMatlab';
startFLTRIDER.func1{end+1} = '@(x) adjust_time_cts5(x)';
startFLTRIDER.func2{end+1} = '@(x) julian_2_gregorian_dec_argo(x)';
startFLTRIDER.name{end+1} = 'FLTRIDER start date';
startFLTRIDER.fmt{end+1} = '%g';
startFLTRIDER.tech{end+1} = get_cts5_tech_data_init_struct(285, 'FLTRIDER start date');
startFLTRIDER.tech{end}.func = '@(x) format_date_yyyymmddhhmiss_dec_argo(x)';
startFLTRIDER.tech{end}.func1 = '@(x) adjust_time_cts5(x)';

startFLTRIDER.id{end+1} = 7;
startFLTRIDER.func{end+1} = [];
startFLTRIDER.func1{end+1} = [];
startFLTRIDER.func2{end+1} = [];
startFLTRIDER.name{end+1} = 'FLTRIDER start pressure (dbar)';
startFLTRIDER.fmt{end+1} = '%g';
startFLTRIDER.tech{end+1} = get_cts5_tech_data_init_struct(286, 'FLTRIDER start pressure (dbar)');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
stopFLTRIDER = init_basic_struct;
stopFLTRIDER.pattern = 'UTC=%u-%u-%u %u:%u:%u Stop';
stopFLTRIDER.count = 6;

stopFLTRIDER.id{end+1} = 1:6;
stopFLTRIDER.func{end+1} = '@(x) datenum(sprintf(''%02d%02d%02d%02d%02d%02d'', x(1), x(2), x(3), x(4), x(5), x(6)), ''yymmddHHMMSS'') - g_decArgo_janFirst1950InMatlab';
stopFLTRIDER.func1{end+1} = '@(x) adjust_time_cts5(x)';
stopFLTRIDER.func2{end+1} = '@(x) julian_2_gregorian_dec_argo(x)';
stopFLTRIDER.name{end+1} = 'FLTRIDER stop date';
stopFLTRIDER.fmt{end+1} = '%g';
stopFLTRIDER.tech{end+1} = get_cts5_tech_data_init_struct(287, 'FLTRIDER stop date');
stopFLTRIDER.tech{end}.func = '@(x) format_date_yyyymmddhhmiss_dec_argo(x)';
stopFLTRIDER.tech{end}.func1 = '@(x) adjust_time_cts5(x)';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
freeSpaceFLTRIDER = init_basic_struct;
freeSpaceFLTRIDER.pattern = 'Available space=%f GB';
freeSpaceFLTRIDER.count = 1;

freeSpaceFLTRIDER.id{end+1} = 1;
freeSpaceFLTRIDER.name{end+1} = 'available space for FLTRIDER sensor (GB)';
freeSpaceFLTRIDER.fmt{end+1} = '%g';
freeSpaceFLTRIDER.tech{end+1} = get_cts5_tech_data_init_struct(232, 'Available space for FLTRIDER sensor (GB)');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
o_techInfoStruct.SENSOR_FLTRIDER = [];
o_techInfoStruct.SENSOR_FLTRIDER{end+1} = startFLTRIDER;
o_techInfoStruct.SENSOR_FLTRIDER{end+1} = stopFLTRIDER;
o_techInfoStruct.SENSOR_FLTRIDER{end+1} = freeSpaceFLTRIDER;
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
energy = init_basic_struct;
energy.pattern = 'Vbatt peak min=%f V (%u dbar)';
energy.pattern = 'Consumption=%f Ah Battery=%f %%';
energy.count = 2;

energy.id{end+1} = 1;
energy.name{end+1} = 'total consumption during the profile (Ah)';
energy.fmt{end+1} = '%g';
energy.tech{end+1} = get_cts5_tech_data_init_struct(289, 'Total consumption during the profile (Ah)');

energy.id{end+1} = 2;
energy.name{end+1} = 'remaining energy in batteries (%)';
energy.fmt{end+1} = '%g';
energy.tech{end+1} = get_cts5_tech_data_init_struct(290, 'Remaining energy in batteries (%)');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
o_techInfoStruct.ENERGY = [];
o_techInfoStruct.ENERGY{end+1} = energy;
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

return

% ------------------------------------------------------------------------------
% Get the basic structure to store information on each item of a section.
%
% SYNTAX :
%  [o_newStruct] = init_basic_struct
%
% INPUT PARAMETERS :
%
% OUTPUT PARAMETERS :
%   o_newStruct : initializes new structure
%
% EXAMPLES :
%
% SEE ALSO : 
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   09/22/2020 - RNU - creation
% ------------------------------------------------------------------------------
function [o_newStruct] = init_basic_struct

o_newStruct = [];
o_newStruct.rawData = []; % data read in the input file
o_newStruct.patternStart = []; % start expected pattern (used to retrieve data between patternStart and patternEnd)
o_newStruct.patternEnd = []; % end expected pattern (used to retrieve data between patternStart and patternEnd)
o_newStruct.pattern = []; % expected pattern (used to retrieve data with sscanf function)
o_newStruct.count = 1; % number of expected outputs from sscanf function
o_newStruct.id = []; % ids of the sscanf output to be used as input parameters of the func function
o_newStruct.func = []; % function to be applied to ids of sscanf outputs to get the final information
o_newStruct.func1 = []; % function to be applied to final information to adjust it from clock offset (time adjustment)
o_newStruct.func2 = []; % function to be applied to final information to get understandable final output
o_newStruct.name = []; % name of the final information
o_newStruct.fmt = []; % format to be applied to the final information to be printed with a sprintf function
o_newStruct.tech = []; % to store collected information for the TECH (and TECH_AUX) nc file
o_newStruct.time = []; % to store collected time information
o_newStruct.traj = []; % to store collected information for the TRAJ nc file
o_newStruct.meta = []; % to store collected information for the META (and META_AUX) nc file

return

% ------------------------------------------------------------------------------
% Get the basic structure to store technical information.
%
% SYNTAX :
%  [o_dataStruct] = get_cts5_tech_data_init_struct(a_techId, a_label)
%
% INPUT PARAMETERS :
%   a_techId : technical item Id
%   a_label  : technical item label
%
% OUTPUT PARAMETERS :
%   o_dataStruct : technical data initialized structure
%
% EXAMPLES :
%
% SEE ALSO : 
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   09/22/2020 - RNU - creation
% ------------------------------------------------------------------------------
function [o_dataStruct] = get_cts5_tech_data_init_struct(a_techId, a_label)

% output parameters initialization
o_dataStruct = struct( ...
   'label', a_label, ...
   'techId', a_techId, ...
   'func', [], ...
   'valueRaw', [], ...
   'valueOutput', [], ...
   'source', 'T', ... % 'T': from tech data 'E': from event data
   'shortSensorName', '', ... % reference to the concerned sensor when nc TECH label contains <shortSensorName>
   'parkingNumber', '' ... % number of the parking phase in case of multi-parking mode
   );

return

% ------------------------------------------------------------------------------
% Get the basic structure to store trajectory information.
%
% SYNTAX :
%  [o_dataStruct] = get_cts5_traj_data_init_struct(a_measCode, a_paramName, a_label)
%
% INPUT PARAMETERS :
%   a_measCode  : trajectory item measurement code
%   a_paramName : trajectory item parameter name
%   a_label     : trajectory item label
%
% OUTPUT PARAMETERS :
%   o_dataStruct : trajectory data initialized structure
%
% EXAMPLES :
%
% SEE ALSO : 
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   09/22/2020 - RNU - creation
% ------------------------------------------------------------------------------
function [o_dataStruct] = get_cts5_traj_data_init_struct(a_measCode, a_paramName, a_label)

% output parameters initialization
o_dataStruct = struct( ...
   'label', a_label, ...
   'paramName', a_paramName, ...
   'measCode', a_measCode, ...
   'group', 0, ... % if different from 0: many items are linked to a same measCode
   'value', [], ...
   'valueAdj', [], ...
   'source', 'T' ... % 'T': from tech data 'E': from event data
   );

return

% ------------------------------------------------------------------------------
% Get the basic structure to store meta-data information.
%
% SYNTAX :
%  [o_dataStruct] = get_cts5_meta_data_init_struct(a_metaId, a_label)
%
% INPUT PARAMETERS :
%   a_metaId : meta-data item Id
%   a_label  : meta-data item label
%
% OUTPUT PARAMETERS :
%   o_dataStruct : meta-data data initialized structure
%
% EXAMPLES :
%
% SEE ALSO : 
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   09/22/2020 - RNU - creation
% ------------------------------------------------------------------------------
function [o_dataStruct] = get_cts5_meta_data_init_struct(a_metaId, a_label)

% output parameters initialization
o_dataStruct = struct( ...
   'label', a_label, ...
   'techId', a_metaId, ...
   'value', [], ...
   'source', 'T' ... % 'T': from tech data 'E': from event data
   );

return

% ------------------------------------------------------------------------------
% Get the basic structure to store time information.
%
% SYNTAX :
%  [o_dataStruct] = get_cts5_time_data_init_struct(a_label, a_paramName)
%
% INPUT PARAMETERS :
%   a_label     : time item label
%   a_paramName : time item parameter name
%
% OUTPUT PARAMETERS :
%   o_dataStruct : time data initialized structure
%
% EXAMPLES :
%
% SEE ALSO : 
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   09/22/2020 - RNU - creation
% ------------------------------------------------------------------------------
function [o_dataStruct] = get_cts5_time_data_init_struct(a_label, a_paramName)

% output parameters initialization
o_dataStruct = struct( ...
   'label', a_label, ...
   'paramName', a_paramName, ...
   'time', [], ...
   'timeAdj', [], ...
   'pres', [], ...
   'source', 'T' ... % 'T': from tech data 'E': from event data
   );

return
