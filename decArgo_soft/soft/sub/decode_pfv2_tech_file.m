% ------------------------------------------------------------------------------
% Decode technical file.
%
% SYNTAX :
% [o_techData] = decode_pfv2_tech_file(a_fileName, a_decoderId)
%
% INPUT PARAMETERS :
%   a_fileName  : technical file name
%   a_decoderId : float decoder Id
%
% OUTPUT PARAMETERS :
%   o_techData : decoded TECH data
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHORS  : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   04/23/2025 - RNU - creation
% ------------------------------------------------------------------------------
function [o_techData] = decode_pfv2_tech_file(a_fileName, a_decoderId)

% output parameters initialization
o_techData = [];

% current float WMO number
global g_decArgo_floatNum;

% list of sensors mounted on the float
global g_decArgo_pfv2SensorListFromTech;
g_decArgo_pfv2SensorListFromTech = '';

% Arvor PFV2 sensor list check flag
global g_decArgo_pfv2SensorListCheckFlag;


switch (a_decoderId)

   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   case {401} % Arvor PFV2 8.01.S

      o_techData = decode_pfv2_tech_file_401(a_fileName, a_decoderId);

   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   case {402} % Arvor PFV2 8.02.S

      o_techData = decode_pfv2_tech_file_402(a_fileName, a_decoderId);

   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   case {404} % Arvor PFV2 8.03.S

      o_techData = decode_pfv2_tech_file_404(a_fileName, a_decoderId);

   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   case {403} % Arvor Deep PFV2 8.51.R

      o_techData = decode_pfv2_tech_file_403(a_fileName, a_decoderId);

   otherwise
      fprintf('WARNING: Float #%d: Nothing implemented yet in decode_pfv2_tech_file for decoderId #%d\n', ...
         g_decArgo_floatNum, ...
         a_decoderId);
end

% compare sensor list with one provided in TECH data
if (~isempty(g_decArgo_pfv2SensorListFromTech) && (g_decArgo_pfv2SensorListCheckFlag == 0))
   check_pfv2_sensor_list;
end

return

% ------------------------------------------------------------------------------
% Compare the META.json float sensor list with the one transmitted with the TECH
% data.
%
% SYNTAX :
%  check_pfv2_sensor_list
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
%   04/03/2026 - RNU - creation
% ------------------------------------------------------------------------------
function check_pfv2_sensor_list

% current float WMO number
global g_decArgo_floatNum;

% sensor list
global g_decArgo_sensorMountedOnFloat;

% liste of sensors mounted on the float
global g_decArgo_pfv2SensorListFromTech;

% Arvor PFV2 sensor list check flag
global g_decArgo_pfv2SensorListCheckFlag;


sensorListBin = fliplr(dec2bin(g_decArgo_pfv2SensorListFromTech));
for id = 1:length(sensorListBin)
   if (sensorListBin(id) == '1')
      sensorNum = id - 1;
      if (sensorNum == 0)
         if (~any(strcmp(g_decArgo_sensorMountedOnFloat, 'IMU')))
            fprintf('ERROR: Float #%d: An ''IMU'' sensor is mounted on the float (but not present in the float sensor list)\n', ...
               g_decArgo_floatNum);
         end
      elseif (ismember(sensorNum, [1 3 4]))
         if (~any(strcmp(g_decArgo_sensorMountedOnFloat, 'CTD')) && ~any(strcmp(g_decArgo_sensorMountedOnFloat, 'CTD_RBR')))
            fprintf('ERROR: Float #%d: A ''CTD'' sensor is mounted on the float (but not present in the float sensor list)\n', ...
               g_decArgo_floatNum);
         end
      elseif (sensorNum == 2)
         if (~any(strcmp(g_decArgo_sensorMountedOnFloat, 'OPTODE')))
            fprintf('ERROR: Float #%d: An ''OPTODE'' sensor is mounted on the float (but not present in the float sensor list)\n', ...
               g_decArgo_floatNum);
         end
      end
   end
end

% check done once
g_decArgo_pfv2SensorListCheckFlag = 1;

return
