% ------------------------------------------------------------------------------
% Generate SPECIAL_FEATURES tag for AUX sensor declaration in META.nc file.
%
% SYNTAX :
%  create_special_features_aux_sensor_list
%
% INPUT PARAMETERS :
%
% OUTPUT PARAMETERS :
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   03/24/2026 - RNU - creation
% ------------------------------------------------------------------------------
function create_special_features_aux_sensor_list

% list of sensors mounted on floats
SENSOR_LIST_FILE_NAME = 'C:\Users\jprannou\_DATA\IN\decArgo_config_floats\argoFloatInfo\float_sensor_list.txt';
SENSOR_LIST_FILE_NAME = 'C:\Users\jprannou\_RNU\DecArgo_soft\work\float_sensor_list_VB_20260326.txt';

% directory to store output CSV file
DIR_CSV_FILE = 'C:\Users\jprannou\_RNU\DecArgo_soft\work\csv\';


% create output CSV file
csvFilepathName = [DIR_CSV_FILE '/create_special_features_aux_sensor_list_' datestr(now, 'yyyymmddTHHMMSSZ') '.csv'];

fId = fopen(csvFilepathName, 'wt');
if (fId == -1)
   fprintf('ERROR: Error while creating file : %s\n', csvFilepathName);
   return
end

header = 'PLATFORM_CODE;TECH_PARAMETER_ID;DIM_LEVEL;PARAMETER_VALUE;TECH_PARAMETER_CODE';
fprintf(fId, '%s\n', header);

% get sensor list
[wmoSensorList, nameSensorList] = get_sensor_list(SENSOR_LIST_FILE_NAME);

floatList = unique(wmoSensorList);
for id = 1:length(floatList)
   floatWmo = floatList(id);
   idF = find(wmoSensorList == floatWmo);
   floatSensorList = nameSensorList(idF);
   floatSensorList = get_aux_sensor_list(floatSensorList);
   if (~isempty(floatSensorList))
      floatSensorListStr = sprintf('AUXILIARY_SENSOR_%s;', floatSensorList{:});
      fprintf(fId, '%d;1254;1;"%s";SPECIAL_FEATURES\n', ...
         floatWmo, floatSensorListStr(1:end-1));
   end
end

fclose(fId);

return

% ------------------------------------------------------------------------------
% Get AUX sensor list from decoder "float_sensor_list" entries.
%
% SYNTAX :
%  [o_sensorList] = get_aux_sensor_list(a_sensorList)
%
% INPUT PARAMETERS :
%   a_sensorList : input list of sensors mounted on the float
%
% OUTPUT PARAMETERS :
%   o_sensorList : output AUX sensor list
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   03/24/2026 - RNU - creation
% ------------------------------------------------------------------------------
function [o_sensorList] = get_aux_sensor_list(a_sensorList)

% output parameters initialization
o_sensorList = [];

for idS = 1:length(a_sensorList)
   switch (a_sensorList{idS})
      case 'FLOATRIDER'
         o_sensorList{end+1} = 'FLOATRIDER';
      case 'HYDROC'
         o_sensorList{end+1} = 'HYDROC';
      case 'IMU'
         o_sensorList{end+1} = 'IMU';
      case 'MPE'
         o_sensorList{end+1} = 'MPE';
      case 'OPUS'
         o_sensorList{end+1} = 'OPUS';
      case 'PAL'
         o_sensorList{end+1} = 'PAL';
      case 'RAFOS'
         o_sensorList{end+1} = 'RAFOS';
      case 'RAFOS_RTC'
         o_sensorList{end+1} = 'RAFOS_RTC';
      case 'RAMSES'
         o_sensorList{end+1} = 'RAMSES_ACC';
      case 'RAMSES_ARC'
         o_sensorList{end+1} = 'RAMSES_ARC';
      case {'TRIDENTE', 'TRIDENTE2'}
         o_sensorList{end+1} = 'TRIDENTE';
      case 'UVP'
         o_sensorList{end+1} = 'UVP';
   end
end

o_sensorList = unique(o_sensorList);

return
