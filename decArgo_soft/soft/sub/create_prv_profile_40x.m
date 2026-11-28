% ------------------------------------------------------------------------------
% Create profiles of sampled measurements.
%
% SYNTAX :
% [o_desc2ParkProf, o_parkDriftProf, o_desc2ProfProf, ...
%   o_profDriftProf, o_ascProf, o_inAirProf] = ...
%   create_prv_profile_40x(a_dataDesc2Park, a_dataParkDrift, a_dataDesc2Prof, ...
%   a_dataProfDrift, a_dataAsc, a_dataInAir)
%
% INPUT PARAMETERS :
%   a_desc2ParkProf : desc2park profile data
%   a_parkDriftProf : parkDrift profile data
%   a_desc2ProfProf : desc2Prof profile data
%   a_profDriftProf : profDrift profile data
%   a_ascProf       : asc profile data
%   a_inAirProf     : inAir profile data
%
% OUTPUT PARAMETERS :
%   o_dataDesc2Park : desc2park data
%   o_dataParkDrift : parkDrift data
%   o_dataDesc2Prof : desc2Prof data
%   o_dataProfDrift : profDrift data
%   o_dataAsc       : asc data
%   o_dataInAir     : inAir data
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   09/23/2024 - RNU - creation
% ------------------------------------------------------------------------------
function [o_desc2ParkProf, o_parkDriftProf, o_desc2ProfProf, ...
   o_profDriftProf, o_ascProf, o_inAirProf] = ...
   create_prv_profile_40x(a_dataDesc2Park, a_dataParkDrift, a_dataDesc2Prof, ...
   a_dataProfDrift, a_dataAsc, a_dataInAir)

% output parameters initialization
o_desc2ParkProf = [];
o_parkDriftProf = [];
o_desc2ProfProf = [];
o_profDriftProf = [];
o_ascProf = [];
o_inAirProf = [];

% current float WMO number
global g_decArgo_floatNum;

% current cycle number
global g_decArgo_cycleNum;

% parameter added "on the fly" to meta-data file
global g_decArgo_addParamListImu;
global g_decArgo_addParamListCtd;


if (isempty(a_dataDesc2Park) && isempty(a_dataParkDrift) && ...
      isempty(a_dataDesc2Prof) && isempty(a_dataProfDrift) && ...
      isempty(a_dataAsc) && isempty(a_dataInAir))
   return
end

for file = 1:6
   if (file == 1)
      inputData = a_dataDesc2Park;
      direction = 'D';
   elseif (file == 2)
      inputData = a_dataParkDrift;
      direction = 'A';
   elseif (file == 3)
      inputData = a_dataDesc2Prof;
      direction = 'D';
   elseif (file == 4)
      inputData = a_dataProfDrift;
      direction = 'A';
   elseif (file == 5)
      inputData = a_dataAsc;
      direction = 'A';
   elseif (file == 6)
      inputData = a_dataInAir;
      direction = 'A';
   end

   if (isempty(inputData))
      continue
   end

   for idL = 1:size(inputData, 1)
      sensorNum = inputData{idL, 1};
      formatNum = inputData{idL, 2};
      data = inputData{idL, 3};

      profStruct = get_profile_init_struct(g_decArgo_cycleNum, -1, -1, -1);

      profStruct.direction = direction;
      if (sensorNum == 0)
         profStruct.sensorNumber = 101; % to go to PROF_AUX
      elseif (sensorNum == 2)
         profStruct.sensorNumber = 1;
      else
         profStruct.sensorNumber = 0;
      end
      profStruct.payloadSensorNumber = sensorNum;

      profStructAux = [];
      switch (sensorNum)

         case {0} % IMU

            paramJuld = get_netcdf_param_attributes('JULD');
            paramPres = get_netcdf_param_attributes('PRES');
            paramTilt = get_netcdf_param_attributes('TILT');

            profStruct.dateList = paramJuld;
            profStruct.paramList = [paramPres paramTilt];

            profStruct.dates = data(:, 1);
            profStruct.data = data(:, 2:3);

            profStruct.dates(isnan(profStruct.dates)) = paramJuld.fillValue;
            profStruct.data((isnan(profStruct.data(:, 1))), 1) = paramPres.fillValue;
            profStruct.data((isnan(profStruct.data(:, 2))), 2) = paramTilt.fillValue;

            % parameter added "on the fly" to meta-data file
            g_decArgo_addParamListImu{end+1} = 'TILT';
            g_decArgo_addParamListImu = unique(g_decArgo_addParamListImu, 'stable');

         case {1, 4} % SBE41, SBE61

            paramJuld = get_netcdf_param_attributes('JULD');
            paramPres = get_netcdf_param_attributes('PRES');
            paramTemp = get_netcdf_param_attributes('TEMP');
            paramSal = get_netcdf_param_attributes('PSAL');

            profStruct.dateList = paramJuld;
            profStruct.paramList = [paramPres paramTemp paramSal];

            profStruct.dates = data(:, 1);
            profStruct.data = data(:, 2:4);

            profStruct.dates(isnan(profStruct.dates)) = paramJuld.fillValue;
            profStruct.data((isnan(profStruct.data(:, 1))), 1) = paramPres.fillValue;
            profStruct.data((isnan(profStruct.data(:, 2))), 2) = paramTemp.fillValue;
            profStruct.data((isnan(profStruct.data(:, 3))), 3) = paramSal.fillValue;

         case 2 % Aanderaa 4330

            paramJuld = get_netcdf_param_attributes('JULD');
            paramPres = get_netcdf_param_attributes('PRES');
            paramC1PhaseDoxy = get_netcdf_param_attributes('C1PHASE_DOXY');
            paramC2PhaseDoxy = get_netcdf_param_attributes('C2PHASE_DOXY');
            paramTempDoxy = get_netcdf_param_attributes('TEMP_DOXY');

            profStruct.dateList = paramJuld;
            profStruct.paramList = [paramPres paramC1PhaseDoxy paramC2PhaseDoxy paramTempDoxy];

            profStruct.dates = data(:, 1);
            profStruct.data = data(:, 2:5);

            profStruct.dates(isnan(profStruct.dates)) = paramJuld.fillValue;
            profStruct.data((isnan(profStruct.data(:, 1))), 1) = paramPres.fillValue;
            profStruct.data((isnan(profStruct.data(:, 2))), 2) = paramC1PhaseDoxy.fillValue;
            profStruct.data((isnan(profStruct.data(:, 3))), 3) = paramC2PhaseDoxy.fillValue;
            profStruct.data((isnan(profStruct.data(:, 4))), 4) = paramTempDoxy.fillValue;

         case 3 % RBRargo3

            switch (formatNum)
               case 0

                  paramJuld = get_netcdf_param_attributes('JULD');
                  paramPres = get_netcdf_param_attributes('PRES');
                  paramTemp = get_netcdf_param_attributes('TEMP');
                  paramSal = get_netcdf_param_attributes('PSAL');

                  profStruct.dateList = paramJuld;
                  profStruct.paramList = [paramPres paramTemp paramSal];

                  profStruct.dates = data(:, 1);
                  profStruct.data = data(:, 2:4);

                  profStruct.dates(isnan(profStruct.dates)) = paramJuld.fillValue;
                  profStruct.data((isnan(profStruct.data(:, 1))), 1) = paramPres.fillValue;
                  profStruct.data((isnan(profStruct.data(:, 2))), 2) = paramTemp.fillValue;
                  profStruct.data((isnan(profStruct.data(:, 3))), 3) = paramSal.fillValue;

               case 2

                  paramJuld = get_netcdf_param_attributes('JULD');
                  paramPres = get_netcdf_param_attributes('PRES');
                  paramTemp = get_netcdf_param_attributes('TEMP');
                  paramSal = get_netcdf_param_attributes('PSAL');
                  paramTempCndc = get_netcdf_param_attributes('TEMP_CNDC');
                  paramSalNoCor = get_netcdf_param_attributes('PSAL_NoDynamicCorrection');

                  profStruct.dateList = paramJuld;
                  profStruct.paramList = [paramPres paramTemp paramSal paramTempCndc];

                  profStruct.dates = data(:, 1);
                  profStruct.data = data(:, [2 3 6 5]); % 'PSAL_DynamicCorrection' used as 'PSAL'

                  profStruct.dates(isnan(profStruct.dates)) = paramJuld.fillValue;
                  profStruct.data((isnan(profStruct.data(:, 1))), 1) = paramPres.fillValue;
                  profStruct.data((isnan(profStruct.data(:, 2))), 2) = paramTemp.fillValue;
                  profStruct.data((isnan(profStruct.data(:, 3))), 3) = paramSal.fillValue;
                  profStruct.data((isnan(profStruct.data(:, 4))), 4) = paramTempCndc.fillValue;

                  % store 'PSAL_NoDynamicCorrection' in PROF_AUX
                  profStructAux = get_profile_init_struct(g_decArgo_cycleNum, -1, -1, -1);

                  profStructAux.direction = direction;
                  profStructAux.sensorNumber = 103; % to go to PROF_AUX
                  profStruct.payloadSensorNumber = sensorNum;

                  profStructAux.dateList = paramJuld;
                  profStructAux.paramList = [paramPres paramSalNoCor];

                  profStructAux.dates = data(:, 1);
                  profStructAux.data = data(:, [2 4]);

                  profStructAux.dates(isnan(profStructAux.dates)) = paramJuld.fillValue;
                  profStructAux.data((isnan(profStructAux.data(:, 1))), 1) = paramPres.fillValue;
                  profStructAux.data((isnan(profStructAux.data(:, 2))), 2) = paramSalNoCor.fillValue;

                  % parameter added "on the fly" to meta-data file
                  g_decArgo_addParamListCtd{end+1} = 'TEMP_CNDC';
                  g_decArgo_addParamListCtd{end+1} = 'PSAL_NoDynamicCorrection';
                  g_decArgo_addParamListCtd = unique(g_decArgo_addParamListCtd, 'stable');

               case {1, 3, 4, 5, 6, 7, 8}

                  fprintf('ERROR: Float #%d: Format #%d of sensor #%d not implemented yet\n', ...
                     g_decArgo_floatNum, ...
                     formatNum, sensorNum);
                  return
            end
      end

      if (file == 1)
         o_desc2ParkProf = [o_desc2ParkProf profStruct profStructAux];
      elseif (file == 2)
         [profStruct, profStructAux] = add_drift_dates(profStruct, profStructAux, 21);
         o_parkDriftProf = [o_parkDriftProf profStruct profStructAux];
      elseif (file == 3)
         o_desc2ProfProf = [o_desc2ProfProf profStruct profStructAux];
      elseif (file == 4)
         [profStruct, profStructAux] = add_drift_dates(profStruct, profStructAux, 23);
         o_profDriftProf = [o_profDriftProf profStruct profStructAux];
      elseif (file == 5)
         o_ascProf = [o_ascProf profStruct profStructAux];
      elseif (file == 6)
         [profStruct, profStructAux] = add_drift_dates(profStruct, profStructAux, 25);
         o_inAirProf = [o_inAirProf profStruct profStructAux];
      end
   end
end

return

% ------------------------------------------------------------------------------
% Set drift measurement dates according to sampling period configuration
% parameter.
%
% SYNTAX :
% [o_dataProf, o_dataProfAux] = add_drift_dates(a_dataProf, a_dataProfAux, a_dataType)
%
% INPUT PARAMETERS :
%   a_dataProf    : input profile data
%   a_dataProfAux : input AUX profile data
%   a_dataType    : type of data (21: parkDrift, 23: profDrift, 25: inAir)
%
% OUTPUT PARAMETERS :
%   o_dataProf : output profile data
%   o_dataProfAux : output AUX profile data
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   09/24/2024 - RNU - creation
% ------------------------------------------------------------------------------
function [o_dataProf, o_dataProfAux] = add_drift_dates(a_dataProf, a_dataProfAux, a_dataType)

% output parameters initialization
o_dataProf = a_dataProf;
o_dataProfAux = a_dataProfAux;

% current float WMO number
global g_decArgo_floatNum;

% current cycle number
global g_decArgo_cycleNum;


paramJuld = get_netcdf_param_attributes('JULD');
for idLoop = 1:2
   if (idLoop == 1)
      if (~isempty(a_dataProf))
         dataProfIn = a_dataProf;
         dataProfOut = o_dataProf;
      else
         continue
      end
   elseif (idLoop == 2)
      if (~isempty(a_dataProfAux))
         dataProfIn = a_dataProfAux;
         dataProfOut = o_dataProfAux;
      else
         continue
      end
   end

   if (any(dataProfIn.dates == paramJuld.fillValue))

      configName = '';
      switch (a_dataType)
         case 21
            configName = sprintf('SENSORS-SENSOR%02d-PARK_DRIFT.P0', dataProfIn.payloadSensorNumber);
         case 23
            configName = sprintf('SENSORS-SENSOR%02d-PROF_DRIFT.P0', dataProfIn.payloadSensorNumber);
         case 25
            configName = sprintf('SENSORS-SENSOR%02d-IN_AIR.P0', dataProfIn.payloadSensorNumber);
      end

      if (isempty(configName))
         fprintf('ERROR: Float #%d Cycle #%d: Cannot determine CONFIG_NAME for sampling period\n', ...
            g_decArgo_floatNum, g_decArgo_cycleNum);
         return
      end

      samplingPeriodSec = get_config_value_pfv2_2(configName, dataProfIn.cycleNumber);
      if (~isempty(samplingPeriodSec))

         if (dataProfIn.dates(1) ~= paramJuld.fillValue)

            dataProfOut.datesTransFlag = zeros(size(dataProfOut.dates));
            dataProfOut.datesTransFlag(1) = 1;

            refDate = dataProfOut.dates(1);
            refDateId = 1;
            for id = 2:length(dataProfOut.dates)
               if (dataProfOut.dates(id) ~= paramJuld.fillValue)
                  refDate = dataProfOut.dates(id);
                  refDateId = id;
                  dataProfOut.datesTransFlag(id) = 1;
               else
                  dataProfOut.dates(id) = refDate + ((id-refDateId)*samplingPeriodSec)/86400;
               end
            end
         else
            fprintf('ERROR: Float #%d Cycle #%d: Base date is FillValue\n', ...
               g_decArgo_floatNum, g_decArgo_cycleNum);
            return
         end
      end
   else
      dataProfOut.datesTransFlag = ones(size(dataProfOut.dates));
   end

   if (idLoop == 1)
      o_dataProf = dataProfOut;
   elseif (idLoop == 2)
      o_dataProfAux = dataProfOut;
   end   
end

return
