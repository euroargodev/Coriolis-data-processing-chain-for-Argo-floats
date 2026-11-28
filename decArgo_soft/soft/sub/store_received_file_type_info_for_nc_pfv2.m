% ------------------------------------------------------------------------------
% Store information on received file types.
%
% SYNTAX :
% [o_tabNcTechIndex, o_tabNcTechVal] = ...
%   store_received_file_type_info_for_nc_pfv2(a_floatData, a_deepCycleFlag, ...
%   a_tabNcTechIndex, a_tabNcTechVal)
%
% INPUT PARAMETERS :
%   a_floatData         : decoded data
%   a_deepCycleFlagFlag : deep cycle flag
%   a_tabNcTechIndex    : input NC TECH Ids
%   a_tabNcTechVal      : input NC TECH values
%
% OUTPUT PARAMETERS :
%   o_tabNcTechIndex : output NC TECH Ids
%   o_tabNcTechVal   : output NC TECH values
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   10/07/2024 - RNU - creation
% ------------------------------------------------------------------------------
function [o_tabNcTechIndex, o_tabNcTechVal] = ...
   store_received_file_type_info_for_nc_pfv2(a_floatData, a_deepCycleFlag, ...
   a_tabNcTechIndex, a_tabNcTechVal)

% output parameters initialization
o_tabNcTechIndex = a_tabNcTechIndex;
o_tabNcTechVal = a_tabNcTechVal;

% current float WMO number
global g_decArgo_floatNum;

% current cycle number
global g_decArgo_cycleNum;

% array to store information on received file types
global g_decArgo_nbSelfTestFileReceived;
global g_decArgo_nbTechFileReceived;
global g_decArgo_nbEolFileReceived;
global g_decArgo_nbParamFileReceived;
global g_decArgo_expectImuDescDataFileReceivedFlag;
global g_decArgo_expectCtdDescDataFileReceivedFlag;
global g_decArgo_expectOptodeDescDataFileReceivedFlag;
global g_decArgo_expectImuParkDriftDataFileReceivedFlag;
global g_decArgo_expectCtdParkDriftDataFileReceivedFlag;
global g_decArgo_expectOptodeParkDriftDataFileReceivedFlag;
global g_decArgo_expectImuDescToProfDataFileReceivedFlag;
global g_decArgo_expectCtdDescToProfDataFileReceivedFlag;
global g_decArgo_expectOptodeDescToProfDataFileReceivedFlag;
global g_decArgo_expectImuProfDriftDataFileReceivedFlag;
global g_decArgo_expectCtdProfDriftDataFileReceivedFlag;
global g_decArgo_expectOptodeProfDriftDataFileReceivedFlag;
global g_decArgo_expectImuAscDataFileReceivedFlag;
global g_decArgo_expectCtdAscDataFileReceivedFlag;
global g_decArgo_expectOptodeAscDataFileReceivedFlag;
global g_decArgo_expectImuInAirDataFileReceivedFlag;
global g_decArgo_expectCtdInAirDataFileReceivedFlag;
global g_decArgo_expectOptodeInAirDataFileReceivedFlag;


if (g_decArgo_nbSelfTestFileReceived > 0)
   o_tabNcTechIndex = [o_tabNcTechIndex;
      g_decArgo_cycleNum 1000];
   o_tabNcTechVal{end+1, 1} = g_decArgo_nbSelfTestFileReceived;
end

o_tabNcTechIndex = [o_tabNcTechIndex;
   g_decArgo_cycleNum 1001];
o_tabNcTechVal{end+1, 1} = g_decArgo_nbTechFileReceived;

if (g_decArgo_nbEolFileReceived > 0)
   o_tabNcTechIndex = [o_tabNcTechIndex;
      g_decArgo_cycleNum 1002];
   o_tabNcTechVal{end+1, 1} = g_decArgo_nbEolFileReceived;
end

if (g_decArgo_nbParamFileReceived > 0)
   o_tabNcTechIndex = [o_tabNcTechIndex;
      g_decArgo_cycleNum 1003];
   o_tabNcTechVal{end+1, 1} = g_decArgo_nbParamFileReceived;
end

o_tabNcTechIndex = [o_tabNcTechIndex;
   g_decArgo_cycleNum 1017];
o_tabNcTechVal{end+1, 1} = a_deepCycleFlag;

% retrieve configuration information
[configNames, configValues] = get_float_config_pfv2(g_decArgo_cycleNum);

iceCapabilityEnableFlag = get_config_value_pfv2_3('ICE.P0', configNames, configValues);
if (~isempty(iceCapabilityEnableFlag))
   o_tabNcTechIndex = [o_tabNcTechIndex;
      g_decArgo_cycleNum 1016];
   o_tabNcTechVal{end+1, 1} = iceCapabilityEnableFlag;
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% check if all expected data files have been received

% get the number of data sampled for each phase and sensor
nbMeasTab = get_expected_number_of_samples_pfv2(g_decArgo_cycleNum, a_floatData);
if (isnan(nbMeasTab))
   if (any(ismember([a_floatData{:, 1}], 20:25)))
      fprintf('INFO: Float #%d Cycle#%d: TECH #2 message not received - unable to check received file consistency\n', ...
         g_decArgo_floatNum, g_decArgo_cycleNum);
   end
else
   if (~isempty(nbMeasTab))

      % process each sensor (one line per sensor)
      sensorNumList = unique(nbMeasTab(:, end));
      for idS = 1:length(sensorNumList)
         sensorNum = sensorNumList(idS);
         nbMeasSensor = nbMeasTab(nbMeasTab(:, end) == sensorNum, 1:end-1);
         for idPhase = 1:6
            if (nbMeasSensor(idPhase) > 0)
               switch (sensorNum)
                  case 0
                     switch (idPhase)
                        case 1
                           o_tabNcTechIndex = [o_tabNcTechIndex;
                              g_decArgo_cycleNum 1018];
                           o_tabNcTechVal{end+1, 1} = g_decArgo_expectImuDescDataFileReceivedFlag;
                        case 2
                           o_tabNcTechIndex = [o_tabNcTechIndex;
                              g_decArgo_cycleNum 1019];
                           o_tabNcTechVal{end+1, 1} = g_decArgo_expectImuParkDriftDataFileReceivedFlag;
                        case 3
                           o_tabNcTechIndex = [o_tabNcTechIndex;
                              g_decArgo_cycleNum 1020];
                           o_tabNcTechVal{end+1, 1} = g_decArgo_expectImuDescToProfDataFileReceivedFlag;
                        case 4
                           o_tabNcTechIndex = [o_tabNcTechIndex;
                              g_decArgo_cycleNum 1021];
                           o_tabNcTechVal{end+1, 1} = g_decArgo_expectImuProfDriftDataFileReceivedFlag;
                        case 5
                           o_tabNcTechIndex = [o_tabNcTechIndex;
                              g_decArgo_cycleNum 1022];
                           o_tabNcTechVal{end+1, 1} = g_decArgo_expectImuAscDataFileReceivedFlag;
                        case 6
                           o_tabNcTechIndex = [o_tabNcTechIndex;
                              g_decArgo_cycleNum 1023];
                           o_tabNcTechVal{end+1, 1} = g_decArgo_expectImuInAirDataFileReceivedFlag;
                     end
                  case {1, 3, 4}
                     switch (idPhase)
                        case 1
                           o_tabNcTechIndex = [o_tabNcTechIndex;
                              g_decArgo_cycleNum 1004];
                           o_tabNcTechVal{end+1, 1} = g_decArgo_expectCtdDescDataFileReceivedFlag;
                        case 2
                           o_tabNcTechIndex = [o_tabNcTechIndex;
                              g_decArgo_cycleNum 1006];
                           o_tabNcTechVal{end+1, 1} = g_decArgo_expectCtdParkDriftDataFileReceivedFlag;
                        case 3
                           o_tabNcTechIndex = [o_tabNcTechIndex;
                              g_decArgo_cycleNum 1008];
                           o_tabNcTechVal{end+1, 1} = g_decArgo_expectCtdDescToProfDataFileReceivedFlag;
                        case 4
                           o_tabNcTechIndex = [o_tabNcTechIndex;
                              g_decArgo_cycleNum 1010];
                           o_tabNcTechVal{end+1, 1} = g_decArgo_expectCtdProfDriftDataFileReceivedFlag;
                        case 5
                           o_tabNcTechIndex = [o_tabNcTechIndex;
                              g_decArgo_cycleNum 1012];
                           o_tabNcTechVal{end+1, 1} = g_decArgo_expectCtdAscDataFileReceivedFlag;
                        case 6
                           o_tabNcTechIndex = [o_tabNcTechIndex;
                              g_decArgo_cycleNum 1014];
                           o_tabNcTechVal{end+1, 1} = g_decArgo_expectCtdInAirDataFileReceivedFlag;
                     end
                  case 2
                     switch (idPhase)
                        case 1
                           o_tabNcTechIndex = [o_tabNcTechIndex;
                              g_decArgo_cycleNum 1005];
                           o_tabNcTechVal{end+1, 1} = g_decArgo_expectOptodeDescDataFileReceivedFlag;
                        case 2
                           o_tabNcTechIndex = [o_tabNcTechIndex;
                              g_decArgo_cycleNum 1007];
                           o_tabNcTechVal{end+1, 1} = g_decArgo_expectOptodeParkDriftDataFileReceivedFlag;
                        case 3
                           o_tabNcTechIndex = [o_tabNcTechIndex;
                              g_decArgo_cycleNum 1009];
                           o_tabNcTechVal{end+1, 1} = g_decArgo_expectOptodeDescToProfDataFileReceivedFlag;
                        case 4
                           o_tabNcTechIndex = [o_tabNcTechIndex;
                              g_decArgo_cycleNum 1011];
                           o_tabNcTechVal{end+1, 1} = g_decArgo_expectOptodeProfDriftDataFileReceivedFlag;
                        case 5
                           o_tabNcTechIndex = [o_tabNcTechIndex;
                              g_decArgo_cycleNum 1013];
                           o_tabNcTechVal{end+1, 1} = g_decArgo_expectOptodeAscDataFileReceivedFlag;
                        case 6
                           o_tabNcTechIndex = [o_tabNcTechIndex;
                              g_decArgo_cycleNum 1015];
                           o_tabNcTechVal{end+1, 1} = g_decArgo_expectOptodeInAirDataFileReceivedFlag;
                     end
               end
            end
         end
      end
   else
      % no mention of data collected in TECH #2
   end
end

return



% if (ismember('CTD_RBR', g_decArgo_sensorMountedOnFloat))
%    ctdNum = 3;
% else
%    if (any(find(cellfun(@(x) strcmp(x, 'SBE61'), struct2cell(g_decArgo_jsonMetaData.SENSOR_MODEL)))))
%       ctdNum = 4;
%    else
%       ctdNum = 1;
%    end
% end
% if (ismember('OPTODE', g_decArgo_sensorMountedOnFloat))
%    optodeFlag = 1;
% else
%    optodeFlag = 0;
% end
% 
% % one loop for CTD, one loop for optode
% for idLoop = 1:2
%    if ((idLoop == 2) && (optodeFlag == 0))
%       continue
%    end
%    if (idLoop == 1)
%       sensorNum = ctdNum;
%    else
%       sensorNum = 2;
%    end
% 
%    configName = sprintf('SENSORS-SENSOR%02d.P0', sensorNum); % sensor enabled
%    sensorAcqFlag = get_config_value_pfv2_3(configName, configNames, configValues);
%    if (~isempty(sensorAcqFlag))
%       if (sensorAcqFlag == 1)
% 
%          configName = sprintf('SENSORS-SENSOR%02d-IN_AIR.P0', sensorNum);
%          inAirAcqFlag = get_config_value_pfv2_3(configName, configNames, configValues);
%          if (~isempty(inAirAcqFlag))
%             if (inAirAcqFlag == 1)
%                if (idLoop == 1)
%                   o_tabNcTechIndex = [o_tabNcTechIndex;
%                      g_decArgo_cycleNum 1014];
%                   o_tabNcTechVal{end+1, 1} = g_decArgo_expectCtdInAirDataFileReceivedFlag;
%                else
%                   o_tabNcTechIndex = [o_tabNcTechIndex;
%                      g_decArgo_cycleNum 1015];
%                   o_tabNcTechVal{end+1, 1} = g_decArgo_expectOptodeInAirDataFileReceivedFlag;
%                end
%             end
%          end
% 
%          if (a_deepCycleFlag)
% 
%             configName = sprintf('SENSORS-SENSOR%02d-DESCENT.P0', sensorNum);
%             descAcqFlag = get_config_value_pfv2_3(configName, configNames, configValues);
%             if (~isempty(descAcqFlag))
%                if (descAcqFlag == 1)
%                   if (idLoop == 1)
%                      o_tabNcTechIndex = [o_tabNcTechIndex;
%                         g_decArgo_cycleNum 1004];
%                      o_tabNcTechVal{end+1, 1} = g_decArgo_expectCtdDescDataFileReceivedFlag;
%                   else
%                      o_tabNcTechIndex = [o_tabNcTechIndex;
%                         g_decArgo_cycleNum 1005];
%                      o_tabNcTechVal{end+1, 1} = g_decArgo_expectOptodeDescDataFileReceivedFlag;
%                   end
%                end
%             end
% 
%             configName = sprintf('SENSORS-SENSOR%02d-PARK_DRIFT.P0', sensorNum);
%             parkDriftSampPeriod = get_config_value_pfv2_3(configName, configNames, configValues);
%             if (~isempty(parkDriftSampPeriod))
%                if (parkDriftSampPeriod > 0)
%                   if (idLoop == 1)
%                      o_tabNcTechIndex = [o_tabNcTechIndex;
%                         g_decArgo_cycleNum 1006];
%                      o_tabNcTechVal{end+1, 1} = g_decArgo_expectCtdParkDriftDataFileReceivedFlag;
%                   else
%                      o_tabNcTechIndex = [o_tabNcTechIndex;
%                         g_decArgo_cycleNum 1007];
%                      o_tabNcTechVal{end+1, 1} = g_decArgo_expectOptodeParkDriftDataFileReceivedFlag;
%                   end
%                end
%             end
% 
%             configName = sprintf('SENSORS-SENSOR%02d-DESCENT.P1', sensorNum);
%             descToProfAcqFlag = get_config_value_pfv2_3(configName, configNames, configValues);
%             if (~isempty(descToProfAcqFlag))
%                if (descToProfAcqFlag == 1)
%                   if (idLoop == 1)
%                      o_tabNcTechIndex = [o_tabNcTechIndex;
%                         g_decArgo_cycleNum 1008];
%                      o_tabNcTechVal{end+1, 1} = g_decArgo_expectCtdDescToProfDataFileReceivedFlag;
%                   else
%                      o_tabNcTechIndex = [o_tabNcTechIndex;
%                         g_decArgo_cycleNum 1009];
%                      o_tabNcTechVal{end+1, 1} = g_decArgo_expectOptodeDescToProfDataFileReceivedFlag;
%                   end
%                end
%             end
% 
%             configName = sprintf('SENSORS-SENSOR%02d-PROF_DRIFT.P0', sensorNum);
%             profDriftSampPeriod = get_config_value_pfv2_3(configName, configNames, configValues);
%             if (~isempty(profDriftSampPeriod))
%                if (profDriftSampPeriod > 0)
%                   if (idLoop == 1)
%                      o_tabNcTechIndex = [o_tabNcTechIndex;
%                         g_decArgo_cycleNum 1010];
%                      o_tabNcTechVal{end+1, 1} = g_decArgo_expectCtdProfDriftDataFileReceivedFlag;
%                   else
%                      o_tabNcTechIndex = [o_tabNcTechIndex;
%                         g_decArgo_cycleNum 1011];
%                      o_tabNcTechVal{end+1, 1} = g_decArgo_expectOptodeProfDriftDataFileReceivedFlag;
%                   end
%                end
%             end
% 
%             configName = sprintf('SENSORS-SENSOR%02d-ASCENT.P0', sensorNum);
%             ascAcqFlag = get_config_value_pfv2_3(configName, configNames, configValues);
%             if (~isempty(ascAcqFlag))
%                if (ascAcqFlag == 1)
%                   if (idLoop == 1)
%                      o_tabNcTechIndex = [o_tabNcTechIndex;
%                         g_decArgo_cycleNum 1012];
%                      o_tabNcTechVal{end+1, 1} = g_decArgo_expectCtdAscDataFileReceivedFlag;
%                   else
%                      o_tabNcTechIndex = [o_tabNcTechIndex;
%                         g_decArgo_cycleNum 1013];
%                      o_tabNcTechVal{end+1, 1} = g_decArgo_expectOptodeAscDataFileReceivedFlag;
%                   end
%                end
%             end
%          end
%       end
% 
%    else
% 
%       % a descending profile is performed on cycle #1
%       if (g_decArgo_cycleNum == 1)
%          if (a_deepCycleFlag)
% 
%             configName = sprintf('SENSORS-SENSOR%02d-DESCENT.P0', sensorNum);
%             descAcqFlag = get_config_value_pfv2_3(configName, configNames, configValues);
%             if (~isempty(descAcqFlag))
%                if (descAcqFlag == 1)
%                   if (idLoop == 1)
%                      o_tabNcTechIndex = [o_tabNcTechIndex;
%                         g_decArgo_cycleNum 1004];
%                      o_tabNcTechVal{end+1, 1} = g_decArgo_expectCtdDescDataFileReceivedFlag;
%                   else
%                      o_tabNcTechIndex = [o_tabNcTechIndex;
%                         g_decArgo_cycleNum 1005];
%                      o_tabNcTechVal{end+1, 1} = g_decArgo_expectOptodeDescDataFileReceivedFlag;
%                   end
%                end
%             end
%          end
%       end
%    end
% end
% 
% return
