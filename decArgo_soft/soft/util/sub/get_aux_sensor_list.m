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
