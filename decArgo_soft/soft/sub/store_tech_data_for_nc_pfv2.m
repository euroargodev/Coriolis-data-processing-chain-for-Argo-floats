% ------------------------------------------------------------------------------
% Store technical message #1 data for output NetCDF file.
%
% SYNTAX :
% [o_tabNcTechIndex, o_tabNcTechVal, o_tabTechNMeas, o_tabTechAuxNMeas] = ...
%   store_tech_data_for_nc_pfv2( ...
%   a_selfTest, a_tech1, a_tech2, a_eol, a_cycleNum, a_tabTechNMeas, a_tabTechAuxNMeas)
%
% INPUT PARAMETERS :
%   a_selfTest        : self test tech data
%   a_tech1           : tech #1 data
%   a_tech2           : tech #2 data
%   a_eol             : EOL tech data
%   a_cycleNum        : cycle number
%   a_tabTechNMeas    : input N_MEASUREMENT structure of technical data time series
%   a_tabTechAuxNMeas : input N_MEASUREMENT structure of AUX technical data time series
%
% OUTPUT PARAMETERS :
%   o_tabNcTechIndex  : NC TECH Ids
%   o_tabNcTechVal    : NC TECH values
%   o_tabTechNMeas    : output N_MEASUREMENT structure of technical data time series
%   o_tabTechAuxNMeas : output N_MEASUREMENT structure of AUX technical data time series
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   10/07/2024 - RNU - creation
% ------------------------------------------------------------------------------
function [o_tabNcTechIndex, o_tabNcTechVal, o_tabTechNMeas, o_tabTechAuxNMeas, o_tabTrajNMeas] = ...
   store_tech_data_for_nc_pfv2( ...
   a_selfTest, a_tech1, a_tech2, a_eol, a_cycleNum, a_tabTechNMeas, a_tabTechAuxNMeas, a_tabTrajNMeas)

% output parameters initialization
o_tabNcTechIndex = [];
o_tabNcTechVal = [];
o_tabTechNMeas = a_tabTechNMeas;
o_tabTechAuxNMeas = a_tabTechAuxNMeas;
o_tabTrajNMeas = a_tabTrajNMeas;

% current float WMO number
global g_decArgo_floatNum;

% current cycle number
global g_decArgo_cycleNum;

% global measurement codes
global g_MC_FillValue;
global g_MC_IceAscentAbort;

% global time status
global g_JULD_STATUS_2;

% default values
global g_decArgo_janFirst1950InMatlab;

% output NetCDF technical parameter Ids
global g_decArgo_outputNcParamId;

% output NetCDF technical parameter labels
global g_decArgo_outputNcParamLabel;
global g_decArgo_outputNcParamDescription;

% list of ICE aborted profiles
global g_decArgo_tabIceAbortedProf


% structure to store N_MEASUREMENT technical data
tabTechNMeas = get_traj_n_meas_init_struct(a_cycleNum, -1);
tabTechAuxNMeas = get_traj_n_meas_init_struct(a_cycleNum, -1);

for file = 1:4
   if (file == 1)
      inputData = a_selfTest;
   elseif (file == 2)
      inputData = a_tech2;
   elseif (file == 3)
      inputData = a_tech1;
   elseif (file == 4)
      inputData = a_eol;
   end

   for idL = 1:size(inputData, 1)      

      techData = inputData{idL, 1};
      techTimeData = inputData{idL, 2};

      % replace templates in TECH labels
      for idT = 1:length(techData)
         if (~isempty(techData(idT).shortSensorName) || ~isempty(techData(idT).depthZoneNum))
            idF = find(g_decArgo_outputNcParamId == techData(idT).techId);
            if (isempty(idF))
               fprintf('ERROR: Float #%d Cycle #%d: Cannot find name and description of techId %d\n', ...
                  g_decArgo_floatNum, g_decArgo_cycleNum, techData(idT).techId);
               continue
            end
            paramName = g_decArgo_outputNcParamLabel{idF};
            paramDescription = g_decArgo_outputNcParamDescription{idF};
            if (~isempty(techData(idT).shortSensorName))
               paramName = regexprep(paramName, '<short_sensor_name>', techData(idT).shortSensorName);
               paramDescription = regexprep(paramDescription, '<short_sensor_name>', techData(idT).shortSensorName);
            end
            if (~isempty(techData(idT).depthZoneNum))
               paramName = regexprep(paramName, '<Z>', num2str(techData(idT).depthZoneNum));
               paramDescription = regexprep(paramDescription, '<Z>', num2str(techData(idT).depthZoneNum));
            end

            % update the techId field (and reference lists if needed)
            idF = find(strcmp(paramName, g_decArgo_outputNcParamLabel));
            if (isempty(idF))
               % add a new entry in g_decArgo_outputNcParamId,
               % g_decArgo_outputNcParamLabel and g_decArgo_outputNcParamDescription
               ncParamId = techData(idT).techId + 1000000;
               while (any(g_decArgo_outputNcParamId == ncParamId))
                  ncParamId = ncParamId + 1;
               end
               g_decArgo_outputNcParamId = [g_decArgo_outputNcParamId ncParamId];
               g_decArgo_outputNcParamLabel{end+1} = paramName;
               g_decArgo_outputNcParamDescription{end+1} = paramDescription;
               techData(idT).techId = ncParamId;
            else
               techData(idT).techId = g_decArgo_outputNcParamId(idF);
            end
         end
      end

      % add ICE common information (duplicated from existing TECH events)
      if (file == 2)

         iceDetectionFlag = get_config_value_pfv2_2('ICE.P1', a_cycleNum);
         if (iceDetectionFlag == 1)

            g_decArgo_tabIceAbortedProf = [g_decArgo_tabIceAbortedProf; [a_cycleNum 0]];

            tabTech = [];
            if (~isempty(techTimeData))
               forcedFlag = 0;
               satMaskFlag = 0;
               isaFlag = 0;
               hangingFlag = 0;
               breakupFlag = 0;

               % TECH_AUX_FLAG_IceForcedAscentAlarm
               idF = find(([techTimeData.techId] == 300001) & ([techTimeData.value] == 39));
               if (~isempty(idF))
                  % TECH_AUX_CLOCK_IceForcedAscentAlarm_YYYYMMDDHHMMSS
                  dataStruct = get_pfv2_tech_data_init_struct(techTimeData(idF).fileType, techTimeData(idF).missNum, techTimeData(idF).cyNum);
                  dataStruct.label = 'Forced ascent (time)';
                  dataStruct.techId = 2007;
                  dataStruct.value = datestr(techTimeData(idF).julD + g_decArgo_janFirst1950InMatlab, 'yyyymmddHHMMSS');
                  tabTech = [tabTech dataStruct];

                  % TECH_AUX_FLAG_IceForcedAscentAlarm_LOGICAL
                  dataStruct = get_pfv2_tech_data_init_struct(techTimeData(idF).fileType, techTimeData(idF).missNum, techTimeData(idF).cyNum);
                  dataStruct.label = 'Forced ascent';
                  dataStruct.techId = 2006;
                  dataStruct.value = '1';
                  tabTech = [tabTech dataStruct];
                  forcedFlag = 1;
               end

               % TECH_AUX_FLAG_IceSatMaskDetectionAlarm
               idF = find(([techTimeData.techId] == 300001) & ([techTimeData.value] == 31));
               if (~isempty(idF))
                  % TECH_AUX_CLOCK_IceSatMaskDetectionAlarm_YYYYMMDDHHMMSS
                  dataStruct = get_pfv2_tech_data_init_struct(techTimeData(idF).fileType, techTimeData(idF).missNum, techTimeData(idF).cyNum);
                  dataStruct.label = 'Sat_mask detection by ICE algorithm (time)';
                  dataStruct.techId = 2009;
                  dataStruct.value = datestr(techTimeData(idF).julD + g_decArgo_janFirst1950InMatlab, 'yyyymmddHHMMSS');
                  tabTech = [tabTech dataStruct];

                  % TECH_AUX_FLAG_IceSatMaskDetectionAlarm_LOGICAL
                  dataStruct = get_pfv2_tech_data_init_struct(techTimeData(idF).fileType, techTimeData(idF).missNum, techTimeData(idF).cyNum);
                  dataStruct.label = 'Sat_mask detection by ICE algorithm';
                  dataStruct.techId = 2008;
                  dataStruct.value = '1';
                  tabTech = [tabTech dataStruct];
                  satMaskFlag = 1;
                  g_decArgo_tabIceAbortedProf(end, 2) = 1;
               end

               % TECH_AUX_FLAG_IceIsaDetectionAlarm
               idF = find(([techTimeData.techId] == 300001) & ([techTimeData.value] == 30));
               if (~isempty(idF))
                  % TECH_AUX_CLOCK_IceIsaDetectionAlarm_YYYYMMDDHHMMSS
                  dataStruct = get_pfv2_tech_data_init_struct(techTimeData(idF).fileType, techTimeData(idF).missNum, techTimeData(idF).cyNum);
                  dataStruct.label = 'ISA detection by ICE algorithm (time)';
                  dataStruct.techId = 2001;
                  dataStruct.value = datestr(techTimeData(idF).julD + g_decArgo_janFirst1950InMatlab, 'yyyymmddHHMMSS');
                  tabTech = [tabTech dataStruct];

                  % TECH_AUX_FLAG_IceIsaDetectionAlarm_LOGICAL
                  dataStruct = get_pfv2_tech_data_init_struct(techTimeData(idF).fileType, techTimeData(idF).missNum, techTimeData(idF).cyNum);
                  dataStruct.label = 'ISA detection by ICE algorithm';
                  dataStruct.techId = 2000;
                  dataStruct.value = '1';
                  tabTech = [tabTech dataStruct];
                  isaFlag = 1;
                  if ~((forcedFlag == 1) && (satMaskFlag == 0))
                     g_decArgo_tabIceAbortedProf(end, 2) = 1;
                  end
               end

               % TECH_AUX_FLAG_IceHangingDetectionAlarm
               idF = find(([techTimeData.techId] == 300101) & ([techTimeData.value] == 29));
               if (~isempty(idF))
                  % TECH_AUX_CLOCK_IceHangingDetectionAlarm_YYYYMMDDHHMMSS
                  dataStruct = get_pfv2_tech_data_init_struct(techTimeData(idF).fileType, techTimeData(idF).missNum, techTimeData(idF).cyNum);
                  dataStruct.label = 'Hanging detection by ICE algorithm (time)';
                  dataStruct.techId = 2003;
                  dataStruct.value = datestr(techTimeData(idF).julD + g_decArgo_janFirst1950InMatlab, 'yyyymmddHHMMSS');
                  tabTech = [tabTech dataStruct];

                  % TECH_AUX_FLAG_IceHangingDetectionAlarm_LOGICAL
                  dataStruct = get_pfv2_tech_data_init_struct(techTimeData(idF).fileType, techTimeData(idF).missNum, techTimeData(idF).cyNum);
                  dataStruct.label = 'Hanging detection by ICE algorithm';
                  dataStruct.techId = 2002;
                  dataStruct.value = '1';
                  tabTech = [tabTech dataStruct];
                  hangingFlag = 1;
                  g_decArgo_tabIceAbortedProf(end, 2) = 1;
               end

               % TECH_AUX_FLAG_IceNoSurfacePeriod
               idF = find(([techTimeData.techId] == 300001) & ([techTimeData.value] == 38));
               if (~isempty(idF))
                  % TECH_AUX_CLOCK_IceNoSurfacePeriod_YYYYMMDDHHMMSS
                  dataStruct = get_pfv2_tech_data_init_struct(techTimeData(idF).fileType, techTimeData(idF).missNum, techTimeData(idF).cyNum);
                  dataStruct.label = 'Ascent aborted by ICE algorithm because in breakup period (time)';
                  dataStruct.techId = 2005;
                  dataStruct.value = datestr(techTimeData(idF).julD + g_decArgo_janFirst1950InMatlab, 'yyyymmddHHMMSS');
                  tabTech = [tabTech dataStruct];

                  % TECH_AUX_FLAG_IceNoSurfacePeriod_LOGICAL
                  dataStruct = get_pfv2_tech_data_init_struct(techTimeData(idF).fileType, techTimeData(idF).missNum, techTimeData(idF).cyNum);
                  dataStruct.label = 'Ascent aborted by ICE algorithm because in breakup period';
                  dataStruct.techId = 2004;
                  dataStruct.value = '1';
                  tabTech = [tabTech dataStruct];
                  breakupFlag = 1;
                  g_decArgo_tabIceAbortedProf(end, 2) = 1;
               end

               % TECH_AUX_FLAG_IceProfileAbortAlarm
               idF = find(([techTimeData.techId] == 300001) & ([techTimeData.value] == 37));
               if (~isempty(idF))
                  % TECH_AUX_CLOCK_IceProfileAbortAlarm_YYYYMMDDHHMMSS
                  dataStruct = get_pfv2_tech_data_init_struct(techTimeData(idF).fileType, techTimeData(idF).missNum, techTimeData(idF).cyNum);
                  dataStruct.label = 'Ice algo profile aborted (time)';
                  dataStruct.techId = 2011;
                  dataStruct.value = datestr(techTimeData(idF).julD + g_decArgo_janFirst1950InMatlab, 'yyyymmddHHMMSS');
                  tabTech = [tabTech dataStruct];

                  % TECH_AUX_FLAG_IceProfileAbortAlarm_LOGICAL
                  dataStruct = get_pfv2_tech_data_init_struct(techTimeData(idF).fileType, techTimeData(idF).missNum, techTimeData(idF).cyNum);
                  dataStruct.label = 'Ice algo profile aborted';
                  dataStruct.techId = 2010;
                  dataStruct.value = '1';
                  tabTech = [tabTech dataStruct];
                  g_decArgo_tabIceAbortedProf(end, 2) = 1;
               end

               % FLAG_IceDetected_bit
               tabIceAbortedProf = g_decArgo_tabIceAbortedProf;
               [~, idSort] = sort(tabIceAbortedProf(:, 1));
               tabIceAbortedProf = tabIceAbortedProf(idSort, :);
               idStart = find(tabIceAbortedProf(:, 1) == a_cycleNum-7);
               if (isempty(idStart))
                  idStart = 1;
               end
               idStop = find(tabIceAbortedProf(:, 1) == a_cycleNum);
               if (all(diff(tabIceAbortedProf(idStart:idStop, 1)) == 1))
                  iceDetectedBit = num2str(tabIceAbortedProf(idStart:idStop, 2))';
                  dataStruct = get_pfv2_tech_data_init_struct(techData(1).fileType, techData(1).missNum, techData(1).cyNum);
                  dataStruct.label = 'Last 8 profiles aborted flags';
                  dataStruct.techId = 2013;
                  dataStruct.value = iceDetectedBit;
                  tabTech = [tabTech dataStruct];
               end

               % TECH_AUX_FLAG_IceAlgorithmStatus_bit

               % Transmission flag
               tabTransFlag = ~(satMaskFlag || isaFlag || hangingFlag || breakupFlag);
               if (tabTransFlag == 0)
                  if ((forcedFlag == 1) && (satMaskFlag == 0))
                     tabTransFlag = 1;
                  end
               end
               tabTech1 = tabTransFlag;

               % ICE algorithm activated flag
               tabTech2 = 0;
               if (~isempty(techData))
                  if (any([techData.techId] == 201100))
                     tabTech2 = 1;
                  end
               end

               % ICE surface avoidance flag
               tabTech3 = tabTech2; % i.e. always 1 when ICE algorithm is activated

               % Aborted profile flag
               tabTech4 = ~tabTransFlag;

               % ISA flag
               tabTech5 = isaFlag;

               % Breakup period flag
               tabTech6 = breakupFlag;

               % Hanging flag
               tabTech7 = hangingFlag;

               % Satellite mask flag
               tabTech8 = satMaskFlag;

               % Forced ascent flag
               tabTech9 = forcedFlag;

               tabFlag = [tabTech9 tabTech8 tabTech7 tabTech6 tabTech5 tabTech4 tabTech3 tabTech2 tabTech1];
               tabFlag = dec2bin(bin2dec(num2str(tabFlag)), 11);
               dataStruct = get_pfv2_tech_data_init_struct(techData(1).fileType, techData(1).missNum, techData(1).cyNum);
               dataStruct.label = 'Digest of ICE information';
               dataStruct.techId = 2014;
               dataStruct.value = tabFlag;
               tabTech = [tabTech dataStruct];
            end

            % PRES_IceAvoidance_dbar
            if (~isempty(techData))
               idF = find([techData.techId] == 201001);
               if (~isempty(idF))
                  dataStruct = get_pfv2_tech_data_init_struct(techData(idF).fileType, techData(idF).missNum, techData(idF).cyNum);
                  dataStruct.label = 'Abort pressure (min PRES meas available)';
                  dataStruct.techId = 2012;
                  dataStruct.value = techData(idF).value;
                  tabTech = [tabTech dataStruct];
               end
            end

            % add duplicated TECH data
            techData = [techData tabTech];

            % update TRAJ data (MC = 593 with Time and PRES of "ASCENT PERIGEE
            % (2010)")
            if (~isempty(techData))
               idF1 = find([techData.techId] == 201000);
               idF2 = find([techData.techId] == 201001);
               if (~isempty(idF1) && ~isempty(idF2))

                  [measStruct, ~] = create_one_meas_float_time_pfv2( ...
                     g_MC_IceAscentAbort, ...
                     techData(idF1).julD, g_JULD_STATUS_2, nan);

                  % add parameter variables to the structure
                  measStruct.paramList = get_netcdf_param_attributes('PRES');
                  measStruct.paramData = str2double(techData(idF2).value);

                  idNMeas = find([o_tabTrajNMeas.cycleNumber] == a_cycleNum);
                  if (~isempty(idNMeas))
                     tabMeas = o_tabTrajNMeas(idNMeas).tabMeas;
                     tabMeas = [tabMeas; measStruct];
                     o_tabTrajNMeas(idNMeas).tabMeas = tabMeas;
                  end
               end
            end
         end
      end

      % store technical information
      o_tabNcTechIndex = [o_tabNcTechIndex; [ones(length(techData), 1)*a_cycleNum [techData.techId]']];
      o_tabNcTechVal = [o_tabNcTechVal; {techData.value}'];

      % create time series of technical data (to be stored in TECH_AUX file)
      if (~isempty(techTimeData))
         juldMcList = unique([[techTimeData.julD]' [techTimeData.measCode]'], 'rows');
         for idJM = 1:size(juldMcList, 1)
            idForJM = find(([techTimeData.julD] == juldMcList(idJM, 1)) & ([techTimeData.measCode] == juldMcList(idJM, 2)));
            measCode = juldMcList(idJM, 2);
            if (measCode == -1) % cannot use nan (not working in unique (.., 'rows')
               measCode = g_MC_FillValue;
            end
            [measStruct, ~] = create_one_meas_float_time_pfv2( ...
               measCode, ...
               juldMcList(idJM, 1), g_JULD_STATUS_2, nan);

            % create parameter list and associated data
            paramList = [];
            paramIdList = [];
            paramData = [];
            paramAuxList = [];
            paramAuxIdList = [];
            paramAuxData = [];
            for id = idForJM
               idF = find(g_decArgo_outputNcParamId == techTimeData(id).techId);
               if (isempty(idF))
                  fprintf('ERROR: Float #%d Cycle #%d: Cannot find name and description of techId %d\n', ...
                     g_decArgo_floatNum, g_decArgo_cycleNum, techTimeData(id).techId);
                  continue
               end
               paramName = g_decArgo_outputNcParamLabel{idF};
               paramDescription = g_decArgo_outputNcParamDescription{idF};

               % replace templates in TECH labels
               if (~isempty(techTimeData(id).shortSensorName) || ~isempty(techTimeData(id).depthZoneNum))
                  if (~isempty(techTimeData(id).shortSensorName))
                     paramName = regexprep(paramName, '<short_sensor_name>', techTimeData(id).shortSensorName);
                     paramDescription = regexprep(paramDescription, '<short_sensor_name>', techTimeData(id).shortSensorName);
                  end
                  if (~isempty(techTimeData(id).depthZoneNum))
                     paramName = regexprep(paramName, '<Z>', num2str(techTimeData(id).depthZoneNum));
                     paramDescription = regexprep(paramDescription, '<Z>', num2str(techTimeData(id).depthZoneNum));
                  end

                  % update the reference lists if needed
                  idF = find(strcmp(paramName, g_decArgo_outputNcParamLabel));
                  if (isempty(idF))
                     % add a new entry in g_decArgo_outputNcParamId,
                     % g_decArgo_outputNcParamLabel and g_decArgo_outputNcParamDescription
                     ncParamId = techTimeData(id).techId + 1000000;
                     while (any(g_decArgo_outputNcParamId == ncParamId))
                        ncParamId = ncParamId + 1;
                     end
                     g_decArgo_outputNcParamId = [g_decArgo_outputNcParamId ncParamId];
                     g_decArgo_outputNcParamLabel{end+1} = paramName;
                     g_decArgo_outputNcParamDescription{end+1} = paramDescription;
                  else
                     ncParamId = g_decArgo_outputNcParamId(idF);
                  end
               else
                  ncParamId = techTimeData(id).techId;
               end

               paramNameForStruct = paramName;
               idUS = strfind(paramName, '_');
               if (strncmp(paramName, 'TECH_AUX_', length('TECH_AUX_')))
                  if (length(idUS) > 3)
                     paramUnits = paramName(idUS(4)+1:end);
                  else
                     paramUnits = '';
                  end
               else
                  if (length(idUS) > 1)
                     paramUnits = paramName(idUS(2)+1:end);
                     paramNameForStruct = paramName(1:idUS(2)-1);
                  else
                     paramUnits = '';
                  end
               end

               paramStruct = struct('name', paramNameForStruct, ...
                  'longName', paramDescription, ...
                  'standardName', '', ...
                  'fillValue', single(99999), ...
                  'units', paramUnits, ...
                  'validMin', '', ...
                  'validMax', '', ...
                  'axis', '', ...
                  'cFormat', '', ...
                  'fortranFormat', '', ...
                  'resolution', '', ...
                  'paramType', 't', ...
                  'paramNcType', 'NC_FLOAT', ...
                  'adjAllowed', 0);

               if (strncmp(paramName, 'TECH_AUX_', length('TECH_AUX_')))
                  paramAuxList = [paramAuxList paramStruct];
                  paramAuxIdList = [paramAuxIdList ncParamId];
                  paramAuxData = [paramAuxData techTimeData(id).value];
               else
                  paramList = [paramList paramStruct];
                  paramIdList = [paramIdList ncParamId];
                  paramData = [paramData techTimeData(id).value];
               end
            end

            if (~isempty(paramList))
               measStruct.paramList = paramList;
               measStruct.paramIdList = paramIdList;
               measStruct.paramData = paramData;
               tabTechNMeas.tabMeas = [tabTechNMeas.tabMeas; measStruct];
            end

            if (~isempty(paramAuxList))
               measStruct.paramList = paramAuxList;
               measStruct.paramIdList = paramAuxIdList;
               measStruct.paramData = paramAuxData;
               tabTechAuxNMeas.tabMeas = [tabTechAuxNMeas.tabMeas; measStruct];
            end
         end
      end
   end
end

if (~isempty(tabTechNMeas.tabMeas))
   o_tabTechNMeas = [o_tabTechNMeas tabTechNMeas];
end
if (~isempty(tabTechAuxNMeas.tabMeas))
   o_tabTechAuxNMeas = [o_tabTechAuxNMeas tabTechAuxNMeas];
end

return
