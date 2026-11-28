% ------------------------------------------------------------------------------'
% Update meta-data stored in the json file.
%
% SYNTAX :
%  [o_metaData] = update_meta_data(a_metaData, a_decoderId)
%
% INPUT PARAMETERS :
%   a_metaData  : input meta-data to be updated
%   a_decoderId : float decoder Id
%
% OUTPUT PARAMETERS :
%   o_metaData : output updated meta-data
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   06/03/2016 - RNU - creation
% ------------------------------------------------------------------------------
function [o_metaData] = update_meta_data(a_metaData, a_decoderId)

% output parameters initialization
o_metaData = a_metaData;

% current float WMO number
global g_decArgo_floatNum;

% lists of managed decoders
global g_decArgo_decoderIdListMtime;


% list of decoder Ids implemented in the current decoder
decoderIdListNke = [1, 3, 4, 11, 12, 17, 19, 24, 25, 27, 28, 29, 30, 31, 32, ...
   105, 106, 107, 109, 110, 111, 112, 113, 114, 115, 116, ...
   121, 122, 123, 124, 125, 126, 127, 128, 129, 130, 131, 132, 133, 134, 135, 136, 137, 138, 139, 140, 141, 142, 143, 144, ...
   201, 202, 203, 204, 205, 206, 208, 209, 210, 211, 212, 222, 213, 214, 215, 216, 217, 218, 219, 220, 221, 223, 224, 225, 226, 227, 228, 229, 230, 231, 232, ...
   401, 402, 403, 404, ...
   301, 302, 303];
decoderIdListApex = [1001, 1002, 1003, 1004, 1005, 1006, 1007, 1008, 1009, 1010, 1011, 1012, 1013, 1014, 1015, 1016, 1021, 1022, ...
   1101, 1102, 1103, 1104, 1105, 1106, 1107, 1108, 1109, 1110, 1111, 1112, 1113, 1114, 1115, 1121, 1122, 1123, 1124, 1125, 1126, 1127, 1128, 1129, 1130, 1131, 1132, ...
   1314, 1321, 1322, 1323];
decoderIdListNavis = [1201];
decoderIdListNova = [2001, 2002, 2003];
decoderIdListNemo = [3001];
decoderIdList = [ ...
   decoderIdListNke ...
   decoderIdListApex ...
   decoderIdListNavis ...
   decoderIdListNova ...
   decoderIdListNemo];
% only to check that the function has been updated for each new decoder
if (~ismember(a_decoderId, decoderIdList))
   fprintf('ERROR: Float #%d: decoderId=%d is not present in the check list of the update_meta_data function\n', ...
      g_decArgo_floatNum, a_decoderId);
   return
end

% add a POSITIONING_SYSTEM = 'IRIDIUM' to GPS floats
% add a POSITIONING_SYSTEM = 'RAFOS' to NEMO floats
% set CONTROLLER_BOARD_TYPE_PRIMARY and BATTERY_TYPE
[o_metaData] = add_misc_meta_data(o_metaData, a_decoderId);

% add 'MTIME' parameter and associated SENSOR to specific floats
if (ismember(a_decoderId, g_decArgo_decoderIdListMtime))
   o_metaData = add_mtime_parameter(o_metaData);
end

fieldList = [ ...
   {'PARAMETER_SENSOR'} ...
   {'PARAMETER_UNITS'} ...
   {'PARAMETER_ACCURACY'} ...
   {'PARAMETER_RESOLUTION'} ...
   {'PREDEPLOYMENT_CALIB_EQUATION'} ...
   {'PREDEPLOYMENT_CALIB_COEFFICIENT'} ...
   {'PREDEPLOYMENT_CALIB_COMMENT'} ...
   ];

if (isfield(o_metaData, 'PARAMETER'))

   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   % update parameter list

   [o_metaData] = update_parameter_list_ctd(o_metaData, a_decoderId);
   [o_metaData] = update_parameter_list_oxygen(o_metaData, a_decoderId);
   [o_metaData] = update_parameter_list_radiometry(o_metaData, a_decoderId);
   [o_metaData] = update_parameter_list_backscattering(o_metaData, a_decoderId);
   [o_metaData] = update_parameter_list_nitrate(o_metaData, a_decoderId);
   [o_metaData] = update_parameter_list_chla(o_metaData, a_decoderId);
   [o_metaData] = update_parameter_list_cdom(o_metaData, a_decoderId);
   [o_metaData] = update_parameter_list_ph(o_metaData, a_decoderId);
   [o_metaData] = update_parameter_list_cp(o_metaData, a_decoderId);
   [o_metaData] = update_parameter_list_turbidity(o_metaData, a_decoderId);
   [o_metaData] = update_parameter_list_rafos(o_metaData, a_decoderId);
   [o_metaData] = update_parameter_list_uvp(o_metaData, a_decoderId);
   [o_metaData] = update_parameter_list_ramses_acc(o_metaData, a_decoderId);
   [o_metaData] = update_parameter_list_pal(o_metaData, a_decoderId);
   [o_metaData] = update_parameter_list_imu(o_metaData, a_decoderId);

   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   % create empty meta-data structures

   paramList = struct2cell(o_metaData.PARAMETER);
   fieldNames = fieldnames(o_metaData.PARAMETER);
   paramNumList = nan(1, length(fieldNames));
   for id = 1:length(fieldNames)
      idF = strfind(fieldNames{id}, '_');
      paramNumList(id) = str2double(fieldNames{id}(idF(end)+1:end));
   end
   for idF = 1:length(fieldList)
      if (isempty(o_metaData.(fieldList{idF})))
         for id = paramNumList
            o_metaData.(fieldList{idF}).([fieldList{idF} '_' num2str(id)]) = '';
         end
      else
         tempStruct = o_metaData.(fieldList{idF});
         o_metaData.(fieldList{idF}) = [];
         for id = paramNumList
            fName = [fieldList{idF} '_' num2str(id)];
            if (isfield(tempStruct, fName))
               o_metaData.(fieldList{idF}).(fName) = tempStruct.(fName);
            else
               o_metaData.(fieldList{idF}).(fName) = '';
            end
         end
      end
   end

   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   % update meta-data (for parameters of the fieldList list)

   % for PREDEPLOYMENT_CALIB_* with 4096 char constraint
   for loopNum = 1:14
      for idP = 1:length(paramList)
         switch (loopNum)
            case 1
               % update CTD meta-data
               [param, paramSensor, paramUnits, paramAccuracy, paramResolution, ...
                  preCalibEq, preCalibCoef, preCalibComment] = get_meta_data_ctd(paramList{idP}, a_decoderId, o_metaData);
            case 2
               % update OXYGEN meta-data
               [param, paramSensor, paramUnits, paramAccuracy, paramResolution, ...
                  preCalibEq, preCalibCoef, preCalibComment] = get_meta_data_oxygen(paramList{idP}, a_decoderId, o_metaData);
            case 3
               % update RADIOMETRY meta-data
               [param, paramSensor, paramUnits, paramAccuracy, paramResolution, ...
                  preCalibEq, preCalibCoef, preCalibComment] = get_meta_data_radiometry(paramList{idP}, a_decoderId);
            case 4
               % update BACKSCATTERING meta-data
               [param, paramSensor, paramUnits, paramAccuracy, paramResolution, ...
                  preCalibEq, preCalibCoef, preCalibComment] = get_meta_data_backscattering(paramList{idP}, a_decoderId, o_metaData);
            case 5
               % update NITRATE meta-data
               [param, paramSensor, paramUnits, paramAccuracy, paramResolution, ...
                  preCalibEq, preCalibCoef, preCalibComment] = get_meta_data_nitrate(paramList{idP}, a_decoderId);
            case 6
               % update CHLA meta-data
               [param, paramSensor, paramUnits, paramAccuracy, paramResolution, ...
                  preCalibEq, preCalibCoef, preCalibComment] = get_meta_data_chla(paramList{idP}, a_decoderId, o_metaData);
            case 7
               % update CDOM meta-data
               [param, paramSensor, paramUnits, paramAccuracy, paramResolution, ...
                  preCalibEq, preCalibCoef, preCalibComment] = get_meta_data_cdom(paramList{idP}, a_decoderId, o_metaData);
            case 8
               % update PH meta-data
               [param, paramSensor, paramUnits, paramAccuracy, paramResolution, ...
                  preCalibEq, preCalibCoef, preCalibComment] = get_meta_data_ph(paramList{idP}, a_decoderId);
            case 9
               % update CP meta-data
               [param, paramSensor, paramUnits, paramAccuracy, paramResolution, ...
                  preCalibEq, preCalibCoef, preCalibComment] = get_meta_data_cp(paramList{idP}, a_decoderId);
            case 10
               % update TURBIDITY meta-data
               [param, paramSensor, paramUnits, paramAccuracy, paramResolution, ...
                  preCalibEq, preCalibCoef, preCalibComment] = get_meta_data_turbidity(paramList{idP}, a_decoderId);
            case 11
               % update RAFOS meta-data
            case 12
               % update UVP meta-data
            case 13
               % update RAMSES_ACC meta-data
            case 14
               % update PAL meta-data

            otherwise
               fprintf('ERROR: Float #%d: inconsistency in implementation\n', ...
                  g_decArgo_floatNum);
               continue
         end

         if (~isempty(param))

            % check meta data length
            FORMAT_SIZE = 4096;
            if (length(preCalibEq) > FORMAT_SIZE)
               fprintf('ERROR: Float #%d: ''PREDEPLOYMENT_CALIB_EQUATION'' information exceeds format size (%d > STRING%d) - cut to fit the format\n', ...
                  g_decArgo_floatNum, length(preCalibEq), FORMAT_SIZE);
               preCalibEq = preCalibEq(1:FORMAT_SIZE);
            end
            if (length(preCalibCoef) > FORMAT_SIZE)
               fprintf('ERROR: Float #%d: ''PREDEPLOYMENT_CALIB_COEFFICIENT'' information exceeds format size (%d > STRING%d) - cut to fit the format\n', ...
                  g_decArgo_floatNum, length(preCalibCoef), FORMAT_SIZE);
               preCalibCoef = preCalibCoef(1:FORMAT_SIZE);
            end
            if (length(preCalibComment) > FORMAT_SIZE)
               fprintf('ERROR: Float #%d: ''PREDEPLOYMENT_CALIB_COMMENT'' information exceeds format size (%d > STRING%d) - cut to fit the format\n', ...
                  g_decArgo_floatNum, length(preCalibComment), FORMAT_SIZE);
               preCalibComment = preCalibComment(1:FORMAT_SIZE);
            end

            o_metaData.PARAMETER_SENSOR.(['PARAMETER_SENSOR_' num2str(paramNumList(idP))]) = paramSensor;
            o_metaData.PARAMETER_UNITS.(['PARAMETER_UNITS_' num2str(paramNumList(idP))]) = paramUnits;
            o_metaData.PARAMETER_ACCURACY.(['PARAMETER_ACCURACY_' num2str(paramNumList(idP))]) = paramAccuracy;
            o_metaData.PARAMETER_RESOLUTION.(['PARAMETER_RESOLUTION_' num2str(paramNumList(idP))]) = paramResolution;
            o_metaData.PREDEPLOYMENT_CALIB_EQUATION.(['PREDEPLOYMENT_CALIB_EQUATION_' num2str(paramNumList(idP))]) = preCalibEq;
            o_metaData.PREDEPLOYMENT_CALIB_COEFFICIENT.(['PREDEPLOYMENT_CALIB_COEFFICIENT_' num2str(paramNumList(idP))]) = preCalibCoef;
            o_metaData.PREDEPLOYMENT_CALIB_COMMENT.(['PREDEPLOYMENT_CALIB_COMMENT_' num2str(paramNumList(idP))]) = preCalibComment;
         end
      end
   end

   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   
   % for PREDEPLOYMENT_CALIB_* with 8192 char constraint
   for loopNum = 1:15
      for idP = 1:length(paramList)
         switch (loopNum)
            case 1
               % update CTD meta-data
            case 2
               % update OXYGEN meta-data
            case 3
               % update RADIOMETRY meta-data
            case 4
               % update BACKSCATTERING meta-data
            case 5
               % update NITRATE meta-data
            case 6
               % update CHLA meta-data
            case 7
               % update CDOM meta-data
            case 8
               % update PH meta-data
            case 9
               % update CP meta-data
            case 10
               % update TURBIDITY meta-data
            case 11
               % update RAFOS meta-data
               [param, paramSensor, paramUnits, paramAccuracy, paramResolution, ...
                  preCalibEq, preCalibCoef, preCalibComment] = get_meta_data_rafos(paramList{idP}, a_decoderId);
            case 12
               % update UVP meta-data
               [param, paramSensor, paramUnits, paramAccuracy, paramResolution, ...
                  preCalibEq, preCalibCoef, preCalibComment] = get_meta_data_uvp(paramList{idP}, a_decoderId);
            case 13
               % update RAMSES_ACC meta-data
               [param, paramSensor, paramUnits, paramAccuracy, paramResolution, ...
                  preCalibEq, preCalibCoef, preCalibComment] = get_meta_data_ramses_acc(paramList{idP}, a_decoderId);
            case 14
               % update PAL meta-data
               [param, paramSensor, paramUnits, paramAccuracy, paramResolution, ...
                  preCalibEq, preCalibCoef, preCalibComment] = get_meta_data_pal(paramList{idP}, a_decoderId);
            case 15
               % update IMU meta-data
               [param, paramSensor, paramUnits, paramAccuracy, paramResolution, ...
                  preCalibEq, preCalibCoef, preCalibComment] = get_meta_data_imu(paramList{idP}, a_decoderId);

            otherwise
               fprintf('ERROR: Float #%d: inconsistency in implementation\n', ...
                  g_decArgo_floatNum);
               continue
         end

         if (~isempty(param))

            % check meta data length
            FORMAT_SIZE = 8192;
            if (length(preCalibEq) > FORMAT_SIZE)
               fprintf('ERROR: Float #%d: ''PREDEPLOYMENT_CALIB_EQUATION'' information exceeds format size (%d > STRING%d) - cut to fit the format\n', ...
                  g_decArgo_floatNum, length(preCalibEq), FORMAT_SIZE);
               preCalibEq = preCalibEq(1:FORMAT_SIZE);
            end
            if (length(preCalibCoef) > FORMAT_SIZE)
               fprintf('ERROR: Float #%d: ''PREDEPLOYMENT_CALIB_COEFFICIENT'' information exceeds format size (%d > STRING%d) - cut to fit the format\n', ...
                  g_decArgo_floatNum, length(preCalibCoef), FORMAT_SIZE);
               preCalibCoef = preCalibCoef(1:FORMAT_SIZE);
            end
            if (length(preCalibComment) > FORMAT_SIZE)
               fprintf('ERROR: Float #%d: ''PREDEPLOYMENT_CALIB_COMMENT'' information exceeds format size (%d > STRING%d) - cut to fit the format\n', ...
                  g_decArgo_floatNum, length(preCalibComment), FORMAT_SIZE);
               preCalibComment = preCalibComment(1:FORMAT_SIZE);
            end

            o_metaData.PARAMETER_SENSOR.(['PARAMETER_SENSOR_' num2str(paramNumList(idP))]) = paramSensor;
            o_metaData.PARAMETER_UNITS.(['PARAMETER_UNITS_' num2str(paramNumList(idP))]) = paramUnits;
            o_metaData.PARAMETER_ACCURACY.(['PARAMETER_ACCURACY_' num2str(paramNumList(idP))]) = paramAccuracy;
            o_metaData.PARAMETER_RESOLUTION.(['PARAMETER_RESOLUTION_' num2str(paramNumList(idP))]) = paramResolution;
            o_metaData.PREDEPLOYMENT_CALIB_EQUATION.(['PREDEPLOYMENT_CALIB_EQUATION_' num2str(paramNumList(idP))]) = preCalibEq;
            o_metaData.PREDEPLOYMENT_CALIB_COEFFICIENT.(['PREDEPLOYMENT_CALIB_COEFFICIENT_' num2str(paramNumList(idP))]) = preCalibCoef;
            o_metaData.PREDEPLOYMENT_CALIB_COMMENT.(['PREDEPLOYMENT_CALIB_COMMENT_' num2str(paramNumList(idP))]) = preCalibComment;
         end
      end
   end
else
   fprintf('WARNING: Float #%d: ''PARAMETER'' field not found in Json meta-data information - parameter information cannot be updated\n', ...
      g_decArgo_floatNum);
end

return

% ------------------------------------------------------------------------------
% Update misc meta data.
%
% SYNTAX :
%  [o_metaData] = add_misc_meta_data(a_metaData, a_decoderId)
%
% INPUT PARAMETERS :
%   a_metaData  : input meta-data to be updated
%   a_decoderId : float decoder Id
%
% OUTPUT PARAMETERS :
%   o_metaData : output updated meta-data
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   02/27/2021 - RNU - creation
% ------------------------------------------------------------------------------
function [o_metaData] = add_misc_meta_data(a_metaData, a_decoderId)

% output parameters initialization
o_metaData = a_metaData;

% current float WMO number
global g_decArgo_floatNum;

% lists of managed decoders
global g_decArgo_decoderIdListNkeIridiumDeep;
global g_decArgo_decoderIdListNkePfv2IridiumRudics;
global g_decArgo_decoderIdListNkePfv2Iridium;
global g_decArgo_decoderIdListNkeCts4;
global g_decArgo_decoderIdListNkeCts5Osean;
global g_decArgo_decoderIdListNkeCts5Usea;
global g_decArgo_decoderIdListNkeCts5;
global g_decArgo_decoderIdListNke;
global g_decArgo_decoderIdListApexApf9Argos;
global g_decArgo_decoderIdListApexApf9Iridium;
global g_decArgo_decoderIdListApexApf11Iridium;
global g_decArgo_decoderIdListApexApf11Argos;
global g_decArgo_decoderIdListApex;
global g_decArgo_decoderIdListNemo;


% add a POSITIONING_SYSTEM = 'IRIDIUM' to GPS floats
if (~ismember(a_decoderId, g_decArgo_decoderIdListNkeCts4) && ... % because this should not be done for Provor CTS4 floats
      ~ismember(a_decoderId, g_decArgo_decoderIdListNkeCts5) && ... % because this should not be done for Provor CTS5 floats
      ~ismember(a_decoderId, g_decArgo_decoderIdListNkePfv2IridiumRudics) && ... % because this should not be done for Arvor PFV2 Rudics floats
      ~(fix(a_decoderId/100) == 11) && ... % because this should not be done for Apex Iridium Rudics floats
      ~(fix(a_decoderId/100) == 12)) % because this should not be done for Navis floats
   if ((isfield(o_metaData, 'POSITIONING_SYSTEM')) && ...
         (isfield(o_metaData.POSITIONING_SYSTEM, 'POSITIONING_SYSTEM_1')) && ...
         (strcmp(o_metaData.POSITIONING_SYSTEM.POSITIONING_SYSTEM_1, 'GPS')) && ...
         ~(isfield(o_metaData.POSITIONING_SYSTEM, 'POSITIONING_SYSTEM_2')))
      o_metaData.POSITIONING_SYSTEM.POSITIONING_SYSTEM_2 = 'IRIDIUM';

      fprintf('INFO: Float #%d: adding ''POSITIONING_SYSTEM = IRIDIUM'' to float positioning systems\n', ...
         g_decArgo_floatNum);
   end
end

% add a POSITIONING_SYSTEM = 'RAFOS' to NEMO floats
if (ismember(a_decoderId, g_decArgo_decoderIdListNemo))
   if ((isfield(o_metaData, 'POSITIONING_SYSTEM')) && ...
         (isfield(o_metaData.POSITIONING_SYSTEM, 'POSITIONING_SYSTEM_1')) && ...
         (strcmp(o_metaData.POSITIONING_SYSTEM.POSITIONING_SYSTEM_1, 'GPS')) && ...
         (isfield(o_metaData.POSITIONING_SYSTEM, 'POSITIONING_SYSTEM_2')) && ...
         (strcmp(o_metaData.POSITIONING_SYSTEM.POSITIONING_SYSTEM_2, 'IRIDIUM')) && ...
         ~(isfield(o_metaData.POSITIONING_SYSTEM, 'POSITIONING_SYSTEM_3')))
      o_metaData.POSITIONING_SYSTEM.POSITIONING_SYSTEM_3 = 'RAFOS';

      fprintf('INFO: Float #%d: adding ''POSITIONING_SYSTEM = RAFOS'' to float positioning systems\n', ...
         g_decArgo_floatNum);
   end
end

% set CONTROLLER_BOARD_TYPE_PRIMARY
if (isfield(o_metaData, 'CONTROLLER_BOARD_TYPE_PRIMARY') && ...
      isempty(o_metaData.CONTROLLER_BOARD_TYPE_PRIMARY))
   if (ismember(a_decoderId, g_decArgo_decoderIdListNke))
      if (ismember(a_decoderId, g_decArgo_decoderIdListNkeCts5))
         o_metaData.CONTROLLER_BOARD_TYPE_PRIMARY = 'APMT';
      elseif (ismember(a_decoderId, g_decArgo_decoderIdListNkePfv2Iridium))
         o_metaData.CONTROLLER_BOARD_TYPE_PRIMARY = 'PFV2';
      else
         o_metaData.CONTROLLER_BOARD_TYPE_PRIMARY = 'I535';
      end
   elseif (ismember(a_decoderId, g_decArgo_decoderIdListApex))
      if (ismember(a_decoderId, g_decArgo_decoderIdListApexApf9Argos) || ...
            ismember(a_decoderId, g_decArgo_decoderIdListApexApf9Iridium))
         o_metaData.CONTROLLER_BOARD_TYPE_PRIMARY = 'APF9';
      elseif (ismember(a_decoderId, g_decArgo_decoderIdListApexApf11Argos) || ...
            ismember(a_decoderId, g_decArgo_decoderIdListApexApf11Iridium))
         o_metaData.CONTROLLER_BOARD_TYPE_PRIMARY = 'APF11';
      end
   end
end

% set CONTROLLER_BOARD_TYPE_SECONDARY
if (isfield(o_metaData, 'CONTROLLER_BOARD_TYPE_SECONDARY') && ...
      isempty(o_metaData.CONTROLLER_BOARD_TYPE_SECONDARY))
   if (ismember(a_decoderId, g_decArgo_decoderIdListNkeCts5))
      if (ismember(a_decoderId, g_decArgo_decoderIdListNkeCts5Osean))
         o_metaData.CONTROLLER_BOARD_TYPE_PRIMARY = 'OSEAN';
      elseif (ismember(a_decoderId, g_decArgo_decoderIdListNkeCts5Usea))
         o_metaData.CONTROLLER_BOARD_TYPE_PRIMARY = 'USEA';
      end
   end
end

% set BATTERY_TYPE
if (isfield(o_metaData, 'BATTERY_TYPE') && ...
      isempty(o_metaData.BATTERY_TYPE))
   if (ismember(a_decoderId, g_decArgo_decoderIdListNke))
      if (ismember(a_decoderId, g_decArgo_decoderIdListNkeIridiumDeep))
         o_metaData.BATTERY_TYPE = 'SAFT Lithium 14.5 V';
      else
         o_metaData.BATTERY_TYPE = 'SAFT Lithium 11 V';
      end
   end
end

return

% ------------------------------------------------------------------------------
% Add 'MTIME' parameter and associated SENSOR in meta-data.
%
% SYNTAX :
%  [o_metaData] = add_mtime_parameter(a_metaData)
%
% INPUT PARAMETERS :
%   a_metaData  : input meta-data to be updated
%
% OUTPUT PARAMETERS :
%   o_metaData : output updated meta-data
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   07/13/2018 - RNU - creation
% ------------------------------------------------------------------------------
function [o_metaData] = add_mtime_parameter(a_metaData)

% output parameters initialization
o_metaData = a_metaData;


if (isfield(a_metaData, 'SENSOR') && ...
      isfield(a_metaData, 'SENSOR_MAKER') && ...
      isfield(a_metaData, 'PLATFORM_MAKER') && ...
      isfield(a_metaData, 'SENSOR_MODEL') && ...
      isfield(a_metaData, 'SENSOR_SERIAL_NO') && ...
      isfield(a_metaData, 'SENSOR_FIRMWARE_VERSION') && ...
      isfield(a_metaData, 'PARAMETER') && ...
      isfield(a_metaData, 'PARAMETER_SENSOR') && ...
      isfield(a_metaData, 'PARAMETER_UNITS') && ...
      isfield(a_metaData, 'PARAMETER_ACCURACY') && ...
      isfield(a_metaData, 'PARAMETER_RESOLUTION') && ...
      isfield(a_metaData, 'PREDEPLOYMENT_CALIB_EQUATION') && ...
      isfield(a_metaData, 'PREDEPLOYMENT_CALIB_COEFFICIENT') && ...
      isfield(a_metaData, 'PREDEPLOYMENT_CALIB_COMMENT'))

   paramMtime = get_netcdf_param_attributes('MTIME');

   o_metaData = add_field_in_top(o_metaData, 'SENSOR');
   o_metaData.SENSOR.SENSOR_1 = 'FLOATCLOCK_MTIME';
   o_metaData = add_field_in_top(o_metaData, 'SENSOR_MAKER');
   o_metaData.SENSOR_MAKER.SENSOR_MAKER_1 = o_metaData.PLATFORM_MAKER;
   o_metaData = add_field_in_top(o_metaData, 'SENSOR_MODEL');
   o_metaData.SENSOR_MODEL.SENSOR_MODEL_1 = 'FLOATCLOCK';
   o_metaData = add_field_in_top(o_metaData, 'SENSOR_SERIAL_NO');
   o_metaData = add_field_in_top(o_metaData, 'SENSOR_FIRMWARE_VERSION');
   o_metaData = add_field_in_top(o_metaData, 'PARAMETER');
   o_metaData.PARAMETER.PARAMETER_1 = 'MTIME';
   o_metaData = add_field_in_top(o_metaData, 'PARAMETER_SENSOR');
   o_metaData.PARAMETER_SENSOR.PARAMETER_SENSOR_1 = 'FLOATCLOCK_MTIME';
   o_metaData = add_field_in_top(o_metaData, 'PARAMETER_UNITS');
   o_metaData.PARAMETER_UNITS.PARAMETER_UNITS_1 = paramMtime.units;
   o_metaData = add_field_in_top(o_metaData, 'PARAMETER_ACCURACY');
   o_metaData = add_field_in_top(o_metaData, 'PARAMETER_RESOLUTION');
   o_metaData = add_field_in_top(o_metaData, 'PREDEPLOYMENT_CALIB_EQUATION');
   o_metaData.PREDEPLOYMENT_CALIB_EQUATION.PREDEPLOYMENT_CALIB_EQUATION_1 = 'none';
   o_metaData = add_field_in_top(o_metaData, 'PREDEPLOYMENT_CALIB_COEFFICIENT');
   o_metaData.PREDEPLOYMENT_CALIB_COEFFICIENT.PREDEPLOYMENT_CALIB_COEFFICIENT_1 = 'none';
   o_metaData = add_field_in_top(o_metaData, 'PREDEPLOYMENT_CALIB_COMMENT');

end

return

% ------------------------------------------------------------------------------
% Insert a new field at the first place of the given structure and fill it with
% ' '.
%
% SYNTAX :
%  [o_metaData] = add_field_in_top(a_metaData, a_fieldName)
%
% INPUT PARAMETERS :
%   a_metaData  : input meta-data to be updated
%   a_fieldName : concerned field name
%
% OUTPUT PARAMETERS :
%   o_metaData : output updated meta-data
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   07/13/2018 - RNU - creation
% ------------------------------------------------------------------------------
function [o_metaData] = add_field_in_top(a_metaData, a_fieldName)

% output parameters initialization
o_metaData = a_metaData;


if (~isempty(o_metaData.(a_fieldName)))
   fieldNames = fieldnames(o_metaData.(a_fieldName));
   for id = length(fieldNames):-1:1
      o_metaData.(a_fieldName).([a_fieldName '_' num2str(id+1)]) = o_metaData.(a_fieldName).([a_fieldName '_' num2str(id)]);
   end
   o_metaData.(a_fieldName).([a_fieldName '_1']) = '';
end

return

% ------------------------------------------------------------------------------
% Update parameter list for ctd associated parameters.
%
% SYNTAX :
%  [o_metaData] = update_parameter_list_ctd(a_metaData, a_decoderId)
%
% INPUT PARAMETERS :
%   a_metaData  : input meta-data to be updated
%   a_decoderId : float decoder Id
%
% OUTPUT PARAMETERS :
%   o_metaData : output updated meta-data
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   03/24/2017 - RNU - creation
% ------------------------------------------------------------------------------
function [o_metaData] = update_parameter_list_ctd(a_metaData, a_decoderId)

% output parameters initialization
o_metaData = a_metaData;

% parameter added "on the fly" to meta-data file
global g_decArgo_addParamListCtd;


% lists of managed decoders
global g_decArgo_decoderIdListNkePfv2Iridium;

paramList = [ ...
   {'PRES'} ...
   {'TEMP'} ...
   {'PSAL'} ...
   ];

if (~isempty(g_decArgo_addParamListCtd))
   paramList = [paramList g_decArgo_addParamListCtd];

   if (ismember(a_decoderId, g_decArgo_decoderIdListNkePfv2Iridium))
      if (ismember('TEMP_CNDC', paramList))
         % 'TEMP_CNDC' has been added because when the output CTD Format #2 is
         % used we should also add the associated sensor ('CTD_TEMP_CNDC')
         if (~any(strcmp(struct2cell(o_metaData.SENSOR), 'CTD_TEMP_CNDC')))
            idCtdCndc = find(strcmp(struct2cell(o_metaData.SENSOR), 'CTD_CNDC'));
            nbFields = length(fieldnames(o_metaData.SENSOR));
            o_metaData.SENSOR.(['SENSOR_' num2str(nbFields+1)]) = 'CTD_TEMP_CNDC';
            o_metaData.SENSOR_MAKER.(['SENSOR_MAKER_' num2str(nbFields+1)]) = '';
            if (isfield(o_metaData.SENSOR_MAKER, ['SENSOR_MAKER_' num2str(idCtdCndc)]))
               o_metaData.SENSOR_MAKER.(['SENSOR_MAKER_' num2str(nbFields+1)]) = o_metaData.SENSOR_MAKER.(['SENSOR_MAKER_' num2str(idCtdCndc)]);
            end
            o_metaData.SENSOR_MODEL.(['SENSOR_MODEL_' num2str(nbFields+1)]) = '';
            if (isfield(o_metaData.SENSOR_MODEL, ['SENSOR_MODEL_' num2str(idCtdCndc)]))
               o_metaData.SENSOR_MODEL.(['SENSOR_MODEL_' num2str(nbFields+1)]) = o_metaData.SENSOR_MODEL.(['SENSOR_MODEL_' num2str(idCtdCndc)]);
            end
            o_metaData.SENSOR_SERIAL_NO.(['SENSOR_SERIAL_NO_' num2str(nbFields+1)]) = '';
            if (isfield(o_metaData.SENSOR_SERIAL_NO, ['SENSOR_SERIAL_NO_' num2str(idCtdCndc)]))
               o_metaData.SENSOR_SERIAL_NO.(['SENSOR_SERIAL_NO_' num2str(nbFields+1)]) = o_metaData.SENSOR_SERIAL_NO.(['SENSOR_SERIAL_NO_' num2str(idCtdCndc)]);
            end
            o_metaData.SENSOR_FIRMWARE_VERSION.(['SENSOR_FIRMWARE_VERSION_' num2str(nbFields+1)]) = '';
            if (isfield(o_metaData.SENSOR_FIRMWARE_VERSION, ['SENSOR_FIRMWARE_VERSION_' num2str(idCtdCndc)]))
               o_metaData.SENSOR_FIRMWARE_VERSION.(['SENSOR_FIRMWARE_VERSION_' num2str(nbFields+1)]) = o_metaData.SENSOR_FIRMWARE_VERSION.(['SENSOR_FIRMWARE_VERSION_' num2str(idCtdCndc)]);
            end
         end
      end
      if (ismember('PSAL_NoDynamicCorrection', paramList))
         % 'PSAL_NoDynamicCorrection' has been added because when the output CTD
         % Format #2 is used we should also add the associated sensor
         % ('AUX_CTD_CNDC')
         if (~any(strcmp(struct2cell(o_metaData.SENSOR), 'AUX_CTD_CNDC')))
            idCtdCndc = find(strcmp(struct2cell(o_metaData.SENSOR), 'CTD_CNDC'));
            nbFields = length(fieldnames(o_metaData.SENSOR));
            o_metaData.SENSOR.(['SENSOR_' num2str(nbFields+1)]) = 'AUX_CTD_CNDC';
            o_metaData.SENSOR_MAKER.(['SENSOR_MAKER_' num2str(nbFields+1)]) = '';
            if (isfield(o_metaData.SENSOR_MAKER, ['SENSOR_MAKER_' num2str(idCtdCndc)]))
               o_metaData.SENSOR_MAKER.(['SENSOR_MAKER_' num2str(nbFields+1)]) = o_metaData.SENSOR_MAKER.(['SENSOR_MAKER_' num2str(idCtdCndc)]);
            end
            o_metaData.SENSOR_MODEL.(['SENSOR_MODEL_' num2str(nbFields+1)]) = '';
            if (isfield(o_metaData.SENSOR_MODEL, ['SENSOR_MODEL_' num2str(idCtdCndc)]))
               o_metaData.SENSOR_MODEL.(['SENSOR_MODEL_' num2str(nbFields+1)]) = o_metaData.SENSOR_MODEL.(['SENSOR_MODEL_' num2str(idCtdCndc)]);
            end
            o_metaData.SENSOR_SERIAL_NO.(['SENSOR_SERIAL_NO_' num2str(nbFields+1)]) = '';
            if (isfield(o_metaData.SENSOR_SERIAL_NO, ['SENSOR_SERIAL_NO_' num2str(idCtdCndc)]))
               o_metaData.SENSOR_SERIAL_NO.(['SENSOR_SERIAL_NO_' num2str(nbFields+1)]) = o_metaData.SENSOR_SERIAL_NO.(['SENSOR_SERIAL_NO_' num2str(idCtdCndc)]);
            end
            o_metaData.SENSOR_FIRMWARE_VERSION.(['SENSOR_FIRMWARE_VERSION_' num2str(nbFields+1)]) = '';
            if (isfield(o_metaData.SENSOR_FIRMWARE_VERSION, ['SENSOR_FIRMWARE_VERSION_' num2str(idCtdCndc)]))
               o_metaData.SENSOR_FIRMWARE_VERSION.(['SENSOR_FIRMWARE_VERSION_' num2str(nbFields+1)]) = o_metaData.SENSOR_FIRMWARE_VERSION.(['SENSOR_FIRMWARE_VERSION_' num2str(idCtdCndc)]);
            end
         end
      end
   end
end

% add parameter associated fields
o_metaData = generate_parameter_fields(o_metaData, paramList);

return

% ------------------------------------------------------------------------------
% Update meta-data for ctd associated parameters.
%
% SYNTAX :
%  [o_param, o_paramSensor, o_paramUnits, o_paramAccuracy, o_paramResolution, ...
%    o_preCalibEq, o_preCalibCoef, o_preCalibComment] = get_meta_data_ctd(a_paramName, a_decoderId, a_metaData)
%
% INPUT PARAMETERS :
%   a_paramName : input parameter to be updated
%   a_decoderId : float decoder Id
%   a_metaData  : input meta-data to be updated
%
% OUTPUT PARAMETERS :
%   o_param           : output updated PARAMETER information
%   o_paramSensor     : output updated PARAMETER_SENSOR information
%   o_paramUnits      : output updated PARAMETER_UNITS information
%   o_paramAccuracy   : output updated PARAMETER_ACCURACY information
%   o_paramResolution : output updated PARAMETER_RESOLUTION information
%   o_preCalibEq      : output updated PREDEPLOYMENT_CALIB_EQUATION information
%   o_preCalibCoef    : output updated PREDEPLOYMENT_CALIB_COEFFICIENT information
%   o_preCalibComment : output updated PARAMETER_ACCURACY information
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   03/27/2017 - RNU - creation
% ------------------------------------------------------------------------------
function [o_param, o_paramSensor, o_paramUnits, o_paramAccuracy, o_paramResolution, ...
   o_preCalibEq, o_preCalibCoef, o_preCalibComment] = get_meta_data_ctd(a_paramName, a_decoderId, a_metaData)

% output parameters initialization
o_param = '';
o_paramSensor = '';
o_paramUnits = '';
o_paramAccuracy = '';
o_paramResolution = '';
o_preCalibEq = '';
o_preCalibCoef = '';
o_preCalibComment = '';

% lists of managed decoders
global g_decArgo_decoderIdListNkeIridiumRbr;
global g_decArgo_decoderIdListApexApf11Iridium;
global g_decArgo_decoderIdListNkeCts5Usea;

% current float WMO number
global g_decArgo_floatNum;


switch (a_paramName)

   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   case {'PRES'}
      o_param = 'PRES';
      o_paramSensor = 'CTD_PRES';
      o_paramUnits = 'decibar';

      sensorId = find(strcmp(o_paramSensor, struct2cell(a_metaData.SENSOR)), 1);
      sensorMakerList = struct2cell(a_metaData.SENSOR_MAKER);
      if (strcmp(sensorMakerList{sensorId}, 'RBR'))
         ctdMaker = 'RBR';
      else
         ctdMaker = 'SBE';
      end

      backCompFlag = 0;
      switch (ctdMaker)
         case 'SBE'
            o_paramAccuracy = '2.4';
            o_paramResolution = '0.1';

            if (isfield(a_metaData.CALIBRATION_COEFFICIENT, 'CTD'))
               o_preCalibEq = 'y=thermistor_output (counts); t=PTHA0+PTHA1*y+PTHA2*y^2; x=instrument_output-PTCA0-PTCA1*t-PTCA2*t^2; n=x*PTCB0/(PTCB0+PTCB1*t+PTCB2*t^2); p=PA0+PA1*n+PA2*n^2; pressure (dbar)=0.6894759*(p-14.7)';
               o_preCalibCoef = sprintf('PTHA0=%s, PTHA1=%s, PTHA2=%s; PTCA0=%s, PTCA1=%s, PTCA2=%s; PTCB0=%s, PTCB1=%s, PTCB2=%s; PA0=%s, PA1=%s, PA2=%s', ...
                  a_metaData.CALIBRATION_COEFFICIENT.CTD.SBE_PRES_COEF_PTHA0, ...
                  a_metaData.CALIBRATION_COEFFICIENT.CTD.SBE_PRES_COEF_PTHA1, ...
                  a_metaData.CALIBRATION_COEFFICIENT.CTD.SBE_PRES_COEF_PTHA2, ...
                  a_metaData.CALIBRATION_COEFFICIENT.CTD.SBE_PRES_COEF_PTCA0, ...
                  a_metaData.CALIBRATION_COEFFICIENT.CTD.SBE_PRES_COEF_PTCA1, ...
                  a_metaData.CALIBRATION_COEFFICIENT.CTD.SBE_PRES_COEF_PTCA2, ...
                  a_metaData.CALIBRATION_COEFFICIENT.CTD.SBE_PRES_COEF_PTCB0, ...
                  a_metaData.CALIBRATION_COEFFICIENT.CTD.SBE_PRES_COEF_PTCB1, ...
                  a_metaData.CALIBRATION_COEFFICIENT.CTD.SBE_PRES_COEF_PTCB2, ...
                  a_metaData.CALIBRATION_COEFFICIENT.CTD.SBE_PRES_COEF_PA0, ...
                  a_metaData.CALIBRATION_COEFFICIENT.CTD.SBE_PRES_COEF_PA1, ...
                  a_metaData.CALIBRATION_COEFFICIENT.CTD.SBE_PRES_COEF_PA2);

               if (~isempty(a_metaData.CALIBRATION_COEFFICIENT.CTD.SBE_PRES_CALIB_DATE))
                  o_preCalibComment = sprintf('PREDEPLOYMENT_CALIB_DATE = %s', ...
                     a_metaData.CALIBRATION_COEFFICIENT.CTD.SBE_PRES_CALIB_DATE);
               end
            else
               backCompFlag = 1;
            end

         case 'RBR'
            o_paramAccuracy = '1';
            o_paramResolution = '0.02';

            if (isfield(a_metaData.CALIBRATION_COEFFICIENT, 'CTD'))
               o_preCalibEq = 'Pmeas=C0+C1*VR+C2*VR^2+C3*VR^3; Pcorr=X0+(Pmeas-X0-X1*(Tpres-X5)-X2*(Tpres-X5)^2-X3*(Tpres-X5)^3)/(1+X4*(Tpres-X5))';
               o_preCalibCoef = sprintf('C0=%s, C1=%s, C2=%s, C3=%s; X0=%s, X1=%s, X2=%s, X3=%s, X4=%s, X5=%s', ...
                  a_metaData.CALIBRATION_COEFFICIENT.CTD.RBR_PRES_COEF_C0, ...
                  a_metaData.CALIBRATION_COEFFICIENT.CTD.RBR_PRES_COEF_C1, ...
                  a_metaData.CALIBRATION_COEFFICIENT.CTD.RBR_PRES_COEF_C2, ...
                  a_metaData.CALIBRATION_COEFFICIENT.CTD.RBR_PRES_COEF_C3, ...
                  a_metaData.CALIBRATION_COEFFICIENT.CTD.RBR_PRES_COEF_X0, ...
                  a_metaData.CALIBRATION_COEFFICIENT.CTD.RBR_PRES_COEF_X1, ...
                  a_metaData.CALIBRATION_COEFFICIENT.CTD.RBR_PRES_COEF_X2, ...
                  a_metaData.CALIBRATION_COEFFICIENT.CTD.RBR_PRES_COEF_X3, ...
                  a_metaData.CALIBRATION_COEFFICIENT.CTD.RBR_PRES_COEF_X4, ...
                  a_metaData.CALIBRATION_COEFFICIENT.CTD.RBR_PRES_COEF_X5);

               if (~isempty(a_metaData.CALIBRATION_COEFFICIENT.CTD.RBR_PRES_CALIB_DATE))
                  o_preCalibComment = sprintf('PREDEPLOYMENT_CALIB_DATE = %s', ...
                     a_metaData.CALIBRATION_COEFFICIENT.CTD.RBR_PRES_CALIB_DATE);
               end
            else
               backCompFlag = 1;
            end
      end

      % to ensure backward compatibility
      if (backCompFlag)

         if ~(ismember(a_decoderId, g_decArgo_decoderIdListNkeIridiumRbr) && (a_decoderId ~= 228)) % in decId 228 RBR data are in (PRES3, TEMP3, PSAL3, TEMP_CNDC) profile
            if (isfield(a_metaData, 'PRES_PREDEPLOYMENT_CALIB_EQUATION') && ~isempty(a_metaData.PRES_PREDEPLOYMENT_CALIB_EQUATION))
               o_preCalibEq = a_metaData.PRES_PREDEPLOYMENT_CALIB_EQUATION;
            end
            if (isfield(a_metaData, 'PRES_PREDEPLOYMENT_CALIB_COEFFICIENT') && ~isempty(a_metaData.PRES_PREDEPLOYMENT_CALIB_COEFFICIENT))
               o_preCalibCoef = a_metaData.PRES_PREDEPLOYMENT_CALIB_COEFFICIENT;
            end
            if (isfield(a_metaData, 'PRES_PREDEPLOYMENT_CALIB_COMMENT') && ~isempty(a_metaData.PRES_PREDEPLOYMENT_CALIB_COMMENT))
               o_preCalibComment = a_metaData.PRES_PREDEPLOYMENT_CALIB_COMMENT;
            end
         end

         if (ismember(a_decoderId, g_decArgo_decoderIdListApexApf11Iridium))

            % Apex APF11 Iridium
            if (isfield(a_metaData, 'SBE_PRES_COEF_PA0'))
               o_preCalibEq = 'y=thermistor_output (counts); t=PTHA0+PTHA1*y+PTHA2*y^2; x=instrument_output-PTCA0-PTCA1*t-PTCA2*t^2; n=x*PTCB0/(PTCB0+PTCB1*t+PTCB2*t^2); p=PA0+PA1*n+PA2*n^2; pressure (dbar)=0.6894759*(p-14.7)';
               o_preCalibCoef = sprintf('%s, %s, %s; %s, %s, %s; %s, %s, %s; %s, %s, %s', ...
                  a_metaData.SBE_PRES_COEF_PTHA0, ...
                  a_metaData.SBE_PRES_COEF_PTHA1, ...
                  a_metaData.SBE_PRES_COEF_PTHA2, ...
                  a_metaData.SBE_PRES_COEF_PTCA0, ...
                  a_metaData.SBE_PRES_COEF_PTCA1, ...
                  a_metaData.SBE_PRES_COEF_PTCA2, ...
                  a_metaData.SBE_PRES_COEF_PTCB0, ...
                  a_metaData.SBE_PRES_COEF_PTCB1, ...
                  a_metaData.SBE_PRES_COEF_PTCB2, ...
                  a_metaData.SBE_PRES_COEF_PA0, ...
                  a_metaData.SBE_PRES_COEF_PA1, ...
                  a_metaData.SBE_PRES_COEF_PA2);
            end
            if (isfield(a_metaData, 'PARAMETER'))
               paramNum = find(strcmp(struct2cell(a_metaData.PARAMETER), o_param));
               fieldName = ['PREDEPLOYMENT_CALIB_COMMENT_' num2str(paramNum)];
               if (isfield(a_metaData, 'PREDEPLOYMENT_CALIB_COMMENT') && ...
                     isfield(a_metaData.PREDEPLOYMENT_CALIB_COMMENT, fieldName))
                  o_preCalibComment = a_metaData.PREDEPLOYMENT_CALIB_COMMENT.(fieldName);
               end
            end
            if (isempty(o_preCalibCoef))
               fprintf('ERROR: Float #%d: inconsistent CTD_PRES calibration information\n', ...
                  g_decArgo_floatNum);
            end
         end
      end

   case {'PRES_2'} % from SBE61
      if (ismember(a_decoderId, [228, 229]))
         % for decIds 228 and 229 SBE61 data are in (PRES_2, TEMP_2, PSAL_2) profiles
         o_param = 'PRES_2';
         o_paramSensor = 'CTD_PRES_2';
         o_paramUnits = 'decibar';
         o_paramAccuracy = '2.4';
         o_paramResolution = '0.1';
         o_preCalibEq = 'none';
         o_preCalibCoef = 'none';
         o_preCalibComment = '';
      end

   case {'PRES_3'} % from RBR
      if (a_decoderId == 228)
         o_param = 'PRES_3';
         o_paramSensor = 'CTD_PRES_3';
         o_paramUnits = 'decibar';
         o_paramAccuracy = '1';
         o_paramResolution = '0.02';
         o_preCalibEq = 'none';
         o_preCalibCoef = 'none';
         o_preCalibComment = '';

         if (isfield(a_metaData, 'PRES_PARAMETER_ACCURACY') && ~isempty(a_metaData.PRES_PARAMETER_ACCURACY))
            o_paramAccuracy = a_metaData.PRES_PARAMETER_ACCURACY;
         end
         if (isfield(a_metaData, 'PRES_PARAMETER_RESOLUTION') && ~isempty(a_metaData.PRES_PARAMETER_RESOLUTION))
            o_paramResolution = a_metaData.PRES_PARAMETER_RESOLUTION;
         end
         if (isfield(a_metaData, 'PRES_PREDEPLOYMENT_CALIB_EQUATION') && ~isempty(a_metaData.PRES_PREDEPLOYMENT_CALIB_EQUATION))
            o_preCalibEq = a_metaData.PRES_PREDEPLOYMENT_CALIB_EQUATION;
         end
         if (isfield(a_metaData, 'PRES_PREDEPLOYMENT_CALIB_COEFFICIENT') && ~isempty(a_metaData.PRES_PREDEPLOYMENT_CALIB_COEFFICIENT))
            o_preCalibCoef = a_metaData.PRES_PREDEPLOYMENT_CALIB_COEFFICIENT;
         end
         if (isfield(a_metaData, 'PRES_PREDEPLOYMENT_CALIB_COMMENT') && ~isempty(a_metaData.PRES_PREDEPLOYMENT_CALIB_COMMENT))
            o_preCalibComment = a_metaData.PRES_PREDEPLOYMENT_CALIB_COMMENT;
         end
      end

      %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   case {'TEMP'}
      o_param = 'TEMP';
      o_paramSensor = 'CTD_TEMP';
      o_paramUnits = 'degree_Celsius';

      sensorId = find(strcmp(o_paramSensor, struct2cell(a_metaData.SENSOR)), 1);
      sensorMakerList = struct2cell(a_metaData.SENSOR_MAKER);
      if (strcmp(sensorMakerList{sensorId}, 'RBR'))
         ctdMaker = 'RBR';
      else
         ctdMaker = 'SBE';
      end

      backCompFlag = 0;
      switch (ctdMaker)
         case 'SBE'
            o_paramAccuracy = '0.002';
            o_paramResolution = '0.001';

            if (isfield(a_metaData.CALIBRATION_COEFFICIENT, 'CTD'))
               o_preCalibEq = 'n=instrument_output (counts); temperature (degC ITS-90) = 1/(TA0+TA1*(ln(n))+TA2*(ln(n)^2)+TA3*(ln(n)^3))-273.15';
               o_preCalibCoef = sprintf('TA0=%s, TA1=%s, TA2=%s, TA3=%s', ...
                  a_metaData.CALIBRATION_COEFFICIENT.CTD.SBE_TEMP_COEF_TA0, ...
                  a_metaData.CALIBRATION_COEFFICIENT.CTD.SBE_TEMP_COEF_TA1, ...
                  a_metaData.CALIBRATION_COEFFICIENT.CTD.SBE_TEMP_COEF_TA2, ...
                  a_metaData.CALIBRATION_COEFFICIENT.CTD.SBE_TEMP_COEF_TA3);

               if (~isempty(a_metaData.CALIBRATION_COEFFICIENT.CTD.SBE_TEMP_CALIB_DATE))
                  o_preCalibComment = sprintf('PREDEPLOYMENT_CALIB_DATE = %s', ...
                     a_metaData.CALIBRATION_COEFFICIENT.CTD.SBE_TEMP_CALIB_DATE);
               end
            else
               backCompFlag = 1;
            end

         case 'RBR'
            o_paramAccuracy = '0.002';
            o_paramResolution = '0.00005';

            if (isfield(a_metaData.CALIBRATION_COEFFICIENT, 'CTD'))
               o_preCalibEq = 'temperature=1/(C0+C1*ln(1/VR-1)+C2*ln(1/VR-1)^2+C3*ln(1/VR-1)^3)-273.15';
               o_preCalibCoef = sprintf('C0=%s, C1=%s, C2=%s, C3=%s', ...
                  a_metaData.CALIBRATION_COEFFICIENT.CTD.RBR_TEMP_COEF_C0, ...
                  a_metaData.CALIBRATION_COEFFICIENT.CTD.RBR_TEMP_COEF_C1, ...
                  a_metaData.CALIBRATION_COEFFICIENT.CTD.RBR_TEMP_COEF_C2, ...
                  a_metaData.CALIBRATION_COEFFICIENT.CTD.RBR_TEMP_COEF_C3);

               if (~isempty(a_metaData.CALIBRATION_COEFFICIENT.CTD.RBR_TEMP_CALIB_DATE))
                  o_preCalibComment = sprintf('PREDEPLOYMENT_CALIB_DATE = %s', ...
                     a_metaData.CALIBRATION_COEFFICIENT.CTD.RBR_TEMP_CALIB_DATE);
               end
            else
               backCompFlag = 1;
            end
      end

      % to ensure backward compatibility
      if (backCompFlag)

         if ~(ismember(a_decoderId, g_decArgo_decoderIdListNkeIridiumRbr) && (a_decoderId ~= 228)) % in decId 228 RBR data are in (PRES3, TEMP3, PSAL3, TEMP_CNDC) profile
            if (isfield(a_metaData, 'TEMP_PREDEPLOYMENT_CALIB_EQUATION') && ~isempty(a_metaData.TEMP_PREDEPLOYMENT_CALIB_EQUATION))
               o_preCalibEq = a_metaData.TEMP_PREDEPLOYMENT_CALIB_EQUATION;
            end
            if (isfield(a_metaData, 'TEMP_PREDEPLOYMENT_CALIB_COEFFICIENT') && ~isempty(a_metaData.TEMP_PREDEPLOYMENT_CALIB_COEFFICIENT))
               o_preCalibCoef = a_metaData.TEMP_PREDEPLOYMENT_CALIB_COEFFICIENT;
            end
            if (isfield(a_metaData, 'TEMP_PREDEPLOYMENT_CALIB_COMMENT') && ~isempty(a_metaData.TEMP_PREDEPLOYMENT_CALIB_COMMENT))
               o_preCalibComment = a_metaData.TEMP_PREDEPLOYMENT_CALIB_COMMENT;
            end
         end

         if (ismember(a_decoderId, g_decArgo_decoderIdListApexApf11Iridium) || ...
               ismember(a_decoderId, g_decArgo_decoderIdListNkeCts5Usea))

            % Apex APF11 Iridium
            % Provor CTS5-USEA
            if (isfield(a_metaData, 'SBE_TEMP_COEF_TA0'))
               o_preCalibEq = 'n=instrument_output (counts); temperature ITS-90 (degC)=1/{a0+a1[ln(n)]+a2[ln^2(n)]+a3[ln^3(n)]}-273.15';
               if (isfield(a_metaData, 'SBE_TEMP_COEF_TA0') && ...
                     isfield(a_metaData, 'SBE_TEMP_COEF_TA1') && ...
                     isfield(a_metaData, 'SBE_TEMP_COEF_TA2') && ...
                     isfield(a_metaData, 'SBE_TEMP_COEF_TA3'))
                  o_preCalibCoef = sprintf('%s, %s, %s, %s', ...
                     a_metaData.SBE_TEMP_COEF_TA0, ...
                     a_metaData.SBE_TEMP_COEF_TA1, ...
                     a_metaData.SBE_TEMP_COEF_TA2, ...
                     a_metaData.SBE_TEMP_COEF_TA3);
               end
               if (isfield(a_metaData, 'PARAMETER'))
                  paramNum = find(strcmp(struct2cell(a_metaData.PARAMETER), o_param));
                  fieldName = ['PREDEPLOYMENT_CALIB_COMMENT_' num2str(paramNum)];
                  if (isfield(a_metaData, 'PREDEPLOYMENT_CALIB_COMMENT') && ...
                        isfield(a_metaData.PREDEPLOYMENT_CALIB_COMMENT, fieldName))
                     o_preCalibComment = a_metaData.PREDEPLOYMENT_CALIB_COMMENT.(fieldName);
                  end
               end
               if (isempty(o_preCalibCoef))
                  fprintf('ERROR: Float #%d: inconsistent CTD_TEMP calibration information\n', ...
                     g_decArgo_floatNum);
               end
            end
         end
      end

   case {'TEMP_2'} % from SBE61
      if (a_decoderId == 228)
         o_param = 'TEMP_2';
         o_paramSensor = 'CTD_TEMP_2';
         o_paramUnits = 'degree_Celsius';
         o_paramAccuracy = '0.002';
         o_paramResolution = '0.001';
         o_preCalibEq = 'none';
         o_preCalibCoef = 'none';
         o_preCalibComment = '';
      end

   case {'TEMP_3'} % from RBR
      if (a_decoderId == 228)
         o_param = 'TEMP_3';
         o_paramSensor = 'CTD_TEMP_3';
         o_paramUnits = 'degree_Celsius';
         o_paramAccuracy = '0.002';
         o_paramResolution = '0.00005';
         o_preCalibEq = 'none';
         o_preCalibCoef = 'none';
         o_preCalibComment = '';

         if (isfield(a_metaData, 'TEMP_PARAMETER_ACCURACY') && ~isempty(a_metaData.TEMP_PARAMETER_ACCURACY))
            o_paramAccuracy = a_metaData.TEMP_PARAMETER_ACCURACY;
         end
         if (isfield(a_metaData, 'TEMP_PARAMETER_RESOLUTION') && ~isempty(a_metaData.TEMP_PARAMETER_RESOLUTION))
            o_paramResolution = a_metaData.TEMP_PARAMETER_RESOLUTION;
         end
         if (isfield(a_metaData, 'TEMP_PREDEPLOYMENT_CALIB_EQUATION') && ~isempty(a_metaData.TEMP_PREDEPLOYMENT_CALIB_EQUATION))
            o_preCalibEq = a_metaData.TEMP_PREDEPLOYMENT_CALIB_EQUATION;
         end
         if (isfield(a_metaData, 'TEMP_PREDEPLOYMENT_CALIB_COEFFICIENT') && ~isempty(a_metaData.TEMP_PREDEPLOYMENT_CALIB_COEFFICIENT))
            o_preCalibCoef = a_metaData.TEMP_PREDEPLOYMENT_CALIB_COEFFICIENT;
         end
         if (isfield(a_metaData, 'TEMP_PREDEPLOYMENT_CALIB_COMMENT') && ~isempty(a_metaData.TEMP_PREDEPLOYMENT_CALIB_COMMENT))
            o_preCalibComment = a_metaData.TEMP_PREDEPLOYMENT_CALIB_COMMENT;
         end
      end

      %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   case {'TEMP_CNDC'}
      o_param = 'TEMP_CNDC';
      o_paramSensor = 'CTD_TEMP_CNDC';
      o_paramUnits = 'degree_Celsius';

      o_paramAccuracy = '0.002';
      o_paramResolution = '0.00005';

      if (isfield(a_metaData.CALIBRATION_COEFFICIENT, 'CTD'))
         o_preCalibEq = 'temperature=1/(C0+C1*ln(1/VR-1)+C2*ln(1/VR-1)^2+C3*ln(1/VR-1)^3)-273.15';
         o_preCalibCoef = sprintf('C0=%s, C1=%s, C2=%s, C3=%s', ...
            a_metaData.CALIBRATION_COEFFICIENT.CTD.RBR_TEMP_CNDC_COEF_C0, ...
            a_metaData.CALIBRATION_COEFFICIENT.CTD.RBR_TEMP_CNDC_COEF_C1, ...
            a_metaData.CALIBRATION_COEFFICIENT.CTD.RBR_TEMP_CNDC_COEF_C2, ...
            a_metaData.CALIBRATION_COEFFICIENT.CTD.RBR_TEMP_CNDC_COEF_C3);

         if (~isempty(a_metaData.CALIBRATION_COEFFICIENT.CTD.RBR_TEMP_CNDC_CALIB_DATE))
            o_preCalibComment = sprintf('PREDEPLOYMENT_CALIB_DATE = %s', ...
               a_metaData.CALIBRATION_COEFFICIENT.CTD.RBR_TEMP_CNDC_CALIB_DATE);
         end
      end
      
      %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   case {'PSAL'}
      o_param = 'PSAL';
      o_paramSensor = 'CTD_CNDC';
      o_paramUnits = 'psu';

      sensorId = find(strcmp(o_paramSensor, struct2cell(a_metaData.SENSOR)), 1);
      sensorMakerList = struct2cell(a_metaData.SENSOR_MAKER);
      if (strcmp(sensorMakerList{sensorId}, 'RBR'))
         ctdMaker = 'RBR';
      else
         ctdMaker = 'SBE';
      end

      backCompFlag = 0;
      switch (ctdMaker)
         case 'SBE'
            o_paramAccuracy = '0.005';
            o_paramResolution = '0.001';

            if (isfield(a_metaData.CALIBRATION_COEFFICIENT, 'CTD'))
               o_preCalibEq = 't=temperature (degree_Celsius); f=instrument_output (Hz) *sqrt(1.0+WBOTC*t)/1000.0; p=pressure (decibars); d=CTCOR; e=CPCOR; conductivity (S/m) =(G+H*f^2+I*f^3+J*f^4)/(1+d*t+e*p); salinity (psu) =PSS-78(temperature, conductivity, hydrostatic pressure)';
               o_preCalibCoef = sprintf('WBOTC=%s; CTCOR=%s, CPCOR=%s, G=%s, H=%s, I=%s, J=%s', ...
                  a_metaData.CALIBRATION_COEFFICIENT.CTD.SBE_PSAL_SBE_CNDC_COEF_WBOTC, ...
                  a_metaData.CALIBRATION_COEFFICIENT.CTD.SBE_PSAL_SBE_CNDC_COEF_CTCOR, ...
                  a_metaData.CALIBRATION_COEFFICIENT.CTD.SBE_PSAL_SBE_CNDC_COEF_CPCOR, ...
                  a_metaData.CALIBRATION_COEFFICIENT.CTD.SBE_PSAL_SBE_CNDC_COEF_G, ...
                  a_metaData.CALIBRATION_COEFFICIENT.CTD.SBE_PSAL_SBE_CNDC_COEF_H, ...
                  a_metaData.CALIBRATION_COEFFICIENT.CTD.SBE_PSAL_SBE_CNDC_COEF_I, ...
                  a_metaData.CALIBRATION_COEFFICIENT.CTD.SBE_PSAL_SBE_CNDC_COEF_J);

               if (~isempty(a_metaData.CALIBRATION_COEFFICIENT.CTD.SBE_PSAL_CALIB_DATE))
                  o_preCalibComment = sprintf('PREDEPLOYMENT_CALIB_DATE = %s', ...
                     a_metaData.CALIBRATION_COEFFICIENT.CTD.SBE_PSAL_CALIB_DATE);
               end
            else
               backCompFlag = 1;
            end

         case 'RBR'
            o_paramAccuracy = '0.003';
            o_paramResolution = '0.001';

            if (isfield(a_metaData.CALIBRATION_COEFFICIENT, 'CTD'))
               o_preCalibEq = 'Cmeas=C0+C1*C2*VR; Ccorr=(Cmeas-X0*(Tcond-X5))/(1+ X1*(Tcond-X5)+X2*(Pcorr-X6)+X3*(Pcorr-X6)^2+X4*(Pcorr-X6)^3); salinity=PSS-78(temperature, Ccorr, hydrostatic pressure)';
               o_preCalibCoef = sprintf('C0=%s, C1=%s, C2=%s; X0=%s, X1=%s, X2=%s, X3=%s, X4=%s, X5=%s, X6=%s', ...
                  a_metaData.CALIBRATION_COEFFICIENT.CTD.RBR_PSAL_RBR_CNDC_COEF_C0, ...
                  a_metaData.CALIBRATION_COEFFICIENT.CTD.RBR_PSAL_RBR_CNDC_COEF_C1, ...
                  a_metaData.CALIBRATION_COEFFICIENT.CTD.RBR_PSAL_RBR_CNDC_COEF_C2, ...
                  a_metaData.CALIBRATION_COEFFICIENT.CTD.RBR_PSAL_RBR_CNDC_COEF_X0, ...
                  a_metaData.CALIBRATION_COEFFICIENT.CTD.RBR_PSAL_RBR_CNDC_COEF_X1, ...
                  a_metaData.CALIBRATION_COEFFICIENT.CTD.RBR_PSAL_RBR_CNDC_COEF_X2, ...
                  a_metaData.CALIBRATION_COEFFICIENT.CTD.RBR_PSAL_RBR_CNDC_COEF_X3, ...
                  a_metaData.CALIBRATION_COEFFICIENT.CTD.RBR_PSAL_RBR_CNDC_COEF_X4, ...
                  a_metaData.CALIBRATION_COEFFICIENT.CTD.RBR_PSAL_RBR_CNDC_COEF_X5, ...
                  a_metaData.CALIBRATION_COEFFICIENT.CTD.RBR_PSAL_RBR_CNDC_COEF_X6);

               if (~isempty(a_metaData.CALIBRATION_COEFFICIENT.CTD.RBR_PSAL_CALIB_DATE))
                  o_preCalibComment = sprintf('PREDEPLOYMENT_CALIB_DATE = %s', ...
                     a_metaData.CALIBRATION_COEFFICIENT.CTD.RBR_PSAL_CALIB_DATE);
               end
            else
               backCompFlag = 1;
            end
      end

      % to ensure backward compatibility
      if (backCompFlag)

         if ~(ismember(a_decoderId, g_decArgo_decoderIdListNkeIridiumRbr) && (a_decoderId ~= 228)) % in decId 228 RBR data are in (PRES3, TEMP3, PSAL3, TEMP_CNDC) profile
            if (isfield(a_metaData, 'PSAL_PREDEPLOYMENT_CALIB_EQUATION') && ~isempty(a_metaData.PSAL_PREDEPLOYMENT_CALIB_EQUATION))
               o_preCalibEq = a_metaData.PSAL_PREDEPLOYMENT_CALIB_EQUATION;
            end
            if (isfield(a_metaData, 'PSAL_PREDEPLOYMENT_CALIB_COEFFICIENT') && ~isempty(a_metaData.PSAL_PREDEPLOYMENT_CALIB_COEFFICIENT))
               o_preCalibCoef = a_metaData.PSAL_PREDEPLOYMENT_CALIB_COEFFICIENT;
            end
            if (isfield(a_metaData, 'PSAL_PREDEPLOYMENT_CALIB_COMMENT') && ~isempty(a_metaData.PSAL_PREDEPLOYMENT_CALIB_COMMENT))
               o_preCalibComment = a_metaData.PSAL_PREDEPLOYMENT_CALIB_COMMENT;
            end
         end

         if (ismember(a_decoderId, g_decArgo_decoderIdListApexApf11Iridium) || ...
               ismember(a_decoderId, g_decArgo_decoderIdListNkeCts5Usea))

            % Apex APF11 Iridium
            % Provor CTS5-USEA
            if (isfield(a_metaData, 'SBE_CNDC_COEF_WBOTC'))
               o_preCalibEq = 'f=instrument_output (Hz)*sqrt(1.0+WBOTC*t)/1000.0; t=temperature (degC); p=pressure (decibars); d=CTcor; e=CPcor; conductivity (S/m)=(g+h*f^2+i*f^3+j*f^4)/(1+d*t+e*p)';
               if (isfield(a_metaData, 'SBE_CNDC_COEF_WBOTC') && ...
                     isfield(a_metaData, 'SBE_CNDC_COEF_CTCOR') && ...
                     isfield(a_metaData, 'SBE_CNDC_COEF_CPCOR') && ...
                     isfield(a_metaData, 'SBE_CNDC_COEF_G') && ...
                     isfield(a_metaData, 'SBE_CNDC_COEF_H') && ...
                     isfield(a_metaData, 'SBE_CNDC_COEF_I') && ...
                     isfield(a_metaData, 'SBE_CNDC_COEF_J'))
                  o_preCalibCoef = sprintf('%s; %s; %s; %s, %s, %s, %s', ...
                     a_metaData.SBE_CNDC_COEF_WBOTC, ...
                     a_metaData.SBE_CNDC_COEF_CTCOR, ...
                     a_metaData.SBE_CNDC_COEF_CPCOR, ...
                     a_metaData.SBE_CNDC_COEF_G, ...
                     a_metaData.SBE_CNDC_COEF_H, ...
                     a_metaData.SBE_CNDC_COEF_I, ...
                     a_metaData.SBE_CNDC_COEF_J);
               end
               if (isfield(a_metaData, 'PARAMETER'))
                  paramNum = find(strcmp(struct2cell(a_metaData.PARAMETER), o_param));
                  fieldName = ['PREDEPLOYMENT_CALIB_COMMENT_' num2str(paramNum)];
                  if (isfield(a_metaData, 'PREDEPLOYMENT_CALIB_COMMENT') && ...
                        isfield(a_metaData.PREDEPLOYMENT_CALIB_COMMENT, fieldName))
                     o_preCalibComment = a_metaData.PREDEPLOYMENT_CALIB_COMMENT.(fieldName);
                  end
               end
               if (isempty(o_preCalibCoef))
                  fprintf('ERROR: Float #%d: inconsistent CTD_CNDC calibration information\n', ...
                     g_decArgo_floatNum);
               end
            end
         end
      end

   case {'PSAL_2'} % from SBE61
      if (ismember(a_decoderId, [228, 229]))
         % for decIds 228 and 229 SBE61 data are in (PRES2, TEMP2, PSAL2) profiles
         o_param = 'PSAL_2';
         o_paramSensor = 'CTD_CNDC_2';
         o_paramUnits = 'psu';
         o_paramAccuracy = '0.005';
         o_paramResolution = '0.001';
         o_preCalibEq = 'none';
         o_preCalibCoef = 'none';
         o_preCalibComment = '';
      end

   case {'PSAL_3'} % from RBR
      if (a_decoderId == 228)
         o_param = 'PSAL_3';
         o_paramSensor = 'CTD_CNDC_3';
         o_paramUnits = 'psu';
         o_paramAccuracy = '0.003';
         o_paramResolution = '0.001';
         o_preCalibEq = 'none';
         o_preCalibCoef = 'none';
         o_preCalibComment = '';

         if (isfield(a_metaData, 'PSAL_PARAMETER_ACCURACY') && ~isempty(a_metaData.PSAL_PARAMETER_ACCURACY))
            o_paramAccuracy = a_metaData.PSAL_PARAMETER_ACCURACY;
         end
         if (isfield(a_metaData, 'PSAL_PARAMETER_RESOLUTION') && ~isempty(a_metaData.PSAL_PARAMETER_RESOLUTION))
            o_paramResolution = a_metaData.PSAL_PARAMETER_RESOLUTION;
         end
         if (isfield(a_metaData, 'PSAL_PREDEPLOYMENT_CALIB_EQUATION') && ~isempty(a_metaData.PSAL_PREDEPLOYMENT_CALIB_EQUATION))
            o_preCalibEq = a_metaData.PSAL_PREDEPLOYMENT_CALIB_EQUATION;
         end
         if (isfield(a_metaData, 'PSAL_PREDEPLOYMENT_CALIB_COEFFICIENT') && ~isempty(a_metaData.PSAL_PREDEPLOYMENT_CALIB_COEFFICIENT))
            o_preCalibCoef = a_metaData.PSAL_PREDEPLOYMENT_CALIB_COEFFICIENT;
         end
         if (isfield(a_metaData, 'PSAL_PREDEPLOYMENT_CALIB_COMMENT') && ~isempty(a_metaData.PSAL_PREDEPLOYMENT_CALIB_COMMENT))
            o_preCalibComment = a_metaData.PSAL_PREDEPLOYMENT_CALIB_COMMENT;
         end
      end

   case {'PSAL_NoDynamicCorrection'} % from RBR
      o_param = 'PSAL_NoDynamicCorrection';
      o_paramSensor = 'AUX_CTD_CNDC';
      o_paramUnits = 'psu';
      o_paramAccuracy = '0.003';
      o_paramResolution = '0.001';
      o_preCalibEq = 'none';
      o_preCalibCoef = 'none';
      o_preCalibComment = '';

      %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
      %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   case {'NB_SAMPLE_CTD'}
      o_param = 'NB_SAMPLE_CTD';
      o_paramSensor = 'CTD_PRES';
      o_paramUnits = 'dimensionless';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'PRES_MED'}
      o_param = 'PRES_MED';
      o_paramSensor = 'CTD_PRES';
      o_paramUnits = 'decibar';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'TEMP_STD'}
      o_param = 'TEMP_STD';
      o_paramSensor = 'CTD_TEMP';
      o_paramUnits = 'degree_Celsius';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'TEMP_MED'}
      o_param = 'TEMP_MED';
      o_paramSensor = 'CTD_TEMP';
      o_paramUnits = 'degree_Celsius';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'PSAL_STD'}
      o_param = 'PSAL_STD';
      o_paramSensor = 'CTD_CNDC';
      o_paramUnits = 'psu';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'PSAL_MED'}
      o_param = 'PSAL_MED';
      o_paramSensor = 'CTD_CNDC';
      o_paramUnits = 'psu';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

end

return

% ------------------------------------------------------------------------------
% Update parameter list for oxygen associated parameters.
%
% SYNTAX :
%  [o_metaData] = update_parameter_list_oxygen(a_metaData, a_decoderId)
%
% INPUT PARAMETERS :
%   a_metaData  : input meta-data to be updated
%   a_decoderId : float decoder Id
%
% OUTPUT PARAMETERS :
%   o_metaData : output updated meta-data
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   06/13/2016 - RNU - creation
% ------------------------------------------------------------------------------
function [o_metaData] = update_parameter_list_oxygen(a_metaData, a_decoderId)

% parameter added "on the fly" to meta-data file
global g_decArgo_addParamListOxygen;

% sensor list
global g_decArgo_sensorMountedOnFloat;


paramList = [];
switch (a_decoderId)
   case {4, 19, 25}
      paramList = [ ...
         {'MOLAR_DOXY'} ...
         {'DOXY'} ...
         ];

   case {27, 28, 29, 32}
      paramList = [ ...
         {'TPHASE_DOXY'} ...
         {'DOXY'} ...
         ];

   case {201, 202, 203, 206, 207, 208, 213, 214, 215, 216, 217, 218, 221, 223, 225, 232, ...
         106, 107, 109, 110, 111, 112, 113, 114, 115, 116, ...
         121, 122, 123, 124, 125, 126, 127, 128, 129, 130, 131, 132, 133, 134, 135, 136, 137, 138, 139, 140, 141, 142, 143, 144, ...
         301}
      if (ismember(a_decoderId, [213, 214, 215, 216, 217, 218, 221, 223, 225, 232, ...
            121, 122, 123, 124, 125, 126, 127, 134, 136]))
         if (a_decoderId == 124) % no optode on CTS5 UVP #6902968
            if (~isempty(g_decArgo_sensorMountedOnFloat) && ismember('OPTODE', g_decArgo_sensorMountedOnFloat))
               paramList = [ ...
                  {'TEMP_DOXY'} ...
                  {'C1PHASE_DOXY'} ...
                  {'C2PHASE_DOXY'} ...
                  {'PPOX_DOXY'} ...
                  {'DOXY'} ...
                  ];
            end
         elseif (ismember(a_decoderId, [221, 232]))
            % since version 5.67, Arvor Deep versions with/without OPTODE are managed with the same decId
            % since version 5.54, Arvor versions with/without OPTODE are managed with the same decId
            if (~isempty(g_decArgo_sensorMountedOnFloat) && ismember('OPTODE', g_decArgo_sensorMountedOnFloat))
               paramList = [ ...
                  {'TEMP_DOXY'} ...
                  {'C1PHASE_DOXY'} ...
                  {'C2PHASE_DOXY'} ...
                  {'PPOX_DOXY'} ...
                  {'DOXY'} ...
                  ];
            end
         else
            paramList = [ ...
               {'TEMP_DOXY'} ...
               {'C1PHASE_DOXY'} ...
               {'C2PHASE_DOXY'} ...
               {'PPOX_DOXY'} ...
               {'DOXY'} ...
               ];
         end
      elseif (ismember(a_decoderId, [106, 107, 109, 110, 111, 112, 113, 114, 115, 116])) % CTS3 with PPOX_DOXY
         if (~isempty(g_decArgo_sensorMountedOnFloat) && ismember('OPTODE', g_decArgo_sensorMountedOnFloat))
            paramList = [ ...
               {'TEMP_DOXY'} ...
               {'C1PHASE_DOXY'} ...
               {'C2PHASE_DOXY'} ...
               {'PPOX_DOXY'} ...
               {'DOXY'} ...
               ];
         end
      else
         if (~isempty(g_decArgo_sensorMountedOnFloat) && ismember('OPTODE', g_decArgo_sensorMountedOnFloat))
            paramList = [ ...
               {'TEMP_DOXY'} ...
               {'C1PHASE_DOXY'} ...
               {'C2PHASE_DOXY'} ...
               {'DOXY'} ...
               ];
         end
      end

   case {209}
      paramList = [ ...
         {'TEMP_DOXY'} ...
         {'C1PHASE_DOXY'} ...
         {'C2PHASE_DOXY'} ...
         {'DOXY'} ...
         {'TEMP_DOXY_2'} ...
         {'PHASE_DELAY_DOXY'} ...
         {'DOXY_2'} ...
         ];

   case {230}
      paramList = [ ...
         {'C1PHASE_DOXY'} ...
         {'C2PHASE_DOXY'} ...
         {'TEMP_DOXY'} ...
         {'PPOX_DOXY'} ...
         {'DOXY'} ...
         {'COUNT_DOXY'} ...
         {'LED_FLASHING_COUNT_DOXY'} ...
         {'TEMP_COUNT_DOXY'} ...
         {'TEMP_DOXY_2'} ...
         {'PPOX_DOXY_2'} ...
         {'DOXY_2'} ...
         ];

   case {401, 402, 403, 404}
      if (~isempty(g_decArgo_sensorMountedOnFloat) && ismember('OPTODE', g_decArgo_sensorMountedOnFloat))
         paramList = [ ...
            {'TEMP_DOXY'} ...
            {'C1PHASE_DOXY'} ...
            {'C2PHASE_DOXY'} ...
            {'PPOX_DOXY'} ...
            {'DOXY'} ...
            ];
      end

   case {302, 303}
      paramList = [ ...
         {'TEMP_DOXY'} ...
         {'DPHASE_DOXY'} ...
         {'DOXY'} ...
         ];

   case {2002}
      paramList = [ ...
         {'TEMP_DOXY'} ...
         {'PHASE_DELAY_DOXY'} ...
         {'DOXY'} ...
         ];

   case {1006, 1008, 1014, 1016}
      paramList = [ ...
         {'TEMP_DOXY'} ...
         {'BPHASE_DOXY'} ...
         {'PPOX_DOXY'} ...
         {'DOXY'} ...
         ];

   case {1009}
      paramList = [ ...
         {'TEMP_DOXY'} ...
         {'TPHASE_DOXY'} ...
         {'RPHASE_DOXY'} ...
         {'PPOX_DOXY'} ...
         {'DOXY'} ...
         ];

   case {1013, 1015, 1101}
      paramList = [ ...
         {'FREQUENCY_DOXY'} ...
         {'DOXY'} ...
         ];

   case {1104}
      paramList = [ ...
         {'TEMP_DOXY'} ...
         {'TPHASE_DOXY'} ...
         {'DOXY'} ...
         ];

   case {1105}
      paramList = [ ...
         {'TEMP_DOXY'} ...
         {'TPHASE_DOXY'} ...
         {'PPOX_DOXY'} ...
         {'DOXY'} ...
         ];

   case {1107, 1113}
      paramList = [ ...
         {'TEMP_DOXY'} ...
         {'TPHASE_DOXY'} ...
         {'C2PHASE_DOXY'} ...
         {'DOXY'} ...
         ];

   case {1110, 1111, 1112, 1114, 1115}
      paramList = [ ...
         {'TEMP_DOXY'} ...
         {'TPHASE_DOXY'} ...
         {'C2PHASE_DOXY'} ...
         {'PPOX_DOXY'} ...
         {'DOXY'} ...
         ];

   case {1201}
      paramList = [ ...
         {'TEMP_DOXY'} ...
         {'TPHASE_DOXY'} ...
         {'RPHASE_DOXY'} ...
         {'PPOX_DOXY'} ...
         {'DOXY'} ...
         {'TEMP_DOXY_2'} ...
         {'PHASE_DELAY_DOXY_2'} ...
         {'DOXY_2'} ...
         ];

   case {1322, 1323, 1121, 1122, 1123, 1124, 1125, 1126, 1127, 1128, 1129, 1130, 1131, 1132}
      if (~isempty(g_decArgo_sensorMountedOnFloat) && ismember('OPTODE', g_decArgo_sensorMountedOnFloat))
         paramList = [ ...
            {'TEMP_DOXY'} ...
            {'C1PHASE_DOXY'} ...
            {'C2PHASE_DOXY'} ...
            {'PPOX_DOXY'} ...
            {'DOXY'} ...
            ];
      end
end

% for a_decoderId = 201 we have 5.61 floats (with DO sensor) and 5.63 floats
% (without DO sensor)
if (a_decoderId == 201)
   if ((isfield(a_metaData, 'DAC_FORMAT_ID')) && (str2num(a_metaData.DAC_FORMAT_ID) == 5.63))
      paramList = [];
   end
end

if (~isempty(g_decArgo_addParamListOxygen))
   paramList = [paramList g_decArgo_addParamListOxygen];
end

% add parameter associated fields
o_metaData = generate_parameter_fields(a_metaData, paramList);

return

% ------------------------------------------------------------------------------
% Update meta-data for oxygen associated parameters.
%
% SYNTAX :
%  [o_param, o_paramSensor, o_paramUnits, o_paramAccuracy, o_paramResolution, ...
%    o_preCalibEq, o_preCalibCoef, o_preCalibComment] = get_meta_data_oxygen(a_paramName, a_decoderId, a_metaData)
%
% INPUT PARAMETERS :
%   a_paramName : input parameter to be updated
%   a_decoderId : float decoder Id
%   a_metaData  : input meta-data to be updated
%
% OUTPUT PARAMETERS :
%   o_param           : output updated PARAMETER information
%   o_paramSensor     : output updated PARAMETER_SENSOR information
%   o_paramUnits      : output updated PARAMETER_UNITS information
%   o_paramAccuracy   : output updated PARAMETER_ACCURACY information
%   o_paramResolution : output updated PARAMETER_RESOLUTION information
%   o_preCalibEq      : output updated PREDEPLOYMENT_CALIB_EQUATION information
%   o_preCalibCoef    : output updated PREDEPLOYMENT_CALIB_COEFFICIENT information
%   o_preCalibComment : output updated PARAMETER_ACCURACY information
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   06/08/2016 - RNU - creation
% ------------------------------------------------------------------------------
function [o_param, o_paramSensor, o_paramUnits, o_paramAccuracy, o_paramResolution, ...
   o_preCalibEq, o_preCalibCoef, o_preCalibComment] = get_meta_data_oxygen(a_paramName, a_decoderId, a_metaData)

% output parameters initialization
o_param = '';
o_paramSensor = '';
o_paramUnits = '';
o_paramAccuracy = '';
o_paramResolution = '';
o_preCalibEq = '';
o_preCalibCoef = '';
o_preCalibComment = '';

% current float WMO number
global g_decArgo_floatNum;

% arrays to store calibration information
global g_decArgo_calibInfo;

% sensor list
global g_decArgo_sensorMountedOnFloat;

% retrieve global coefficient default values
global g_decArgo_doxy_201and202_201_301_d0;
global g_decArgo_doxy_201and202_201_301_d1;
global g_decArgo_doxy_201and202_201_301_d2;
global g_decArgo_doxy_201and202_201_301_d3;
global g_decArgo_doxy_201and202_201_301_sPreset;
global g_decArgo_doxy_201and202_201_301_b0;
global g_decArgo_doxy_201and202_201_301_b1;
global g_decArgo_doxy_201and202_201_301_b2;
global g_decArgo_doxy_201and202_201_301_b3;
global g_decArgo_doxy_201and202_201_301_c0;
global g_decArgo_doxy_201and202_201_301_pCoef2;
global g_decArgo_doxy_201and202_201_301_pCoef3;

global g_decArgo_doxy_202_204_204_d0;
global g_decArgo_doxy_202_204_204_d1;
global g_decArgo_doxy_202_204_204_d2;
global g_decArgo_doxy_202_204_204_d3;
global g_decArgo_doxy_202_204_204_sPreset;
global g_decArgo_doxy_202_204_204_b0;
global g_decArgo_doxy_202_204_204_b1;
global g_decArgo_doxy_202_204_204_b2;
global g_decArgo_doxy_202_204_204_b3;
global g_decArgo_doxy_202_204_204_c0;
global g_decArgo_doxy_202_204_204_pCoef1;
global g_decArgo_doxy_202_204_204_pCoef2;
global g_decArgo_doxy_202_204_204_pCoef3;

global g_decArgo_doxy_202_204_304_d0;
global g_decArgo_doxy_202_204_304_d1;
global g_decArgo_doxy_202_204_304_d2;
global g_decArgo_doxy_202_204_304_d3;
global g_decArgo_doxy_202_204_304_sPreset;
global g_decArgo_doxy_202_204_304_b0;
global g_decArgo_doxy_202_204_304_b1;
global g_decArgo_doxy_202_204_304_b2;
global g_decArgo_doxy_202_204_304_b3;
global g_decArgo_doxy_202_204_304_c0;
global g_decArgo_doxy_202_204_304_pCoef1;
global g_decArgo_doxy_202_204_304_pCoef2;
global g_decArgo_doxy_202_204_304_pCoef3;

global g_decArgo_doxy_202_204_202_a0;
global g_decArgo_doxy_202_204_202_a1;
global g_decArgo_doxy_202_204_202_a2;
global g_decArgo_doxy_202_204_202_a3;
global g_decArgo_doxy_202_204_202_a4;
global g_decArgo_doxy_202_204_202_a5;
global g_decArgo_doxy_202_204_202_d0;
global g_decArgo_doxy_202_204_202_d1;
global g_decArgo_doxy_202_204_202_d2;
global g_decArgo_doxy_202_204_202_d3;
global g_decArgo_doxy_202_204_202_sPreset;
global g_decArgo_doxy_202_204_202_b0;
global g_decArgo_doxy_202_204_202_b1;
global g_decArgo_doxy_202_204_202_b2;
global g_decArgo_doxy_202_204_202_b3;
global g_decArgo_doxy_202_204_202_c0;
global g_decArgo_doxy_202_204_202_pCoef1;
global g_decArgo_doxy_202_204_202_pCoef2;
global g_decArgo_doxy_202_204_202_pCoef3;

global g_decArgo_doxy_202_204_203_a0;
global g_decArgo_doxy_202_204_203_a1;
global g_decArgo_doxy_202_204_203_a2;
global g_decArgo_doxy_202_204_203_a3;
global g_decArgo_doxy_202_204_203_a4;
global g_decArgo_doxy_202_204_203_a5;
global g_decArgo_doxy_202_204_203_d0;
global g_decArgo_doxy_202_204_203_d1;
global g_decArgo_doxy_202_204_203_d2;
global g_decArgo_doxy_202_204_203_d3;
global g_decArgo_doxy_202_204_203_sPreset;
global g_decArgo_doxy_202_204_203_b0;
global g_decArgo_doxy_202_204_203_b1;
global g_decArgo_doxy_202_204_203_b2;
global g_decArgo_doxy_202_204_203_b3;
global g_decArgo_doxy_202_204_203_c0;
global g_decArgo_doxy_202_204_203_pCoef1;
global g_decArgo_doxy_202_204_203_pCoef2;
global g_decArgo_doxy_202_204_203_pCoef3;

global g_decArgo_doxy_202_204_302_a0;
global g_decArgo_doxy_202_204_302_a1;
global g_decArgo_doxy_202_204_302_a2;
global g_decArgo_doxy_202_204_302_a3;
global g_decArgo_doxy_202_204_302_a4;
global g_decArgo_doxy_202_204_302_a5;
global g_decArgo_doxy_202_204_302_d0;
global g_decArgo_doxy_202_204_302_d1;
global g_decArgo_doxy_202_204_302_d2;
global g_decArgo_doxy_202_204_302_d3;
global g_decArgo_doxy_202_204_302_sPreset;
global g_decArgo_doxy_202_204_302_b0;
global g_decArgo_doxy_202_204_302_b1;
global g_decArgo_doxy_202_204_302_b2;
global g_decArgo_doxy_202_204_302_b3;
global g_decArgo_doxy_202_204_302_c0;
global g_decArgo_doxy_202_204_302_pCoef1;
global g_decArgo_doxy_202_204_302_pCoef2;
global g_decArgo_doxy_202_204_302_pCoef3;

global g_decArgo_doxy_202_205_302_a0;
global g_decArgo_doxy_202_205_302_a1;
global g_decArgo_doxy_202_205_302_a2;
global g_decArgo_doxy_202_205_302_a3;
global g_decArgo_doxy_202_205_302_a4;
global g_decArgo_doxy_202_205_302_a5;
global g_decArgo_doxy_202_205_302_d0;
global g_decArgo_doxy_202_205_302_d1;
global g_decArgo_doxy_202_205_302_d2;
global g_decArgo_doxy_202_205_302_d3;
global g_decArgo_doxy_202_205_302_sPreset;
global g_decArgo_doxy_202_205_302_b0;
global g_decArgo_doxy_202_205_302_b1;
global g_decArgo_doxy_202_205_302_b2;
global g_decArgo_doxy_202_205_302_b3;
global g_decArgo_doxy_202_205_302_c0;
global g_decArgo_doxy_202_205_302_pCoef1;
global g_decArgo_doxy_202_205_302_pCoef2;
global g_decArgo_doxy_202_205_302_pCoef3;

global g_decArgo_doxy_202_204_303_a0;
global g_decArgo_doxy_202_204_303_a1;
global g_decArgo_doxy_202_204_303_a2;
global g_decArgo_doxy_202_204_303_a3;
global g_decArgo_doxy_202_204_303_a4;
global g_decArgo_doxy_202_204_303_a5;
global g_decArgo_doxy_202_204_303_d0;
global g_decArgo_doxy_202_204_303_d1;
global g_decArgo_doxy_202_204_303_d2;
global g_decArgo_doxy_202_204_303_d3;
global g_decArgo_doxy_202_204_303_sPreset;
global g_decArgo_doxy_202_204_303_b0;
global g_decArgo_doxy_202_204_303_b1;
global g_decArgo_doxy_202_204_303_b2;
global g_decArgo_doxy_202_204_303_b3;
global g_decArgo_doxy_202_204_303_c0;
global g_decArgo_doxy_202_204_303_pCoef1;
global g_decArgo_doxy_202_204_303_pCoef2;
global g_decArgo_doxy_202_204_303_pCoef3;

global g_decArgo_doxy_202_205_303_a0;
global g_decArgo_doxy_202_205_303_a1;
global g_decArgo_doxy_202_205_303_a2;
global g_decArgo_doxy_202_205_303_a3;
global g_decArgo_doxy_202_205_303_a4;
global g_decArgo_doxy_202_205_303_a5;
global g_decArgo_doxy_202_205_303_d0;
global g_decArgo_doxy_202_205_303_d1;
global g_decArgo_doxy_202_205_303_d2;
global g_decArgo_doxy_202_205_303_d3;
global g_decArgo_doxy_202_205_303_sPreset;
global g_decArgo_doxy_202_205_303_b0;
global g_decArgo_doxy_202_205_303_b1;
global g_decArgo_doxy_202_205_303_b2;
global g_decArgo_doxy_202_205_303_b3;
global g_decArgo_doxy_202_205_303_c0;
global g_decArgo_doxy_202_205_303_pCoef1;
global g_decArgo_doxy_202_205_303_pCoef2;
global g_decArgo_doxy_202_205_303_pCoef3;

global g_decArgo_doxy_202_205_304_d0;
global g_decArgo_doxy_202_205_304_d1;
global g_decArgo_doxy_202_205_304_d2;
global g_decArgo_doxy_202_205_304_d3;
global g_decArgo_doxy_202_205_304_sPreset;
global g_decArgo_doxy_202_205_304_b0;
global g_decArgo_doxy_202_205_304_b1;
global g_decArgo_doxy_202_205_304_b2;
global g_decArgo_doxy_202_205_304_b3;
global g_decArgo_doxy_202_205_304_c0;
global g_decArgo_doxy_202_205_304_pCoef1;
global g_decArgo_doxy_202_205_304_pCoef2;
global g_decArgo_doxy_202_205_304_pCoef3;

global g_decArgo_doxy_103_208_307_d0;
global g_decArgo_doxy_103_208_307_d1;
global g_decArgo_doxy_103_208_307_d2;
global g_decArgo_doxy_103_208_307_d3;
global g_decArgo_doxy_103_208_307_sPreset;
global g_decArgo_doxy_103_208_307_solB0;
global g_decArgo_doxy_103_208_307_solB1;
global g_decArgo_doxy_103_208_307_solB2;
global g_decArgo_doxy_103_208_307_solB3;
global g_decArgo_doxy_103_208_307_solC0;
global g_decArgo_doxy_103_208_307_pCoef1;
global g_decArgo_doxy_103_208_307_pCoef2;
global g_decArgo_doxy_103_208_307_pCoef3;

global g_decArgo_doxy_201_203_202_d0;
global g_decArgo_doxy_201_203_202_d1;
global g_decArgo_doxy_201_203_202_d2;
global g_decArgo_doxy_201_203_202_d3;
global g_decArgo_doxy_201_203_202_sPreset;
global g_decArgo_doxy_201_203_202_b0;
global g_decArgo_doxy_201_203_202_b1;
global g_decArgo_doxy_201_203_202_b2;
global g_decArgo_doxy_201_203_202_b3;
global g_decArgo_doxy_201_203_202_c0;
global g_decArgo_doxy_201_203_202_pCoef1;
global g_decArgo_doxy_201_203_202_pCoef2;
global g_decArgo_doxy_201_203_202_pCoef3;

global g_decArgo_doxy_201_202_202_d0;
global g_decArgo_doxy_201_202_202_d1;
global g_decArgo_doxy_201_202_202_d2;
global g_decArgo_doxy_201_202_202_d3;
global g_decArgo_doxy_201_202_202_sPreset;
global g_decArgo_doxy_201_202_202_b0;
global g_decArgo_doxy_201_202_202_b1;
global g_decArgo_doxy_201_202_202_b2;
global g_decArgo_doxy_201_202_202_b3;
global g_decArgo_doxy_201_202_202_c0;
global g_decArgo_doxy_201_202_202_pCoef1;
global g_decArgo_doxy_201_202_202_pCoef2;
global g_decArgo_doxy_201_202_202_pCoef3;

global g_decArgo_doxy_102_207_206_a0;
global g_decArgo_doxy_102_207_206_a1;
global g_decArgo_doxy_102_207_206_a2;
global g_decArgo_doxy_102_207_206_a3;
global g_decArgo_doxy_102_207_206_a4;
global g_decArgo_doxy_102_207_206_a5;
global g_decArgo_doxy_102_207_206_b0;
global g_decArgo_doxy_102_207_206_b1;
global g_decArgo_doxy_102_207_206_b2;
global g_decArgo_doxy_102_207_206_b3;
global g_decArgo_doxy_102_207_206_c0;

global g_decArgo_doxy_301_210_401_d0;
global g_decArgo_doxy_301_210_401_d1;
global g_decArgo_doxy_301_210_401_d2;
global g_decArgo_doxy_301_210_401_d3;
global g_decArgo_doxy_301_210_401_sPreset;
global g_decArgo_doxy_301_210_401_b0;
global g_decArgo_doxy_301_210_401_b1;
global g_decArgo_doxy_301_210_401_b2;
global g_decArgo_doxy_301_210_401_b3;
global g_decArgo_doxy_301_210_401_c0;


switch (a_decoderId)
   case {4, 19, 25}
      % find SENSOR_MODEL
      sensorList = struct2cell(a_metaData.SENSOR);
      idF = find(strcmp(sensorList, 'OPTODE_DOXY'), 1);
      if (isempty(idF))
         fprintf('WARNING: Float #%d: ''OPTODE_DOXY'' sensor is missing in JSON meta-data\n', ...
            g_decArgo_floatNum);
         return
      end
      sensorModel = a_metaData.SENSOR_MODEL.(['SENSOR_MODEL_' num2str(idF)]);
      if (~strcmp(sensorModel, 'AANDERAA_OPTODE_3830') && ~strcmp(sensorModel, 'AANDERAA_OPTODE_4330'))
         fprintf('WARNING: Float #%d: ''OPTODE_DOXY'' sensor model is inconsistent in JSON meta-data\n', ...
            g_decArgo_floatNum);
         return
      end

      if (strcmp(sensorModel, 'AANDERAA_OPTODE_3830'))

         % CASE_201_201_301
         switch (a_paramName)

            case {'MOLAR_DOXY'}
               o_param = 'MOLAR_DOXY';
               o_paramSensor = 'OPTODE_DOXY';
               o_paramUnits = 'umol/L';
               o_paramAccuracy = '8 umol/L or 10%';
               o_paramResolution = '1 umol/L';
               o_preCalibEq = 'none';
               o_preCalibCoef = 'none';
               o_preCalibComment = 'dissolved oxygen concentration at zero pressure and in fresh water or at a reference salinity; see TD218 operating manual oxygen optode 3830, 3835, 3930, 3975, 4130, 4175';

            case {'DOXY'}
               % get calibration information
               if (isempty(g_decArgo_calibInfo) || ...
                     ~isfield(g_decArgo_calibInfo, 'OPTODE') || ...
                     ~isfield(g_decArgo_calibInfo.OPTODE, 'DoxyCalibRefSalinity'))
                  fprintf('ERROR: Float #%d: inconsistent DOXY calibration information\n', ...
                     g_decArgo_floatNum);
                  return
               end
               doxyCalibRefSalinity = g_decArgo_calibInfo.OPTODE.DoxyCalibRefSalinity;

               o_param = 'DOXY';
               o_paramSensor = 'OPTODE_DOXY';
               o_paramUnits = 'umol/kg';
               o_paramAccuracy = '8 umol/kg or 10%';
               o_paramResolution = '1 umol/kg';
               o_preCalibEq = 'O2=MOLAR_DOXY*Scorr*Pcorr; Scorr=A*exp[(PSAL-Sref)*(B0+B1*Ts+B2*Ts^2+B3*Ts^3)+C0*(PSAL^2-Sref^2)]; A=[(1013.25-pH2O(TEMP,Spreset))/(1013.25-pH2O(TEMP,PSAL))]; pH2O(TEMP,S)=1013.25*exp[D0+D1*(100/(TEMP+273.15))+D2*ln((TEMP+273.15)/100)+D3*S]; Pcorr=1+((Pcoef2*TEMP+Pcoef3)*PRES)/1000; Ts=ln[(298.15-TEMP)/(273.15+TEMP)]; DOXY=O2/rho; where rho is the potential density [kg/L] calculated from CTD data';
               o_preCalibCoef = sprintf('Sref=%e; Spreset=%e; Pcoef2=%e, Pcoef3=%e; B0=%e, B1=%e, B2=%e, B3=%e; C0=%e; D0=%e, D1=%e, D2=%e, D3=%e', ...
                  doxyCalibRefSalinity, ...
                  g_decArgo_doxy_201and202_201_301_sPreset, ...
                  g_decArgo_doxy_201and202_201_301_pCoef2, ...
                  g_decArgo_doxy_201and202_201_301_pCoef3, ...
                  g_decArgo_doxy_201and202_201_301_b0, ...
                  g_decArgo_doxy_201and202_201_301_b1, ...
                  g_decArgo_doxy_201and202_201_301_b2, ...
                  g_decArgo_doxy_201and202_201_301_b3, ...
                  g_decArgo_doxy_201and202_201_301_c0, ...
                  g_decArgo_doxy_201and202_201_301_d0, ...
                  g_decArgo_doxy_201and202_201_301_d1, ...
                  g_decArgo_doxy_201and202_201_301_d2, ...
                  g_decArgo_doxy_201and202_201_301_d3 ...
                  );
               o_preCalibComment = 'see TD218 operating manual oxygen optode 3830, 3835, 3930, 3975, 4130, 4175; see Processing Argo OXYGEN data at the DAC level, Version 2.2 (DOI: http://dx.doi.org/10.13155/39795)';
         end

      else

         % CASE_202_201_301
         switch (a_paramName)

            case {'MOLAR_DOXY'}
               o_param = 'MOLAR_DOXY';
               o_paramSensor = 'OPTODE_DOXY';
               o_paramUnits = 'umol/L';
               o_paramAccuracy = '8 umol/L or 10%';
               o_paramResolution = '1 umol/L';
               o_preCalibEq = 'none';
               o_preCalibCoef = 'none';
               o_preCalibComment = 'dissolved oxygen concentration at zero pressure and in fresh water or at a reference salinity; see TD269 Operating manual oxygen optode 4330, 4835, 4831';

            case {'DOXY'}
               % get calibration information
               if (isempty(g_decArgo_calibInfo) || ...
                     ~isfield(g_decArgo_calibInfo, 'OPTODE') || ...
                     ~isfield(g_decArgo_calibInfo.OPTODE, 'DoxyCalibRefSalinity'))
                  fprintf('ERROR: Float #%d: inconsistent DOXY calibration information\n', ...
                     g_decArgo_floatNum);
                  return
               end
               doxyCalibRefSalinity = g_decArgo_calibInfo.OPTODE.DoxyCalibRefSalinity;

               o_param = 'DOXY';
               o_paramSensor = 'OPTODE_DOXY';
               o_paramUnits = 'umol/kg';
               o_paramAccuracy = '8 umol/kg or 10%';
               o_paramResolution = '1 umol/kg';
               o_preCalibEq = 'O2=MOLAR_DOXY*Scorr*Pcorr; Scorr=A*exp[(PSAL-Sref)*(B0+B1*Ts+B2*Ts^2+B3*Ts^3)+C0*(PSAL^2-Sref^2)]; A=[(1013.25-pH2O(TEMP,Spreset))/(1013.25-pH2O(TEMP,PSAL))]; pH2O(TEMP,S)=1013.25*exp[D0+D1*(100/(TEMP+273.15))+D2*ln((TEMP+273.15)/100)+D3*S]; Pcorr=1+((Pcoef2*TEMP+Pcoef3)*PRES)/1000; Ts=ln[(298.15-TEMP)/(273.15+TEMP)]; DOXY=O2/rho; where rho is the potential density [kg/L] calculated from CTD data';
               o_preCalibCoef = sprintf('Sref=%e; Spreset=%e; Pcoef2=%e, Pcoef3=%e; B0=%e, B1=%e, B2=%e, B3=%e; C0=%e; D0=%e, D1=%e, D2=%e, D3=%e', ...
                  doxyCalibRefSalinity, ...
                  g_decArgo_doxy_201and202_201_301_sPreset, ...
                  g_decArgo_doxy_201and202_201_301_pCoef2, ...
                  g_decArgo_doxy_201and202_201_301_pCoef3, ...
                  g_decArgo_doxy_201and202_201_301_b0, ...
                  g_decArgo_doxy_201and202_201_301_b1, ...
                  g_decArgo_doxy_201and202_201_301_b2, ...
                  g_decArgo_doxy_201and202_201_301_b3, ...
                  g_decArgo_doxy_201and202_201_301_c0, ...
                  g_decArgo_doxy_201and202_201_301_d0, ...
                  g_decArgo_doxy_201and202_201_301_d1, ...
                  g_decArgo_doxy_201and202_201_301_d2, ...
                  g_decArgo_doxy_201and202_201_301_d3 ...
                  );
               o_preCalibComment = 'see TD269 Operating manual oxygen optode 4330, 4835, 4831; see Processing Argo OXYGEN data at the DAC level, Version 2.2 (DOI: http://dx.doi.org/10.13155/39795)';
         end
      end

   case {27, 32}
      % CASE_202_204_204
      switch (a_paramName)

         case {'TPHASE_DOXY'}
            o_param = 'TPHASE_DOXY';
            o_paramSensor = 'OPTODE_DOXY';
            o_paramUnits = 'degree';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'none';
            o_preCalibCoef = 'none';
            o_preCalibComment = 'Phase measurement with blue excitation light; see TD269 Operating manual oxygen optode 4330, 4835, 4831';

         case {'DOXY'}
            % get calibration information
            if (isempty(g_decArgo_calibInfo) || ...
                  ~isfield(g_decArgo_calibInfo, 'OPTODE') || ...
                  ~isfield(g_decArgo_calibInfo.OPTODE, 'TabDoxyCoef'))
               fprintf('ERROR: Float #%d: inconsistent DOXY calibration information\n', ...
                  g_decArgo_floatNum);
               return
            end
            tabDoxyCoef = g_decArgo_calibInfo.OPTODE.TabDoxyCoef;
            % the size of the tabDoxyCoef should be: size(tabDoxyCoef) = 2 7
            if (~isempty(find((size(tabDoxyCoef) == [2 7]) ~= 1, 1)))
               fprintf('ERROR: Float #%d: DOXY calibration coefficients are inconsistent\n', ...
                  g_decArgo_floatNum);
               return
            end

            o_param = 'DOXY';
            o_paramSensor = 'OPTODE_DOXY';
            o_paramUnits = 'umol/kg';
            o_paramAccuracy = '8 umol/kg or 10%';
            o_paramResolution = '1 umol/kg';
            o_preCalibEq = 'Phase_Pcorr=TPHASE_DOXY+Pcoef1*PRES/1000; CalPhase=PhaseCoef0+PhaseCoef1*Phase_Pcorr+PhaseCoef2*Phase_Pcorr^2+PhaseCoef3*Phase_Pcorr^3; MOLAR_DOXY=[((c3+c4*TEMP)/(c5+c6*CalPhase))-1]/Ksv; Ksv=c0+c1*TEMP+c2*TEMP^2; O2=MOLAR_DOXY*Scorr*Pcorr; Scorr=A*exp[PSAL*(B0+B1*Ts+B2*Ts^2+B3*Ts^3)+C0*PSAL^2]; A=[(1013.25-pH2O(TEMP,Spreset))/(1013.25-pH2O(TEMP,PSAL))]; pH2O(TEMP,S)=1013.25*exp[D0+D1*(100/(TEMP+273.15))+D2*ln((TEMP+273.15)/100)+D3*S]; Pcorr=1+((Pcoef2*TEMP+Pcoef3)*PRES)/1000; Ts=ln[(298.15-TEMP)/(273.15+TEMP)]; DOXY=O2/rho, where rho is the potential density [kg/L] calculated from CTD data';
            o_preCalibCoef = sprintf('Spreset=%e; Pcoef1=%e, Pcoef2=%e, Pcoef3=%e; B0=%e, B1=%e, B2=%e, B3=%e; C0=%e; PhaseCoef0=%e, PhaseCoef1=%e, PhaseCoef2=%e, PhaseCoef3=%e; c0=%e, c1=%e, c2=%e, c3=%e, c4=%e, c5=%e, c6=%e; D0=%e, D1=%e, D2=%e, D3=%e', ...
               g_decArgo_doxy_202_204_204_sPreset, ...
               g_decArgo_doxy_202_204_204_pCoef1, ...
               g_decArgo_doxy_202_204_204_pCoef2, ...
               g_decArgo_doxy_202_204_204_pCoef3, ...
               g_decArgo_doxy_202_204_204_b0, ...
               g_decArgo_doxy_202_204_204_b1, ...
               g_decArgo_doxy_202_204_204_b2, ...
               g_decArgo_doxy_202_204_204_b3, ...
               g_decArgo_doxy_202_204_204_c0, ...
               tabDoxyCoef(1, 1:4), ...
               tabDoxyCoef(2, 1:7), ...
               g_decArgo_doxy_202_204_204_d0, ...
               g_decArgo_doxy_202_204_204_d1, ...
               g_decArgo_doxy_202_204_204_d2, ...
               g_decArgo_doxy_202_204_204_d3 ...
               );
            o_preCalibComment = 'see TD269 Operating manual oxygen optode 4330, 4835, 4831; see Processing Argo OXYGEN data at the DAC level, Version 2.2 (DOI: http://dx.doi.org/10.13155/39795)';
      end

   case {28}
      % CASE_202_204_202
      switch (a_paramName)

         case {'TPHASE_DOXY'}
            o_param = 'TPHASE_DOXY';
            o_paramSensor = 'OPTODE_DOXY';
            o_paramUnits = 'degree';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'none';
            o_preCalibCoef = 'none';
            o_preCalibComment = 'Phase measurement with blue excitation light; see TD269 Operating manual oxygen optode 4330, 4835, 4831';

         case {'DOXY'}
            % get calibration information
            if (isempty(g_decArgo_calibInfo) || ...
                  ~isfield(g_decArgo_calibInfo, 'OPTODE') || ...
                  ~isfield(g_decArgo_calibInfo.OPTODE, 'TabDoxyCoef'))
               fprintf('ERROR: Float #%d: inconsistent DOXY calibration information\n', ...
                  g_decArgo_floatNum);
               return
            end
            tabDoxyCoef = g_decArgo_calibInfo.OPTODE.TabDoxyCoef;
            % the size of the tabDoxyCoef should be: size(tabDoxyCoef) = 5 28 for the
            % Aanderaa standard calibration
            if (~isempty(find((size(tabDoxyCoef) == [5 28]) ~= 1, 1)))
               fprintf('ERROR: Float #%d: DOXY calibration coefficients are inconsistent\n', ...
                  g_decArgo_floatNum);
               return
            end

            o_param = 'DOXY';
            o_paramSensor = 'OPTODE_DOXY';
            o_paramUnits = 'umol/kg';
            o_paramAccuracy = '8 umol/kg or 10%';
            o_paramResolution = '1 umol/kg';
            o_preCalibEq = 'Phase_Pcorr=TPHASE_DOXY+Pcoef1*PRES/1000; CalPhase=PhaseCoef0+PhaseCoef1*Phase_Pcorr+PhaseCoef2*Phase_Pcorr^2+PhaseCoef3*Phase_Pcorr^3; deltaP=c0*TEMP^m0*CalPhase^n0+c1*TEMP^m1*CalPhase^n1+..+c27*TEMP^m27*CalPhase^n27; AirSat=deltaP*100/[(1013.25-exp[52.57-6690.9/(TEMP+273.15)-4.681*ln(TEMP+273.15)])*0.20946]; MOLAR_DOXY=Cstar*44.614*AirSat/100; ln(Cstar)=A0+A1*Ts+A2*Ts^2+A3*Ts^3+A4*Ts^4+A5*Ts^5; Ts=ln[(298.15-TEMP)/(273.15+TEMP)]; O2=MOLAR_DOXY*Scorr*Pcorr; Scorr=A*exp[PSAL*(B0+B1*Ts+B2*Ts^2+B3*Ts^3)+C0*PSAL^2]; A=[(1013.25-pH2O(TEMP,Spreset))/(1013.25-pH2O(TEMP,PSAL))]; pH2O(TEMP,S)=1013.25*exp[D0+D1*(100/(TEMP+273.15))+D2*ln((TEMP+273.15)/100)+D3*S]; Pcorr=1+((Pcoef2*TEMP+Pcoef3)*PRES)/1000; DOXY=O2/rho, where rho is the potential density [kg/L] calculated from CTD data';
            o_preCalibCoef = sprintf('Spreset=%e; Pcoef1=%e, Pcoef2=%e, Pcoef3=%e; B0=%e, B1=%e, B2=%e, B3=%e; C0=%e; PhaseCoef0=%e, PhaseCoef1=%e, PhaseCoef2=%e, PhaseCoef3=%e; c0=%e, c1=%e, c2=%e, c3=%e, c4=%e, c5=%e, c6=%e, c7=%e, c8=%e, c9=%e, c10=%e, c11=%e, c12=%e, c13=%e, c14=%e, c15=%e, c16=%e, c17=%e, c18=%e, c19=%e, c20=%e, c21=%e, c22=%e, c23=%e, c24=%e, c25=%e, c26=%e, c27=%e; m0=%e, m1=%e, m2=%e, m3=%e, m4=%e, m5=%e, m6=%e, m7=%e, m8=%e, m9=%e, m10=%e, m11=%e, m12=%e, m13=%e, m14=%e, m15=%e, m16=%e, m17=%e, m18=%e, m19=%e, m20=%e, m21=%e, m22=%e, m23=%e, m24=%e, m25=%e, m26=%e, m27=%e; n0=%e, n1=%e, n2=%e, n3=%e, n4=%e, n5=%e, n6=%e, n7=%e, n8=%e, n9=%e, n10=%e, n11=%e, n12=%e, n13=%e, n14=%e, n15=%e, n16=%e, n17=%e, n18=%e, n19=%e, n20=%e, n21=%e, n22=%e, n23=%e, n24=%e, n25=%e, n26=%e, n27=%e; A0=%e, A1=%e, A2=%e, A3=%e, A4=%e, A5=%e; D0=%e, D1=%e, D2=%e, D3=%e', ...
               g_decArgo_doxy_202_204_202_sPreset, ...
               g_decArgo_doxy_202_204_202_pCoef1, ...
               g_decArgo_doxy_202_204_202_pCoef2, ...
               g_decArgo_doxy_202_204_202_pCoef3, ...
               g_decArgo_doxy_202_204_202_b0, ...
               g_decArgo_doxy_202_204_202_b1, ...
               g_decArgo_doxy_202_204_202_b2, ...
               g_decArgo_doxy_202_204_202_b3, ...
               g_decArgo_doxy_202_204_202_c0, ...
               tabDoxyCoef(1, 1:4), ...
               tabDoxyCoef(3, 1:28), ...
               tabDoxyCoef(4, 1:28), ...
               tabDoxyCoef(5, 1:28), ...
               g_decArgo_doxy_202_204_202_a0, ...
               g_decArgo_doxy_202_204_202_a1, ...
               g_decArgo_doxy_202_204_202_a2, ...
               g_decArgo_doxy_202_204_202_a3, ...
               g_decArgo_doxy_202_204_202_a4, ...
               g_decArgo_doxy_202_204_202_a5, ...
               g_decArgo_doxy_202_204_202_d0, ...
               g_decArgo_doxy_202_204_202_d1, ...
               g_decArgo_doxy_202_204_202_d2, ...
               g_decArgo_doxy_202_204_202_d3 ...
               );
            o_preCalibComment = 'see TD269 Operating manual oxygen optode 4330, 4835, 4831; see Processing Argo OXYGEN data at the DAC level, Version 2.2 (DOI: http://dx.doi.org/10.13155/39795)';
      end

   case {29}
      % CASE_202_204_203
      switch (a_paramName)

         case {'TPHASE_DOXY'}
            o_param = 'TPHASE_DOXY';
            o_paramSensor = 'OPTODE_DOXY';
            o_paramUnits = 'degree';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'none';
            o_preCalibCoef = 'none';
            o_preCalibComment = 'Phase measurement with blue excitation light; see TD269 Operating manual oxygen optode 4330, 4835, 4831';

         case {'DOXY'}
            % get calibration information
            if (isempty(g_decArgo_calibInfo) || ...
                  ~isfield(g_decArgo_calibInfo, 'OPTODE') || ...
                  ~isfield(g_decArgo_calibInfo.OPTODE, 'TabDoxyCoef'))
               fprintf('ERROR: Float #%d: inconsistent DOXY calibration information\n', ...
                  g_decArgo_floatNum);
               return
            end
            tabDoxyCoef = g_decArgo_calibInfo.OPTODE.TabDoxyCoef;
            % the size of the tabDoxyCoef should be: size(tabDoxyCoef) = 6 28 for the
            % Aanderaa standard calibration + an additional two-point adjustment
            if (~isempty(find((size(tabDoxyCoef) == [6 28]) ~= 1, 1)))
               fprintf('ERROR: Float #%d: DOXY calibration coefficients are inconsistent\n', ...
                  g_decArgo_floatNum);
               return
            end

            o_param = 'DOXY';
            o_paramSensor = 'OPTODE_DOXY';
            o_paramUnits = 'umol/kg';
            o_paramAccuracy = '8 umol/kg or 10%';
            o_paramResolution = '1 umol/kg';
            o_preCalibEq = 'Phase_Pcorr=TPHASE_DOXY+Pcoef1*PRES/1000; CalPhase=PhaseCoef0+PhaseCoef1*Phase_Pcorr+PhaseCoef2*Phase_Pcorr^2+PhaseCoef3*Phase_Pcorr^3; deltaP=c0*TEMP^m0*CalPhase^n0+c1*TEMP^m1*CalPhase^n1+..+c27*TEMP^m27*CalPhase^n27; AirSat=deltaP*100/[(1013.25-exp[52.57-6690.9/(TEMP+273.15)-4.681*ln(TEMP+273.15)])*0.20946]; MOLAR_DOXY=Cstar*44.614*AirSat/100; ln(Cstar)=A0+A1*Ts+A2*Ts^2+A3*Ts^3+A4*Ts^4+A5*Ts^5; Ts=ln[(298.15-TEMP)/(273.15+TEMP)]; MOLAR_DOXY=ConcCoef0+ConcCoef1*MOLAR_DOXY; O2=MOLAR_DOXY*Scorr*Pcorr; Scorr=A*exp[PSAL*(B0+B1*Ts+B2*Ts^2+B3*Ts^3)+C0*PSAL^2]; A=[(1013.25-pH2O(TEMP,Spreset))/(1013.25-pH2O(TEMP,PSAL))]; pH2O(TEMP,S)=1013.25*exp[D0+D1*(100/(TEMP+273.15))+D2*ln((TEMP+273.15)/100)+D3*S]; Pcorr=1+((Pcoef2*TEMP+Pcoef3)*PRES)/1000; DOXY=O2/rho, where rho is the potential density [kg/L] calculated from CTD data';
            o_preCalibCoef = sprintf('Spreset=%e; Pcoef1=%e, Pcoef2=%e, Pcoef3=%e; B0=%e, B1=%e, B2=%e, B3=%e; C0=%e; PhaseCoef0=%e, PhaseCoef1=%e, PhaseCoef2=%e, PhaseCoef3=%e; c0=%e, c1=%e, c2=%e, c3=%e, c4=%e, c5=%e, c6=%e, c7=%e, c8=%e, c9=%e, c10=%e, c11=%e, c12=%e, c13=%e, c14=%e, c15=%e, c16=%e, c17=%e, c18=%e, c19=%e, c20=%e, c21=%e, c22=%e, c23=%e, c24=%e, c25=%e, c26=%e, c27=%e; m0=%e, m1=%e, m2=%e, m3=%e, m4=%e, m5=%e, m6=%e, m7=%e, m8=%e, m9=%e, m10=%e, m11=%e, m12=%e, m13=%e, m14=%e, m15=%e, m16=%e, m17=%e, m18=%e, m19=%e, m20=%e, m21=%e, m22=%e, m23=%e, m24=%e, m25=%e, m26=%e, m27=%e; n0=%e, n1=%e, n2=%e, n3=%e, n4=%e, n5=%e, n6=%e, n7=%e, n8=%e, n9=%e, n10=%e, n11=%e, n12=%e, n13=%e, n14=%e, n15=%e, n16=%e, n17=%e, n18=%e, n19=%e, n20=%e, n21=%e, n22=%e, n23=%e, n24=%e, n25=%e, n26=%e, n27=%e; ConcCoef0=%e, ConcCoef1=%e; A0=%e, A1=%e, A2=%e, A3=%e, A4=%e, A5=%e; D0=%e, D1=%e, D2=%e, D3=%e', ...
               g_decArgo_doxy_202_204_203_sPreset, ...
               g_decArgo_doxy_202_204_203_pCoef1, ...
               g_decArgo_doxy_202_204_203_pCoef2, ...
               g_decArgo_doxy_202_204_203_pCoef3, ...
               g_decArgo_doxy_202_204_203_b0, ...
               g_decArgo_doxy_202_204_203_b1, ...
               g_decArgo_doxy_202_204_203_b2, ...
               g_decArgo_doxy_202_204_203_b3, ...
               g_decArgo_doxy_202_204_203_c0, ...
               tabDoxyCoef(1, 1:4), ...
               tabDoxyCoef(3, 1:28), ...
               tabDoxyCoef(4, 1:28), ...
               tabDoxyCoef(5, 1:28), ...
               tabDoxyCoef(6, 1:2), ...
               g_decArgo_doxy_202_204_203_a0, ...
               g_decArgo_doxy_202_204_203_a1, ...
               g_decArgo_doxy_202_204_203_a2, ...
               g_decArgo_doxy_202_204_203_a3, ...
               g_decArgo_doxy_202_204_203_a4, ...
               g_decArgo_doxy_202_204_203_a5, ...
               g_decArgo_doxy_202_204_203_d0, ...
               g_decArgo_doxy_202_204_203_d1, ...
               g_decArgo_doxy_202_204_203_d2, ...
               g_decArgo_doxy_202_204_203_d3 ...
               );
            o_preCalibComment = 'see TD269 Operating manual oxygen optode 4330, 4835, 4831; see Processing Argo OXYGEN data at the DAC level, Version 2.2 (DOI: http://dx.doi.org/10.13155/39795)';
      end

   case {106, 301, 202, 207}
      % CASE_202_205_302
      switch (a_paramName)

         case {'TEMP_DOXY'} % CASE_202_102_001
            % get calibration information
            if (isempty(g_decArgo_calibInfo) || ...
                  ~isfield(g_decArgo_calibInfo, 'OPTODE') || ...
                  ~isfield(g_decArgo_calibInfo.OPTODE, 'TabDoxyCoef'))
               fprintf('ERROR: Float #%d: inconsistent DOXY calibration information\n', ...
                  g_decArgo_floatNum);
               return
            end
            tabDoxyCoef = g_decArgo_calibInfo.OPTODE.TabDoxyCoef;
            % the size of the tabDoxyCoef should be: size(tabDoxyCoef) = 5 28 for the
            % Aanderaa standard calibration
            if (~isempty(find((size(tabDoxyCoef) == [5 28]) ~= 1, 1)))
               fprintf('ERROR: Float #%d: DOXY calibration coefficients are inconsistent\n', ...
                  g_decArgo_floatNum);
               return
            end

            o_param = 'TEMP_DOXY';
            o_paramSensor = 'OPTODE_DOXY';
            o_paramUnits = 'degC';
            o_paramAccuracy = '0.03 degC';
            o_paramResolution = '0.01 degC';
            o_preCalibEq = 'TEMP_DOXY=T0+T1*TEMP_VOLTAGE_DOXY+T2*TEMP_VOLTAGE_DOXY^2+T3*TEMP_VOLTAGE_DOXY^3+T4*TEMP_VOLTAGE_DOXY^4+T5*TEMP_VOLTAGE_DOXY^5; with TEMP_VOLTAGE_DOXY=voltage from thermistor bridge (mV)';
            o_preCalibCoef = sprintf('T0=%e; T1=%e; T2=%e; T3=%e; T4=%e; T5=%e', ...
               tabDoxyCoef(2, 1:6));
            o_preCalibComment = 'optode temperature, see TD269 Operating manual oxygen optode 4330, 4835, 4831';

         case {'C1PHASE_DOXY'}
            o_param = 'C1PHASE_DOXY';
            o_paramSensor = 'OPTODE_DOXY';
            o_paramUnits = 'degree';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'none';
            o_preCalibCoef = 'none';
            o_preCalibComment = 'Phase measurement with blue excitation light; see TD269 Operating manual oxygen optode 4330, 4835, 4831';

         case {'C2PHASE_DOXY'}
            o_param = 'C2PHASE_DOXY';
            o_paramSensor = 'OPTODE_DOXY';
            o_paramUnits = 'degree';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'none';
            o_preCalibCoef = 'none';
            o_preCalibComment = 'Phase measurement with red excitation light; see TD269 Operating manual oxygen optode 4330, 4835, 4831';

         case {'DOXY'}
            % get calibration information
            if (isempty(g_decArgo_calibInfo) || ...
                  ~isfield(g_decArgo_calibInfo, 'OPTODE') || ...
                  ~isfield(g_decArgo_calibInfo.OPTODE, 'TabDoxyCoef'))
               fprintf('ERROR: Float #%d: inconsistent DOXY calibration information\n', ...
                  g_decArgo_floatNum);
               return
            end
            tabDoxyCoef = g_decArgo_calibInfo.OPTODE.TabDoxyCoef;
            % the size of the tabDoxyCoef should be: size(tabDoxyCoef) = 5 28 for the
            % Aanderaa standard calibration
            if (~isempty(find((size(tabDoxyCoef) == [5 28]) ~= 1, 1)))
               fprintf('ERROR: Float #%d: DOXY calibration coefficients are inconsistent\n', ...
                  g_decArgo_floatNum);
               return
            end

            o_param = 'DOXY';
            o_paramSensor = 'OPTODE_DOXY';
            o_paramUnits = 'umol/kg';
            o_paramAccuracy = '8 umol/kg or 10%';
            o_paramResolution = '1 umol/kg';
            o_preCalibEq = 'TPHASE_DOXY=C1PHASE_DOXY-C2PHASE_DOXY; Phase_Pcorr=TPHASE_DOXY+Pcoef1*PRES/1000; CalPhase=PhaseCoef0+PhaseCoef1*Phase_Pcorr+PhaseCoef2*Phase_Pcorr^2+PhaseCoef3*Phase_Pcorr^3; deltaP=c0*TEMP_DOXY^m0*CalPhase^n0+c1*TEMP_DOXY^m1*CalPhase^n1+..+c27*TEMP_DOXY^m27*CalPhase^n27; AirSat=deltaP*100/[(1013.25-exp[52.57-6690.9/(TEMP_DOXY+273.15)-4.681*ln(TEMP_DOXY+273.15)])*0.20946]; MOLAR_DOXY=Cstar*44.614*AirSat/100; ln(Cstar)=A0+A1*Ts1+A2*Ts1^2+A3*Ts1^3+A4*Ts1^4+A5*Ts1^5; Ts1=ln[(298.15-TEMP_DOXY)/(273.15+TEMP_DOXY)]; O2=MOLAR_DOXY*Scorr*Pcorr; Scorr=A*exp[PSAL*(B0+B1*Ts2+B2*Ts2^2+B3*Ts2^3)+C0*PSAL^2]; A=[(1013.25-pH2O(TEMP,Spreset))/(1013.25-pH2O(TEMP,PSAL))]; pH2O(TEMP,S)=1013.25*exp[D0+D1*(100/(TEMP+273.15))+D2*ln((TEMP+273.15)/100)+D3*S]; Ts2=ln[(298.15-TEMP)/(273.15+TEMP)]; Pcorr=1+((Pcoef2*TEMP+Pcoef3)*PRES)/1000; DOXY=O2/rho, where rho is the potential density [kg/L] calculated from CTD data';
            o_preCalibCoef = sprintf('Spreset=%e; Pcoef1=%e, Pcoef2=%e, Pcoef3=%e; B0=%e, B1=%e, B2=%e, B3=%e; C0=%e; PhaseCoef0=%e, PhaseCoef1=%e, PhaseCoef2=%e, PhaseCoef3=%e; c0=%e, c1=%e, c2=%e, c3=%e, c4=%e, c5=%e, c6=%e, c7=%e, c8=%e, c9=%e, c10=%e, c11=%e, c12=%e, c13=%e, c14=%e, c15=%e, c16=%e, c17=%e, c18=%e, c19=%e, c20=%e, c21=%e, c22=%e, c23=%e, c24=%e, c25=%e, c26=%e, c27=%e; m0=%e, m1=%e, m2=%e, m3=%e, m4=%e, m5=%e, m6=%e, m7=%e, m8=%e, m9=%e, m10=%e, m11=%e, m12=%e, m13=%e, m14=%e, m15=%e, m16=%e, m17=%e, m18=%e, m19=%e, m20=%e, m21=%e, m22=%e, m23=%e, m24=%e, m25=%e, m26=%e, m27=%e; n0=%e, n1=%e, n2=%e, n3=%e, n4=%e, n5=%e, n6=%e, n7=%e, n8=%e, n9=%e, n10=%e, n11=%e, n12=%e, n13=%e, n14=%e, n15=%e, n16=%e, n17=%e, n18=%e, n19=%e, n20=%e, n21=%e, n22=%e, n23=%e, n24=%e, n25=%e, n26=%e, n27=%e; A0=%e, A1=%e, A2=%e, A3=%e, A4=%e, A5=%e; D0=%e, D1=%e, D2=%e, D3=%e', ...
               g_decArgo_doxy_202_205_302_sPreset, ...
               g_decArgo_doxy_202_205_302_pCoef1, ...
               g_decArgo_doxy_202_205_302_pCoef2, ...
               g_decArgo_doxy_202_205_302_pCoef3, ...
               g_decArgo_doxy_202_205_302_b0, ...
               g_decArgo_doxy_202_205_302_b1, ...
               g_decArgo_doxy_202_205_302_b2, ...
               g_decArgo_doxy_202_205_302_b3, ...
               g_decArgo_doxy_202_205_302_c0, ...
               tabDoxyCoef(1, 1:4), ...
               tabDoxyCoef(3, 1:28), ...
               tabDoxyCoef(4, 1:28), ...
               tabDoxyCoef(5, 1:28), ...
               g_decArgo_doxy_202_205_302_a0, ...
               g_decArgo_doxy_202_205_302_a1, ...
               g_decArgo_doxy_202_205_302_a2, ...
               g_decArgo_doxy_202_205_302_a3, ...
               g_decArgo_doxy_202_205_302_a4, ...
               g_decArgo_doxy_202_205_302_a5, ...
               g_decArgo_doxy_202_205_302_d0, ...
               g_decArgo_doxy_202_205_302_d1, ...
               g_decArgo_doxy_202_205_302_d2, ...
               g_decArgo_doxy_202_205_302_d3 ...
               );
            o_preCalibComment = 'see TD269 Operating manual oxygen optode 4330, 4835, 4831; see Processing Argo OXYGEN data at the DAC level, Version 2.2 (DOI: http://dx.doi.org/10.13155/39795)';

         case {'PPOX_DOXY'}
            % get calibration information
            if (isempty(g_decArgo_calibInfo) || ...
                  ~isfield(g_decArgo_calibInfo, 'OPTODE') || ...
                  ~isfield(g_decArgo_calibInfo.OPTODE, 'TabDoxyCoef'))
               fprintf('ERROR: Float #%d: inconsistent DOXY calibration information\n', ...
                  g_decArgo_floatNum);
               return
            end
            tabDoxyCoef = g_decArgo_calibInfo.OPTODE.TabDoxyCoef;
            % the size of the tabDoxyCoef should be: size(tabDoxyCoef) = 5 28 for the
            % Aanderaa standard calibration
            if (~isempty(find((size(tabDoxyCoef) == [5 28]) ~= 1, 1)))
               fprintf('ERROR: Float #%d: DOXY calibration coefficients are inconsistent\n', ...
                  g_decArgo_floatNum);
               return
            end

            o_param = 'PPOX_DOXY';
            o_paramSensor = 'OPTODE_DOXY';
            o_paramUnits = 'mbar';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'Phase_Pcorr=TPHASE_DOXY+Pcoef1*PRES/1000; CalPhase=PhaseCoef0+PhaseCoef1*Phase_Pcorr+PhaseCoef2*Phase_Pcorr^2+PhaseCoef3*Phase_Pcorr^3; deltaP=c0*TEMP_DOXY^m0*CalPhase^n0+c1*TEMP_DOXY^m1*CalPhase^n1+..+c27*TEMP_DOXY^m27*CalPhase^n27; AirSat=deltaP*100/[(1013.25-exp[52.57-6690.9/(TEMP_DOXY+273.15)-4.681*ln(TEMP_DOXY+273.15)])*0.20946]; ln(Cstar)=A0+A1*Ts+A2*Ts^2+A3*Ts^3+A4*Ts^4+A5*Ts^5; MOLAR_DOXY=Cstar*44.614*AirSat/100; Pcorr=1+((Pcoef2*TEMP_DOXY+Pcoef3)*PRES)/1000; MOLAR_DOXY=MOLAR_DOXY*Pcorr; pH2Osat=1013.25*exp[D0+D1*(100/(TEMP_DOXY+273.15))+D2*ln((TEMP_DOXY+273.15)/100)]; Tcorr=44.6596*exp[2.00907+3.22014*Ts+4.05010*Ts^2+4.94457*Ts^3-2.56847e-1*Ts^4+3.88767*Ts^5]; Ts=ln[(298.15-TEMP_DOXY)/(273.15+TEMP_DOXY)]; PPOX_DOXY=MOLAR_DOXY*(0.20946*(1013.25-pH2Osat))/Tcorr*exp[0.317*PRES/(8.314*(TEMP_DOXY+273.15))]';
            o_preCalibCoef = sprintf('Pcoef1=%e, Pcoef2=%e, Pcoef3=%e; PhaseCoef0=%e, PhaseCoef1=%e, PhaseCoef2=%e, PhaseCoef3=%e; c0=%e, c1=%e, c2=%e, c3=%e, c4=%e, c5=%e, c6=%e, c7=%e, c8=%e, c9=%e, c10=%e, c11=%e, c12=%e, c13=%e, c14=%e, c15=%e, c16=%e, c17=%e, c18=%e, c19=%e, c20=%e, c21=%e, c22=%e, c23=%e, c24=%e, c25=%e, c26=%e, c27=%e; m0=%e, m1=%e, m2=%e, m3=%e, m4=%e, m5=%e, m6=%e, m7=%e, m8=%e, m9=%e, m10=%e, m11=%e, m12=%e, m13=%e, m14=%e, m15=%e, m16=%e, m17=%e, m18=%e, m19=%e, m20=%e, m21=%e, m22=%e, m23=%e, m24=%e, m25=%e, m26=%e, m27=%e; n0=%e, n1=%e, n2=%e, n3=%e, n4=%e, n5=%e, n6=%e, n7=%e, n8=%e, n9=%e, n10=%e, n11=%e, n12=%e, n13=%e, n14=%e, n15=%e, n16=%e, n17=%e, n18=%e, n19=%e, n20=%e, n21=%e, n22=%e, n23=%e, n24=%e, n25=%e, n26=%e, n27=%e; A0=%e, A1=%e, A2=%e, A3=%e, A4=%e, A5=%e; D0=%e, D1=%e, D2=%e', ...
               g_decArgo_doxy_202_205_302_pCoef1, ...
               g_decArgo_doxy_202_205_302_pCoef2, ...
               g_decArgo_doxy_202_205_302_pCoef3, ...
               tabDoxyCoef(1, 1:4), ...
               tabDoxyCoef(3, 1:28), ...
               tabDoxyCoef(4, 1:28), ...
               tabDoxyCoef(5, 1:28), ...
               g_decArgo_doxy_202_205_302_a0, ...
               g_decArgo_doxy_202_205_302_a1, ...
               g_decArgo_doxy_202_205_302_a2, ...
               g_decArgo_doxy_202_205_302_a3, ...
               g_decArgo_doxy_202_205_302_a4, ...
               g_decArgo_doxy_202_205_302_a5, ...
               g_decArgo_doxy_202_205_302_d0, ...
               g_decArgo_doxy_202_205_302_d1, ...
               g_decArgo_doxy_202_205_302_d2 ...
               );
            o_preCalibComment = 'see TD269 Operating manual oxygen optode 4330, 4835, 4831; see Processing Argo OXYGEN data at the DAC level, Version 2.2 (DOI: http://dx.doi.org/10.13155/39795)';

      end

   case {208, 112, 123, 125}
      % CASE_202_205_303
      switch (a_paramName)

         case {'TEMP_DOXY'} % CASE_202_102_001
            % get calibration information
            if (isempty(g_decArgo_calibInfo) || ...
                  ~isfield(g_decArgo_calibInfo, 'OPTODE') || ...
                  ~isfield(g_decArgo_calibInfo.OPTODE, 'TabDoxyCoef'))
               fprintf('ERROR: Float #%d: inconsistent DOXY calibration information\n', ...
                  g_decArgo_floatNum);
               return
            end
            tabDoxyCoef = g_decArgo_calibInfo.OPTODE.TabDoxyCoef;
            % the size of the tabDoxyCoef should be: size(tabDoxyCoef) = 6 28 for the
            % Aanderaa standard calibration + an additional two-point adjustment
            if (~isempty(find((size(tabDoxyCoef) == [6 28]) ~= 1, 1)))
               fprintf('ERROR: Float #%d: DOXY calibration coefficients are inconsistent\n', ...
                  g_decArgo_floatNum);
               return
            end

            o_param = 'TEMP_DOXY';
            o_paramSensor = 'OPTODE_DOXY';
            o_paramUnits = 'degC';
            o_paramAccuracy = '0.03 degC';
            o_paramResolution = '0.01 degC';
            o_preCalibEq = 'TEMP_DOXY=T0+T1*TEMP_VOLTAGE_DOXY+T2*TEMP_VOLTAGE_DOXY^2+T3*TEMP_VOLTAGE_DOXY^3+T4*TEMP_VOLTAGE_DOXY^4+T5*TEMP_VOLTAGE_DOXY^5; with TEMP_VOLTAGE_DOXY=voltage from thermistor bridge (mV)';
            o_preCalibCoef = sprintf('T0=%e; T1=%e; T2=%e; T3=%e; T4=%e; T5=%e', ...
               tabDoxyCoef(2, 1:6));
            o_preCalibComment = 'optode temperature, see TD269 Operating manual oxygen optode 4330, 4835, 4831';

         case {'C1PHASE_DOXY'}
            o_param = 'C1PHASE_DOXY';
            o_paramSensor = 'OPTODE_DOXY';
            o_paramUnits = 'degree';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'none';
            o_preCalibCoef = 'none';
            o_preCalibComment = 'Phase measurement with blue excitation light; see TD269 Operating manual oxygen optode 4330, 4835, 4831';

         case {'C2PHASE_DOXY'}
            o_param = 'C2PHASE_DOXY';
            o_paramSensor = 'OPTODE_DOXY';
            o_paramUnits = 'degree';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'none';
            o_preCalibCoef = 'none';
            o_preCalibComment = 'Phase measurement with red excitation light; see TD269 Operating manual oxygen optode 4330, 4835, 4831';

         case {'DOXY'}
            % get calibration information
            if (isempty(g_decArgo_calibInfo) || ...
                  ~isfield(g_decArgo_calibInfo, 'OPTODE') || ...
                  ~isfield(g_decArgo_calibInfo.OPTODE, 'TabDoxyCoef'))
               fprintf('ERROR: Float #%d: inconsistent DOXY calibration information\n', ...
                  g_decArgo_floatNum);
               return
            end
            tabDoxyCoef = g_decArgo_calibInfo.OPTODE.TabDoxyCoef;
            % the size of the tabDoxyCoef should be: size(tabDoxyCoef) = 6 28 for the
            % Aanderaa standard calibration + an additional two-point adjustment
            if (~isempty(find((size(tabDoxyCoef) == [6 28]) ~= 1, 1)))
               fprintf('ERROR: Float #%d: DOXY calibration coefficients are inconsistent\n', ...
                  g_decArgo_floatNum);
               return
            end

            o_param = 'DOXY';
            o_paramSensor = 'OPTODE_DOXY';
            o_paramUnits = 'umol/kg';
            o_paramAccuracy = '8 umol/kg or 10%';
            o_paramResolution = '1 umol/kg';
            o_preCalibEq = 'TPHASE_DOXY=C1PHASE_DOXY-C2PHASE_DOXY; Phase_Pcorr=TPHASE_DOXY+Pcoef1*PRES/1000; CalPhase=PhaseCoef0+PhaseCoef1*Phase_Pcorr+PhaseCoef2*Phase_Pcorr^2+PhaseCoef3*Phase_Pcorr^3; deltaP=c0*TEMP^m0*CalPhase^n0+c1*TEMP^m1*CalPhase^n1+..+c27*TEMP^m27*CalPhase^n27; AirSat=deltaP*100/[(1013.25-exp[52.57-6690.9/(TEMP+273.15)-4.681*ln(TEMP+273.15)])*0.20946]; MOLAR_DOXY=Cstar*44.614*AirSat/100; ln(Cstar)=A0+A1*Ts+A2*Ts^2+A3*Ts^3+A4*Ts^4+A5*Ts^5; Ts=ln[(298.15-TEMP)/(273.15+TEMP)]; MOLAR_DOXY=ConcCoef0+ConcCoef1*MOLAR_DOXY; O2=MOLAR_DOXY*Scorr*Pcorr; Scorr=A*exp[PSAL*(B0+B1*Ts+B2*Ts^2+B3*Ts^3)+C0*PSAL^2]; A=[(1013.25-pH2O(TEMP,Spreset))/(1013.25-pH2O(TEMP,PSAL))]; pH2O(TEMP,S)=1013.25*exp[D0+D1*(100/(TEMP+273.15))+D2*ln((TEMP+273.15)/100)+D3*S]; Pcorr=1+((Pcoef2*TEMP+Pcoef3)*PRES)/1000; DOXY=O2/rho, where rho is the potential density [kg/L] calculated from CTD data';
            o_preCalibCoef = sprintf('Spreset=%e; Pcoef1=%e, Pcoef2=%e, Pcoef3=%e; B0=%e, B1=%e, B2=%e, B3=%e; C0=%e; PhaseCoef0=%e, PhaseCoef1=%e, PhaseCoef2=%e, PhaseCoef3=%e; c0=%e, c1=%e, c2=%e, c3=%e, c4=%e, c5=%e, c6=%e, c7=%e, c8=%e, c9=%e, c10=%e, c11=%e, c12=%e, c13=%e, c14=%e, c15=%e, c16=%e, c17=%e, c18=%e, c19=%e, c20=%e, c21=%e, c22=%e, c23=%e, c24=%e, c25=%e, c26=%e, c27=%e; m0=%e, m1=%e, m2=%e, m3=%e, m4=%e, m5=%e, m6=%e, m7=%e, m8=%e, m9=%e, m10=%e, m11=%e, m12=%e, m13=%e, m14=%e, m15=%e, m16=%e, m17=%e, m18=%e, m19=%e, m20=%e, m21=%e, m22=%e, m23=%e, m24=%e, m25=%e, m26=%e, m27=%e; n0=%e, n1=%e, n2=%e, n3=%e, n4=%e, n5=%e, n6=%e, n7=%e, n8=%e, n9=%e, n10=%e, n11=%e, n12=%e, n13=%e, n14=%e, n15=%e, n16=%e, n17=%e, n18=%e, n19=%e, n20=%e, n21=%e, n22=%e, n23=%e, n24=%e, n25=%e, n26=%e, n27=%e; ConcCoef0=%e, ConcCoef1=%e; A0=%e, A1=%e, A2=%e, A3=%e, A4=%e, A5=%e; D0=%e, D1=%e, D2=%e, D3=%e', ...
               g_decArgo_doxy_202_205_303_sPreset, ...
               g_decArgo_doxy_202_205_303_pCoef1, ...
               g_decArgo_doxy_202_205_303_pCoef2, ...
               g_decArgo_doxy_202_205_303_pCoef3, ...
               g_decArgo_doxy_202_205_303_b0, ...
               g_decArgo_doxy_202_205_303_b1, ...
               g_decArgo_doxy_202_205_303_b2, ...
               g_decArgo_doxy_202_205_303_b3, ...
               g_decArgo_doxy_202_205_303_c0, ...
               tabDoxyCoef(1, 1:4), ...
               tabDoxyCoef(3, 1:28), ...
               tabDoxyCoef(4, 1:28), ...
               tabDoxyCoef(5, 1:28), ...
               tabDoxyCoef(6, 1:2), ...
               g_decArgo_doxy_202_205_303_a0, ...
               g_decArgo_doxy_202_205_303_a1, ...
               g_decArgo_doxy_202_205_303_a2, ...
               g_decArgo_doxy_202_205_303_a3, ...
               g_decArgo_doxy_202_205_303_a4, ...
               g_decArgo_doxy_202_205_303_a5, ...
               g_decArgo_doxy_202_205_303_d0, ...
               g_decArgo_doxy_202_205_303_d1, ...
               g_decArgo_doxy_202_205_303_d2, ...
               g_decArgo_doxy_202_205_303_d3 ...
               );
            o_preCalibComment = 'see TD269 Operating manual oxygen optode 4330, 4835, 4831; see Processing Argo OXYGEN data at the DAC level, Version 2.2 (DOI: http://dx.doi.org/10.13155/39795)';

         case {'PPOX_DOXY'}
            % get calibration information
            if (isempty(g_decArgo_calibInfo) || ...
                  ~isfield(g_decArgo_calibInfo, 'OPTODE') || ...
                  ~isfield(g_decArgo_calibInfo.OPTODE, 'TabDoxyCoef'))
               fprintf('ERROR: Float #%d: inconsistent DOXY calibration information\n', ...
                  g_decArgo_floatNum);
               return
            end
            tabDoxyCoef = g_decArgo_calibInfo.OPTODE.TabDoxyCoef;
            % the size of the tabDoxyCoef should be: size(tabDoxyCoef) = 6 28 for the
            % Aanderaa standard calibration + an additional two-point adjustment
            if (~isempty(find((size(tabDoxyCoef) == [6 28]) ~= 1, 1)))
               fprintf('ERROR: Float #%d: DOXY calibration coefficients are inconsistent\n', ...
                  g_decArgo_floatNum);
               return
            end

            o_param = 'PPOX_DOXY';
            o_paramSensor = 'OPTODE_DOXY';
            o_paramUnits = 'mbar';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'TPHASE_DOXY=C1PHASE_DOXY-C2PHASE_DOXY; Phase_Pcorr=TPHASE_DOXY+Pcoef1*PRES/1000; CalPhase=PhaseCoef0+PhaseCoef1*Phase_Pcorr+PhaseCoef2*Phase_Pcorr^2+PhaseCoef3*Phase_Pcorr^3; deltaP=c0*TEMP^m0*CalPhase^n0+c1*TEMP^m1*CalPhase^n1+..+c27*TEMP^m27*CalPhase^n27; AirSat=deltaP*100/[(1013.25-exp[52.57-6690.9/(TEMP+273.15)-4.681*ln(TEMP+273.15)])*0.20946]; MOLAR_DOXY=Cstar*44.614*AirSat/100; ln(Cstar)=A0+A1*Ts+A2*Ts^2+A3*Ts^3+A4*Ts^4+A5*Ts^5; MOLAR_DOXY=ConcCoef0+ConcCoef1*MOLAR_DOXY; Pcorr=1+((Pcoef2*TEMP+Pcoef3)*PRES)/1000; MOLAR_DOXY=MOLAR_DOXY*Pcorr; pH2Osat=1013.25*exp[D0+D1*(100/(TEMP+273.15))+D2*ln((TEMP+273.15)/100)]; Tcorr=44.6596*exp[2.00907+3.22014*Ts+4.05010*Ts^2+4.94457*Ts^3-2.56847e-1*Ts^4+3.88767*Ts^5]; Ts=ln[(298.15-TEMP)/(273.15+TEMP)]; PPOX_DOXY=MOLAR_DOXY*(0.20946*(1013.25-pH2Osat))/Tcorr*exp[0.317*PRES/(8.314*(TEMP+273.15))]';
            o_preCalibCoef = sprintf('Spreset=%e; Pcoef1=%e, Pcoef2=%e, Pcoef3=%e; PhaseCoef0=%e, PhaseCoef1=%e, PhaseCoef2=%e, PhaseCoef3=%e; c0=%e, c1=%e, c2=%e, c3=%e, c4=%e, c5=%e, c6=%e, c7=%e, c8=%e, c9=%e, c10=%e, c11=%e, c12=%e, c13=%e, c14=%e, c15=%e, c16=%e, c17=%e, c18=%e, c19=%e, c20=%e, c21=%e, c22=%e, c23=%e, c24=%e, c25=%e, c26=%e, c27=%e; m0=%e, m1=%e, m2=%e, m3=%e, m4=%e, m5=%e, m6=%e, m7=%e, m8=%e, m9=%e, m10=%e, m11=%e, m12=%e, m13=%e, m14=%e, m15=%e, m16=%e, m17=%e, m18=%e, m19=%e, m20=%e, m21=%e, m22=%e, m23=%e, m24=%e, m25=%e, m26=%e, m27=%e; n0=%e, n1=%e, n2=%e, n3=%e, n4=%e, n5=%e, n6=%e, n7=%e, n8=%e, n9=%e, n10=%e, n11=%e, n12=%e, n13=%e, n14=%e, n15=%e, n16=%e, n17=%e, n18=%e, n19=%e, n20=%e, n21=%e, n22=%e, n23=%e, n24=%e, n25=%e, n26=%e, n27=%e; ConcCoef0=%e, ConcCoef1=%e; A0=%e, A1=%e, A2=%e, A3=%e, A4=%e, A5=%e; D0=%e, D1=%e, D2=%e', ...
               g_decArgo_doxy_202_205_303_sPreset, ...
               g_decArgo_doxy_202_205_303_pCoef1, ...
               g_decArgo_doxy_202_205_303_pCoef2, ...
               g_decArgo_doxy_202_205_303_pCoef3, ...
               tabDoxyCoef(1, 1:4), ...
               tabDoxyCoef(3, 1:28), ...
               tabDoxyCoef(4, 1:28), ...
               tabDoxyCoef(5, 1:28), ...
               tabDoxyCoef(6, 1:2), ...
               g_decArgo_doxy_202_205_303_a0, ...
               g_decArgo_doxy_202_205_303_a1, ...
               g_decArgo_doxy_202_205_303_a2, ...
               g_decArgo_doxy_202_205_303_a3, ...
               g_decArgo_doxy_202_205_303_a4, ...
               g_decArgo_doxy_202_205_303_a5, ...
               g_decArgo_doxy_202_205_303_d0, ...
               g_decArgo_doxy_202_205_303_d1, ...
               g_decArgo_doxy_202_205_303_d2 ...
               );
            o_preCalibComment = 'see TD269 Operating manual oxygen optode 4330, 4835, 4831; see Processing Argo OXYGEN data at the DAC level, Version 2.2 (DOI: http://dx.doi.org/10.13155/39795)';
      end

   case {107, 109, 110, 111, 113, 114, 115, 116, ...
         121, 122, 124, 126, 127, 128, 129, 130, 131, 132, 133, 134, 135, 136, 137, 138, 139, 140, 141, 142, 143, 144, ...
         201, 203, 206, 213, 214, 215, 216, 217, 218, 221, 223, 225, ...
         401, 402, 403, 404, ...
         1121, 1122, 1123, 1124, 1125, 1126, 1127, 1128, 1129, 1130, 1131, 1132, 1322, 1323}

      if (~ismember(a_decoderId, [401, 402, 403, 404]) || ...
            (ismember(a_decoderId, [401, 402, 403, 404]) && ...
            ~isempty(g_decArgo_sensorMountedOnFloat) && ismember('OPTODE', g_decArgo_sensorMountedOnFloat)))

         % CASE_202_205_304
         switch (a_paramName)

            case {'TEMP_DOXY'} % CASE_202_102_001
               o_param = 'TEMP_DOXY';
               o_paramSensor = 'OPTODE_DOXY';
               o_paramUnits = 'degC';
               o_paramAccuracy = '0.03 degC';
               o_paramResolution = '0.01 degC';
               o_preCalibEq = 'TEMP_DOXY=T0+T1*TEMP_VOLTAGE_DOXY+T2*TEMP_VOLTAGE_DOXY^2+T3*TEMP_VOLTAGE_DOXY^3+T4*TEMP_VOLTAGE_DOXY^4+T5*TEMP_VOLTAGE_DOXY^5; with TEMP_VOLTAGE_DOXY=voltage from thermistor bridge (mV)';
               o_preCalibCoef = 'T0=not available; T1=not available; T2=not available; T3=not available; T4=not available; T5=not available';
               o_preCalibComment = 'optode temperature, see TD269 Operating manual oxygen optode 4330, 4835, 4831';

            case {'C1PHASE_DOXY'}
               o_param = 'C1PHASE_DOXY';
               o_paramSensor = 'OPTODE_DOXY';
               o_paramUnits = 'degree';
               o_paramAccuracy = '';
               o_paramResolution = '';
               o_preCalibEq = 'none';
               o_preCalibCoef = 'none';
               o_preCalibComment = 'Phase measurement with blue excitation light; see TD269 Operating manual oxygen optode 4330, 4835, 4831';

            case {'C2PHASE_DOXY'}
               o_param = 'C2PHASE_DOXY';
               o_paramSensor = 'OPTODE_DOXY';
               o_paramUnits = 'degree';
               o_paramAccuracy = '';
               o_paramResolution = '';
               o_preCalibEq = 'none';
               o_preCalibCoef = 'none';
               o_preCalibComment = 'Phase measurement with red excitation light; see TD269 Operating manual oxygen optode 4330, 4835, 4831';

            case {'DOXY'}
               % get calibration information
               if (isempty(g_decArgo_calibInfo) || ...
                     ~isfield(g_decArgo_calibInfo, 'OPTODE') || ...
                     ~isfield(g_decArgo_calibInfo.OPTODE, 'TabDoxyCoef'))
                  fprintf('ERROR: Float #%d: inconsistent DOXY calibration information\n', ...
                     g_decArgo_floatNum);
                  return
               end
               tabDoxyCoef = g_decArgo_calibInfo.OPTODE.TabDoxyCoef;
               % the size of the tabDoxyCoef should be: size(tabDoxyCoef) = 2 7
               if (~isempty(find((size(tabDoxyCoef) == [2 7]) ~= 1, 1)))
                  fprintf('ERROR: Float #%d: DOXY calibration coefficients are inconsistent\n', ...
                     g_decArgo_floatNum);
                  return
               end

               o_param = 'DOXY';
               o_paramSensor = 'OPTODE_DOXY';
               o_paramUnits = 'umol/kg';
               o_paramAccuracy = '8 umol/kg or 10%';
               o_paramResolution = '1 umol/kg';
               o_preCalibEq = 'TPHASE_DOXY=C1PHASE_DOXY-C2PHASE_DOXY; Phase_Pcorr=TPHASE_DOXY+Pcoef1*PRES/1000; CalPhase=PhaseCoef0+PhaseCoef1*Phase_Pcorr+PhaseCoef2*Phase_Pcorr^2+PhaseCoef3*Phase_Pcorr^3; MOLAR_DOXY=[((c3+c4*TEMP_DOXY)/(c5+c6*CalPhase))-1]/Ksv; Ksv=c0+c1*TEMP_DOXY+c2*TEMP_DOXY^2; O2=MOLAR_DOXY*Scorr*Pcorr; Scorr=A*exp[PSAL*(B0+B1*Ts+B2*Ts^2+B3*Ts^3)+C0*PSAL^2]; A=[(1013.25-pH2O(TEMP,Spreset))/(1013.25-pH2O(TEMP,PSAL))]; pH2O(TEMP,S)=1013.25*exp[D0+D1*(100/(TEMP+273.15))+D2*ln((TEMP+273.15)/100)+D3*S]; Pcorr=1+((Pcoef2*TEMP+Pcoef3)*PRES)/1000; Ts=ln[(298.15-TEMP)/(273.15+TEMP)]; DOXY=O2/rho, where rho is the potential density [kg/L] calculated from CTD data';
               o_preCalibCoef = sprintf('Spreset=%e; Pcoef1=%e, Pcoef2=%e, Pcoef3=%e; B0=%e, B1=%e, B2=%e, B3=%e; C0=%e; PhaseCoef0=%e, PhaseCoef1=%e, PhaseCoef2=%e, PhaseCoef3=%e; c0=%e, c1=%e, c2=%e, c3=%e, c4=%e, c5=%e, c6=%e; D0=%e, D1=%e, D2=%e, D3=%e', ...
                  g_decArgo_doxy_202_205_304_sPreset, ...
                  g_decArgo_doxy_202_205_304_pCoef1, ...
                  g_decArgo_doxy_202_205_304_pCoef2, ...
                  g_decArgo_doxy_202_205_304_pCoef3, ...
                  g_decArgo_doxy_202_205_304_b0, ...
                  g_decArgo_doxy_202_205_304_b1, ...
                  g_decArgo_doxy_202_205_304_b2, ...
                  g_decArgo_doxy_202_205_304_b3, ...
                  g_decArgo_doxy_202_205_304_c0, ...
                  tabDoxyCoef(1, 1:4), ...
                  tabDoxyCoef(2, 1:7), ...
                  g_decArgo_doxy_202_205_304_d0, ...
                  g_decArgo_doxy_202_205_304_d1, ...
                  g_decArgo_doxy_202_205_304_d2, ...
                  g_decArgo_doxy_202_205_304_d3 ...
                  );
               o_preCalibComment = 'see TD269 Operating manual oxygen optode 4330, 4835, 4831; see Processing Argo OXYGEN data at the DAC level, Version 2.2 (DOI: http://dx.doi.org/10.13155/39795)';

            case {'PPOX_DOXY'}
               % get calibration information
               if (isempty(g_decArgo_calibInfo) || ...
                     ~isfield(g_decArgo_calibInfo, 'OPTODE') || ...
                     ~isfield(g_decArgo_calibInfo.OPTODE, 'TabDoxyCoef'))
                  fprintf('ERROR: Float #%d: inconsistent DOXY calibration information\n', ...
                     g_decArgo_floatNum);
                  return
               end
               tabDoxyCoef = g_decArgo_calibInfo.OPTODE.TabDoxyCoef;
               % the size of the tabDoxyCoef should be: size(tabDoxyCoef) = 2 7
               if (~isempty(find((size(tabDoxyCoef) == [2 7]) ~= 1, 1)))
                  fprintf('ERROR: Float #%d: DOXY calibration coefficients are inconsistent\n', ...
                     g_decArgo_floatNum);
                  return
               end

               o_param = 'PPOX_DOXY';
               o_paramSensor = 'OPTODE_DOXY';
               o_paramUnits = 'mbar';
               o_paramAccuracy = '';
               o_paramResolution = '';
               o_preCalibEq = 'TPHASE_DOXY=C1PHASE_DOXY-C2PHASE_DOXY; Phase_Pcorr=TPHASE_DOXY+Pcoef1*PRES/1000; CalPhase=PhaseCoef0+PhaseCoef1*Phase_Pcorr+PhaseCoef2*Phase_Pcorr^2+PhaseCoef3*Phase_Pcorr^3; Ksv=c0+c1*TEMP_DOXY+c2*TEMP_DOXY^2; MOLAR_DOXY=[((c3+c4*TEMP_DOXY)/(c5+c6*CalPhase))-1]/Ksv; Pcorr=1+((Pcoef2*TEMP+Pcoef3)*PRES)/1000; MOLAR_DOXY=MOLAR_DOXY*Pcorr; pH2Osat=1013.25*exp[D0+D1*(100/(TEMP+273.15))+D2*ln((TEMP+273.15)/100)]; Tcorr=44.6596*exp[2.00907+3.22014*Ts+4.05010*Ts^2+4.94457*Ts^3-2.56847e-1*Ts^4+3.88767*Ts^5]; Ts=ln[(298.15-TEMP)/(273.15+TEMP)]; PPOX_DOXY=MOLAR_DOXY*(0.20946*(1013.25-pH2Osat))/Tcorr*exp[0.317*PRES/(8.314*(TEMP+273.15))]';
               o_preCalibCoef = sprintf('Pcoef1=%e, Pcoef2=%e, Pcoef3=%e; PhaseCoef0=%e, PhaseCoef1=%e, PhaseCoef2=%e, PhaseCoef3=%e; c0=%e, c1=%e, c2=%e, c3=%e, c4=%e, c5=%e, c6=%e; D0=%e, D1=%e, D2=%e', ...
                  g_decArgo_doxy_202_205_304_pCoef1, ...
                  g_decArgo_doxy_202_205_304_pCoef2, ...
                  g_decArgo_doxy_202_205_304_pCoef3, ...
                  tabDoxyCoef(1, 1:4), ...
                  tabDoxyCoef(2, 1:7), ...
                  g_decArgo_doxy_202_205_304_d0, ...
                  g_decArgo_doxy_202_205_304_d1, ...
                  g_decArgo_doxy_202_205_304_d2 ...
                  );
               o_preCalibComment = 'see TD269 Operating manual oxygen optode 4330, 4835, 4831; see Processing Argo OXYGEN data at the DAC level, Version 2.2 (DOI: http://dx.doi.org/10.13155/39795)';
         end
      end

   case {209}
      % CASE_202_205_304 for AANDERAA
      % CASE_103_208_307 for SBE
      switch (a_paramName)

         case {'TEMP_DOXY'} % CASE_202_102_001
            o_param = 'TEMP_DOXY';
            o_paramSensor = 'OPTODE_DOXY';
            o_paramUnits = 'degC';
            o_paramAccuracy = '0.03 degC';
            o_paramResolution = '0.01 degC';
            o_preCalibEq = 'TEMP_DOXY=T0+T1*TEMP_VOLTAGE_DOXY+T2*TEMP_VOLTAGE_DOXY^2+T3*TEMP_VOLTAGE_DOXY^3+T4*TEMP_VOLTAGE_DOXY^4+T5*TEMP_VOLTAGE_DOXY^5; with TEMP_VOLTAGE_DOXY=voltage from thermistor bridge (mV)';
            o_preCalibCoef = 'T0=not available; T1=not available; T2=not available; T3=not available; T4=not available; T5=not available';
            o_preCalibComment = 'optode temperature, see TD269 Operating manual oxygen optode 4330, 4835, 4831';

            % CASE_202_205_304 for AANDERAA

         case {'C1PHASE_DOXY'}
            o_param = 'C1PHASE_DOXY';
            o_paramSensor = 'OPTODE_DOXY';
            o_paramUnits = 'degree';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'none';
            o_preCalibCoef = 'none';
            o_preCalibComment = 'Phase measurement with blue excitation light; see TD269 Operating manual oxygen optode 4330, 4835, 4831';

         case {'C2PHASE_DOXY'}
            o_param = 'C2PHASE_DOXY';
            o_paramSensor = 'OPTODE_DOXY';
            o_paramUnits = 'degree';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'none';
            o_preCalibCoef = 'none';
            o_preCalibComment = 'Phase measurement with red excitation light; see TD269 Operating manual oxygen optode 4330, 4835, 4831';

         case {'DOXY'}
            % get calibration information
            if (isempty(g_decArgo_calibInfo) || ...
                  ~isfield(g_decArgo_calibInfo, 'OPTODE') || ...
                  ~isfield(g_decArgo_calibInfo.OPTODE, 'TabDoxyCoef'))
               fprintf('ERROR: Float #%d: inconsistent DOXY calibration information\n', ...
                  g_decArgo_floatNum);
               return
            end
            tabDoxyCoef = g_decArgo_calibInfo.OPTODE.TabDoxyCoef;
            % the size of the tabDoxyCoef should be: size(tabDoxyCoef) = 2 7
            if (~isempty(find((size(tabDoxyCoef) == [2 7]) ~= 1, 1)))
               fprintf('ERROR: Float #%d: DOXY calibration coefficients are inconsistent\n', ...
                  g_decArgo_floatNum);
               return
            end

            o_param = 'DOXY';
            o_paramSensor = 'OPTODE_DOXY';
            o_paramUnits = 'umol/kg';
            o_paramAccuracy = '8 umol/kg or 10%';
            o_paramResolution = '1 umol/kg';
            o_preCalibEq = 'TPHASE_DOXY=C1PHASE_DOXY-C2PHASE_DOXY; Phase_Pcorr=TPHASE_DOXY+Pcoef1*PRES/1000; CalPhase=PhaseCoef0+PhaseCoef1*Phase_Pcorr+PhaseCoef2*Phase_Pcorr^2+PhaseCoef3*Phase_Pcorr^3; MOLAR_DOXY=[((c3+c4*TEMP_DOXY)/(c5+c6*CalPhase))-1]/Ksv; Ksv=c0+c1*TEMP_DOXY+c2*TEMP_DOXY^2; O2=MOLAR_DOXY*Scorr*Pcorr; Scorr=A*exp[PSAL*(B0+B1*Ts+B2*Ts^2+B3*Ts^3)+C0*PSAL^2]; A=[(1013.25-pH2O(TEMP,Spreset))/(1013.25-pH2O(TEMP,PSAL))]; pH2O(TEMP,S)=1013.25*exp[D0+D1*(100/(TEMP+273.15))+D2*ln((TEMP+273.15)/100)+D3*S]; Pcorr=1+((Pcoef2*TEMP+Pcoef3)*PRES)/1000; Ts=ln[(298.15-TEMP)/(273.15+TEMP)]; DOXY=O2/rho, where rho is the potential density [kg/L] calculated from CTD data';
            o_preCalibCoef = sprintf('Spreset=%e; Pcoef1=%e, Pcoef2=%e, Pcoef3=%e; B0=%e, B1=%e, B2=%e, B3=%e; C0=%e; PhaseCoef0=%e, PhaseCoef1=%e, PhaseCoef2=%e, PhaseCoef3=%e; c0=%e, c1=%e, c2=%e, c3=%e, c4=%e, c5=%e, c6=%e; D0=%e, D1=%e, D2=%e, D3=%e', ...
               g_decArgo_doxy_202_205_304_sPreset, ...
               g_decArgo_doxy_202_205_304_pCoef1, ...
               g_decArgo_doxy_202_205_304_pCoef2, ...
               g_decArgo_doxy_202_205_304_pCoef3, ...
               g_decArgo_doxy_202_205_304_b0, ...
               g_decArgo_doxy_202_205_304_b1, ...
               g_decArgo_doxy_202_205_304_b2, ...
               g_decArgo_doxy_202_205_304_b3, ...
               g_decArgo_doxy_202_205_304_c0, ...
               tabDoxyCoef(1, 1:4), ...
               tabDoxyCoef(2, 1:7), ...
               g_decArgo_doxy_202_205_304_d0, ...
               g_decArgo_doxy_202_205_304_d1, ...
               g_decArgo_doxy_202_205_304_d2, ...
               g_decArgo_doxy_202_205_304_d3 ...
               );
            o_preCalibComment = 'see TD269 Operating manual oxygen optode 4330, 4835, 4831; see Processing Argo OXYGEN data at the DAC level, Version 2.2 (DOI: http://dx.doi.org/10.13155/39795)';

         case {'TEMP_DOXY_2'} % CASE_103_102_001
            o_param = 'TEMP_DOXY_2';
            o_paramSensor = 'OPTODE_DOXY';
            o_paramUnits = 'degC';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'TEMP_DOXY_2=1/(TA0+TA1*L+TA2*L^2+TA3*L^3)-273.15; L=ln(100000*TEMP_VOLTAGE_DOXY/(3.3-TEMP_VOLTAGE_DOXY)); TEMP_VOLTAGE_DOXY is the thermistor voltage in volts';
            o_preCalibCoef = 'TA0=not available; TA1=not available; TA2=not available; TA3=not available';
            o_preCalibComment = 'optode temperature, see SBE63 User’s Manual (manual version #007, 10/28/13)';

            % CASE_103_208_307 for SBE

         case {'PHASE_DELAY_DOXY'}
            o_param = 'PHASE_DELAY_DOXY';
            o_paramSensor = 'OPTODE_DOXY';
            o_paramUnits = 'usec';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'none';
            o_preCalibCoef = 'none';
            o_preCalibComment = 'output phase delay';

         case {'DOXY_2'}
            % get calibration information
            if (isempty(g_decArgo_calibInfo) || ...
                  ~isfield(g_decArgo_calibInfo, 'OPTODE') || ...
                  ~isfield(g_decArgo_calibInfo.OPTODE, 'SbeTabDoxyCoef'))
               fprintf('ERROR: Float #%d: inconsistent DOXY calibration information\n', ...
                  g_decArgo_floatNum);
               return
            end
            tabDoxyCoef = g_decArgo_calibInfo.OPTODE.SbeTabDoxyCoef;
            % the size of the tabDoxyCoef should be: size(tabDoxyCoef) = 1 9
            if (~isempty(find((size(tabDoxyCoef) == [1 9]) ~= 1, 1)))
               fprintf('ERROR: Float #%d: DOXY calibration coefficients are inconsistent\n', ...
                  g_decArgo_floatNum);
               return
            end

            o_param = 'DOXY_2';
            o_paramSensor = 'OPTODE_DOXY';
            o_paramUnits = 'umol/kg';
            o_paramAccuracy = '3 umol/kg or 2%';
            o_paramResolution = '0.2 umol/kg';
            o_preCalibEq = 'V=(PHASE_DELAY_DOXY+Pcoef1*PRES/1000)/39.457071; Ksv=C0+C1*TEMP_DOXY_2+C2*TEMP_DOXY_2^2; MLPL_DOXY=[(A0+A1*TEMP_DOXY_2+A2*V^2)/(B0+B1*V)-1]/Ksv; O2=MLPL_DOXY*Scorr*Pcorr; Scorr=A*exp[PSAL*(SolB0+SolB1*TS+SolB2*TS^2+SolB3*TS^3)+SolC0*PSAL^2]; A=[(1013.25-pH2O(TEMP,Spreset))/(1013.25-pH2O(TEMP,PSAL))]; pH2O(TEMP,S)=1013.25*exp[D0+D1*(100/(TEMP+273.15))+D2*ln((TEMP+273.15)/100)+D3*S]; Pcorr=1+((Pcoef2*TEMP+Pcoef3)*PRES)/1000; TS=ln[(298.15–TEMP)/(273.15+TEMP)]; DOXY_2[umol/kg]=44.6596*O2/rho, where rho is the potential density [kg/L] calculated from CTD data';
            o_preCalibCoef = sprintf('Pcoef1=%e, Pcoef2=%e, Pcoef3=%e; A0=%e, A1=%e, A2=%e; B0=%e, B1=%e; C0=%e, C1=%e, C2=%e; Spreset=%e; D0=%e, D1=%e, D2=%e, D3=%e; SolB0=%e, SolB1=%e, SolB2=%e, SolB3=%e; SolC0=%e', ...
               g_decArgo_doxy_103_208_307_pCoef1, ...
               g_decArgo_doxy_103_208_307_pCoef2, ...
               g_decArgo_doxy_103_208_307_pCoef3, ...
               tabDoxyCoef(1, 1:8), ...
               g_decArgo_doxy_103_208_307_sPreset, ...
               g_decArgo_doxy_103_208_307_d0, ...
               g_decArgo_doxy_103_208_307_d1, ...
               g_decArgo_doxy_103_208_307_d2, ...
               g_decArgo_doxy_103_208_307_d3, ...
               g_decArgo_doxy_103_208_307_solB0, ...
               g_decArgo_doxy_103_208_307_solB1, ...
               g_decArgo_doxy_103_208_307_solB2, ...
               g_decArgo_doxy_103_208_307_solB3, ...
               g_decArgo_doxy_103_208_307_solC0 ...
               );
            o_preCalibComment = 'see SBE63 User’s Manual (manual version #007, 10/28/13); see Processing Argo OXYGEN data at the DAC level, Version 2.2 (DOI: http://dx.doi.org/10.13155/39795)';
      end

   case {230}
      % CASE_202_205_304 for AANDERAA
      % CASE_301_210_401 for AROD_FT
      switch (a_paramName)

         case {'TEMP_DOXY'} % CASE_202_102_001
            o_param = 'TEMP_DOXY';
            o_paramSensor = 'OPTODE_DOXY';
            o_paramUnits = 'degC';
            o_paramAccuracy = '0.03 degC';
            o_paramResolution = '0.01 degC';
            o_preCalibEq = 'TEMP_DOXY=T0+T1*TEMP_VOLTAGE_DOXY+T2*TEMP_VOLTAGE_DOXY^2+T3*TEMP_VOLTAGE_DOXY^3+T4*TEMP_VOLTAGE_DOXY^4+T5*TEMP_VOLTAGE_DOXY^5; with TEMP_VOLTAGE_DOXY=voltage from thermistor bridge (mV)';
            o_preCalibCoef = 'T0=not available; T1=not available; T2=not available; T3=not available; T4=not available; T5=not available';
            o_preCalibComment = 'optode temperature, see TD269 Operating manual oxygen optode 4330, 4835, 4831';

            %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
            % CASE_202_205_304 for AANDERAA

         case {'C1PHASE_DOXY'}
            o_param = 'C1PHASE_DOXY';
            o_paramSensor = 'OPTODE_DOXY';
            o_paramUnits = 'degree';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'none';
            o_preCalibCoef = 'none';
            o_preCalibComment = 'Phase measurement with blue excitation light; see TD269 Operating manual oxygen optode 4330, 4835, 4831';

         case {'C2PHASE_DOXY'}
            o_param = 'C2PHASE_DOXY';
            o_paramSensor = 'OPTODE_DOXY';
            o_paramUnits = 'degree';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'none';
            o_preCalibCoef = 'none';
            o_preCalibComment = 'Phase measurement with red excitation light; see TD269 Operating manual oxygen optode 4330, 4835, 4831';

         case {'DOXY'}
            % get calibration information
            if (isempty(g_decArgo_calibInfo) || ...
                  ~isfield(g_decArgo_calibInfo, 'OPTODE') || ...
                  ~isfield(g_decArgo_calibInfo.OPTODE, 'TabDoxyCoef'))
               fprintf('ERROR: Float #%d: inconsistent DOXY calibration information\n', ...
                  g_decArgo_floatNum);
               return
            end
            tabDoxyCoef = g_decArgo_calibInfo.OPTODE.TabDoxyCoef;
            % the size of the tabDoxyCoef should be: size(tabDoxyCoef) = 7 7
            if (~isempty(find((size(tabDoxyCoef) == [7 7]) ~= 1, 1)))
               fprintf('ERROR: Float #%d: DOXY calibration coefficients are inconsistent\n', ...
                  g_decArgo_floatNum);
               return
            end

            o_param = 'DOXY';
            o_paramSensor = 'OPTODE_DOXY';
            o_paramUnits = 'umol/kg';
            o_paramAccuracy = '8 umol/kg or 10%';
            o_paramResolution = '1 umol/kg';
            o_preCalibEq = 'TPHASE_DOXY=C1PHASE_DOXY-C2PHASE_DOXY; Phase_Pcorr=TPHASE_DOXY+Pcoef1*PRES/1000; CalPhase=PhaseCoef0+PhaseCoef1*Phase_Pcorr+PhaseCoef2*Phase_Pcorr^2+PhaseCoef3*Phase_Pcorr^3; MOLAR_DOXY=[((c3+c4*TEMP_DOXY)/(c5+c6*CalPhase))-1]/Ksv; Ksv=c0+c1*TEMP_DOXY+c2*TEMP_DOXY^2; O2=MOLAR_DOXY*Scorr*Pcorr; Scorr=A*exp[PSAL*(B0+B1*Ts+B2*Ts^2+B3*Ts^3)+C0*PSAL^2]; A=[(1013.25-pH2O(TEMP,Spreset))/(1013.25-pH2O(TEMP,PSAL))]; pH2O(TEMP,S)=1013.25*exp[D0+D1*(100/(TEMP+273.15))+D2*ln((TEMP+273.15)/100)+D3*S]; Pcorr=1+((Pcoef2*TEMP+Pcoef3)*PRES)/1000; Ts=ln[(298.15-TEMP)/(273.15+TEMP)]; DOXY=O2/rho, where rho is the potential density [kg/L] calculated from CTD data';
            o_preCalibCoef = sprintf('Spreset=%e; Pcoef1=%e, Pcoef2=%e, Pcoef3=%e; B0=%e, B1=%e, B2=%e, B3=%e; C0=%e; PhaseCoef0=%e, PhaseCoef1=%e, PhaseCoef2=%e, PhaseCoef3=%e; c0=%e, c1=%e, c2=%e, c3=%e, c4=%e, c5=%e, c6=%e; D0=%e, D1=%e, D2=%e, D3=%e', ...
               g_decArgo_doxy_202_205_304_sPreset, ...
               g_decArgo_doxy_202_205_304_pCoef1, ...
               g_decArgo_doxy_202_205_304_pCoef2, ...
               g_decArgo_doxy_202_205_304_pCoef3, ...
               g_decArgo_doxy_202_205_304_b0, ...
               g_decArgo_doxy_202_205_304_b1, ...
               g_decArgo_doxy_202_205_304_b2, ...
               g_decArgo_doxy_202_205_304_b3, ...
               g_decArgo_doxy_202_205_304_c0, ...
               tabDoxyCoef(1, 1:4), ...
               tabDoxyCoef(2, 1:7), ...
               g_decArgo_doxy_202_205_304_d0, ...
               g_decArgo_doxy_202_205_304_d1, ...
               g_decArgo_doxy_202_205_304_d2, ...
               g_decArgo_doxy_202_205_304_d3 ...
               );
            o_preCalibComment = 'see TD269 Operating manual oxygen optode 4330, 4835, 4831; see Processing Argo OXYGEN data at the DAC level, Version 2.2 (DOI: http://dx.doi.org/10.13155/39795)';

         case {'PPOX_DOXY'}
            % get calibration information
            if (isempty(g_decArgo_calibInfo) || ...
                  ~isfield(g_decArgo_calibInfo, 'OPTODE') || ...
                  ~isfield(g_decArgo_calibInfo.OPTODE, 'TabDoxyCoef'))
               fprintf('ERROR: Float #%d: inconsistent DOXY calibration information\n', ...
                  g_decArgo_floatNum);
               return
            end
            tabDoxyCoef = g_decArgo_calibInfo.OPTODE.TabDoxyCoef;
            % the size of the tabDoxyCoef should be: size(tabDoxyCoef) = 7 7
            if (~isempty(find((size(tabDoxyCoef) == [7 7]) ~= 1, 1)))
               fprintf('ERROR: Float #%d: DOXY calibration coefficients are inconsistent\n', ...
                  g_decArgo_floatNum);
               return
            end

            o_param = 'PPOX_DOXY';
            o_paramSensor = 'OPTODE_DOXY';
            o_paramUnits = 'mbar';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'TPHASE_DOXY=C1PHASE_DOXY-C2PHASE_DOXY; Phase_Pcorr=TPHASE_DOXY+Pcoef1*PRES/1000; CalPhase=PhaseCoef0+PhaseCoef1*Phase_Pcorr+PhaseCoef2*Phase_Pcorr^2+PhaseCoef3*Phase_Pcorr^3; Ksv=c0+c1*TEMP_DOXY+c2*TEMP_DOXY^2; MOLAR_DOXY=[((c3+c4*TEMP_DOXY)/(c5+c6*CalPhase))-1]/Ksv; Pcorr=1+((Pcoef2*TEMP+Pcoef3)*PRES)/1000; MOLAR_DOXY=MOLAR_DOXY*Pcorr; pH2Osat=1013.25*exp[D0+D1*(100/(TEMP+273.15))+D2*ln((TEMP+273.15)/100)]; Tcorr=44.6596*exp[2.00907+3.22014*Ts+4.05010*Ts^2+4.94457*Ts^3-2.56847e-1*Ts^4+3.88767*Ts^5]; Ts=ln[(298.15-TEMP)/(273.15+TEMP)]; PPOX_DOXY=MOLAR_DOXY*(0.20946*(1013.25-pH2Osat))/Tcorr*exp[0.317*PRES/(8.314*(TEMP+273.15))]';
            o_preCalibCoef = sprintf('Pcoef1=%e, Pcoef2=%e, Pcoef3=%e; PhaseCoef0=%e, PhaseCoef1=%e, PhaseCoef2=%e, PhaseCoef3=%e; c0=%e, c1=%e, c2=%e, c3=%e, c4=%e, c5=%e, c6=%e; D0=%e, D1=%e, D2=%e', ...
               g_decArgo_doxy_202_205_304_pCoef1, ...
               g_decArgo_doxy_202_205_304_pCoef2, ...
               g_decArgo_doxy_202_205_304_pCoef3, ...
               tabDoxyCoef(1, 1:4), ...
               tabDoxyCoef(2, 1:7), ...
               g_decArgo_doxy_202_205_304_d0, ...
               g_decArgo_doxy_202_205_304_d1, ...
               g_decArgo_doxy_202_205_304_d2 ...
               );
            o_preCalibComment = 'see TD269 Operating manual oxygen optode 4330, 4835, 4831; see Processing Argo OXYGEN data at the DAC level, Version 2.2 (DOI: http://dx.doi.org/10.13155/39795)';

            %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
            % CASE_301_210_401 for AROD_FT

         case {'TEMP_COUNT_DOXY'}
            o_param = 'TEMP_COUNT_DOXY';
            o_paramSensor = 'OPTODE_DOXY_2';
            o_paramUnits = 'count';
            o_paramAccuracy = '1';
            o_paramResolution = '1';
            o_preCalibEq = 'none';
            o_preCalibCoef = 'none';
            o_preCalibComment = 'optode temperature';

         case {'TEMP_DOXY_2'} % CASE_301_103_101
            % get calibration information
            if (isempty(g_decArgo_calibInfo) || ...
                  ~isfield(g_decArgo_calibInfo, 'OPTODE') || ...
                  ~isfield(g_decArgo_calibInfo.OPTODE, 'TabDoxyCoef'))
               fprintf('ERROR: Float #%d: inconsistent DOXY calibration information\n', ...
                  g_decArgo_floatNum);
               return
            end
            tabDoxyCoef = g_decArgo_calibInfo.OPTODE.TabDoxyCoef;
            % the size of the tabDoxyCoef should be: size(tabDoxyCoef) = 7 7
            if (~isempty(find((size(tabDoxyCoef) == [7 7]) ~= 1, 1)))
               fprintf('ERROR: Float #%d: DOXY calibration coefficients are inconsistent\n', ...
                  g_decArgo_floatNum);
               return
            end

            o_param = 'TEMP_DOXY_2';
            o_paramSensor = 'OPTODE_DOXY_2';
            o_paramUnits = 'degC';
            o_paramAccuracy = '0.01 degC';
            o_paramResolution = '0.001 degC';
            o_preCalibEq = 'TEMP_DOXY_2=A+B*TEMP_COUNT_DOXY+C*TEMP_COUNT_DOXY^2+D*TEMP_COUNT_DOXY^3+E*TEMP_COUNT_DOXY^4+F*TEMP_COUNT_DOXY^5';
            o_preCalibCoef = sprintf('A=%e; B=%e, C=%e, D=%e; E=%e, F=%e', ...
               tabDoxyCoef(3, 1:6));
            o_preCalibComment = 'optode temperature, see ARO_FT manual';

         case {'COUNT_DOXY'}
            o_param = 'COUNT_DOXY';
            o_paramSensor = 'OPTODE_DOXY_2';
            o_paramUnits = 'count';
            o_paramAccuracy = '1';
            o_paramResolution = '1';
            o_preCalibEq = 'none';
            o_preCalibCoef = 'none';
            o_preCalibComment = 'The difference between the phase obtained with blue light excitation and the phase obtained with red light excitation in count';

         case {'LED_FLASHING_COUNT_DOXY'}
            o_param = 'LED_FLASHING_COUNT_DOXY';
            o_paramSensor = 'OPTODE_DOXY_2';
            o_paramUnits = 'count';
            o_paramAccuracy = '1';
            o_paramResolution = '1';
            o_preCalibEq = 'none';
            o_preCalibCoef = 'none';
            o_preCalibComment = 'LED flashing frequency';

         case {'DOXY_2'}
            % get calibration information
            if (isempty(g_decArgo_calibInfo) || ...
                  ~isfield(g_decArgo_calibInfo, 'OPTODE') || ...
                  ~isfield(g_decArgo_calibInfo.OPTODE, 'TabDoxyCoef'))
               fprintf('ERROR: Float #%d: inconsistent DOXY calibration information\n', ...
                  g_decArgo_floatNum);
               return
            end
            tabDoxyCoef = g_decArgo_calibInfo.OPTODE.TabDoxyCoef;
            % the size of the tabDoxyCoef should be: size(tabDoxyCoef) = 7 7
            if (~isempty(find((size(tabDoxyCoef) == [7 7]) ~= 1, 1)))
               fprintf('ERROR: Float #%d: DOXY calibration coefficients are inconsistent\n', ...
                  g_decArgo_floatNum);
               return
            end

            o_param = 'DOXY_2';
            o_paramSensor = 'OPTODE_DOXY_2';
            o_paramUnits = 'umol/kg';
            o_paramAccuracy = '2 umol/kg or 2%';
            o_paramResolution = '0.01 umol/kg';
            o_preCalibEq = 'N=0.0001*COUNT_DOXY; t=0.01*LED_FLASHING_COUNT_DOXY; MOLAR_DOXY=[[(1+d0*TEMP)/(d1+d2*N+d3*t+d4*t*N)]^e0-1]*[1/(c0+c1*TEMP+c2*TEMP^2)]; Ts=ln[(298.15-TEMP)/(273.15+TEMP)]; pH2O(TEMP,PSAL)=1013.25*exp[D0+D1*(100/(TEMP+273.15))+D2*ln((TEMP+273.15)/100)+D3*PSAL]; A=[(1013.25-pH2O(TEMP,Spreset))/(1013.25-pH2O(TEMP,PSAL))]; Scorr=A*exp[PSAL*(B0+B1*Ts+B2*Ts^2+B3*Ts^3)+C0*PSAL^2]; Pcorr=1+(Cp*PRES)/100; O2=MOLAR_DOXY*Scorr*Pcorr; DOXY_2=O2/rho, where rho is the potential density [kg/L] calculated from CTD data';
            o_preCalibCoef = sprintf('d0=%e, d1=%e, d2=%e, d3=%e, d4=%e; e0=%e; c0=%e, c1=%e, c2=%e; D0=%e, D1=%e, D2=%e, D3=%e; Spreset=%e; B0=%e, B1=%e, B2=%e, B3=%e; C0=%e; Cp=%e', ...
               tabDoxyCoef(5, 1:5), ...
               tabDoxyCoef(6, 1), ...
               tabDoxyCoef(4, 1:3), ...
               g_decArgo_doxy_301_210_401_d0, ...
               g_decArgo_doxy_301_210_401_d1, ...
               g_decArgo_doxy_301_210_401_d2, ...
               g_decArgo_doxy_301_210_401_d3, ...
               g_decArgo_doxy_301_210_401_sPreset, ...
               g_decArgo_doxy_301_210_401_b0, ...
               g_decArgo_doxy_301_210_401_b1, ...
               g_decArgo_doxy_301_210_401_b2, ...
               g_decArgo_doxy_301_210_401_b3, ...
               g_decArgo_doxy_301_210_401_c0, ...
               tabDoxyCoef(7, 1) ...
               );
            o_preCalibComment = 'see ARO_FT manual; see Processing Argo OXYGEN data at the DAC level, Version 2.2 (DOI: http://dx.doi.org/10.13155/39795)';

         case {'PPOX_DOXY_2'}
            % get calibration information
            if (isempty(g_decArgo_calibInfo) || ...
                  ~isfield(g_decArgo_calibInfo, 'OPTODE') || ...
                  ~isfield(g_decArgo_calibInfo.OPTODE, 'TabDoxyCoef'))
               fprintf('ERROR: Float #%d: inconsistent DOXY calibration information\n', ...
                  g_decArgo_floatNum);
               return
            end
            tabDoxyCoef = g_decArgo_calibInfo.OPTODE.TabDoxyCoef;
            % the size of the tabDoxyCoef should be: size(tabDoxyCoef) = 7 7
            if (~isempty(find((size(tabDoxyCoef) == [7 7]) ~= 1, 1)))
               fprintf('ERROR: Float #%d: DOXY calibration coefficients are inconsistent\n', ...
                  g_decArgo_floatNum);
               return
            end

            o_param = 'PPOX_DOXY_2';
            o_paramSensor = 'OPTODE_DOXY_2';
            o_paramUnits = 'mbar';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'N=0.0001*COUNT_DOXY; t=0.01*LED_FLASHING_COUNT_DOXY; MOLAR_DOXY=[[(1+d0*TEMP)/(d1+d2*N+d3*t+d4*t*N)]^e0-1]*[1/(c0+c1*TEMP+c2*TEMP^2)]; Pcorr=1+(Cp*PRES)/100; MOLAR_DOXY=MOLAR_DOXY*Pcorr; pH2Osat=1013.25*exp[D0+D1*(100/(TEMP+273.15))+D2*ln((TEMP+273.15)/100)]; Ts=ln[(298.15-TEMP)/(273.15+TEMP)]; Tcorr=44.6596*exp[2.00907+3.22014*Ts+4.05010*Ts^2+4.94457*Ts^3-2.56847e-1*Ts^4+3.88767*Ts^5]; PPOX_DOXY=MOLAR_DOXY*(0.20946*(1013.25-pH2Osat))/Tcorr*exp[0.317*PRES/(8.314*(TEMP+273.15))]';
            o_preCalibCoef = sprintf('d0=%e, d1=%e, d2=%e, d3=%e, d4=%e; e0=%e; c0=%e, c1=%e, c2=%e; Cp=%e; D0=%e, D1=%e, D2=%e', ...
               tabDoxyCoef(5, 1:5), ...
               tabDoxyCoef(6, 1), ...
               tabDoxyCoef(4, 1:3), ...
               tabDoxyCoef(7, 1), ...
               g_decArgo_doxy_301_210_401_d0, ...
               g_decArgo_doxy_301_210_401_d1, ...
               g_decArgo_doxy_301_210_401_d2 ...
               );
            o_preCalibComment = 'see ARO_FT manual; see Processing Argo OXYGEN data at the DAC level, Version 2.2 (DOI: http://dx.doi.org/10.13155/39795)';
      end

   case {302, 303}
      % CASE_201_203_202
      switch (a_paramName)

         case {'TEMP_DOXY'} % CASE_201_102_001
            o_param = 'TEMP_DOXY';
            o_paramSensor = 'OPTODE_DOXY';
            o_paramUnits = 'degC';
            o_paramAccuracy = '0.05 degC';
            o_paramResolution = '0.01 degC';
            o_preCalibEq = 'TEMP_DOXY=T0+T1*TEMP_VOLTAGE_DOXY+T2*TEMP_VOLTAGE_DOXY^2+T3*TEMP_VOLTAGE_DOXY^3+T4*TEMP_VOLTAGE_DOXY^4+T5*TEMP_VOLTAGE_DOXY^5; with TEMP_VOLTAGE_DOXY=voltage from thermistor bridge (mV)';
            o_preCalibCoef = 'T0=not available; T1=not available; T2=not available; T3=not available; T4=not available; T5=not available';
            o_preCalibComment = 'optode temperature, see TD218 Operating manual oxygen optode 3830, 3835, 3930, 3975, 4130, 4175';

         case {'DPHASE_DOXY'}
            o_param = 'DPHASE_DOXY';
            o_paramSensor = 'OPTODE_DOXY';
            o_paramUnits = 'degree';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'none';
            o_preCalibCoef = 'none';
            o_preCalibComment = 'Calibrated phase measurement; see TD218 operating manual oxygen optode 3830, 3835, 3930, 3975, 4130, 4175';

         case {'DOXY'}
            % get calibration information
            if (isempty(g_decArgo_calibInfo) || ...
                  ~isfield(g_decArgo_calibInfo, 'OPTODE') || ...
                  ~isfield(g_decArgo_calibInfo.OPTODE, 'TabDoxyCoef'))
               fprintf('ERROR: Float #%d: inconsistent DOXY calibration information\n', ...
                  g_decArgo_floatNum);
               return
            end
            tabDoxyCoef = g_decArgo_calibInfo.OPTODE.TabDoxyCoef;
            % the size of the tabDoxyCoef should be: size(tabDoxyCoef) = 5 4 for the
            % Aanderaa standard calibration (tabDoxyCoef(i,j) = Cij).
            if (~isempty(find((size(tabDoxyCoef) == [5 4]) ~= 1, 1)))
               fprintf('ERROR: Float #%d: DOXY calibration coefficients are inconsistent\n', ...
                  g_decArgo_floatNum);
               return
            end

            o_param = 'DOXY';
            o_paramSensor = 'OPTODE_DOXY';
            o_paramUnits = 'umol/kg';
            o_paramAccuracy = '8 umol/kg or 10%';
            o_paramResolution = '1 umol/kg';
            o_preCalibEq = 'Phase_Pcorr=DPHASE_DOXY+Pcoef1*PRES/1000; MOLAR_DOXY=c0+c1*Phase_Pcorr+c2*Phase_Pcorr^2+c3*Phase_Pcorr^3+c4*Phase_Pcorr^4; ci=ci0+ci1*TEMP+ci2*TEMP^2+ci3*TEMP^3, i=0..4; O2=MOLAR_DOXY*Scorr*Pcorr; Scorr=A*exp[PSAL*(B0+B1*Ts+B2*Ts^2+B3*Ts^3)+C0*PSAL^2]; A=[(1013.25-pH2O(TEMP,Spreset))/(1013.25-pH2O(TEMP,PSAL))]; pH2O(TEMP,S)=1013.25*exp[D0+D1*(100/(TEMP+273.15))+D2*ln((TEMP+273.15)/100)+D3*S]; Pcorr=1+((Pcoef2*TEMP+Pcoef3)*PRES)/1000; Ts=ln[(298.15-TEMP)/(273.15+TEMP)]; DOXY=O2/rho, where rho is the potential density [kg/L] calculated from CTD data';
            o_preCalibCoef = sprintf('Spreset=%e; Pcoef1=%e, Pcoef2=%e, Pcoef3=%e; B0=%e, B1=%e, B2=%e, B3=%e; C0=%e; c00=%e, c01=%e, c02=%e, c03=%e, c10=%e, c11=%e, c12=%e, c13=%e, c20=%e, c21=%e, c22=%e, c23=%e, c30=%e, c31=%e, c32=%e, c33=%e, c40=%e, c41=%e, c42=%e, c43=%e; D0=%e, D1=%e, D2=%e, D3=%e', ...
               g_decArgo_doxy_201_203_202_sPreset, ...
               g_decArgo_doxy_201_203_202_pCoef1, ...
               g_decArgo_doxy_201_203_202_pCoef2, ...
               g_decArgo_doxy_201_203_202_pCoef3, ...
               g_decArgo_doxy_201_203_202_b0, ...
               g_decArgo_doxy_201_203_202_b1, ...
               g_decArgo_doxy_201_203_202_b2, ...
               g_decArgo_doxy_201_203_202_b3, ...
               g_decArgo_doxy_201_203_202_c0, ...
               tabDoxyCoef(1, 1:4), ...
               tabDoxyCoef(2, 1:4), ...
               tabDoxyCoef(3, 1:4), ...
               tabDoxyCoef(4, 1:4), ...
               tabDoxyCoef(5, 1:4), ...
               g_decArgo_doxy_201_203_202_d0, ...
               g_decArgo_doxy_201_203_202_d1, ...
               g_decArgo_doxy_201_203_202_d2, ...
               g_decArgo_doxy_201_203_202_d3 ...
               );
            o_preCalibComment = 'see TD218 operating manual oxygen optode 3830, 3835, 3930, 3975, 4130, 4175; see Processing Argo OXYGEN data at the DAC level, Version 2.2 (DOI: http://dx.doi.org/10.13155/39795)';
      end

   case {2002}
      % CASE_103_208_307
      switch (a_paramName)

         case {'TEMP_DOXY'} % CASE_103_102_001
            o_param = 'TEMP_DOXY';
            o_paramSensor = 'OPTODE_DOXY';
            o_paramUnits = 'degC';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'TEMP_DOXY=1/(TA0+TA1*L+TA2*L^2+TA3*L^3)-273.15; L=ln(100000*TEMP_VOLTAGE_DOXY/(3.3-TEMP_VOLTAGE_DOXY)); TEMP_VOLTAGE_DOXY is the thermistor voltage in volts';
            o_preCalibCoef = 'TA0=not available; TA1=not available; TA2=not available; TA3=not available';
            o_preCalibComment = 'optode temperature, see SBE63 User’s Manual (manual version #007, 10/28/13)';

         case {'PHASE_DELAY_DOXY'}
            o_param = 'PHASE_DELAY_DOXY';
            o_paramSensor = 'OPTODE_DOXY';
            o_paramUnits = 'usec';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'none';
            o_preCalibCoef = 'none';
            o_preCalibComment = 'output phase delay';

         case {'DOXY'}
            % get calibration information
            if (isempty(g_decArgo_calibInfo) || ...
                  ~isfield(g_decArgo_calibInfo, 'OPTODE') || ...
                  ~isfield(g_decArgo_calibInfo.OPTODE, 'SbeTabDoxyCoef'))
               fprintf('ERROR: Float #%d: inconsistent DOXY calibration information\n', ...
                  g_decArgo_floatNum);
               return
            end
            tabDoxyCoef = g_decArgo_calibInfo.OPTODE.SbeTabDoxyCoef;
            % the size of the tabDoxyCoef should be: size(tabDoxyCoef) = 1 9
            if (~isempty(find((size(tabDoxyCoef) == [1 9]) ~= 1, 1)))
               fprintf('ERROR: Float #%d: DOXY calibration coefficients are inconsistent\n', ...
                  g_decArgo_floatNum);
               return
            end

            o_param = 'DOXY';
            o_paramSensor = 'OPTODE_DOXY';
            o_paramUnits = 'umol/kg';
            o_paramAccuracy = '3 umol/kg or 2%';
            o_paramResolution = '0.2 umol/kg';
            o_preCalibEq = 'V=(PHASE_DELAY_DOXY+Pcoef1*PRES/1000)/39.457071; Ksv=C0+C1*TEMP_DOXY+C2*TEMP_DOXY^2; MLPL_DOXY=[(A0+A1*TEMP_DOXY+A2*V^2)/(B0+B1*V)-1]/Ksv; MOLAR_DOXY=44.6596*MLPL_DOXY; Pcorr=1+((Pcoef2*TEMP+Pcoef3)*PRES)/1000; MOLAR_DOXY=MOLAR_DOXY*Pcorr; pH2Osat=1013.25*exp[D0+D1*(100/(TEMP+273.15))+D2*ln((TEMP+273.15)/100)]; Tcorr=44.6596*exp[2.00907+3.22014*Ts+4.05010*Ts^2+4.94457*Ts^3-2.56847e-1*Ts^4+3.88767*Ts^5]; Ts=ln[(298.15-TEMP)/(273.15+TEMP)]; PPOX_DOXY=MOLAR_DOXY*(0.20946*(1013.25-pH2Osat))/Tcorr*exp[0.317*PRES/(8.314*(TEMP+273.15))]';
            o_preCalibCoef = sprintf('Pcoef1=%e, Pcoef2=%e, Pcoef3=%e; A0=%e, A1=%e, A2=%e; B0=%e, B1=%e; C0=%e, C1=%e, C2=%e; Spreset=%e; D0=%e, D1=%e, D2=%e, D3=%e; SolB0=%e, SolB1=%e, SolB2=%e, SolB3=%e; SolC0=%e', ...
               g_decArgo_doxy_103_208_307_pCoef1, ...
               g_decArgo_doxy_103_208_307_pCoef2, ...
               g_decArgo_doxy_103_208_307_pCoef3, ...
               tabDoxyCoef(1, 1:8), ...
               g_decArgo_doxy_103_208_307_sPreset, ...
               g_decArgo_doxy_103_208_307_d0, ...
               g_decArgo_doxy_103_208_307_d1, ...
               g_decArgo_doxy_103_208_307_d2, ...
               g_decArgo_doxy_103_208_307_d3, ...
               g_decArgo_doxy_103_208_307_solB1, ...
               g_decArgo_doxy_103_208_307_solB2, ...
               g_decArgo_doxy_103_208_307_solB3, ...
               g_decArgo_doxy_103_208_307_solC0 ...
               );
            o_preCalibComment = 'see SBE63 User’s Manual (manual version #007, 10/28/13); see Processing Argo OXYGEN data at the DAC level, Version 2.2 (DOI: http://dx.doi.org/10.13155/39795)';
      end

   case {1006, 1008, 1014, 1016}
      % CASE_201_202_202
      switch (a_paramName)

         case {'TEMP_DOXY'} % CASE_201_102_001

            % get calibration information
            tabDoxyTempCoef = [];
            if (~isempty(g_decArgo_calibInfo) && ...
                  isfield(g_decArgo_calibInfo, 'OPTODE') && ...
                  isfield(g_decArgo_calibInfo.OPTODE, 'TabDoxyTempCoef'))
               tabDoxyTempCoef = g_decArgo_calibInfo.OPTODE.TabDoxyTempCoef;
            end

            o_param = 'TEMP_DOXY';
            o_paramSensor = 'OPTODE_DOXY';
            o_paramUnits = 'degC';
            o_paramAccuracy = '0.05 degC';
            o_paramResolution = '0.01 degC';
            o_preCalibEq = 'TEMP_DOXY=T0+T1*TEMP_VOLTAGE_DOXY+T2*TEMP_VOLTAGE_DOXY^2+T3*TEMP_VOLTAGE_DOXY^3+T4*TEMP_VOLTAGE_DOXY^4+T5*TEMP_VOLTAGE_DOXY^5; with TEMP_VOLTAGE_DOXY=voltage from thermistor bridge (mV)';
            if (isempty(tabDoxyTempCoef))
               o_preCalibCoef = 'T0=not available; T1=not available; T2=not available; T3=not available; T4=not available; T5=not available';
            else
               o_preCalibCoef = sprintf('T0=%e; T1=%e; T2=%e; T3=%e; T4=%e; T5=%e', ...
                  tabDoxyTempCoef(1, 1:6));
            end
            o_preCalibComment = 'optode temperature, see TD218 Operating manual oxygen optode 3830, 3835, 3930, 3975, 4130, 4175';

         case {'BPHASE_DOXY'}
            o_param = 'BPHASE_DOXY';
            o_paramSensor = 'OPTODE_DOXY';
            o_paramUnits = 'degree';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'none';
            o_preCalibCoef = 'none';
            o_preCalibComment = 'Phase measurement with blue excitation light; see TD218 operating manual oxygen optode 3830, 3835, 3930, 3975, 4130, 4175';

         case {'DOXY'}
            % get calibration information
            if (isempty(g_decArgo_calibInfo) || ...
                  ~isfield(g_decArgo_calibInfo, 'OPTODE') || ...
                  ~isfield(g_decArgo_calibInfo.OPTODE, 'TabPhaseCoef') || ...
                  ~isfield(g_decArgo_calibInfo.OPTODE, 'TabDoxyCoef'))
               fprintf('ERROR: Float #%d: inconsistent DOXY calibration information\n', ...
                  g_decArgo_floatNum);
               return
            end
            tabPhaseCoef = g_decArgo_calibInfo.OPTODE.TabPhaseCoef;
            % the size of the tabPhaseCoef should be: size(tabPhaseCoef) = 1 4 for the
            % Aanderaa standard calibration (tabPhaseCoef(i) = PhaseCoefi).
            if (~isempty(find((size(tabPhaseCoef) == [1 4]) ~= 1, 1)))
               fprintf('ERROR: Float #%d: DOXY calibration coefficients are inconsistent\n', ...
                  g_decArgo_floatNum);
               return
            end
            tabDoxyCoef = g_decArgo_calibInfo.OPTODE.TabDoxyCoef;
            % the size of the tabDoxyCoef should be: size(tabDoxyCoef) = 5 4 for the
            % Aanderaa standard calibration (tabDoxyCoef(i,j) = Cij).
            if (~isempty(find((size(tabDoxyCoef) == [5 4]) ~= 1, 1)))
               fprintf('ERROR: Float #%d: DOXY calibration coefficients are inconsistent\n', ...
                  g_decArgo_floatNum);
               return
            end

            o_param = 'DOXY';
            o_paramSensor = 'OPTODE_DOXY';
            o_paramUnits = 'umol/kg';
            o_paramAccuracy = '8 umol/kg or 10%';
            o_paramResolution = '1 umol/kg';
            o_preCalibEq = 'UNCAL_Phase=BPHASE_DOXY-RPHASE_DOXY; Phase_Pcorr=UNCAL_Phase+Pcoef1*PRES/1000; DPHASE_DOXY=PhaseCoef0+PhaseCoef1*Phase_Pcorr+PhaseCoef2*Pcorr_Phase^2+PhaseCoef3*Pcorr_Phase^3; MOLAR_DOXY=c0+c1*DPHASE_DOXY+c2*DPHASE_DOXY^2+c3*DPHASE_DOXY^3+c4*DPHASE_DOXY^4; ci=ci0+ci1*TEMP+ci2*TEMP^2+ci3*TEMP^3, i=0..4; O2=MOLAR_DOXY*Scorr*Pcorr; Scorr=A*exp[PSAL*(B0+B1*Ts+B2*Ts^2+B3*Ts^3)+C0*PSAL^2]; A=[(1013.25-pH2O(TEMP,Spreset))/(1013.25-pH2O(TEMP,PSAL))]; pH2O(TEMP,S)=1013.25*exp[D0+D1*(100/(TEMP+273.15))+D2*ln((TEMP+273.15)/100)+D3*S]; Pcorr=1+((Pcoef2*TEMP+Pcoef3)*PRES)/1000; Ts=ln[(298.15-TEMP)/(273.15+TEMP)]; DOXY=O2/rho, where rho is the potential density [kg/L] calculated from CTD data';
            o_preCalibCoef = sprintf('Spreset=%e; Pcoef1=%e, Pcoef2=%e, Pcoef3=%e; B0=%e, B1=%e, B2=%e, B3=%e; C0=%e; PhaseCoef0=%e, PhaseCoef1=%e, PhaseCoef2=%e, PhaseCoef3=%e; c00=%e, c01=%e, c02=%e, c03=%e, c10=%e, c11=%e, c12=%e, c13=%e, c20=%e, c21=%e, c22=%e, c23=%e, c30=%e, c31=%e, c32=%e, c33=%e, c40=%e, c41=%e, c42=%e, c43=%e; D0=%e, D1=%e, D2=%e, D3=%e', ...
               g_decArgo_doxy_201_202_202_sPreset, ...
               g_decArgo_doxy_201_202_202_pCoef1, ...
               g_decArgo_doxy_201_202_202_pCoef2, ...
               g_decArgo_doxy_201_202_202_pCoef3, ...
               g_decArgo_doxy_201_202_202_b0, ...
               g_decArgo_doxy_201_202_202_b1, ...
               g_decArgo_doxy_201_202_202_b2, ...
               g_decArgo_doxy_201_202_202_b3, ...
               g_decArgo_doxy_201_202_202_c0, ...
               tabPhaseCoef(1, 1:4), ...
               tabDoxyCoef(1, 1:4), ...
               tabDoxyCoef(2, 1:4), ...
               tabDoxyCoef(3, 1:4), ...
               tabDoxyCoef(4, 1:4), ...
               tabDoxyCoef(5, 1:4), ...
               g_decArgo_doxy_201_202_202_d0, ...
               g_decArgo_doxy_201_202_202_d1, ...
               g_decArgo_doxy_201_202_202_d2, ...
               g_decArgo_doxy_201_202_202_d3 ...
               );
            o_preCalibComment = 'see TD218 operating manual oxygen optode 3830, 3835, 3930, 3975, 4130, 4175; see Processing Argo OXYGEN data at the DAC level, Version 2.2 (DOI: http://dx.doi.org/10.13155/39795)';

         case {'PPOX_DOXY'}
            % get calibration information
            if (isempty(g_decArgo_calibInfo) || ...
                  ~isfield(g_decArgo_calibInfo, 'OPTODE') || ...
                  ~isfield(g_decArgo_calibInfo.OPTODE, 'TabPhaseCoef') || ...
                  ~isfield(g_decArgo_calibInfo.OPTODE, 'TabDoxyCoef'))
               fprintf('ERROR: Float #%d: inconsistent DOXY calibration information\n', ...
                  g_decArgo_floatNum);
               return
            end
            tabPhaseCoef = g_decArgo_calibInfo.OPTODE.TabPhaseCoef;
            % the size of the tabPhaseCoef should be: size(tabPhaseCoef) = 1 4 for the
            % Aanderaa standard calibration (tabPhaseCoef(i) = PhaseCoefi).
            if (~isempty(find((size(tabPhaseCoef) == [1 4]) ~= 1, 1)))
               fprintf('ERROR: Float #%d: DOXY calibration coefficients are inconsistent\n', ...
                  g_decArgo_floatNum);
               return
            end
            tabDoxyCoef = g_decArgo_calibInfo.OPTODE.TabDoxyCoef;
            % the size of the tabDoxyCoef should be: size(tabDoxyCoef) = 5 4 for the
            % Aanderaa standard calibration (tabDoxyCoef(i,j) = Cij).
            if (~isempty(find((size(tabDoxyCoef) == [5 4]) ~= 1, 1)))
               fprintf('ERROR: Float #%d: DOXY calibration coefficients are inconsistent\n', ...
                  g_decArgo_floatNum);
               return
            end

            o_param = 'PPOX_DOXY';
            o_paramSensor = 'OPTODE_DOXY';
            o_paramUnits = 'mbar';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'UNCAL_Phase=BPHASE_DOXY-RPHASE_DOXY; Phase_Pcorr=UNCAL_Phase+Pcoef1*PRES/1000; DPHASE_DOXY=PhaseCoef0+PhaseCoef1*Phase_Pcorr+PhaseCoef2*Pcorr_Phase^2+PhaseCoef3*Pcorr_Phase^3; ci=ci0+ci1*TEMP_DOXY+ci2*TEMP_DOXY^2+ci3*TEMP_DOXY^3, i=0..4; MOLAR_DOXY=c0+c1*DPHASE_DOXY+c2*DPHASE_DOXY^2+c3*DPHASE_DOXY^3+c4*DPHASE_DOXY^4; Pcorr=1+((Pcoef2*TEMP_DOXY+Pcoef3)*PRES)/1000; MOLAR_DOXY=MOLAR_DOXY*Pcorr; pH2Osat=1013.25*exp[D0+D1*(100/(TEMP_DOXY+273.15))+D2*ln((TEMP_DOXY+273.15)/100)]; Tcorr=44.6596*exp[2.00907+3.22014*Ts+4.05010*Ts^2+4.94457*Ts^3-2.56847e-1*Ts^4+3.88767*Ts^5]; Ts=ln[(298.15-TEMP_DOXY)/(273.15+TEMP_DOXY)]; PPOX_DOXY=MOLAR_DOXY*(0.20946*(1013.25-pH2Osat))/Tcorr*exp[0.317*PRES/(8.314*(TEMP_DOXY+273.15))]';
            o_preCalibCoef = sprintf('Pcoef1=%e, Pcoef2=%e, Pcoef3=%e; PhaseCoef0=%e, PhaseCoef1=%e, PhaseCoef2=%e, PhaseCoef3=%e; c00=%e, c01=%e, c02=%e, c03=%e, c10=%e, c11=%e, c12=%e, c13=%e, c20=%e, c21=%e, c22=%e, c23=%e, c30=%e, c31=%e, c32=%e, c33=%e, c40=%e, c41=%e, c42=%e, c43=%e; D0=%e, D1=%e, D2=%e', ...
               g_decArgo_doxy_201_202_202_pCoef1, ...
               g_decArgo_doxy_201_202_202_pCoef2, ...
               g_decArgo_doxy_201_202_202_pCoef3, ...
               tabPhaseCoef(1, 1:4), ...
               tabDoxyCoef(1, 1:4), ...
               tabDoxyCoef(2, 1:4), ...
               tabDoxyCoef(3, 1:4), ...
               tabDoxyCoef(4, 1:4), ...
               tabDoxyCoef(5, 1:4), ...
               g_decArgo_doxy_201_202_202_d0, ...
               g_decArgo_doxy_201_202_202_d1, ...
               g_decArgo_doxy_201_202_202_d2 ...
               );
            o_preCalibComment = 'see TD218 operating manual oxygen optode 3830, 3835, 3930, 3975, 4130, 4175; see Processing Argo OXYGEN data at the DAC level, Version 2.2 (DOI: http://dx.doi.org/10.13155/39795)';
      end

   case {1009, 1107, 1112, 1113, 1115}
      % CASE_202_204_304
      switch (a_paramName)

         case {'TEMP_DOXY'} % CASE_202_102_001

            % get calibration information
            tabDoxyTempCoef = [];
            if (~isempty(g_decArgo_calibInfo) && ...
                  isfield(g_decArgo_calibInfo, 'OPTODE') && ...
                  isfield(g_decArgo_calibInfo.OPTODE, 'TabDoxyTempCoef'))
               tabDoxyTempCoef = g_decArgo_calibInfo.OPTODE.TabDoxyTempCoef;
            end

            o_param = 'TEMP_DOXY';
            o_paramSensor = 'OPTODE_DOXY';
            o_paramUnits = 'degC';
            o_paramAccuracy = '0.03 degC';
            o_paramResolution = '0.01 degC';
            o_preCalibEq = 'TEMP_DOXY=T0+T1*TEMP_VOLTAGE_DOXY+T2*TEMP_VOLTAGE_DOXY^2+T3*TEMP_VOLTAGE_DOXY^3+T4*TEMP_VOLTAGE_DOXY^4+T5*TEMP_VOLTAGE_DOXY^5; with TEMP_VOLTAGE_DOXY=voltage from thermistor bridge (mV)';
            if (isempty(tabDoxyTempCoef))
               o_preCalibCoef = 'T0=not available; T1=not available; T2=not available; T3=not available; T4=not available; T5=not available';
            else
               o_preCalibCoef = sprintf('T0=%e; T1=%e; T2=%e; T3=%e; T4=%e; T5=%e', ...
                  tabDoxyTempCoef(1, 1:6));
            end
            o_preCalibComment = 'optode temperature, see TD269 Operating manual oxygen optode 4330, 4835, 4831';

         case {'TPHASE_DOXY'}
            o_param = 'TPHASE_DOXY';
            o_paramSensor = 'OPTODE_DOXY';
            o_paramUnits = 'degree';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'none';
            o_preCalibCoef = 'none';
            o_preCalibComment = 'Phase measurement with blue excitation light; see TD269 Operating manual oxygen optode 4330, 4835, 4831';

         case {'RPHASE_DOXY'}
            o_param = 'RPHASE_DOXY';
            o_paramSensor = 'OPTODE_DOXY';
            o_paramUnits = 'degree';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'none';
            o_preCalibCoef = 'none';
            o_preCalibComment = 'Phase measurement with red excitation light; see TD269 Operating manual oxygen optode 4330, 4835, 4831';

         case {'C2PHASE_DOXY'}
            o_param = 'C2PHASE_DOXY';
            o_paramSensor = 'OPTODE_DOXY';
            o_paramUnits = 'degree';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'none';
            o_preCalibCoef = 'none';
            o_preCalibComment = 'Phase measurement with red excitation light; see TD269 Operating manual oxygen optode 4330, 4835, 4831';

         case {'DOXY'}
            % get calibration information
            if (isempty(g_decArgo_calibInfo) || ...
                  ~isfield(g_decArgo_calibInfo, 'OPTODE') || ...
                  ~isfield(g_decArgo_calibInfo.OPTODE, 'TabDoxyCoef'))
               fprintf('ERROR: Float #%d: inconsistent DOXY calibration information\n', ...
                  g_decArgo_floatNum);
               return
            end
            tabDoxyCoef = g_decArgo_calibInfo.OPTODE.TabDoxyCoef;
            % the size of the tabDoxyCoef should be: size(tabDoxyCoef) = 2 7
            if (~isempty(find((size(tabDoxyCoef) == [2 7]) ~= 1, 1)))
               fprintf('ERROR: Float #%d: DOXY calibration coefficients are inconsistent\n', ...
                  g_decArgo_floatNum);
               return
            end

            o_param = 'DOXY';
            o_paramSensor = 'OPTODE_DOXY';
            o_paramUnits = 'umol/kg';
            o_paramAccuracy = '8 umol/kg or 10%';
            o_paramResolution = '1 umol/kg';
            o_preCalibEq = 'Phase_Pcorr=TPHASE_DOXY+Pcoef1*PRES/1000; CalPhase=PhaseCoef0+PhaseCoef1*Phase_Pcorr+PhaseCoef2*Phase_Pcorr^2+PhaseCoef3*Phase_Pcorr^3; MOLAR_DOXY=[((c3+c4*TEMP_DOXY)/(c5+c6*CalPhase))-1]/Ksv; Ksv=c0+c1*TEMP_DOXY+c2*TEMP_DOXY^2; O2=MOLAR_DOXY*Scorr*Pcorr; Scorr=A*exp[PSAL*(B0+B1*Ts+B2*Ts^2+B3*Ts^3)+C0*PSAL^2]; A=[(1013.25-pH2O(TEMP,Spreset))/(1013.25-pH2O(TEMP,PSAL))]; pH2O(TEMP,S)=1013.25*exp[D0+D1*(100/(TEMP+273.15))+D2*ln((TEMP+273.15)/100)+D3*S]; Pcorr=1+((Pcoef2*TEMP+Pcoef3)*PRES)/1000; Ts=ln[(298.15-TEMP)/(273.15+TEMP)]; DOXY=O2/rho, where rho is the potential density [kg/L] calculated from CTD data';
            o_preCalibCoef = sprintf('Spreset=%e; Pcoef1=%e, Pcoef2=%e, Pcoef3=%e; B0=%e, B1=%e, B2=%e, B3=%e; C0=%e; PhaseCoef0=%e, PhaseCoef1=%e, PhaseCoef2=%e, PhaseCoef3=%e; c0=%e, c1=%e, c2=%e, c3=%e, c4=%e, c5=%e, c6=%e; D0=%e, D1=%e, D2=%e, D3=%e', ...
               g_decArgo_doxy_202_204_304_sPreset, ...
               g_decArgo_doxy_202_204_304_pCoef1, ...
               g_decArgo_doxy_202_204_304_pCoef2, ...
               g_decArgo_doxy_202_204_304_pCoef3, ...
               g_decArgo_doxy_202_204_304_b0, ...
               g_decArgo_doxy_202_204_304_b1, ...
               g_decArgo_doxy_202_204_304_b2, ...
               g_decArgo_doxy_202_204_304_b3, ...
               g_decArgo_doxy_202_204_304_c0, ...
               tabDoxyCoef(1, 1:4), ...
               tabDoxyCoef(2, 1:7), ...
               g_decArgo_doxy_202_204_304_d0, ...
               g_decArgo_doxy_202_204_304_d1, ...
               g_decArgo_doxy_202_204_304_d2, ...
               g_decArgo_doxy_202_204_304_d3 ...
               );
            o_preCalibComment = 'see TD269 Operating manual oxygen optode 4330, 4835, 4831; see Processing Argo OXYGEN data at the DAC level, Version 2.2 (DOI: http://dx.doi.org/10.13155/39795)';

         case {'PPOX_DOXY'}
            % get calibration information
            if (isempty(g_decArgo_calibInfo) || ...
                  ~isfield(g_decArgo_calibInfo, 'OPTODE') || ...
                  ~isfield(g_decArgo_calibInfo.OPTODE, 'TabDoxyCoef'))
               fprintf('ERROR: Float #%d: inconsistent DOXY calibration information\n', ...
                  g_decArgo_floatNum);
               return
            end
            tabDoxyCoef = g_decArgo_calibInfo.OPTODE.TabDoxyCoef;
            % the size of the tabDoxyCoef should be: size(tabDoxyCoef) = 2 7
            if (~isempty(find((size(tabDoxyCoef) == [2 7]) ~= 1, 1)))
               fprintf('ERROR: Float #%d: DOXY calibration coefficients are inconsistent\n', ...
                  g_decArgo_floatNum);
               return
            end

            o_param = 'PPOX_DOXY';
            o_paramSensor = 'OPTODE_DOXY';
            o_paramUnits = 'mbar';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'Phase_Pcorr=TPHASE_DOXY+Pcoef1*PRES/1000; CalPhase=PhaseCoef0+PhaseCoef1*Phase_Pcorr+PhaseCoef2*Phase_Pcorr^2+PhaseCoef3*Phase_Pcorr^3; Ksv=c0+c1*TEMP_DOXY+c2*TEMP_DOXY^2; MOLAR_DOXY=[((c3+c4*TEMP_DOXY)/(c5+c6*CalPhase))-1]/Ksv; Pcorr=1+((Pcoef2*TEMP+Pcoef3)*PRES)/1000; MOLAR_DOXY=MOLAR_DOXY*Pcorr; pH2Osat=1013.25*exp[D0+D1*(100/(TEMP+273.15))+D2*ln((TEMP+273.15)/100)]; Tcorr=44.6596*exp[2.00907+3.22014*Ts+4.05010*Ts^2+4.94457*Ts^3-2.56847e-1*Ts^4+3.88767*Ts^5]; Ts=ln[(298.15-TEMP)/(273.15+TEMP)]; PPOX_DOXY=MOLAR_DOXY*(0.20946*(1013.25-pH2Osat))/Tcorr*exp[0.317*PRES/(8.314*(TEMP+273.15))]';
            o_preCalibCoef = sprintf('Pcoef1=%e, Pcoef2=%e, Pcoef3=%e; PhaseCoef0=%e, PhaseCoef1=%e, PhaseCoef2=%e, PhaseCoef3=%e; c0=%e, c1=%e, c2=%e, c3=%e, c4=%e, c5=%e, c6=%e; D0=%e, D1=%e, D2=%e', ...
               g_decArgo_doxy_202_204_304_pCoef1, ...
               g_decArgo_doxy_202_204_304_pCoef2, ...
               g_decArgo_doxy_202_204_304_pCoef3, ...
               tabDoxyCoef(1, 1:4), ...
               tabDoxyCoef(2, 1:7), ...
               g_decArgo_doxy_202_204_304_d0, ...
               g_decArgo_doxy_202_204_304_d1, ...
               g_decArgo_doxy_202_204_304_d2 ...
               );
            o_preCalibComment = 'see TD269 Operating manual oxygen optode 4330, 4835, 4831; see Processing Argo OXYGEN data at the DAC level, Version 2.2 (DOI: http://dx.doi.org/10.13155/39795)';
      end

   case {1013, 1015, 1101}
      % CASE_102_207_206
      switch (a_paramName)

         case {'FREQUENCY_DOXY'}
            o_param = 'FREQUENCY_DOXY';
            o_paramSensor = 'IDO_DOXY';
            o_paramUnits = 'hertz';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'none';
            o_preCalibCoef = 'none';
            o_preCalibComment = 'Output frequency of the DO sensor';

         case {'DOXY'}
            % get calibration information
            if (isempty(g_decArgo_calibInfo) || ...
                  ~isfield(g_decArgo_calibInfo, 'OPTODE') || ...
                  ~isfield(g_decArgo_calibInfo.OPTODE, 'SbeTabDoxyCoef'))
               fprintf('ERROR: Float #%d: inconsistent DOXY calibration information\n', ...
                  g_decArgo_floatNum);
               return
            end
            tabDoxyCoef = g_decArgo_calibInfo.OPTODE.SbeTabDoxyCoef;
            % the size of the tabDoxyCoef should be: size(tabDoxyCoef) = 1 6
            if (~isempty(find((size(tabDoxyCoef) == [1 6]) ~= 1, 1)))
               fprintf('ERROR: Float #%d: DOXY calibration coefficients are inconsistent\n', ...
                  g_decArgo_floatNum);
               return
            end

            o_param = 'DOXY';
            o_paramSensor = 'IDO_DOXY';
            o_paramUnits = 'umol/kg';
            o_paramAccuracy = '4 umol/kg or 2%';
            o_paramResolution = '0.4 umol/kg';
            o_preCalibEq = 'Ts=ln[(298.15-TEMP)/(273.15+TEMP)]; Oxsol=exp[A0+A1*Ts+A2*Ts^2+A3*Ts^3+A4*Ts^4+A5*Ts^5+PSAL*(B0+B1*Ts+B2*Ts^2+B3*Ts^3)+C0*PSAL^2]; MLPL_DOXY=Soc*(FREQUENCY_DOXY+Foffset)*Oxsol*(1.0+A*TEMP+B*TEMP^2+C*TEMP^3)*exp[E*PRES/(273.15+TEMP)]; DOXY=44.6596*MLPL_DOXY/rho, where rho is the potential density [kg/L] calculated from CTD data';
            o_preCalibCoef = sprintf('Soc=%e, Foffset=%e, A=%e, B=%e, C=%e, E=%e; A0=%e, A1=%e, A2=%e, A3=%e, A4=%e, A5=%e; B0=%e, B1=%e, B2=%e, B3=%e; C0=%e', ...
               tabDoxyCoef(1:6), ...
               g_decArgo_doxy_102_207_206_a0, ...
               g_decArgo_doxy_102_207_206_a1, ...
               g_decArgo_doxy_102_207_206_a2, ...
               g_decArgo_doxy_102_207_206_a3, ...
               g_decArgo_doxy_102_207_206_a4, ...
               g_decArgo_doxy_102_207_206_a5, ...
               g_decArgo_doxy_102_207_206_b0, ...
               g_decArgo_doxy_102_207_206_b1, ...
               g_decArgo_doxy_102_207_206_b2, ...
               g_decArgo_doxy_102_207_206_b3, ...
               g_decArgo_doxy_102_207_206_c0);
            o_preCalibComment = 'see Application note #64: SBE43 Dissolved Oxygen Sensor – Background Information, Deployment Recommendations and Clearing and Storage (revised June 2013); see Processing Argo OXYGEN data at the DAC level, Version 2.2 (DOI: http://dx.doi.org/10.13155/39795)';
      end

   case {1104, 1105, 1110, 1111}
      % CASE_202_204_302
      switch (a_paramName)

         case {'TEMP_DOXY'} % CASE_202_102_001

            % get calibration information
            tabDoxyTempCoef = [];
            if (~isempty(g_decArgo_calibInfo) && ...
                  isfield(g_decArgo_calibInfo, 'OPTODE') && ...
                  isfield(g_decArgo_calibInfo.OPTODE, 'TabDoxyTempCoef'))
               tabDoxyTempCoef = g_decArgo_calibInfo.OPTODE.TabDoxyTempCoef;
            end

            o_param = 'TEMP_DOXY';
            o_paramSensor = 'OPTODE_DOXY';
            o_paramUnits = 'degC';
            o_paramAccuracy = '0.03 degC';
            o_paramResolution = '0.01 degC';
            o_preCalibEq = 'TEMP_DOXY=T0+T1*TEMP_VOLTAGE_DOXY+T2*TEMP_VOLTAGE_DOXY^2+T3*TEMP_VOLTAGE_DOXY^3+T4*TEMP_VOLTAGE_DOXY^4+T5*TEMP_VOLTAGE_DOXY^5; with TEMP_VOLTAGE_DOXY=voltage from thermistor bridge (mV)';
            if (isempty(tabDoxyTempCoef))
               o_preCalibCoef = 'T0=not available; T1=not available; T2=not available; T3=not available; T4=not available; T5=not available';
            else
               o_preCalibCoef = sprintf('T0=%e; T1=%e; T2=%e; T3=%e; T4=%e; T5=%e', ...
                  tabDoxyTempCoef(1, 1:6));
            end
            o_preCalibComment = 'optode temperature, see TD269 Operating manual oxygen optode 4330, 4835, 4831';

         case {'TPHASE_DOXY'}
            o_param = 'TPHASE_DOXY';
            o_paramSensor = 'OPTODE_DOXY';
            o_paramUnits = 'degree';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'none';
            o_preCalibCoef = 'none';
            o_preCalibComment = 'Phase measurement with blue excitation light; see TD269 Operating manual oxygen optode 4330, 4835, 4831';

         case {'C2PHASE_DOXY'}
            o_param = 'C2PHASE_DOXY';
            o_paramSensor = 'OPTODE_DOXY';
            o_paramUnits = 'degree';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'none';
            o_preCalibCoef = 'none';
            o_preCalibComment = 'Phase measurement with red excitation light; see TD269 Operating manual oxygen optode 4330, 4835, 4831';

         case {'DOXY'}
            % get calibration information
            if (isempty(g_decArgo_calibInfo) || ...
                  ~isfield(g_decArgo_calibInfo, 'OPTODE') || ...
                  ~isfield(g_decArgo_calibInfo.OPTODE, 'TabDoxyCoef'))
               fprintf('ERROR: Float #%d: inconsistent DOXY calibration information\n', ...
                  g_decArgo_floatNum);
               return
            end
            tabDoxyCoef = g_decArgo_calibInfo.OPTODE.TabDoxyCoef;
            % the size of the tabDoxyCoef should be: size(tabDoxyCoef) = 5 28 for the
            % Aanderaa standard calibration
            if (~isempty(find((size(tabDoxyCoef) == [5 28]) ~= 1, 1)))
               fprintf('ERROR: Float #%d: DOXY calibration coefficients are inconsistent\n', ...
                  g_decArgo_floatNum);
               return
            end

            o_param = 'DOXY';
            o_paramSensor = 'OPTODE_DOXY';
            o_paramUnits = 'umol/kg';
            o_paramAccuracy = '8 umol/kg or 10%';
            o_paramResolution = '1 umol/kg';
            o_preCalibEq = 'Phase_Pcorr=TPHASE_DOXY+Pcoef1*PRES/1000; CalPhase=PhaseCoef0+PhaseCoef1*Phase_Pcorr+PhaseCoef2*Phase_Pcorr^2+PhaseCoef3*Phase_Pcorr^3; deltaP=c0*TEMP_DOXY^m0*CalPhase^n0+c1*TEMP_DOXY^m1*CalPhase^n1+..+c27*TEMP^m27*CalPhase^n27; AirSat=deltaP*100/[(1013.25-exp[52.57-6690.9/(TEMP_DOXY+273.15)-4.681*ln(TEMP_DOXY+273.15)])*0.20946]; MOLAR_DOXY=Cstar*44.614*AirSat/100; ln(Cstar)=A0+A1*Ts+A2*Ts^2+A3*Ts^3+A4*Ts^4+A5*Ts^5; Ts=ln[(298.15-TEMP)/(273.15+TEMP)]; O2=MOLAR_DOXY*Scorr*Pcorr; Scorr=A*exp[PSAL*(B0+B1*Ts+B2*Ts^2+B3*Ts^3)+C0*PSAL^2]; A=[(1013.25-pH2O(TEMP,Spreset))/(1013.25-pH2O(TEMP,PSAL))]; pH2O(TEMP,S)=1013.25*exp[D0+D1*(100/(TEMP+273.15))+D2*ln((TEMP+273.15)/100)+D3*S]; Pcorr=1+((Pcoef2*TEMP+Pcoef3)*PRES)/1000; DOXY=O2/rho, where rho is the potential density [kg/L] calculated from CTD data';
            o_preCalibCoef = sprintf('Spreset=%e; Pcoef1=%e, Pcoef2=%e, Pcoef3=%e; B0=%e, B1=%e, B2=%e, B3=%e; C0=%e; PhaseCoef0=%e, PhaseCoef1=%e, PhaseCoef2=%e, PhaseCoef3=%e; c0=%e, c1=%e, c2=%e, c3=%e, c4=%e, c5=%e, c6=%e, c7=%e, c8=%e, c9=%e, c10=%e, c11=%e, c12=%e, c13=%e, c14=%e, c15=%e, c16=%e, c17=%e, c18=%e, c19=%e, c20=%e, c21=%e, c22=%e, c23=%e, c24=%e, c25=%e, c26=%e, c27=%e; m0=%e, m1=%e, m2=%e, m3=%e, m4=%e, m5=%e, m6=%e, m7=%e, m8=%e, m9=%e, m10=%e, m11=%e, m12=%e, m13=%e, m14=%e, m15=%e, m16=%e, m17=%e, m18=%e, m19=%e, m20=%e, m21=%e, m22=%e, m23=%e, m24=%e, m25=%e, m26=%e, m27=%e; n0=%e, n1=%e, n2=%e, n3=%e, n4=%e, n5=%e, n6=%e, n7=%e, n8=%e, n9=%e, n10=%e, n11=%e, n12=%e, n13=%e, n14=%e, n15=%e, n16=%e, n17=%e, n18=%e, n19=%e, n20=%e, n21=%e, n22=%e, n23=%e, n24=%e, n25=%e, n26=%e, n27=%e; A0=%e, A1=%e, A2=%e, A3=%e, A4=%e, A5=%e; D0=%e, D1=%e, D2=%e, D3=%e', ...
               g_decArgo_doxy_202_204_302_sPreset, ...
               g_decArgo_doxy_202_204_302_pCoef1, ...
               g_decArgo_doxy_202_204_302_pCoef2, ...
               g_decArgo_doxy_202_204_302_pCoef3, ...
               g_decArgo_doxy_202_204_302_b0, ...
               g_decArgo_doxy_202_204_302_b1, ...
               g_decArgo_doxy_202_204_302_b2, ...
               g_decArgo_doxy_202_204_302_b3, ...
               g_decArgo_doxy_202_204_302_c0, ...
               tabDoxyCoef(1, 1:4), ...
               tabDoxyCoef(3, 1:28), ...
               tabDoxyCoef(4, 1:28), ...
               tabDoxyCoef(5, 1:28), ...
               g_decArgo_doxy_202_204_302_a0, ...
               g_decArgo_doxy_202_204_302_a1, ...
               g_decArgo_doxy_202_204_302_a2, ...
               g_decArgo_doxy_202_204_302_a3, ...
               g_decArgo_doxy_202_204_302_a4, ...
               g_decArgo_doxy_202_204_302_a5, ...
               g_decArgo_doxy_202_204_302_d0, ...
               g_decArgo_doxy_202_204_302_d1, ...
               g_decArgo_doxy_202_204_302_d2, ...
               g_decArgo_doxy_202_204_302_d3 ...
               );
            o_preCalibComment = 'see TD269 Operating manual oxygen optode 4330, 4835, 4831; see Processing Argo OXYGEN data at the DAC level, Version 2.2 (DOI: http://dx.doi.org/10.13155/39795)';

         case {'PPOX_DOXY'}
            % get calibration information
            if (isempty(g_decArgo_calibInfo) || ...
                  ~isfield(g_decArgo_calibInfo, 'OPTODE') || ...
                  ~isfield(g_decArgo_calibInfo.OPTODE, 'TabDoxyCoef'))
               fprintf('ERROR: Float #%d: inconsistent DOXY calibration information\n', ...
                  g_decArgo_floatNum);
               return
            end
            tabDoxyCoef = g_decArgo_calibInfo.OPTODE.TabDoxyCoef;
            % the size of the tabDoxyCoef should be: size(tabDoxyCoef) = 5 28 for the
            % Aanderaa standard calibration
            if (~isempty(find((size(tabDoxyCoef) == [5 28]) ~= 1, 1)))
               fprintf('ERROR: Float #%d: DOXY calibration coefficients are inconsistent\n', ...
                  g_decArgo_floatNum);
               return
            end

            o_param = 'PPOX_DOXY';
            o_paramSensor = 'OPTODE_DOXY';
            o_paramUnits = 'mbar';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'Phase_Pcorr=TPHASE_DOXY+Pcoef1*PRES/1000; CalPhase=PhaseCoef0+PhaseCoef1*Phase_Pcorr+PhaseCoef2*Phase_Pcorr^2+PhaseCoef3*Phase_Pcorr^3; deltaP=c0*TEMP_DOXY^m0*CalPhase^n0+c1*TEMP_DOXY^m1*CalPhase^n1+..+c27*TEMP_DOXY^m27*CalPhase^n27; AirSat=deltaP*100/[(1013.25-exp[52.57-6690.9/(TEMP_DOXY+273.15)-4.681*ln(TEMP_DOXY+273.15)])*0.20946]; ln(Cstar)=A0+A1*Ts+A2*Ts^2+A3*Ts^3+A4*Ts^4+A5*Ts^5; MOLAR_DOXY=Cstar*44.614*AirSat/100; Pcorr=1+((Pcoef2*TEMP_DOXY+Pcoef3)*PRES)/1000; MOLAR_DOXY=MOLAR_DOXY*Pcorr; pH2Osat=1013.25*exp[D0+D1*(100/(TEMP_DOXY+273.15))+D2*ln((TEMP_DOXY+273.15)/100)]; Tcorr=44.6596*exp[2.00907+3.22014*Ts+4.05010*Ts^2+4.94457*Ts^3-2.56847e-1*Ts^4+3.88767*Ts^5]; Ts=ln[(298.15-TEMP_DOXY)/(273.15+TEMP_DOXY)]; PPOX_DOXY=MOLAR_DOXY*(0.20946*(1013.25-pH2Osat))/Tcorr*exp[0.317*PRES/(8.314*(TEMP_DOXY+273.15))]';
            o_preCalibCoef = sprintf('Pcoef1=%e, Pcoef2=%e, Pcoef3=%e; PhaseCoef0=%e, PhaseCoef1=%e, PhaseCoef2=%e, PhaseCoef3=%e; c0=%e, c1=%e, c2=%e, c3=%e, c4=%e, c5=%e, c6=%e, c7=%e, c8=%e, c9=%e, c10=%e, c11=%e, c12=%e, c13=%e, c14=%e, c15=%e, c16=%e, c17=%e, c18=%e, c19=%e, c20=%e, c21=%e, c22=%e, c23=%e, c24=%e, c25=%e, c26=%e, c27=%e; m0=%e, m1=%e, m2=%e, m3=%e, m4=%e, m5=%e, m6=%e, m7=%e, m8=%e, m9=%e, m10=%e, m11=%e, m12=%e, m13=%e, m14=%e, m15=%e, m16=%e, m17=%e, m18=%e, m19=%e, m20=%e, m21=%e, m22=%e, m23=%e, m24=%e, m25=%e, m26=%e, m27=%e; n0=%e, n1=%e, n2=%e, n3=%e, n4=%e, n5=%e, n6=%e, n7=%e, n8=%e, n9=%e, n10=%e, n11=%e, n12=%e, n13=%e, n14=%e, n15=%e, n16=%e, n17=%e, n18=%e, n19=%e, n20=%e, n21=%e, n22=%e, n23=%e, n24=%e, n25=%e, n26=%e, n27=%e; A0=%e, A1=%e, A2=%e, A3=%e, A4=%e, A5=%e; D0=%e, D1=%e, D2=%e', ...
               g_decArgo_doxy_202_204_302_pCoef1, ...
               g_decArgo_doxy_202_204_302_pCoef2, ...
               g_decArgo_doxy_202_204_302_pCoef3, ...
               tabDoxyCoef(1, 1:4), ...
               tabDoxyCoef(3, 1:28), ...
               tabDoxyCoef(4, 1:28), ...
               tabDoxyCoef(5, 1:28), ...
               g_decArgo_doxy_202_204_302_a0, ...
               g_decArgo_doxy_202_204_302_a1, ...
               g_decArgo_doxy_202_204_302_a2, ...
               g_decArgo_doxy_202_204_302_a3, ...
               g_decArgo_doxy_202_204_302_a4, ...
               g_decArgo_doxy_202_204_302_a5, ...
               g_decArgo_doxy_202_204_302_d0, ...
               g_decArgo_doxy_202_204_302_d1, ...
               g_decArgo_doxy_202_204_302_d2 ...
               );
            o_preCalibComment = 'see TD269 Operating manual oxygen optode 4330, 4835, 4831; see Processing Argo OXYGEN data at the DAC level, Version 2.2 (DOI: http://dx.doi.org/10.13155/39795)';
      end

   case {1114}
      % CASE_202_204_303
      switch (a_paramName)

         case {'TEMP_DOXY'} % CASE_202_102_001

            % get calibration information
            tabDoxyTempCoef = [];
            if (~isempty(g_decArgo_calibInfo) && ...
                  isfield(g_decArgo_calibInfo, 'OPTODE') && ...
                  isfield(g_decArgo_calibInfo.OPTODE, 'TabDoxyTempCoef'))
               tabDoxyTempCoef = g_decArgo_calibInfo.OPTODE.TabDoxyTempCoef;
            end

            o_param = 'TEMP_DOXY';
            o_paramSensor = 'OPTODE_DOXY';
            o_paramUnits = 'degC';
            o_paramAccuracy = '0.03 degC';
            o_paramResolution = '0.01 degC';
            o_preCalibEq = 'TEMP_DOXY=T0+T1*TEMP_VOLTAGE_DOXY+T2*TEMP_VOLTAGE_DOXY^2+T3*TEMP_VOLTAGE_DOXY^3+T4*TEMP_VOLTAGE_DOXY^4+T5*TEMP_VOLTAGE_DOXY^5; with TEMP_VOLTAGE_DOXY=voltage from thermistor bridge (mV)';
            if (isempty(tabDoxyTempCoef))
               o_preCalibCoef = 'T0=not available; T1=not available; T2=not available; T3=not available; T4=not available; T5=not available';
            else
               o_preCalibCoef = sprintf('T0=%e; T1=%e; T2=%e; T3=%e; T4=%e; T5=%e', ...
                  tabDoxyTempCoef(1, 1:6));
            end
            o_preCalibComment = 'optode temperature, see TD269 Operating manual oxygen optode 4330, 4835, 4831';

         case {'TPHASE_DOXY'}
            o_param = 'TPHASE_DOXY';
            o_paramSensor = 'OPTODE_DOXY';
            o_paramUnits = 'degree';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'none';
            o_preCalibCoef = 'none';
            o_preCalibComment = 'Phase measurement with blue excitation light; see TD269 Operating manual oxygen optode 4330, 4835, 4831';

         case {'C2PHASE_DOXY'}
            o_param = 'C2PHASE_DOXY';
            o_paramSensor = 'OPTODE_DOXY';
            o_paramUnits = 'degree';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'none';
            o_preCalibCoef = 'none';
            o_preCalibComment = 'Phase measurement with red excitation light; see TD269 Operating manual oxygen optode 4330, 4835, 4831';

         case {'DOXY'}
            % get calibration information
            if (isempty(g_decArgo_calibInfo) || ...
                  ~isfield(g_decArgo_calibInfo, 'OPTODE') || ...
                  ~isfield(g_decArgo_calibInfo.OPTODE, 'TabDoxyCoef'))
               fprintf('ERROR: Float #%d: inconsistent DOXY calibration information\n', ...
                  g_decArgo_floatNum);
               return
            end
            tabDoxyCoef = g_decArgo_calibInfo.OPTODE.TabDoxyCoef;
            % the size of the tabDoxyCoef should be: size(tabDoxyCoef) = 6 28 for the
            % Aanderaa standard calibration + an additional two-point adjustment
            if (~isempty(find((size(tabDoxyCoef) == [6 28]) ~= 1, 1)))
               fprintf('ERROR: Float #%d: DOXY calibration coefficients are inconsistent - DOXY data set to fill value in ''%c'' profile of OPTODE sensor\n', ...
                  g_decArgo_floatNum);
               return
            end

            o_param = 'DOXY';
            o_paramSensor = 'OPTODE_DOXY';
            o_paramUnits = 'umol/kg';
            o_paramAccuracy = '8 umol/kg or 10%';
            o_paramResolution = '1 umol/kg';
            o_preCalibEq = 'TPHASE_DOXY=C1PHASE_DOXY-C2PHASE_DOXY; Phase_Pcorr=TPHASE_DOXY+Pcoef1*PRES/1000; CalPhase=PhaseCoef0+PhaseCoef1*Phase_Pcorr+PhaseCoef2*Phase_Pcorr^2+PhaseCoef3*Phase_Pcorr^3; deltaP=c0*TEMP^m0*CalPhase^n0+c1*TEMP^m1*CalPhase^n1+..+c27*TEMP^m27*CalPhase^n27; AirSat=deltaP*100/[(1013.25-exp[52.57-6690.9/(TEMP+273.15)-4.681*ln(TEMP+273.15)])*0.20946]; MOLAR_DOXY=Cstar*44.614*AirSat/100; ln(Cstar)=A0+A1*Ts+A2*Ts^2+A3*Ts^3+A4*Ts^4+A5*Ts^5; Ts=ln[(298.15-TEMP)/(273.15+TEMP)]; MOLAR_DOXY=ConcCoef0+ConcCoef1*MOLAR_DOXY; O2=MOLAR_DOXY*Scorr*Pcorr; Scorr=A*exp[PSAL*(B0+B1*Ts+B2*Ts^2+B3*Ts^3)+C0*PSAL^2]; A=[(1013.25-pH2O(TEMP,Spreset))/(1013.25-pH2O(TEMP,PSAL))]; pH2O(TEMP,S)=1013.25*exp[D0+D1*(100/(TEMP+273.15))+D2*ln((TEMP+273.15)/100)+D3*S]; Pcorr=1+((Pcoef2*TEMP+Pcoef3)*PRES)/1000; DOXY=O2/rho, where rho is the potential density [kg/L] calculated from CTD data';
            o_preCalibCoef = sprintf('Spreset=%e; Pcoef1=%e, Pcoef2=%e, Pcoef3=%e; B0=%e, B1=%e, B2=%e, B3=%e; C0=%e; PhaseCoef0=%e, PhaseCoef1=%e, PhaseCoef2=%e, PhaseCoef3=%e; c0=%e, c1=%e, c2=%e, c3=%e, c4=%e, c5=%e, c6=%e, c7=%e, c8=%e, c9=%e, c10=%e, c11=%e, c12=%e, c13=%e, c14=%e, c15=%e, c16=%e, c17=%e, c18=%e, c19=%e, c20=%e, c21=%e, c22=%e, c23=%e, c24=%e, c25=%e, c26=%e, c27=%e; m0=%e, m1=%e, m2=%e, m3=%e, m4=%e, m5=%e, m6=%e, m7=%e, m8=%e, m9=%e, m10=%e, m11=%e, m12=%e, m13=%e, m14=%e, m15=%e, m16=%e, m17=%e, m18=%e, m19=%e, m20=%e, m21=%e, m22=%e, m23=%e, m24=%e, m25=%e, m26=%e, m27=%e; n0=%e, n1=%e, n2=%e, n3=%e, n4=%e, n5=%e, n6=%e, n7=%e, n8=%e, n9=%e, n10=%e, n11=%e, n12=%e, n13=%e, n14=%e, n15=%e, n16=%e, n17=%e, n18=%e, n19=%e, n20=%e, n21=%e, n22=%e, n23=%e, n24=%e, n25=%e, n26=%e, n27=%e; ConcCoef0=%e, ConcCoef1=%e; A0=%e, A1=%e, A2=%e, A3=%e, A4=%e, A5=%e; D0=%e, D1=%e, D2=%e, D3=%e', ...
               g_decArgo_doxy_202_204_303_sPreset, ...
               g_decArgo_doxy_202_204_303_pCoef1, ...
               g_decArgo_doxy_202_204_303_pCoef2, ...
               g_decArgo_doxy_202_204_303_pCoef3, ...
               g_decArgo_doxy_202_204_303_b0, ...
               g_decArgo_doxy_202_204_303_b1, ...
               g_decArgo_doxy_202_204_303_b2, ...
               g_decArgo_doxy_202_204_303_b3, ...
               g_decArgo_doxy_202_204_303_c0, ...
               tabDoxyCoef(1, 1:4), ...
               tabDoxyCoef(3, 1:28), ...
               tabDoxyCoef(4, 1:28), ...
               tabDoxyCoef(5, 1:28), ...
               tabDoxyCoef(6, 1:2), ...
               g_decArgo_doxy_202_204_303_a0, ...
               g_decArgo_doxy_202_204_303_a1, ...
               g_decArgo_doxy_202_204_303_a2, ...
               g_decArgo_doxy_202_204_303_a3, ...
               g_decArgo_doxy_202_204_303_a4, ...
               g_decArgo_doxy_202_204_303_a5, ...
               g_decArgo_doxy_202_204_303_d0, ...
               g_decArgo_doxy_202_204_303_d1, ...
               g_decArgo_doxy_202_204_303_d2, ...
               g_decArgo_doxy_202_204_303_d3 ...
               );
            o_preCalibComment = 'see TD269 Operating manual oxygen optode 4330, 4835, 4831; see Processing Argo OXYGEN data at the DAC level, Version 2.2 (DOI: http://dx.doi.org/10.13155/39795)';

         case {'PPOX_DOXY'}
            % get calibration information
            if (isempty(g_decArgo_calibInfo) || ...
                  ~isfield(g_decArgo_calibInfo, 'OPTODE') || ...
                  ~isfield(g_decArgo_calibInfo.OPTODE, 'TabDoxyCoef'))
               fprintf('ERROR: Float #%d: inconsistent DOXY calibration information\n', ...
                  g_decArgo_floatNum);
               return
            end
            tabDoxyCoef = g_decArgo_calibInfo.OPTODE.TabDoxyCoef;
            % the size of the tabDoxyCoef should be: size(tabDoxyCoef) = 6 28 for the
            % Aanderaa standard calibration + an additional two-point adjustment
            if (~isempty(find((size(tabDoxyCoef) == [6 28]) ~= 1, 1)))
               fprintf('ERROR: Float #%d: DOXY calibration coefficients are inconsistent - DOXY data set to fill value in ''%c'' profile of OPTODE sensor\n', ...
                  g_decArgo_floatNum);
               return
            end

            o_param = 'PPOX_DOXY';
            o_paramSensor = 'OPTODE_DOXY';
            o_paramUnits = 'mbar';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'TPHASE_DOXY=C1PHASE_DOXY-C2PHASE_DOXY; Phase_Pcorr=TPHASE_DOXY+Pcoef1*PRES/1000; CalPhase=PhaseCoef0+PhaseCoef1*Phase_Pcorr+PhaseCoef2*Phase_Pcorr^2+PhaseCoef3*Phase_Pcorr^3; deltaP=c0*TEMP^m0*CalPhase^n0+c1*TEMP^m1*CalPhase^n1+..+c27*TEMP^m27*CalPhase^n27; AirSat=deltaP*100/[(1013.25-exp[52.57-6690.9/(TEMP+273.15)-4.681*ln(TEMP+273.15)])*0.20946]; MOLAR_DOXY=Cstar*44.614*AirSat/100; ln(Cstar)=A0+A1*Ts+A2*Ts^2+A3*Ts^3+A4*Ts^4+A5*Ts^5; MOLAR_DOXY=ConcCoef0+ConcCoef1*MOLAR_DOXY; Pcorr=1+((Pcoef2*TEMP+Pcoef3)*PRES)/1000; MOLAR_DOXY=MOLAR_DOXY*Pcorr; pH2Osat=1013.25*exp[D0+D1*(100/(TEMP+273.15))+D2*ln((TEMP+273.15)/100)]; Tcorr=44.6596*exp[2.00907+3.22014*Ts+4.05010*Ts^2+4.94457*Ts^3-2.56847e-1*Ts^4+3.88767*Ts^5]; Ts=ln[(298.15-TEMP)/(273.15+TEMP)]; PPOX_DOXY=MOLAR_DOXY*(0.20946*(1013.25-pH2Osat))/Tcorr*exp[0.317*PRES/(8.314*(TEMP+273.15))]';
            o_preCalibCoef = sprintf('Spreset=%e; Pcoef1=%e, Pcoef2=%e, Pcoef3=%e; PhaseCoef0=%e, PhaseCoef1=%e, PhaseCoef2=%e, PhaseCoef3=%e; c0=%e, c1=%e, c2=%e, c3=%e, c4=%e, c5=%e, c6=%e, c7=%e, c8=%e, c9=%e, c10=%e, c11=%e, c12=%e, c13=%e, c14=%e, c15=%e, c16=%e, c17=%e, c18=%e, c19=%e, c20=%e, c21=%e, c22=%e, c23=%e, c24=%e, c25=%e, c26=%e, c27=%e; m0=%e, m1=%e, m2=%e, m3=%e, m4=%e, m5=%e, m6=%e, m7=%e, m8=%e, m9=%e, m10=%e, m11=%e, m12=%e, m13=%e, m14=%e, m15=%e, m16=%e, m17=%e, m18=%e, m19=%e, m20=%e, m21=%e, m22=%e, m23=%e, m24=%e, m25=%e, m26=%e, m27=%e; n0=%e, n1=%e, n2=%e, n3=%e, n4=%e, n5=%e, n6=%e, n7=%e, n8=%e, n9=%e, n10=%e, n11=%e, n12=%e, n13=%e, n14=%e, n15=%e, n16=%e, n17=%e, n18=%e, n19=%e, n20=%e, n21=%e, n22=%e, n23=%e, n24=%e, n25=%e, n26=%e, n27=%e; ConcCoef0=%e, ConcCoef1=%e; A0=%e, A1=%e, A2=%e, A3=%e, A4=%e, A5=%e; D0=%e, D1=%e, D2=%e', ...
               g_decArgo_doxy_202_204_303_sPreset, ...
               g_decArgo_doxy_202_204_303_pCoef1, ...
               g_decArgo_doxy_202_204_303_pCoef2, ...
               g_decArgo_doxy_202_204_303_pCoef3, ...
               tabDoxyCoef(1, 1:4), ...
               tabDoxyCoef(3, 1:28), ...
               tabDoxyCoef(4, 1:28), ...
               tabDoxyCoef(5, 1:28), ...
               tabDoxyCoef(6, 1:2), ...
               g_decArgo_doxy_202_204_303_a0, ...
               g_decArgo_doxy_202_204_303_a1, ...
               g_decArgo_doxy_202_204_303_a2, ...
               g_decArgo_doxy_202_204_303_a3, ...
               g_decArgo_doxy_202_204_303_a4, ...
               g_decArgo_doxy_202_204_303_a5, ...
               g_decArgo_doxy_202_204_303_d0, ...
               g_decArgo_doxy_202_204_303_d1, ...
               g_decArgo_doxy_202_204_303_d2 ...
               );
            o_preCalibComment = 'see TD269 Operating manual oxygen optode 4330, 4835, 4831; see Processing Argo OXYGEN data at the DAC level, Version 2.2 (DOI: http://dx.doi.org/10.13155/39795)';
      end

   case {1201}
      % CASE_202_204_304 for AANDERAA
      % CASE_103_208_307 for SBE
      switch (a_paramName)

         case {'TEMP_DOXY'} % CASE_202_102_001

            % get calibration information
            tabDoxyTempCoef = [];
            if (~isempty(g_decArgo_calibInfo) && ...
                  isfield(g_decArgo_calibInfo, 'OPTODE') && ...
                  isfield(g_decArgo_calibInfo.OPTODE, 'TabDoxyTempCoef'))
               tabDoxyTempCoef = g_decArgo_calibInfo.OPTODE.TabDoxyTempCoef;
            end

            o_param = 'TEMP_DOXY';
            o_paramSensor = 'OPTODE_DOXY';
            o_paramUnits = 'degC';
            o_paramAccuracy = '0.03 degC';
            o_paramResolution = '0.01 degC';
            o_preCalibEq = 'TEMP_DOXY=T0+T1*TEMP_VOLTAGE_DOXY+T2*TEMP_VOLTAGE_DOXY^2+T3*TEMP_VOLTAGE_DOXY^3+T4*TEMP_VOLTAGE_DOXY^4+T5*TEMP_VOLTAGE_DOXY^5; with TEMP_VOLTAGE_DOXY=voltage from thermistor bridge (mV)';
            if (isempty(tabDoxyTempCoef))
               o_preCalibCoef = 'T0=not available; T1=not available; T2=not available; T3=not available; T4=not available; T5=not available';
            else
               o_preCalibCoef = sprintf('T0=%e; T1=%e; T2=%e; T3=%e; T4=%e; T5=%e', ...
                  tabDoxyTempCoef(1, 1:6));
            end
            o_preCalibComment = 'optode temperature, see TD269 Operating manual oxygen optode 4330, 4835, 4831';

            % CASE_202_204_304 for AANDERAA

         case {'TPHASE_DOXY'}
            o_param = 'TPHASE_DOXY';
            o_paramSensor = 'OPTODE_DOXY';
            o_paramUnits = 'degree';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'none';
            o_preCalibCoef = 'none';
            o_preCalibComment = 'Phase measurement with blue excitation light; see TD269 Operating manual oxygen optode 4330, 4835, 4831';

         case {'RPHASE_DOXY'}
            o_param = 'RPHASE_DOXY';
            o_paramSensor = 'OPTODE_DOXY';
            o_paramUnits = 'degree';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'none';
            o_preCalibCoef = 'none';
            o_preCalibComment = 'Phase measurement with red excitation light; see TD269 Operating manual oxygen optode 4330, 4835, 4831';

         case {'DOXY'}
            % get calibration information
            if (isempty(g_decArgo_calibInfo) || ...
                  ~isfield(g_decArgo_calibInfo, 'OPTODE') || ...
                  ~isfield(g_decArgo_calibInfo.OPTODE, 'TabDoxyCoef'))
               fprintf('ERROR: Float #%d: inconsistent DOXY calibration information\n', ...
                  g_decArgo_floatNum);
               return
            end
            tabDoxyCoef = g_decArgo_calibInfo.OPTODE.TabDoxyCoef;
            % the size of the tabDoxyCoef should be: size(tabDoxyCoef) = 2 7
            if (~isempty(find((size(tabDoxyCoef) == [2 7]) ~= 1, 1)))
               fprintf('ERROR: Float #%d: DOXY calibration coefficients are inconsistent\n', ...
                  g_decArgo_floatNum);
               return
            end

            o_param = 'DOXY';
            o_paramSensor = 'OPTODE_DOXY';
            o_paramUnits = 'umol/kg';
            o_paramAccuracy = '8 umol/kg or 10%';
            o_paramResolution = '1 umol/kg';
            o_preCalibEq = 'Phase_Pcorr=TPHASE_DOXY+Pcoef1*PRES/1000; CalPhase=PhaseCoef0+PhaseCoef1*Phase_Pcorr+PhaseCoef2*Phase_Pcorr^2+PhaseCoef3*Phase_Pcorr^3; MOLAR_DOXY=[((c3+c4*TEMP_DOXY)/(c5+c6*CalPhase))-1]/Ksv; Ksv=c0+c1*TEMP_DOXY+c2*TEMP_DOXY^2; O2=MOLAR_DOXY*Scorr*Pcorr; Scorr=A*exp[PSAL*(B0+B1*Ts+B2*Ts^2+B3*Ts^3)+C0*PSAL^2]; A=[(1013.25-pH2O(TEMP,Spreset))/(1013.25-pH2O(TEMP,PSAL))]; pH2O(TEMP,S)=1013.25*exp[D0+D1*(100/(TEMP+273.15))+D2*ln((TEMP+273.15)/100)+D3*S]; Pcorr=1+((Pcoef2*TEMP+Pcoef3)*PRES)/1000; Ts=ln[(298.15-TEMP)/(273.15+TEMP)]; DOXY=O2/rho, where rho is the potential density [kg/L] calculated from CTD data';
            o_preCalibCoef = sprintf('Spreset=%e; Pcoef1=%e, Pcoef2=%e, Pcoef3=%e; B0=%e, B1=%e, B2=%e, B3=%e; C0=%e; PhaseCoef0=%e, PhaseCoef1=%e, PhaseCoef2=%e, PhaseCoef3=%e; c0=%e, c1=%e, c2=%e, c3=%e, c4=%e, c5=%e, c6=%e; D0=%e, D1=%e, D2=%e, D3=%e', ...
               g_decArgo_doxy_202_204_304_sPreset, ...
               g_decArgo_doxy_202_204_304_pCoef1, ...
               g_decArgo_doxy_202_204_304_pCoef2, ...
               g_decArgo_doxy_202_204_304_pCoef3, ...
               g_decArgo_doxy_202_204_304_b0, ...
               g_decArgo_doxy_202_204_304_b1, ...
               g_decArgo_doxy_202_204_304_b2, ...
               g_decArgo_doxy_202_204_304_b3, ...
               g_decArgo_doxy_202_204_304_c0, ...
               tabDoxyCoef(1, 1:4), ...
               tabDoxyCoef(2, 1:7), ...
               g_decArgo_doxy_202_204_304_d0, ...
               g_decArgo_doxy_202_204_304_d1, ...
               g_decArgo_doxy_202_204_304_d2, ...
               g_decArgo_doxy_202_204_304_d3 ...
               );
            o_preCalibComment = 'see TD269 Operating manual oxygen optode 4330, 4835, 4831; see Processing Argo OXYGEN data at the DAC level, Version 2.2 (DOI: http://dx.doi.org/10.13155/39795)';

         case {'PPOX_DOXY'}
            % get calibration information
            if (isempty(g_decArgo_calibInfo) || ...
                  ~isfield(g_decArgo_calibInfo, 'OPTODE') || ...
                  ~isfield(g_decArgo_calibInfo.OPTODE, 'TabDoxyCoef'))
               fprintf('ERROR: Float #%d: inconsistent DOXY calibration information\n', ...
                  g_decArgo_floatNum);
               return
            end
            tabDoxyCoef = g_decArgo_calibInfo.OPTODE.TabDoxyCoef;
            % the size of the tabDoxyCoef should be: size(tabDoxyCoef) = 2 7
            if (~isempty(find((size(tabDoxyCoef) == [2 7]) ~= 1, 1)))
               fprintf('ERROR: Float #%d: DOXY calibration coefficients are inconsistent\n', ...
                  g_decArgo_floatNum);
               return
            end

            o_param = 'PPOX_DOXY';
            o_paramSensor = 'OPTODE_DOXY';
            o_paramUnits = 'mbar';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'Phase_Pcorr=TPHASE_DOXY+Pcoef1*PRES/1000; CalPhase=PhaseCoef0+PhaseCoef1*Phase_Pcorr+PhaseCoef2*Phase_Pcorr^2+PhaseCoef3*Phase_Pcorr^3; Ksv=c0+c1*TEMP_DOXY+c2*TEMP_DOXY^2; MOLAR_DOXY=[((c3+c4*TEMP_DOXY)/(c5+c6*CalPhase))-1]/Ksv; Pcorr=1+((Pcoef2*TEMP+Pcoef3)*PRES)/1000; MOLAR_DOXY=MOLAR_DOXY*Pcorr; pH2Osat=1013.25*exp[D0+D1*(100/(TEMP+273.15))+D2*ln((TEMP+273.15)/100)]; Tcorr=44.6596*exp[2.00907+3.22014*Ts+4.05010*Ts^2+4.94457*Ts^3-2.56847e-1*Ts^4+3.88767*Ts^5]; Ts=ln[(298.15-TEMP)/(273.15+TEMP)]; PPOX_DOXY=MOLAR_DOXY*(0.20946*(1013.25-pH2Osat))/Tcorr*exp[0.317*PRES/(8.314*(TEMP+273.15))]';
            o_preCalibCoef = sprintf('Pcoef1=%e, Pcoef2=%e, Pcoef3=%e; PhaseCoef0=%e, PhaseCoef1=%e, PhaseCoef2=%e, PhaseCoef3=%e; c0=%e, c1=%e, c2=%e, c3=%e, c4=%e, c5=%e, c6=%e; D0=%e, D1=%e, D2=%e', ...
               g_decArgo_doxy_202_204_304_pCoef1, ...
               g_decArgo_doxy_202_204_304_pCoef2, ...
               g_decArgo_doxy_202_204_304_pCoef3, ...
               tabDoxyCoef(1, 1:4), ...
               tabDoxyCoef(2, 1:7), ...
               g_decArgo_doxy_202_204_304_d0, ...
               g_decArgo_doxy_202_204_304_d1, ...
               g_decArgo_doxy_202_204_304_d2 ...
               );
            o_preCalibComment = 'see TD269 Operating manual oxygen optode 4330, 4835, 4831; see Processing Argo OXYGEN data at the DAC level, Version 2.2 (DOI: http://dx.doi.org/10.13155/39795)';

         case {'TEMP_DOXY_2'} % CASE_103_102_001
            o_param = 'TEMP_DOXY_2';
            o_paramSensor = 'OPTODE_DOXY_2';
            o_paramUnits = 'degC';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'TEMP_DOXY_2=1/(TA0+TA1*L+TA2*L^2+TA3*L^3)-273.15; L=ln(100000*TEMP_VOLTAGE_DOXY/(3.3-TEMP_VOLTAGE_DOXY)); TEMP_VOLTAGE_DOXY is the thermistor voltage in volts';
            o_preCalibCoef = 'TA0=not available; TA1=not available; TA2=not available; TA3=not available';
            o_preCalibComment = 'optode temperature, see SBE63 User’s Manual (manual version #007, 10/28/13)';

            % CASE_103_208_307 for SBE

         case {'PHASE_DELAY_DOXY_2'}
            o_param = 'PHASE_DELAY_DOXY_2';
            o_paramSensor = 'OPTODE_DOXY_2';
            o_paramUnits = 'usec';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'none';
            o_preCalibCoef = 'none';
            o_preCalibComment = 'output phase delay';

         case {'DOXY_2'}
            % get calibration information
            if (isempty(g_decArgo_calibInfo) || ...
                  ~isfield(g_decArgo_calibInfo, 'OPTODE') || ...
                  ~isfield(g_decArgo_calibInfo.OPTODE, 'SbeTabDoxyCoef'))
               fprintf('ERROR: Float #%d: inconsistent DOXY calibration information\n', ...
                  g_decArgo_floatNum);
               return
            end
            tabDoxyCoef = g_decArgo_calibInfo.OPTODE.SbeTabDoxyCoef;
            % the size of the tabDoxyCoef should be: size(tabDoxyCoef) = 1 9
            if (~isempty(find((size(tabDoxyCoef) == [1 9]) ~= 1, 1)))
               fprintf('ERROR: Float #%d: DOXY calibration coefficients are inconsistent - DOXY data set to fill value in ''%c'' profile of OPTODE sensor\n', ...
                  g_decArgo_floatNum);
               return
            end

            o_param = 'DOXY_2';
            o_paramSensor = 'OPTODE_DOXY_2';
            o_paramUnits = 'umol/kg';
            o_paramAccuracy = '3 umol/kg or 2%';
            o_paramResolution = '0.2 umol/kg';
            o_preCalibEq = 'V=(PHASE_DELAY_DOXY+Pcoef1*PRES/1000)/39.457071; Ksv=C0+C1*TEMP_DOXY_2+C2*TEMP_DOXY_2^2; MLPL_DOXY=[(A0+A1*TEMP_DOXY_2+A2*V^2)/(B0+B1*V)-1]/Ksv; O2=MLPL_DOXY*Scorr*Pcorr; Scorr=A*exp[PSAL*(SolB0+SolB1*TS+SolB2*TS^2+SolB3*TS^3)+SolC0*PSAL^2]; A=[(1013.25-pH2O(TEMP,Spreset))/(1013.25-pH2O(TEMP,PSAL))]; pH2O(TEMP,S)=1013.25*exp[D0+D1*(100/(TEMP+273.15))+D2*ln((TEMP+273.15)/100)+D3*S]; Pcorr=1+((Pcoef2*TEMP+Pcoef3)*PRES)/1000; TS=ln[(298.15–TEMP)/(273.15+TEMP)]; DOXY_2[umol/kg]=44.6596*O2/rho, where rho is the potential density [kg/L] calculated from CTD data';
            o_preCalibCoef = sprintf('Pcoef1=%e, Pcoef2=%e, Pcoef3=%e; A0=%e, A1=%e, A2=%e; B0=%e, B1=%e; C0=%e, C1=%e, C2=%e; Spreset=%e; D0=%e, D1=%e, D2=%e, D3=%e; SolB0=%e, SolB1=%e, SolB2=%e, SolB3=%e; SolC0=%e', ...
               g_decArgo_doxy_103_208_307_pCoef1, ...
               g_decArgo_doxy_103_208_307_pCoef2, ...
               g_decArgo_doxy_103_208_307_pCoef3, ...
               tabDoxyCoef(1, 1:8), ...
               g_decArgo_doxy_103_208_307_sPreset, ...
               g_decArgo_doxy_103_208_307_d0, ...
               g_decArgo_doxy_103_208_307_d1, ...
               g_decArgo_doxy_103_208_307_d2, ...
               g_decArgo_doxy_103_208_307_d3, ...
               g_decArgo_doxy_103_208_307_solB0, ...
               g_decArgo_doxy_103_208_307_solB1, ...
               g_decArgo_doxy_103_208_307_solB2, ...
               g_decArgo_doxy_103_208_307_solB3, ...
               g_decArgo_doxy_103_208_307_solC0 ...
               );
            o_preCalibComment = 'see SBE63 User’s Manual (manual version #007, 10/28/13); see Processing Argo OXYGEN data at the DAC level, Version 2.2 (DOI: http://dx.doi.org/10.13155/39795)';
      end
end

switch (a_paramName)

   case {'TEMP_DOXY_STD'}
      o_param = 'TEMP_DOXY_STD';
      o_paramSensor = 'OPTODE_DOXY';
      o_paramUnits = 'degC';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'TEMP_DOXY_MED'}
      o_param = 'TEMP_DOXY_MED';
      o_paramSensor = 'OPTODE_DOXY';
      o_paramUnits = 'degC';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'C1PHASE_DOXY_STD'}
      o_param = 'C1PHASE_DOXY_STD';
      o_paramSensor = 'OPTODE_DOXY';
      o_paramUnits = 'degree';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'C1PHASE_DOXY_MED'}
      o_param = 'C1PHASE_DOXY_MED';
      o_paramSensor = 'OPTODE_DOXY';
      o_paramUnits = 'degree';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'C2PHASE_DOXY_STD'}
      o_param = 'C2PHASE_DOXY_STD';
      o_paramSensor = 'OPTODE_DOXY';
      o_paramUnits = 'degree';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'C2PHASE_DOXY_MED'}
      o_param = 'C2PHASE_DOXY_MED';
      o_paramSensor = 'OPTODE_DOXY';
      o_paramUnits = 'degree';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'DPHASE_DOXY_STD'}
      o_param = 'DPHASE_DOXY_STD';
      o_paramSensor = 'OPTODE_DOXY';
      o_paramUnits = 'degree';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'DPHASE_DOXY_MED'}
      o_param = 'DPHASE_DOXY_MED';
      o_paramSensor = 'OPTODE_DOXY';
      o_paramUnits = 'degree';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

end

return

% ------------------------------------------------------------------------------
% Update parameter list for radiometry associated parameters.
%
% SYNTAX :
%  [o_metaData] = update_parameter_list_radiometry(a_metaData, a_decoderId)
%
% INPUT PARAMETERS :
%   a_metaData  : input meta-data to be updated
%   a_decoderId : float decoder Id
%
% OUTPUT PARAMETERS :
%   o_metaData : output updated meta-data
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   03/27/2017 - RNU - creation
% ------------------------------------------------------------------------------
function [o_metaData] = update_parameter_list_radiometry(a_metaData, a_decoderId)

% output parameters initialization
o_metaData = a_metaData;

% current float WMO number
global g_decArgo_floatNum;

% arrays to store decoded calibration coefficient
global g_decArgo_calibInfo;

% parameter added "on the fly" to meta-data file
global g_decArgo_addParamListRadiometry;

% sensor list
global g_decArgo_sensorMountedOnFloat;


paramList = [];
switch (a_decoderId)
   case {105, 106, 107, 108, 109, 110, 111, 112, 113, 114, 115, 116, ...
         121, 122, 123, 124, 125, 126, 127, 128, 129, 132, 135, 136, 137, 141, 142, 143}
      if (~isempty(g_decArgo_sensorMountedOnFloat) && ismember('OCR', g_decArgo_sensorMountedOnFloat))
         paramList = [ ...
            {'RAW_DOWNWELLING_IRRADIANCE380'} ...
            {'RAW_DOWNWELLING_IRRADIANCE412'} ...
            {'RAW_DOWNWELLING_IRRADIANCE490'} ...
            {'RAW_DOWNWELLING_PAR'} ...
            {'DOWN_IRRADIANCE380'} ...
            {'DOWN_IRRADIANCE412'} ...
            {'DOWN_IRRADIANCE490'} ...
            {'DOWNWELLING_PAR'} ...
            ];
      end
      if (~isempty(g_decArgo_sensorMountedOnFloat) && ismember('MPE', g_decArgo_sensorMountedOnFloat))
         paramList = [paramList ...
            {'VOLTAGE_DOWNWELLING_PAR'} ...
            {'TEMP_DOWNWELLING_PAR'} ...
            {'DOWNWELLING_PAR_2'} ...
            ];
      end
   case {130, 131}
      if (~isempty(g_decArgo_sensorMountedOnFloat) && ismember('OCR', g_decArgo_sensorMountedOnFloat))
         paramList = [ ...
            {'RAW_DOWNWELLING_IRRADIANCE412'} ...
            {'RAW_DOWNWELLING_IRRADIANCE443'} ...
            {'RAW_DOWNWELLING_IRRADIANCE490'} ...
            {'RAW_DOWNWELLING_IRRADIANCE665'} ...
            {'DOWN_IRRADIANCE412'} ...
            {'DOWN_IRRADIANCE443'} ...
            {'DOWN_IRRADIANCE490'} ...
            {'DOWN_IRRADIANCE665'} ...
            ];
      end
      if (~isempty(g_decArgo_sensorMountedOnFloat) && ismember('MPE', g_decArgo_sensorMountedOnFloat))
         paramList = [paramList ...
            {'VOLTAGE_DOWNWELLING_PAR'} ...
            {'TEMP_DOWNWELLING_PAR'} ...
            {'DOWNWELLING_PAR_2'} ...
            ];
      end
   case {133, 138, 139, 140, 144}
      if (~isempty(g_decArgo_sensorMountedOnFloat) && ismember('OCR', g_decArgo_sensorMountedOnFloat))
         paramList = [ ...
            {'RAW_DOWNWELLING_IRRADIANCE380'} ...
            {'RAW_DOWNWELLING_IRRADIANCE443'} ...
            {'RAW_DOWNWELLING_IRRADIANCE490'} ...
            {'RAW_DOWNWELLING_IRRADIANCE555'} ...
            {'DOWN_IRRADIANCE380'} ...
            {'DOWN_IRRADIANCE443'} ...
            {'DOWN_IRRADIANCE490'} ...
            {'DOWN_IRRADIANCE555'} ...
            ];
      end
      if (~isempty(g_decArgo_sensorMountedOnFloat) && ismember('MPE', g_decArgo_sensorMountedOnFloat))
         paramList = [paramList ...
            {'VOLTAGE_DOWNWELLING_PAR'} ...
            {'TEMP_DOWNWELLING_PAR'} ...
            {'DOWNWELLING_PAR_2'} ...
            ];
      end
   case {134}
      if (~isempty(g_decArgo_sensorMountedOnFloat) && ismember('OCR', g_decArgo_sensorMountedOnFloat))
         paramList = [ ...
            {'RAW_DOWNWELLING_IRRADIANCE443'} ...
            {'RAW_DOWNWELLING_IRRADIANCE490'} ...
            {'RAW_DOWNWELLING_IRRADIANCE555'} ...
            {'RAW_DOWNWELLING_PAR'} ...
            {'DOWN_IRRADIANCE443'} ...
            {'DOWN_IRRADIANCE490'} ...
            {'DOWN_IRRADIANCE555'} ...
            {'DOWNWELLING_PAR'} ...
            ];
      end
      if (~isempty(g_decArgo_sensorMountedOnFloat) && ismember('MPE', g_decArgo_sensorMountedOnFloat))
         paramList = [paramList ...
            {'VOLTAGE_DOWNWELLING_PAR'} ...
            {'TEMP_DOWNWELLING_PAR'} ...
            {'DOWNWELLING_PAR_2'} ...
            ];
      end
   case {1322, 1323, 1121, 1122, 1123, 1124, 1125, 1126, 1127, 1128, 1129, 1130, 1131, 1132}
      if (~isempty(g_decArgo_sensorMountedOnFloat) && ismember('OCR', g_decArgo_sensorMountedOnFloat))
         % for Apex APF11 floats, parameter names is defined from calibration
         % information
         if (~isempty(g_decArgo_calibInfo) && isfield(g_decArgo_calibInfo, 'OCR'))
            if (isfield(g_decArgo_calibInfo.OCR, 'A0Lambda380') && ...
                  isfield(g_decArgo_calibInfo.OCR, 'A1Lambda380') && ...
                  isfield(g_decArgo_calibInfo.OCR, 'LmLambda380') && ...
                  isfield(g_decArgo_calibInfo.OCR, 'A0Lambda412') && ...
                  isfield(g_decArgo_calibInfo.OCR, 'A1Lambda412') && ...
                  isfield(g_decArgo_calibInfo.OCR, 'LmLambda412') && ...
                  isfield(g_decArgo_calibInfo.OCR, 'A0Lambda490') && ...
                  isfield(g_decArgo_calibInfo.OCR, 'A1Lambda490') && ...
                  isfield(g_decArgo_calibInfo.OCR, 'LmLambda490') && ...
                  isfield(g_decArgo_calibInfo.OCR, 'A0PAR') && ...
                  isfield(g_decArgo_calibInfo.OCR, 'A1PAR') && ...
                  isfield(g_decArgo_calibInfo.OCR, 'LmPAR'))

               paramList = [ ...
                  {'DOWN_IRRADIANCE380'} ...
                  {'DOWN_IRRADIANCE412'} ...
                  {'DOWN_IRRADIANCE490'} ...
                  {'DOWNWELLING_PAR'} ...
                  ];

            elseif (isfield(g_decArgo_calibInfo.OCR, 'A0Lambda443') && ...
                  isfield(g_decArgo_calibInfo.OCR, 'A1Lambda443') && ...
                  isfield(g_decArgo_calibInfo.OCR, 'LmLambda443') && ...
                  isfield(g_decArgo_calibInfo.OCR, 'A0Lambda490') && ...
                  isfield(g_decArgo_calibInfo.OCR, 'A1Lambda490') && ...
                  isfield(g_decArgo_calibInfo.OCR, 'LmLambda490') && ...
                  isfield(g_decArgo_calibInfo.OCR, 'A0Lambda555') && ...
                  isfield(g_decArgo_calibInfo.OCR, 'A1Lambda555') && ...
                  isfield(g_decArgo_calibInfo.OCR, 'LmLambda555') && ...
                  isfield(g_decArgo_calibInfo.OCR, 'A0Lambda670') && ...
                  isfield(g_decArgo_calibInfo.OCR, 'A1Lambda670') && ...
                  isfield(g_decArgo_calibInfo.OCR, 'LmLambda670'))

               paramList = [ ...
                  {'DOWN_IRRADIANCE443'} ...
                  {'DOWN_IRRADIANCE490'} ...
                  {'DOWN_IRRADIANCE555'} ...
                  {'DOWN_IRRADIANCE670'} ...
                  ];

            elseif (isfield(g_decArgo_calibInfo.OCR, 'A0Lambda380') && ...
                  isfield(g_decArgo_calibInfo.OCR, 'A1Lambda380') && ...
                  isfield(g_decArgo_calibInfo.OCR, 'LmLambda380') && ...
                  isfield(g_decArgo_calibInfo.OCR, 'A0Lambda443') && ...
                  isfield(g_decArgo_calibInfo.OCR, 'A1Lambda443') && ...
                  isfield(g_decArgo_calibInfo.OCR, 'LmLambda443') && ...
                  isfield(g_decArgo_calibInfo.OCR, 'A0Lambda490') && ...
                  isfield(g_decArgo_calibInfo.OCR, 'A1Lambda490') && ...
                  isfield(g_decArgo_calibInfo.OCR, 'LmLambda490') && ...
                  isfield(g_decArgo_calibInfo.OCR, 'A0Lambda555') && ...
                  isfield(g_decArgo_calibInfo.OCR, 'A1Lambda555') && ...
                  isfield(g_decArgo_calibInfo.OCR, 'LmLambda555'))

               paramList = [ ...
                  {'DOWN_IRRADIANCE380'} ...
                  {'DOWN_IRRADIANCE443'} ...
                  {'DOWN_IRRADIANCE490'} ...
                  {'DOWN_IRRADIANCE555'} ...
                  ];

            else
               fprintf('ERROR: Float #%d: Found unexpected set of OCR calibration coefficients - cannot determine OCR parameters\n', ...
                  g_decArgo_floatNum);
               return
            end
         end
      end
end

if (~isempty(g_decArgo_addParamListRadiometry))
   paramList = [paramList g_decArgo_addParamListRadiometry];
end

% add parameter associated fields
o_metaData = generate_parameter_fields(a_metaData, paramList);

return

% ------------------------------------------------------------------------------
% Update meta-data for radiometry associated parameters.
%
% SYNTAX :
%  [o_param, o_paramSensor, o_paramUnits, o_paramAccuracy, o_paramResolution, ...
%    o_preCalibEq, o_preCalibCoef, o_preCalibComment] = get_meta_data_radiometry(a_paramName, a_decoderId)
%
% INPUT PARAMETERS :
%   a_paramName : input parameter to be updated
%   a_decoderId : float decoder Id
%
% OUTPUT PARAMETERS :
%   o_param           : output updated PARAMETER information
%   o_paramSensor     : output updated PARAMETER_SENSOR information
%   o_paramUnits      : output updated PARAMETER_UNITS information
%   o_paramAccuracy   : output updated PARAMETER_ACCURACY information
%   o_paramResolution : output updated PARAMETER_RESOLUTION information
%   o_preCalibEq      : output updated PREDEPLOYMENT_CALIB_EQUATION information
%   o_preCalibCoef    : output updated PREDEPLOYMENT_CALIB_COEFFICIENT information
%   o_preCalibComment : output updated PARAMETER_ACCURACY information
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   09/30/2016 - RNU - creation
% ------------------------------------------------------------------------------
function [o_param, o_paramSensor, o_paramUnits, o_paramAccuracy, o_paramResolution, ...
   o_preCalibEq, o_preCalibCoef, o_preCalibComment] = get_meta_data_radiometry(a_paramName, a_decoderId)

% output parameters initialization
o_param = '';
o_paramSensor = '';
o_paramUnits = '';
o_paramAccuracy = '';
o_paramResolution = '';
o_preCalibEq = '';
o_preCalibCoef = '';
o_preCalibComment = '';

% current float WMO number
global g_decArgo_floatNum;

% arrays to store calibration information
global g_decArgo_calibInfo;


switch (a_decoderId)
   case {105, 106, 107, 108, 109, 110, 111, 112, 113, 114, 115, 116, ...
         121, 122, 123, 124, 125, 126, 127, 128, 129, 130, 131, 132, 133, 134, ...
         135, 136, 137, 138, 139, 140, 141, 142, 143, 144, ...
         1322, 1323, 1121, 1122, 1123, 1124, 1125, 1126, 1127, 1128, 1129, 1130, 1131, 1132}
      switch (a_paramName)

         case {'RAW_DOWNWELLING_IRRADIANCE380'}
            o_param = 'RAW_DOWNWELLING_IRRADIANCE380';
            o_paramSensor = 'RADIOMETER_DOWN_IRR380';
            o_paramUnits = 'count';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'none';
            o_preCalibCoef = 'none';
            o_preCalibComment = 'Uncalibrated downwelling irradiance measurement at 380 nm';

         case {'RAW_DOWNWELLING_IRRADIANCE412'}
            o_param = 'RAW_DOWNWELLING_IRRADIANCE412';
            o_paramSensor = 'RADIOMETER_DOWN_IRR412';
            o_paramUnits = 'count';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'none';
            o_preCalibCoef = 'none';
            o_preCalibComment = 'Uncalibrated downwelling irradiance measurement at 412 nm';

         case {'RAW_DOWNWELLING_IRRADIANCE443'}
            o_param = 'RAW_DOWNWELLING_IRRADIANCE443';
            o_paramSensor = 'RADIOMETER_DOWN_IRR443';
            o_paramUnits = 'count';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'none';
            o_preCalibCoef = 'none';
            o_preCalibComment = 'Uncalibrated downwelling irradiance measurement at 443 nm';

         case {'RAW_DOWNWELLING_IRRADIANCE490'}
            o_param = 'RAW_DOWNWELLING_IRRADIANCE490';
            o_paramSensor = 'RADIOMETER_DOWN_IRR490';
            o_paramUnits = 'count';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'none';
            o_preCalibCoef = 'none';
            o_preCalibComment = 'Uncalibrated downwelling irradiance measurement at 490 nm';

         case {'RAW_DOWNWELLING_IRRADIANCE555'}
            o_param = 'RAW_DOWNWELLING_IRRADIANCE555';
            o_paramSensor = 'RADIOMETER_DOWN_IRR555';
            o_paramUnits = 'count';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'none';
            o_preCalibCoef = 'none';
            o_preCalibComment = 'Uncalibrated downwelling irradiance measurement at 555 nm';

         case {'RAW_DOWNWELLING_IRRADIANCE665'}
            o_param = 'RAW_DOWNWELLING_IRRADIANCE665';
            o_paramSensor = 'RADIOMETER_DOWN_IRR665';
            o_paramUnits = 'count';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'none';
            o_preCalibCoef = 'none';
            o_preCalibComment = 'Uncalibrated downwelling irradiance measurement at 665 nm';

         case {'RAW_DOWNWELLING_PAR'}
            o_param = 'RAW_DOWNWELLING_PAR';
            o_paramSensor = 'RADIOMETER_PAR';
            o_paramUnits = 'count';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'none';
            o_preCalibCoef = 'none';
            o_preCalibComment = 'Uncalibrated downwelling PAR measurement';

         case {'DOWN_IRRADIANCE380'}

            % get calibration information
            if (isempty(g_decArgo_calibInfo))
               fprintf('ERROR: Float #%d: missing DOWN_IRRADIANCE380 calibration information\n', ...
                  g_decArgo_floatNum);
               return
            elseif (isfield(g_decArgo_calibInfo, 'OCR') && ...
                  isfield(g_decArgo_calibInfo.OCR, 'A0Lambda380') && ...
                  isfield(g_decArgo_calibInfo.OCR, 'A1Lambda380') && ...
                  isfield(g_decArgo_calibInfo.OCR, 'LmLambda380'))
               a0Lambda380 = double(g_decArgo_calibInfo.OCR.A0Lambda380);
               a1Lambda380 = double(g_decArgo_calibInfo.OCR.A1Lambda380);
               lmLambda380 = double(g_decArgo_calibInfo.OCR.LmLambda380);
            else
               fprintf('ERROR: Float #%d: inconsistent DOWN_IRRADIANCE380 calibration information\n', ...
                  g_decArgo_floatNum);
               return
            end

            o_param = 'DOWN_IRRADIANCE380';
            o_paramSensor = 'RADIOMETER_DOWN_IRR380';
            o_paramUnits = 'W/m^2/nm';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'DOWN_IRRADIANCE380=0.01*A1_380*(RAW_DOWNWELLING_IRRADIANCE380-A0_380)*lm_380';
            o_preCalibCoef = sprintf('A1_380=%g, A0_380=%g, lm_380=%g', ...
               a1Lambda380, a0Lambda380, lmLambda380);
            o_preCalibComment = '';

         case {'DOWN_IRRADIANCE412'}

            % get calibration information
            if (isempty(g_decArgo_calibInfo))
               fprintf('ERROR: Float #%d: missing DOWN_IRRADIANCE412 calibration information\n', ...
                  g_decArgo_floatNum);
               return
            elseif (isfield(g_decArgo_calibInfo, 'OCR') && ...
                  isfield(g_decArgo_calibInfo.OCR, 'A0Lambda412') && ...
                  isfield(g_decArgo_calibInfo.OCR, 'A1Lambda412') && ...
                  isfield(g_decArgo_calibInfo.OCR, 'LmLambda412'))
               a0Lambda412 = double(g_decArgo_calibInfo.OCR.A0Lambda412);
               a1Lambda412 = double(g_decArgo_calibInfo.OCR.A1Lambda412);
               lmLambda412 = double(g_decArgo_calibInfo.OCR.LmLambda412);
            else
               fprintf('ERROR: Float #%d: inconsistent DOWN_IRRADIANCE412 calibration information\n', ...
                  g_decArgo_floatNum);
               return
            end

            o_param = 'DOWN_IRRADIANCE412';
            o_paramSensor = 'RADIOMETER_DOWN_IRR412';
            o_paramUnits = 'W/m^2/nm';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'DOWN_IRRADIANCE412=0.01*A1_412*(RAW_DOWNWELLING_IRRADIANCE412-A0_412)*lm_412';
            o_preCalibCoef = sprintf('A1_412=%g, A0_412=%g, lm_412=%g', ...
               a1Lambda412, a0Lambda412, lmLambda412);
            o_preCalibComment = '';

         case {'DOWN_IRRADIANCE443'}

            % get calibration information
            if (isempty(g_decArgo_calibInfo))
               fprintf('ERROR: Float #%d: missing DOWN_IRRADIANCE443 calibration information\n', ...
                  g_decArgo_floatNum);
               return
            elseif (isfield(g_decArgo_calibInfo, 'OCR') && ...
                  isfield(g_decArgo_calibInfo.OCR, 'A0Lambda443') && ...
                  isfield(g_decArgo_calibInfo.OCR, 'A1Lambda443') && ...
                  isfield(g_decArgo_calibInfo.OCR, 'LmLambda443'))
               a0Lambda443 = double(g_decArgo_calibInfo.OCR.A0Lambda443);
               a1Lambda443 = double(g_decArgo_calibInfo.OCR.A1Lambda443);
               lmLambda443 = double(g_decArgo_calibInfo.OCR.LmLambda443);
            else
               fprintf('ERROR: Float #%d: inconsistent DOWN_IRRADIANCE443 calibration information\n', ...
                  g_decArgo_floatNum);
               return
            end

            o_param = 'DOWN_IRRADIANCE443';
            o_paramSensor = 'RADIOMETER_DOWN_IRR443';
            o_paramUnits = 'W/m^2/nm';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'DOWN_IRRADIANCE443=0.01*A1_443*(RAW_DOWNWELLING_IRRADIANCE443-A0_443)*lm_443';
            o_preCalibCoef = sprintf('A1_443=%g, A0_443=%g, lm_443=%g', ...
               a1Lambda443, a0Lambda443, lmLambda443);
            o_preCalibComment = '';

         case {'DOWN_IRRADIANCE490'}

            % get calibration information
            if (isempty(g_decArgo_calibInfo))
               fprintf('ERROR: Float #%d: missing DOWN_IRRADIANCE490 calibration information\n', ...
                  g_decArgo_floatNum);
               return
            elseif (isfield(g_decArgo_calibInfo, 'OCR') && ...
                  isfield(g_decArgo_calibInfo.OCR, 'A0Lambda490') && ...
                  isfield(g_decArgo_calibInfo.OCR, 'A1Lambda490') && ...
                  isfield(g_decArgo_calibInfo.OCR, 'LmLambda490'))
               a0Lambda490 = double(g_decArgo_calibInfo.OCR.A0Lambda490);
               a1Lambda490 = double(g_decArgo_calibInfo.OCR.A1Lambda490);
               lmLambda490 = double(g_decArgo_calibInfo.OCR.LmLambda490);
            else
               fprintf('ERROR: Float #%d: inconsistent DOWN_IRRADIANCE490 calibration information\n', ...
                  g_decArgo_floatNum);
               return
            end

            o_param = 'DOWN_IRRADIANCE490';
            o_paramSensor = 'RADIOMETER_DOWN_IRR490';
            o_paramUnits = 'W/m^2/nm';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'DOWN_IRRADIANCE490=0.01*A1_490*(RAW_DOWNWELLING_IRRADIANCE490-A0_490)*lm_490';
            o_preCalibCoef = sprintf('A1_490=%g, A0_490=%g, lm_490=%g', ...
               a1Lambda490, a0Lambda490, lmLambda490);
            o_preCalibComment = '';

         case {'DOWN_IRRADIANCE555'}

            % get calibration information
            if (isempty(g_decArgo_calibInfo))
               fprintf('ERROR: Float #%d: missing DOWN_IRRADIANCE555 calibration information\n', ...
                  g_decArgo_floatNum);
               return
            elseif (isfield(g_decArgo_calibInfo, 'OCR') && ...
                  isfield(g_decArgo_calibInfo.OCR, 'A0Lambda555') && ...
                  isfield(g_decArgo_calibInfo.OCR, 'A1Lambda555') && ...
                  isfield(g_decArgo_calibInfo.OCR, 'LmLambda555'))
               a0Lambda555 = double(g_decArgo_calibInfo.OCR.A0Lambda555);
               a1Lambda555 = double(g_decArgo_calibInfo.OCR.A1Lambda555);
               lmLambda555 = double(g_decArgo_calibInfo.OCR.LmLambda555);
            else
               fprintf('ERROR: Float #%d: inconsistent DOWN_IRRADIANCE555 calibration information\n', ...
                  g_decArgo_floatNum);
               return
            end

            o_param = 'DOWN_IRRADIANCE555';
            o_paramSensor = 'RADIOMETER_DOWN_IRR555';
            o_paramUnits = 'W/m^2/nm';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'DOWN_IRRADIANCE555=0.01*A1_555*(RAW_DOWNWELLING_IRRADIANCE555-A0_555)*lm_555';
            o_preCalibCoef = sprintf('A1_555=%g, A0_555=%g, lm_555=%g', ...
               a1Lambda555, a0Lambda555, lmLambda555);
            o_preCalibComment = '';

         case {'DOWN_IRRADIANCE665'}

            % get calibration information
            if (isempty(g_decArgo_calibInfo))
               fprintf('ERROR: Float #%d: missing DOWN_IRRADIANCE665 calibration information\n', ...
                  g_decArgo_floatNum);
               return
            elseif (isfield(g_decArgo_calibInfo, 'OCR') && ...
                  isfield(g_decArgo_calibInfo.OCR, 'A0Lambda665') && ...
                  isfield(g_decArgo_calibInfo.OCR, 'A1Lambda665') && ...
                  isfield(g_decArgo_calibInfo.OCR, 'LmLambda665'))
               a0Lambda665 = double(g_decArgo_calibInfo.OCR.A0Lambda665);
               a1Lambda665 = double(g_decArgo_calibInfo.OCR.A1Lambda665);
               lmLambda665 = double(g_decArgo_calibInfo.OCR.LmLambda665);
            else
               fprintf('ERROR: Float #%d: inconsistent DOWN_IRRADIANCE665 calibration information\n', ...
                  g_decArgo_floatNum);
               return
            end

            o_param = 'DOWN_IRRADIANCE665';
            o_paramSensor = 'RADIOMETER_DOWN_IRR665';
            o_paramUnits = 'W/m^2/nm';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'DOWN_IRRADIANCE665=0.01*A1_665*(RAW_DOWNWELLING_IRRADIANCE665-A0_665)*lm_665';
            o_preCalibCoef = sprintf('A1_665=%g, A0_665=%g, lm_665=%g', ...
               a1Lambda665, a0Lambda665, lmLambda665);
            o_preCalibComment = '';

         case {'DOWN_IRRADIANCE670'}

            % get calibration information
            if (isempty(g_decArgo_calibInfo))
               fprintf('ERROR: Float #%d: missing DOWN_IRRADIANCE670 calibration information\n', ...
                  g_decArgo_floatNum);
               return
            elseif (isfield(g_decArgo_calibInfo, 'OCR') && ...
                  isfield(g_decArgo_calibInfo.OCR, 'A0Lambda670') && ...
                  isfield(g_decArgo_calibInfo.OCR, 'A1Lambda670') && ...
                  isfield(g_decArgo_calibInfo.OCR, 'LmLambda670'))
               a0Lambda670 = double(g_decArgo_calibInfo.OCR.A0Lambda670);
               a1Lambda670 = double(g_decArgo_calibInfo.OCR.A1Lambda670);
               lmLambda670 = double(g_decArgo_calibInfo.OCR.LmLambda670);
            else
               fprintf('ERROR: Float #%d: inconsistent DOWN_IRRADIANCE670 calibration information\n', ...
                  g_decArgo_floatNum);
               return
            end

            o_param = 'DOWN_IRRADIANCE670';
            o_paramSensor = 'RADIOMETER_DOWN_IRR670';
            o_paramUnits = 'W/m^2/nm';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'DOWN_IRRADIANCE670=0.01*A1_670*(RAW_DOWNWELLING_IRRADIANCE670-A0_670)*lm_670';
            o_preCalibCoef = sprintf('A1_670=%g, A0_670=%g, lm_670=%g', ...
               a1Lambda670, a0Lambda670, lmLambda670);
            o_preCalibComment = '';

         case {'DOWNWELLING_PAR'}

            % get calibration information
            if (isempty(g_decArgo_calibInfo))
               fprintf('ERROR: Float #%d: missing DOWNWELLING_PAR calibration information\n', ...
                  g_decArgo_floatNum);
               return
            elseif (isfield(g_decArgo_calibInfo, 'OCR') && ...
                  isfield(g_decArgo_calibInfo.OCR, 'A0PAR') && ...
                  isfield(g_decArgo_calibInfo.OCR, 'A1PAR') && ...
                  isfield(g_decArgo_calibInfo.OCR, 'LmPAR'))
               a0PAR = double(g_decArgo_calibInfo.OCR.A0PAR);
               a1PAR = double(g_decArgo_calibInfo.OCR.A1PAR);
               lmPAR = double(g_decArgo_calibInfo.OCR.LmPAR);
            else
               fprintf('ERROR: Float #%d: inconsistent DOWNWELLING_PAR calibration information\n', ...
                  g_decArgo_floatNum);
               return
            end

            o_param = 'DOWNWELLING_PAR';
            o_paramSensor = 'RADIOMETER_PAR';
            o_paramUnits = 'microMoleQuanta/m^2/sec';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'DOWNWELLING_PAR=A1_PAR*(RAW_DOWNWELLING_PAR-A0_PAR)*lm_PAR';
            o_preCalibCoef = sprintf('A1_PAR=%g, A0_PAR=%g, lm_PAR=%g', ...
               a1PAR, a0PAR, lmPAR);
            o_preCalibComment = '';

         case {'DOWNWELLING_PAR_2'}

            % get calibration information
            if (isempty(g_decArgo_calibInfo))
               fprintf('ERROR: Float #%d: missing DOWNWELLING_PAR_2 calibration information\n', ...
                  g_decArgo_floatNum);
               return
            elseif (isfield(g_decArgo_calibInfo, 'MPE') && ...
                  isfield(g_decArgo_calibInfo.MPE, 'ResponsivityW'))
               responsivityW = str2double(g_decArgo_calibInfo.MPE.ResponsivityW);
            else
               fprintf('ERROR: Float #%d: inconsistent DOWNWELLING_PAR_2 calibration information\n', ...
                  g_decArgo_floatNum);
               return
            end

            o_param = 'DOWNWELLING_PAR_2';
            o_paramSensor = 'AUX_RADIOMETER_PAR';
            o_paramUnits = 'microMoleQuanta/m^2/sec';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'DOWNWELLING_PAR_2=1E4*VOLTAGE_DOWNWELLING_PAR/ResponsivityW';
            o_preCalibCoef = sprintf('ResponsivityW=%.5f', ...
               responsivityW);
            o_preCalibComment = '';

      end
end

switch (a_paramName)

   case {'RAW_DOWNWELLING_IRRADIANCE380_STD'}
      o_param = 'RAW_DOWNWELLING_IRRADIANCE380_STD';
      o_paramSensor = 'RADIOMETER_DOWN_IRR380';
      o_paramUnits = 'count';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'RAW_DOWNWELLING_IRRADIANCE380_MED'}
      o_param = 'RAW_DOWNWELLING_IRRADIANCE380_MED';
      o_paramSensor = 'RADIOMETER_DOWN_IRR380';
      o_paramUnits = 'count';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'RAW_DOWNWELLING_IRRADIANCE412_STD'}
      o_param = 'RAW_DOWNWELLING_IRRADIANCE412_STD';
      o_paramSensor = 'RADIOMETER_DOWN_IRR412';
      o_paramUnits = 'count';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'RAW_DOWNWELLING_IRRADIANCE412_MED'}
      o_param = 'RAW_DOWNWELLING_IRRADIANCE412_MED';
      o_paramSensor = 'RADIOMETER_DOWN_IRR412';
      o_paramUnits = 'count';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'RAW_DOWNWELLING_IRRADIANCE443_STD'}
      o_param = 'RAW_DOWNWELLING_IRRADIANCE443_STD';
      o_paramSensor = 'RADIOMETER_DOWN_IRR443';
      o_paramUnits = 'count';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'RAW_DOWNWELLING_IRRADIANCE443_MED'}
      o_param = 'RAW_DOWNWELLING_IRRADIANCE443_MED';
      o_paramSensor = 'RADIOMETER_DOWN_IRR443';
      o_paramUnits = 'count';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'RAW_DOWNWELLING_IRRADIANCE490_STD'}
      o_param = 'RAW_DOWNWELLING_IRRADIANCE490_STD';
      o_paramSensor = 'RADIOMETER_DOWN_IRR490';
      o_paramUnits = 'count';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'RAW_DOWNWELLING_IRRADIANCE490_MED'}
      o_param = 'RAW_DOWNWELLING_IRRADIANCE490_MED';
      o_paramSensor = 'RADIOMETER_DOWN_IRR490';
      o_paramUnits = 'count';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'RAW_DOWNWELLING_IRRADIANCE555_STD'}
      o_param = 'RAW_DOWNWELLING_IRRADIANCE555_STD';
      o_paramSensor = 'RADIOMETER_DOWN_IRR555';
      o_paramUnits = 'count';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'RAW_DOWNWELLING_IRRADIANCE555_MED'}
      o_param = 'RAW_DOWNWELLING_IRRADIANCE555_MED';
      o_paramSensor = 'RADIOMETER_DOWN_IRR555';
      o_paramUnits = 'count';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'RAW_DOWNWELLING_IRRADIANCE665_STD'}
      o_param = 'RAW_DOWNWELLING_IRRADIANCE665_STD';
      o_paramSensor = 'RADIOMETER_DOWN_IRR665';
      o_paramUnits = 'count';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'RAW_DOWNWELLING_IRRADIANCE665_MED'}
      o_param = 'RAW_DOWNWELLING_IRRADIANCE665_MED';
      o_paramSensor = 'RADIOMETER_DOWN_IRR665';
      o_paramUnits = 'count';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'RAW_DOWNWELLING_PAR_STD'}
      o_param = 'RAW_DOWNWELLING_PAR_STD';
      o_paramSensor = 'RADIOMETER_PAR';
      o_paramUnits = 'count';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'RAW_DOWNWELLING_PAR_MED'}
      o_param = 'RAW_DOWNWELLING_PAR_MED';
      o_paramSensor = 'RADIOMETER_PAR';
      o_paramUnits = 'count';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

end

return

% ------------------------------------------------------------------------------
% Update parameter list for backscattering associated parameters.
%
% SYNTAX :
%  [o_metaData] = update_parameter_list_backscattering(a_metaData, a_decoderId)
%
% INPUT PARAMETERS :
%   a_metaData  : input meta-data to be updated
%   a_decoderId : float decoder Id
%
% OUTPUT PARAMETERS :
%   o_metaData : output updated meta-data
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   09/30/2016 - RNU - creation
% ------------------------------------------------------------------------------
function [o_metaData] = update_parameter_list_backscattering(a_metaData, a_decoderId)

% parameter added "on the fly" to meta-data file
global g_decArgo_addParamListBackscattering;

% sensor list
global g_decArgo_sensorMountedOnFloat;


paramList = [];
switch (a_decoderId)
   case {105, 106, 107, 110, 111, 112, 113, 114, 116, ...
         121, 122, 123, 124, 125, 126, 127, 128, 129, 130, 131, 132, 133, 134, 135, 136, 137, 138, 139, 140, 141, 142, 143, 144, ...
         1322, 1323, 1121, 1122, 1123, 1124, 1125, 1126, 1127, 1128, 1129, 1130, 1131, 1132}
      if (~isempty(g_decArgo_sensorMountedOnFloat) && any(ismember(g_decArgo_sensorMountedOnFloat, [{'ECO2'} {'ECO3'}])))
         paramList = [ ...
            {'BETA_BACKSCATTERING700'} ...
            {'BBP700'} ...
            ];
      end
   case {108, 109, 115}
      if (~isempty(g_decArgo_sensorMountedOnFloat) && ismember('ECO3', g_decArgo_sensorMountedOnFloat))
         paramList = [ ...
            {'BETA_BACKSCATTERING700'} ...
            {'BBP700'} ...
            {'BETA_BACKSCATTERING532'} ...
            {'BBP532'} ...
            ];
      end
   case {301}
      if (~isempty(g_decArgo_sensorMountedOnFloat) && ismember('FLBB', g_decArgo_sensorMountedOnFloat))
         paramList = [ ...
            {'BETA_BACKSCATTERING700'} ...
            {'BBP700'} ...
            ];
      end
   case {1015, 1101, 1105, 1110, 1111, 1112, 1114, 1115}
      paramList = [ ...
         {'BETA_BACKSCATTERING700'} ...
         {'BBP700'} ...
         ];
end

if (~isempty(g_decArgo_sensorMountedOnFloat) && ismember('TRIDENTE', g_decArgo_sensorMountedOnFloat) && ~ismember('TRIDENTE2', g_decArgo_sensorMountedOnFloat))
   paramList = [ ...
      {'BETA_BACKSCATTERING700_SCALED'} ...
      {'BBP700'} ...
      ];
end
if (~isempty(g_decArgo_sensorMountedOnFloat) && ismember('TRIDENTE2', g_decArgo_sensorMountedOnFloat))
   paramList = [ ...
      {'BETA_BACKSCATTERING700'} ... % from ECO2
      {'BBP700'} ... % from ECO2
      {'BETA_BACKSCATTERING700_SCALED'} ...
      {'BETA_BACKSCATTERING700_SCALED_2'} ...
      {'BBP700_2'} ...
      {'BBP700_3'} ...
      ];
end

if (~isempty(g_decArgo_addParamListBackscattering))
   paramList = [paramList g_decArgo_addParamListBackscattering];
end

% add parameter associated fields
o_metaData = generate_parameter_fields(a_metaData, paramList);

return

% ------------------------------------------------------------------------------
% Update meta-data for backscattering associated parameters.
%
% SYNTAX :
%  [o_param, o_paramSensor, o_paramUnits, o_paramAccuracy, o_paramResolution, ...
%    o_preCalibEq, o_preCalibCoef, o_preCalibComment] = get_meta_data_backscattering(a_paramName, a_decoderId, a_metaData)
%
% INPUT PARAMETERS :
%   a_paramName : input parameter to be updated
%   a_decoderId : float decoder Id
%   a_metaData  : input meta-data
%
% OUTPUT PARAMETERS :
%   o_param           : output updated PARAMETER information
%   o_paramSensor     : output updated PARAMETER_SENSOR information
%   o_paramUnits      : output updated PARAMETER_UNITS information
%   o_paramAccuracy   : output updated PARAMETER_ACCURACY information
%   o_paramResolution : output updated PARAMETER_RESOLUTION information
%   o_preCalibEq      : output updated PREDEPLOYMENT_CALIB_EQUATION information
%   o_preCalibCoef    : output updated PREDEPLOYMENT_CALIB_COEFFICIENT information
%   o_preCalibComment : output updated PARAMETER_ACCURACY information
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   09/30/2016 - RNU - creation
% ------------------------------------------------------------------------------
function [o_param, o_paramSensor, o_paramUnits, o_paramAccuracy, o_paramResolution, ...
   o_preCalibEq, o_preCalibCoef, o_preCalibComment] = get_meta_data_backscattering(a_paramName, a_decoderId, a_metaData)

% output parameters initialization
o_param = '';
o_paramSensor = '';
o_paramUnits = '';
o_paramAccuracy = '';
o_paramResolution = '';
o_preCalibEq = '';
o_preCalibCoef = '';
o_preCalibComment = '';

% current float WMO number
global g_decArgo_floatNum;

% arrays to store calibration information
global g_decArgo_calibInfo;

% sensor list
global g_decArgo_sensorMountedOnFloat;


if ~(~isempty(g_decArgo_sensorMountedOnFloat) && ismember('TRIDENTE', g_decArgo_sensorMountedOnFloat) && ~ismember('TRIDENTE2', g_decArgo_sensorMountedOnFloat))

   switch (a_decoderId)
      case {105, 106, 107, 110, 111, 112, 113, 114, 116, ...
            121, 122, 123, 124, 125, 126, 127, 128, 129, 130, 131, 132, 133, 134, 135, 136, 137, 138, 139, 140, 141, 142, 143, 144, ...
            1322, 1323, 1121, 1122, 1123, 1124, 1125, 1126, 1127, 1128, 1129, 1130, 1131, 1132}
         switch (a_paramName)

            case {'BETA_BACKSCATTERING700'}
               o_param = 'BETA_BACKSCATTERING700';
               o_paramSensor = 'BACKSCATTERINGMETER_BBP700';
               o_paramUnits = 'count';
               o_paramAccuracy = '';
               o_paramResolution = '';
               o_preCalibEq = 'none';
               o_preCalibCoef = 'none';
               o_preCalibComment = 'Uncalibrated backscattering measurement';

            case {'BBP700'}

               % get calibration information
               if (isempty(g_decArgo_calibInfo))
                  fprintf('ERROR: Float #%d: missing BBP700 calibration information\n', ...
                     g_decArgo_floatNum);
                  return
               elseif (isfield(g_decArgo_calibInfo, 'ECO2') && ...
                     isfield(g_decArgo_calibInfo.ECO2, 'ScaleFactBackscatter700') && ...
                     isfield(g_decArgo_calibInfo.ECO2, 'DarkCountBackscatter700') && ...
                     isfield(g_decArgo_calibInfo.ECO2, 'KhiCoefBackscatter'))
                  scaleFactBackscatter700 = double(g_decArgo_calibInfo.ECO2.ScaleFactBackscatter700);
                  darkCountBackscatter700 = double(g_decArgo_calibInfo.ECO2.DarkCountBackscatter700);
                  khiCoefBackscatter = double(g_decArgo_calibInfo.ECO2.KhiCoefBackscatter);
                  % determine angle of measurement
                  % if SENSOR_MODEL == ECO_FLBB => 142°
                  % if (ECO_FLBBCD || ECO_FLBB2) == ECO_FLBB => 124°
                  angle = 142;
               elseif (isfield(g_decArgo_calibInfo, 'ECO3') && ...
                     isfield(g_decArgo_calibInfo.ECO3, 'ScaleFactBackscatter700') && ...
                     isfield(g_decArgo_calibInfo.ECO3, 'DarkCountBackscatter700') && ...
                     isfield(g_decArgo_calibInfo.ECO3, 'KhiCoefBackscatter'))
                  scaleFactBackscatter700 = double(g_decArgo_calibInfo.ECO3.ScaleFactBackscatter700);
                  darkCountBackscatter700 = double(g_decArgo_calibInfo.ECO3.DarkCountBackscatter700);
                  khiCoefBackscatter = double(g_decArgo_calibInfo.ECO3.KhiCoefBackscatter);
                  angle = 124;
               else
                  fprintf('ERROR: Float #%d: inconsistent BBP700 calibration information\n', ...
                     g_decArgo_floatNum);
                  return
               end

               o_param = 'BBP700';
               o_paramSensor = 'BACKSCATTERINGMETER_BBP700';
               o_paramUnits = 'm-1';
               o_paramAccuracy = '';
               o_paramResolution = '';
               o_preCalibEq = 'BBP700=2*pi*khi*((BETA_BACKSCATTERING700-DARK_BACKSCATTERING700)*SCALE_BACKSCATTERING700-BETASW700)';
               o_preCalibCoef = sprintf('DARK_BACKSCATTERING700=%g, SCALE_BACKSCATTERING700=%g, khi=%g, BETASW700 (contribution of pure sea water) is calculated at %d angularDeg', ...
                  darkCountBackscatter700, scaleFactBackscatter700, khiCoefBackscatter, angle);
               o_preCalibComment = 'Sullivan et al., 2012, Zhang et al., 2009, BETASW700 is the contribution by the pure seawater at 700nm, the calculation can be found at http://doi.org/10.17882/42916. Reprocessed from the file provided by Andrew Bernard (Seabird) following ADMT18. This file is accessible at http://doi.org/10.17882/54520.';

         end

      case {108, 109, 115}
         switch (a_paramName)

            case {'BETA_BACKSCATTERING700'}
               o_param = 'BETA_BACKSCATTERING700';
               o_paramSensor = 'BACKSCATTERINGMETER_BBP700';
               o_paramUnits = 'count';
               o_paramAccuracy = '';
               o_paramResolution = '';
               o_preCalibEq = 'none';
               o_preCalibCoef = 'none';
               o_preCalibComment = 'Uncalibrated backscattering measurement';

            case {'BBP700'}

               % get calibration information
               if (isempty(g_decArgo_calibInfo))
                  fprintf('ERROR: Float #%d: missing BBP700 calibration information\n', ...
                     g_decArgo_floatNum);
                  return
               elseif (isfield(g_decArgo_calibInfo, 'ECO3') && ...
                     isfield(g_decArgo_calibInfo.ECO3, 'ScaleFactBackscatter700') && ...
                     isfield(g_decArgo_calibInfo.ECO3, 'DarkCountBackscatter700') && ...
                     isfield(g_decArgo_calibInfo.ECO3, 'KhiCoefBackscatter'))
                  scaleFactBackscatter700 = double(g_decArgo_calibInfo.ECO3.ScaleFactBackscatter700);
                  darkCountBackscatter700 = double(g_decArgo_calibInfo.ECO3.DarkCountBackscatter700);
                  khiCoefBackscatter = double(g_decArgo_calibInfo.ECO3.KhiCoefBackscatter);
               else
                  fprintf('ERROR: Float #%d: inconsistent BBP700 calibration information\n', ...
                     g_decArgo_floatNum);
                  return
               end

               o_param = 'BBP700';
               o_paramSensor = 'BACKSCATTERINGMETER_BBP700';
               o_paramUnits = 'm-1';
               o_paramAccuracy = '';
               o_paramResolution = '';
               o_preCalibEq = 'BBP700=2*pi*khi*((BETA_BACKSCATTERING700-DARK_BACKSCATTERING700)*SCALE_BACKSCATTERING700-BETASW700)';
               o_preCalibCoef = sprintf('DARK_BACKSCATTERING700=%g, SCALE_BACKSCATTERING700=%g, khi=%g, BETASW700 (contribution of pure sea water) is calculated at 124 angularDeg', ...
                  darkCountBackscatter700, scaleFactBackscatter700, khiCoefBackscatter);
               o_preCalibComment = 'Sullivan et al., 2012, Zhang et al., 2009, BETASW700 is the contribution by the pure seawater at 700nm, the calculation can be found at http://doi.org/10.17882/42916. Reprocessed from the file provided by Andrew Bernard (Seabird) following ADMT18. This file is accessible at http://doi.org/10.17882/54520.';

            case {'BETA_BACKSCATTERING532'}
               o_param = 'BETA_BACKSCATTERING532';
               o_paramSensor = 'BACKSCATTERINGMETER_BBP532';
               o_paramUnits = 'count';
               o_paramAccuracy = '';
               o_paramResolution = '';
               o_preCalibEq = 'none';
               o_preCalibCoef = 'none';
               o_preCalibComment = 'Uncalibrated backscattering measurement';

            case {'BBP532'}

               % get calibration information
               if (isempty(g_decArgo_calibInfo))
                  fprintf('ERROR: Float #%d: missing BBP532 calibration information\n', ...
                     g_decArgo_floatNum);
                  return
               elseif (isfield(g_decArgo_calibInfo, 'ECO3') && ...
                     isfield(g_decArgo_calibInfo.ECO3, 'ScaleFactBackscatter532') && ...
                     isfield(g_decArgo_calibInfo.ECO3, 'DarkCountBackscatter532') && ...
                     isfield(g_decArgo_calibInfo.ECO3, 'KhiCoefBackscatter'))
                  scaleFactBackscatter532 = double(g_decArgo_calibInfo.ECO3.ScaleFactBackscatter532);
                  darkCountBackscatter532 = double(g_decArgo_calibInfo.ECO3.DarkCountBackscatter532);
                  khiCoefBackscatter = double(g_decArgo_calibInfo.ECO3.KhiCoefBackscatter);
               else
                  fprintf('ERROR: Float #%d: inconsistent BBP532 calibration information\n', ...
                     g_decArgo_floatNum);
                  return
               end

               o_param = 'BBP532';
               o_paramSensor = 'BACKSCATTERINGMETER_BBP532';
               o_paramUnits = 'm-1';
               o_paramAccuracy = '';
               o_paramResolution = '';
               o_preCalibEq = 'BBP532=2*pi*khi*((BETA_BACKSCATTERING532-DARK_BACKSCATTERING532)*SCALE_BACKSCATTERING532-BETASW532)';
               o_preCalibCoef = sprintf('DARK_BACKSCATTERING532=%g, SCALE_BACKSCATTERING532=%g, khi=%g, BETASW532 (contribution of pure sea water) is calculated at 124 angularDeg', ...
                  darkCountBackscatter532, scaleFactBackscatter532, khiCoefBackscatter);
               o_preCalibComment = 'Sullivan et al., 2012, Zhang et al., 2009, BETASW532 is the contribution by the pure seawater at 532nm, the calculation can be found at http://doi.org/10.17882/42916. Reprocessed from the file provided by Andrew Bernard (Seabird) following ADMT18. This file is accessible at http://doi.org/10.17882/54520.';

         end

      case {301, 1015, 1101, 1105, 1110, 1111, 1112, 1114, 1115}
         switch (a_paramName)

            case {'BETA_BACKSCATTERING700'}
               o_param = 'BETA_BACKSCATTERING700';
               o_paramSensor = 'BACKSCATTERINGMETER_BBP700';
               o_paramUnits = 'count';
               o_paramAccuracy = '';
               o_paramResolution = '';
               o_preCalibEq = 'none';
               o_preCalibCoef = 'none';
               o_preCalibComment = 'Uncalibrated backscattering measurement';

            case {'BBP700'}

               % get calibration information
               if (isempty(g_decArgo_calibInfo))
                  fprintf('ERROR: Float #%d: missing BBP700 calibration information\n', ...
                     g_decArgo_floatNum);
                  return
               elseif (isfield(g_decArgo_calibInfo, 'FLBB') && ...
                     isfield(g_decArgo_calibInfo.FLBB, 'ScaleFactBackscatter700') && ...
                     isfield(g_decArgo_calibInfo.FLBB, 'DarkCountBackscatter700') && ...
                     isfield(g_decArgo_calibInfo.FLBB, 'KhiCoefBackscatter'))
                  scaleFactBackscatter700 = double(g_decArgo_calibInfo.FLBB.ScaleFactBackscatter700);
                  darkCountBackscatter700 = double(g_decArgo_calibInfo.FLBB.DarkCountBackscatter700);
                  khiCoefBackscatter = double(g_decArgo_calibInfo.FLBB.KhiCoefBackscatter);
               else
                  fprintf('ERROR: Float #%d: inconsistent BBP700 calibration information\n', ...
                     g_decArgo_floatNum);
                  return
               end

               o_param = 'BBP700';
               o_paramSensor = 'BACKSCATTERINGMETER_BBP700';
               o_paramUnits = 'm-1';
               o_paramAccuracy = '';
               o_paramResolution = '';
               o_preCalibEq = 'BBP700=2*pi*khi*((BETA_BACKSCATTERING700-DARK_BACKSCATTERING700)*SCALE_BACKSCATTERING700-BETASW700)';
               o_preCalibCoef = sprintf('DARK_BACKSCATTERING700=%g, SCALE_BACKSCATTERING700=%g, khi=%g, BETASW700 (contribution of pure sea water) is calculated at 142 angularDeg', ...
                  darkCountBackscatter700, scaleFactBackscatter700, khiCoefBackscatter);
               o_preCalibComment = 'Sullivan et al., 2012, Zhang et al., 2009, BETASW700 is the contribution by the pure seawater at 700nm, the calculation can be found at http://doi.org/10.17882/42916. Reprocessed from the file provided by Andrew Bernard (Seabird) following ADMT18. This file is accessible at http://doi.org/10.17882/54520.';

         end
   end

else % TRIDENTE sensor

   switch (a_paramName)

      case {'BETA_BACKSCATTERING700_SCALED'}
         o_param = 'BETA_BACKSCATTERING700_SCALED';
         o_paramSensor = 'AUX_BACKSCATTERINGMETER_BBP700';
         o_paramUnits = 'm-1sr-1';
         o_paramAccuracy = '';
         o_paramResolution = '';
         o_preCalibEq = 'none';
         o_preCalibCoef = 'none';
         o_preCalibComment = 'Factory calibrated backscattering measurement';

      case {'BETA_BACKSCATTERING700_SCALED_STD'}
         o_param = 'BETA_BACKSCATTERING700_SCALED_STD';
         o_paramSensor = 'AUX_BACKSCATTERINGMETER_BBP700';
         o_paramUnits = 'm-1sr-1';
         o_paramAccuracy = '';
         o_paramResolution = '';
         o_preCalibEq = 'none';
         o_preCalibCoef = 'none';
         o_preCalibComment = '';

      case {'BETA_BACKSCATTERING700_SCALED_MED'}
         o_param = 'BETA_BACKSCATTERING700_SCALED_MED';
         o_paramSensor = 'AUX_BACKSCATTERINGMETER_BBP700';
         o_paramUnits = 'm-1sr-1';
         o_paramAccuracy = '';
         o_paramResolution = '';
         o_preCalibEq = 'none';
         o_preCalibCoef = 'none';
         o_preCalibComment = '';

      case {'BBP700'}
         KHI_COEF_BACKSCATTER = 1.0801;
         ANGLE = 120;
         o_param = 'BBP700';
         o_paramSensor = 'AUX_BACKSCATTERINGMETER_BBP700';
         o_paramUnits = 'm-1';
         o_paramAccuracy = '';
         o_paramResolution = '';
         o_preCalibEq = 'BBP700=2*pi*khi*(BETA_BACKSCATTERING700_SCALED-BETASW700)';
         o_preCalibCoef = sprintf('khi=%g, BETASW700 (contribution of pure sea water) is calculated at %d angularDeg', ...
            KHI_COEF_BACKSCATTER, ANGLE);
         o_preCalibComment = 'Sullivan et al., 2012, Zhang et al., 2009, BETASW700 is the contribution by the pure seawater at 700nm, the calculation can be found at http://doi.org/10.17882/42916.';

      case {'BBP700_STD'}
         KHI_COEF_BACKSCATTER = 1.0801;
         ANGLE = 120;
         o_param = 'BBP700_STD';
         o_paramSensor = 'AUX_BACKSCATTERINGMETER_BBP700';
         o_paramUnits = 'm-1';
         o_paramAccuracy = '';
         o_paramResolution = '';
         o_preCalibEq = 'BBP700_STD=2*pi*khi*(BETA_BACKSCATTERING700_SCALED_STD-BETASW700)';
         o_preCalibCoef = sprintf('khi=%g, BETASW700 (contribution of pure sea water) is calculated at %d angularDeg', ...
            KHI_COEF_BACKSCATTER, ANGLE);
         o_preCalibComment = 'Sullivan et al., 2012, Zhang et al., 2009, BETASW700 is the contribution by the pure seawater at 700nm, the calculation can be found at http://doi.org/10.17882/42916.';

      case {'BBP700_MED'}
         KHI_COEF_BACKSCATTER = 1.0801;
         ANGLE = 120;
         o_param = 'BBP700_MED';
         o_paramSensor = 'AUX_BACKSCATTERINGMETER_BBP700';
         o_paramUnits = 'm-1';
         o_paramAccuracy = '';
         o_paramResolution = '';
         o_preCalibEq = 'BBP700_MED=2*pi*khi*(BETA_BACKSCATTERING700_SCALED_MED-BETASW700)';
         o_preCalibCoef = sprintf('khi=%g, BETASW700 (contribution of pure sea water) is calculated at %d angularDeg', ...
            KHI_COEF_BACKSCATTER, ANGLE);
         o_preCalibComment = 'Sullivan et al., 2012, Zhang et al., 2009, BETASW700 is the contribution by the pure seawater at 700nm, the calculation can be found at http://doi.org/10.17882/42916.';

   end
end

if (~isempty(g_decArgo_sensorMountedOnFloat) && ismember('TRIDENTE2', g_decArgo_sensorMountedOnFloat))

   switch (a_paramName)

      case {'BETA_BACKSCATTERING700_SCALED'}
         o_param = 'BETA_BACKSCATTERING700_SCALED';
         o_paramSensor = 'AUX_BACKSCATTERINGMETER_BBP700_2';
         o_paramUnits = 'm-1sr-1';
         o_paramAccuracy = '';
         o_paramResolution = '';
         o_preCalibEq = 'none';
         o_preCalibCoef = 'none';
         o_preCalibComment = 'Factory calibrated backscattering measurement';

      case {'BETA_BACKSCATTERING700_SCALED_2'}
         o_param = 'BETA_BACKSCATTERING700_SCALED_2';
         o_paramSensor = 'AUX_BACKSCATTERINGMETER_BBP700_3';
         o_paramUnits = 'm-1sr-1';
         o_paramAccuracy = '';
         o_paramResolution = '';
         o_preCalibEq = 'none';
         o_preCalibCoef = 'none';
         o_preCalibComment = 'Factory calibrated backscattering measurement';

      case {'BETA_BACKSCATTERING700_SCALED_STD'}
         o_param = 'BETA_BACKSCATTERING700_SCALED_STD';
         o_paramSensor = 'AUX_BACKSCATTERINGMETER_BBP700_2';
         o_paramUnits = 'm-1sr-1';
         o_paramAccuracy = '';
         o_paramResolution = '';
         o_preCalibEq = 'none';
         o_preCalibCoef = 'none';
         o_preCalibComment = '';

      case {'BETA_BACKSCATTERING700_SCALED_2_STD'}
         o_param = 'BETA_BACKSCATTERING700_SCALED_2_STD';
         o_paramSensor = 'AUX_BACKSCATTERINGMETER_BBP700_3';
         o_paramUnits = 'm-1sr-1';
         o_paramAccuracy = '';
         o_paramResolution = '';
         o_preCalibEq = 'none';
         o_preCalibCoef = 'none';
         o_preCalibComment = '';

      case {'BETA_BACKSCATTERING700_SCALED_MED'}
         o_param = 'BETA_BACKSCATTERING700_SCALED_MED';
         o_paramSensor = 'AUX_BACKSCATTERINGMETER_BBP700_2';
         o_paramUnits = 'm-1sr-1';
         o_paramAccuracy = '';
         o_paramResolution = '';
         o_preCalibEq = 'none';
         o_preCalibCoef = 'none';
         o_preCalibComment = '';

      case {'BETA_BACKSCATTERING700_SCALED_2_MED'}
         o_param = 'BETA_BACKSCATTERING700_SCALED_2_MED';
         o_paramSensor = 'AUX_BACKSCATTERINGMETER_BBP700_3';
         o_paramUnits = 'm-1sr-1';
         o_paramAccuracy = '';
         o_paramResolution = '';
         o_preCalibEq = 'none';
         o_preCalibCoef = 'none';
         o_preCalibComment = '';

      case {'BBP700_2'}
         KHI_COEF_BACKSCATTER = 1.0801;
         ANGLE = 120;
         o_param = 'BBP700_2';
         o_paramSensor = 'AUX_BACKSCATTERINGMETER_BBP700_2';
         o_paramUnits = 'm-1';
         o_paramAccuracy = '';
         o_paramResolution = '';
         o_preCalibEq = 'BBP700=2*pi*khi*(BETA_BACKSCATTERING700_SCALED-BETASW700)';
         o_preCalibCoef = sprintf('khi=%g, BETASW700 (contribution of pure sea water) is calculated at %d angularDeg', ...
            KHI_COEF_BACKSCATTER, ANGLE);
         o_preCalibComment = 'Sullivan et al., 2012, Zhang et al., 2009, BETASW700 is the contribution by the pure seawater at 700nm, the calculation can be found at http://doi.org/10.17882/42916.';

      case {'BBP700_3'}
         KHI_COEF_BACKSCATTER = 1.0801;
         ANGLE = 120;
         o_param = 'BBP700_3';
         o_paramSensor = 'AUX_BACKSCATTERINGMETER_BBP700_3';
         o_paramUnits = 'm-1';
         o_paramAccuracy = '';
         o_paramResolution = '';
         o_preCalibEq = 'BBP700=2*pi*khi*(BETA_BACKSCATTERING700_SCALED-BETASW700)';
         o_preCalibCoef = sprintf('khi=%g, BETASW700 (contribution of pure sea water) is calculated at %d angularDeg', ...
            KHI_COEF_BACKSCATTER, ANGLE);
         o_preCalibComment = 'Sullivan et al., 2012, Zhang et al., 2009, BETASW700 is the contribution by the pure seawater at 700nm, the calculation can be found at http://doi.org/10.17882/42916.';

      case {'BBP700_2_STD'}
         KHI_COEF_BACKSCATTER = 1.0801;
         ANGLE = 120;
         o_param = 'BBP700_2_STD';
         o_paramSensor = 'AUX_BACKSCATTERINGMETER_BBP700_2';
         o_paramUnits = 'm-1';
         o_paramAccuracy = '';
         o_paramResolution = '';
         o_preCalibEq = 'BBP700_STD=2*pi*khi*(BETA_BACKSCATTERING700_SCALED_STD-BETASW700)';
         o_preCalibCoef = sprintf('khi=%g, BETASW700 (contribution of pure sea water) is calculated at %d angularDeg', ...
            KHI_COEF_BACKSCATTER, ANGLE);
         o_preCalibComment = 'Sullivan et al., 2012, Zhang et al., 2009, BETASW700 is the contribution by the pure seawater at 700nm, the calculation can be found at http://doi.org/10.17882/42916.';

      case {'BBP700_3_STD'}
         KHI_COEF_BACKSCATTER = 1.0801;
         ANGLE = 120;
         o_param = 'BBP700_3_STD';
         o_paramSensor = 'AUX_BACKSCATTERINGMETER_BBP700_3';
         o_paramUnits = 'm-1';
         o_paramAccuracy = '';
         o_paramResolution = '';
         o_preCalibEq = 'BBP700_STD=2*pi*khi*(BETA_BACKSCATTERING700_SCALED_STD-BETASW700)';
         o_preCalibCoef = sprintf('khi=%g, BETASW700 (contribution of pure sea water) is calculated at %d angularDeg', ...
            KHI_COEF_BACKSCATTER, ANGLE);
         o_preCalibComment = 'Sullivan et al., 2012, Zhang et al., 2009, BETASW700 is the contribution by the pure seawater at 700nm, the calculation can be found at http://doi.org/10.17882/42916.';

      case {'BBP700_2_MED'}
         KHI_COEF_BACKSCATTER = 1.0801;
         ANGLE = 120;
         o_param = 'BBP700_2_MED';
         o_paramSensor = 'AUX_BACKSCATTERINGMETER_BBP700_2';
         o_paramUnits = 'm-1';
         o_paramAccuracy = '';
         o_paramResolution = '';
         o_preCalibEq = 'BBP700_MED=2*pi*khi*(BETA_BACKSCATTERING700_SCALED_MED-BETASW700)';
         o_preCalibCoef = sprintf('khi=%g, BETASW700 (contribution of pure sea water) is calculated at %d angularDeg', ...
            KHI_COEF_BACKSCATTER, ANGLE);
         o_preCalibComment = 'Sullivan et al., 2012, Zhang et al., 2009, BETASW700 is the contribution by the pure seawater at 700nm, the calculation can be found at http://doi.org/10.17882/42916.';

      case {'BBP700_3_MED'}
         KHI_COEF_BACKSCATTER = 1.0801;
         ANGLE = 120;
         o_param = 'BBP700_3_MED';
         o_paramSensor = 'AUX_BACKSCATTERINGMETER_BBP700_3';
         o_paramUnits = 'm-1';
         o_paramAccuracy = '';
         o_paramResolution = '';
         o_preCalibEq = 'BBP700_MED=2*pi*khi*(BETA_BACKSCATTERING700_SCALED_MED-BETASW700)';
         o_preCalibCoef = sprintf('khi=%g, BETASW700 (contribution of pure sea water) is calculated at %d angularDeg', ...
            KHI_COEF_BACKSCATTER, ANGLE);
         o_preCalibComment = 'Sullivan et al., 2012, Zhang et al., 2009, BETASW700 is the contribution by the pure seawater at 700nm, the calculation can be found at http://doi.org/10.17882/42916.';

   end
end

switch (a_paramName)

   case {'BETA_BACKSCATTERING532_STD'}
      o_param = 'BETA_BACKSCATTERING532_STD';
      o_paramSensor = 'BACKSCATTERINGMETER_BBP532';
      o_paramUnits = 'count';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'BETA_BACKSCATTERING532_MED'}
      o_param = 'BETA_BACKSCATTERING532_MED';
      o_paramSensor = 'BACKSCATTERINGMETER_BBP532';
      o_paramUnits = 'count';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'BETA_BACKSCATTERING700_STD'}
      o_param = 'BETA_BACKSCATTERING700_STD';
      o_paramSensor = 'BACKSCATTERINGMETER_BBP700';
      o_paramUnits = 'count';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'BETA_BACKSCATTERING700_MED'}
      o_param = 'BETA_BACKSCATTERING700_MED';
      o_paramSensor = 'BACKSCATTERINGMETER_BBP700';
      o_paramUnits = 'count';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

end

return

% ------------------------------------------------------------------------------
% Update parameter list for chla associated parameters.
%
% SYNTAX :
%  [o_metaData] = update_parameter_list_chla(a_metaData, a_decoderId)
%
% INPUT PARAMETERS :
%   a_metaData  : input meta-data to be updated
%   a_decoderId : float decoder Id
%
% OUTPUT PARAMETERS :
%   o_metaData : output updated meta-data
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   09/30/2016 - RNU - creation
% ------------------------------------------------------------------------------
function [o_metaData] = update_parameter_list_chla(a_metaData, a_decoderId)

% parameter added "on the fly" to meta-data file
global g_decArgo_addParamListChla;

% sensor list
global g_decArgo_sensorMountedOnFloat;


paramList = [];
switch (a_decoderId)
   case {105, 106, 107, 108, 109, 110, 111, 112, 113, 114, 115, 116, ...
         121, 122, 123, 124, 125, 126, 127, 128, 129, 130, 133, 134, 135, 136, 138, 139, 141, 143, 144, ...
         301, 302, 303, ...
         1322, 1323, 1121, 1122, 1123, 1124, 1125, 1126, 1127, 1128, 1129, 1130, 1131, 1132}
      if (~isempty(g_decArgo_sensorMountedOnFloat) && any(ismember(g_decArgo_sensorMountedOnFloat, [{'ECO2'} {'ECO3'} {'ECO_FLNTU'}])))
         paramList = [ ...
            {'CHLA'} ...
            {'CHLA_FLUORESCENCE'} ...
            ];
      end
      if (~isempty(g_decArgo_sensorMountedOnFloat) && ismember('TRIDENTE', g_decArgo_sensorMountedOnFloat) && ~ismember('TRIDENTE2', g_decArgo_sensorMountedOnFloat))
         paramList = [ ...
            {'CHLA'} ...
            ];
      end
      if (~isempty(g_decArgo_sensorMountedOnFloat) && ismember('TRIDENTE2', g_decArgo_sensorMountedOnFloat))
         paramList = [ ...
            {'CHLA'} ... % from ECO2
            {'CHLA_FLUORESCENCE'} ... % from ECO2
            {'CHLA_2'} ...
            ];
      end
      if (~isempty(g_decArgo_sensorMountedOnFloat) && ismember('CYCLOPS', g_decArgo_sensorMountedOnFloat))
         paramList = [ ...
            {'FLUORESCENCE_VOLTAGE_CHLA'} ...
            {'CHLA_2'} ...
            ];
      end
   case {131, 132, 137, 140, 142}
      if (~isempty(g_decArgo_sensorMountedOnFloat) && ismember('ECO3', g_decArgo_sensorMountedOnFloat))
         paramList = [ ...
            {'FLUORESCENCE_CHLA'} ...
            {'CHLA'} ...
            {'CHLA_FLUORESCENCE'} ...
            {'FLUORESCENCE_CHLA435'} ...
            {'CHLA435'} ...
            ];
      end
   case {1015, 1101, 1105, 1110, 1111, 1112, 1114, 1115}
      paramList = [ ...
         {'FLUORESCENCE_CHLA'} ...
         {'TEMP_CPU_CHLA'} ...
         {'CHLA'} ...
         {'CHLA_FLUORESCENCE'} ...
         ];
   case {1014}
      paramList = [ ...
         {'FLUORESCENCE_CHLA'} ...
         {'CHLA'} ...
         {'CHLA_FLUORESCENCE'} ...
         ];
end

if (~isempty(g_decArgo_addParamListChla))
   paramList = [paramList g_decArgo_addParamListChla];
end

% add parameter associated fields
o_metaData = generate_parameter_fields(a_metaData, paramList);

return

% ------------------------------------------------------------------------------
% Update meta-data for chla associated parameters.
%
% SYNTAX :
%  [o_param, o_paramSensor, o_paramUnits, o_paramAccuracy, o_paramResolution, ...
%    o_preCalibEq, o_preCalibCoef, o_preCalibComment] = get_meta_data_chla(a_paramName, a_decoderId, a_metaData)
%
% INPUT PARAMETERS :
%   a_paramName : input parameter to be updated
%   a_decoderId : float decoder Id
%   a_metaData  : input meta-data
%
% OUTPUT PARAMETERS :
%   o_param           : output updated PARAMETER information
%   o_paramSensor     : output updated PARAMETER_SENSOR information
%   o_paramUnits      : output updated PARAMETER_UNITS information
%   o_paramAccuracy   : output updated PARAMETER_ACCURACY information
%   o_paramResolution : output updated PARAMETER_RESOLUTION information
%   o_preCalibEq      : output updated PREDEPLOYMENT_CALIB_EQUATION information
%   o_preCalibCoef    : output updated PREDEPLOYMENT_CALIB_COEFFICIENT information
%   o_preCalibComment : output updated PARAMETER_ACCURACY information
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   09/30/2016 - RNU - creation
% ------------------------------------------------------------------------------
function [o_param, o_paramSensor, o_paramUnits, o_paramAccuracy, o_paramResolution, ...
   o_preCalibEq, o_preCalibCoef, o_preCalibComment] = get_meta_data_chla(a_paramName, a_decoderId, a_metaData)

% output parameters initialization
o_param = '';
o_paramSensor = '';
o_paramUnits = '';
o_paramAccuracy = '';
o_paramResolution = '';
o_preCalibEq = '';
o_preCalibCoef = '';
o_preCalibComment = '';

% current float WMO number
global g_decArgo_floatNum;

% arrays to store calibration information
global g_decArgo_calibInfo;

% sensor list
global g_decArgo_sensorMountedOnFloat;


if ~(~isempty(g_decArgo_sensorMountedOnFloat) && ismember('TRIDENTE', g_decArgo_sensorMountedOnFloat) && ~ismember('TRIDENTE2', g_decArgo_sensorMountedOnFloat))

   switch (a_decoderId)
      case {105, 106, 107, 108, 109, 110, 111, 112, 113, 114, 115, 116, ...
            121, 122, 123, 124, 125, 126, 127, 128, 129, 130, 131, 132, 133, 134, 135, 136, 137, 138, 139, 140, 141, 142, 143, 144, ...
            1322, 1323, 1121, 1122, 1123, 1124, 1125, 1126, 1127, 1128, 1129, 1130, 1131, 1132}
         switch (a_paramName)

            case {'FLUORESCENCE_CHLA'}
               o_param = 'FLUORESCENCE_CHLA';
               o_paramSensor = 'FLUOROMETER_CHLA';
               o_paramUnits = 'count';
               o_paramAccuracy = '';
               o_paramResolution = '';
               o_preCalibEq = 'none';
               o_preCalibCoef = 'none';
               o_preCalibComment = 'Uncalibrated chlorophyll-a fluorescence measurement';

            case {'CHLA'}

               % get calibration information
               if (isempty(g_decArgo_calibInfo))
                  fprintf('ERROR: Float #%d: missing CHLA calibration information\n', ...
                     g_decArgo_floatNum);
                  return
               elseif (isfield(g_decArgo_calibInfo, 'ECO2') && ...
                     isfield(g_decArgo_calibInfo.ECO2, 'ScaleFactChloroA') && ...
                     isfield(g_decArgo_calibInfo.ECO2, 'DarkCountChloroA'))
                  scaleFactChloroA = double(g_decArgo_calibInfo.ECO2.ScaleFactChloroA);
                  darkCountChloroA = double(g_decArgo_calibInfo.ECO2.DarkCountChloroA);
               elseif (isfield(g_decArgo_calibInfo, 'ECO_FLNTU') && ...
                     isfield(g_decArgo_calibInfo.ECO_FLNTU, 'ScaleFactChloroA') && ...
                     isfield(g_decArgo_calibInfo.ECO_FLNTU, 'DarkCountChloroA'))
                  scaleFactChloroA = double(g_decArgo_calibInfo.ECO_FLNTU.ScaleFactChloroA);
                  darkCountChloroA = double(g_decArgo_calibInfo.ECO_FLNTU.DarkCountChloroA);
               elseif (isfield(g_decArgo_calibInfo, 'ECO3') && ...
                     isfield(g_decArgo_calibInfo.ECO3, 'ScaleFactChloroA') && ...
                     isfield(g_decArgo_calibInfo.ECO3, 'DarkCountChloroA'))
                  scaleFactChloroA = double(g_decArgo_calibInfo.ECO3.ScaleFactChloroA);
                  darkCountChloroA = double(g_decArgo_calibInfo.ECO3.DarkCountChloroA);
               else
                  fprintf('ERROR: Float #%d: inconsistent CHLA calibration information\n', ...
                     g_decArgo_floatNum);
                  return
               end

               o_param = 'CHLA';
               o_paramSensor = 'FLUOROMETER_CHLA';
               o_paramUnits = 'mg/m3';
               o_paramAccuracy = '0.08 mg/m3';
               o_paramResolution = '0.025 mg/m3';
               o_preCalibEq = 'CHLA=(FLUORESCENCE_CHLA-DARK_CHLA)*SCALE_CHLA';
               o_preCalibCoef = sprintf('SCALE_CHLA=%g, DARK_CHLA=%g', ...
                  scaleFactChloroA, darkCountChloroA);
               o_preCalibComment = '';

            case {'CHLA_FLUORESCENCE'}

               % get calibration information
               if (isempty(g_decArgo_calibInfo))
                  fprintf('ERROR: Float #%d: missing CHLA calibration information\n', ...
                     g_decArgo_floatNum);
                  return
               elseif (isfield(g_decArgo_calibInfo, 'ECO2') && ...
                     isfield(g_decArgo_calibInfo.ECO2, 'ScaleFactChloroA') && ...
                     isfield(g_decArgo_calibInfo.ECO2, 'DarkCountChloroA'))
                  scaleFactChloroA = double(g_decArgo_calibInfo.ECO2.ScaleFactChloroA);
                  darkCountChloroA = double(g_decArgo_calibInfo.ECO2.DarkCountChloroA);
               elseif (isfield(g_decArgo_calibInfo, 'ECO_FLNTU') && ...
                     isfield(g_decArgo_calibInfo.ECO_FLNTU, 'ScaleFactChloroA') && ...
                     isfield(g_decArgo_calibInfo.ECO_FLNTU, 'DarkCountChloroA'))
                  scaleFactChloroA = double(g_decArgo_calibInfo.ECO_FLNTU.ScaleFactChloroA);
                  darkCountChloroA = double(g_decArgo_calibInfo.ECO_FLNTU.DarkCountChloroA);
               elseif (isfield(g_decArgo_calibInfo, 'ECO3') && ...
                     isfield(g_decArgo_calibInfo.ECO3, 'ScaleFactChloroA') && ...
                     isfield(g_decArgo_calibInfo.ECO3, 'DarkCountChloroA'))
                  scaleFactChloroA = double(g_decArgo_calibInfo.ECO3.ScaleFactChloroA);
                  darkCountChloroA = double(g_decArgo_calibInfo.ECO3.DarkCountChloroA);
               else
                  fprintf('ERROR: Float #%d: inconsistent CHLA calibration information\n', ...
                     g_decArgo_floatNum);
                  return
               end

               o_param = 'CHLA_FLUORESCENCE';
               o_paramSensor = 'FLUOROMETER_CHLA';
               o_paramUnits = 'ru';
               o_paramAccuracy = '';
               o_paramResolution = '';
               o_preCalibEq = 'CHLA_FLUORESCENCE=(FLUORESCENCE_CHLA-DARK_CHLA)*SCALE_CHLA';
               o_preCalibCoef = sprintf('SCALE_CHLA=%g, DARK_CHLA=%g', ...
                  scaleFactChloroA, darkCountChloroA);
               o_preCalibComment = '';

            case {'FLUORESCENCE_CHLA435'}
               o_param = 'FLUORESCENCE_CHLA435';
               o_paramSensor = 'AUX_FLUOROMETER_CHLA435';
               o_paramUnits = 'count';
               o_paramAccuracy = '';
               o_paramResolution = '';
               o_preCalibEq = 'none';
               o_preCalibCoef = 'none';
               o_preCalibComment = 'Uncalibrated chlorophyll-a at 435 nanometers fluorescence measurement';

            case {'CHLA435'}

               % get calibration information
               if (isempty(g_decArgo_calibInfo))
                  fprintf('ERROR: Float #%d: missing CHLA435 calibration information\n', ...
                     g_decArgo_floatNum);
                  return
               elseif (isfield(g_decArgo_calibInfo, 'ECO3') && ...
                     isfield(g_decArgo_calibInfo.ECO3, 'ScaleFactChloroA435') && ...
                     isfield(g_decArgo_calibInfo.ECO3, 'DarkCountChloroA435'))
                  scaleFactChloroA435 = double(g_decArgo_calibInfo.ECO3.ScaleFactChloroA435);
                  darkCountChloroA435 = double(g_decArgo_calibInfo.ECO3.DarkCountChloroA435);
               else
                  fprintf('ERROR: Float #%d: inconsistent CHLA435 calibration information\n', ...
                     g_decArgo_floatNum);
                  return
               end

               o_param = 'CHLA435';
               o_paramSensor = 'AUX_FLUOROMETER_CHLA435';
               o_paramUnits = 'mg/m3';
               o_paramAccuracy = '0.08 mg/m3';
               o_paramResolution = '0.025 mg/m3';
               o_preCalibEq = 'CHLA435=(FLUORESCENCE_CHLA435-DARK_CHLA435)*SCALE_CHLA435';
               o_preCalibCoef = sprintf('SCALE_CHLA435=%g, DARK_CHLA435=%g', ...
                  scaleFactChloroA435, darkCountChloroA435);
               o_preCalibComment = '';

         end

      case {302, 303}
         switch (a_paramName)

            case {'FLUORESCENCE_CHLA'}
               o_param = 'FLUORESCENCE_CHLA';
               o_paramSensor = 'FLUOROMETER_CHLA';
               o_paramUnits = 'count';
               o_paramAccuracy = '';
               o_paramResolution = '';
               o_preCalibEq = 'none';
               o_preCalibCoef = 'none';
               o_preCalibComment = 'Uncalibrated chlorophyll-a fluorescence measurement';

            case {'CHLA'}

               % get calibration information
               if (isempty(g_decArgo_calibInfo))
                  fprintf('ERROR: Float #%d: missing CHLA calibration information\n', ...
                     g_decArgo_floatNum);
                  return
               elseif (isfield(g_decArgo_calibInfo, 'FLNTU') && ...
                     isfield(g_decArgo_calibInfo.FLNTU, 'ScaleFactChloroA') && ...
                     isfield(g_decArgo_calibInfo.FLNTU, 'DarkCountChloroA'))
                  scaleFactChloroA = double(g_decArgo_calibInfo.FLNTU.ScaleFactChloroA);
                  darkCountChloroA = double(g_decArgo_calibInfo.FLNTU.DarkCountChloroA);
               else
                  fprintf('ERROR: Float #%d: inconsistent CHLA calibration information\n', ...
                     g_decArgo_floatNum);
                  return
               end

               o_param = 'CHLA';
               o_paramSensor = 'FLUOROMETER_CHLA';
               o_paramUnits = 'mg/m3';
               o_paramAccuracy = '0.08 mg/m3';
               o_paramResolution = '0.025 mg/m3';
               o_preCalibEq = 'CHLA=(FLUORESCENCE_CHLA-DARK_CHLA)*SCALE_CHLA';
               o_preCalibCoef = sprintf('SCALE_CHLA=%g, DARK_CHLA=%g', ...
                  scaleFactChloroA, darkCountChloroA);
               o_preCalibComment = '';

            case {'CHLA_FLUORESCENCE'}

               % get calibration information
               if (isempty(g_decArgo_calibInfo))
                  fprintf('ERROR: Float #%d: missing CHLA calibration information\n', ...
                     g_decArgo_floatNum);
                  return
               elseif (isfield(g_decArgo_calibInfo, 'FLNTU') && ...
                     isfield(g_decArgo_calibInfo.FLNTU, 'ScaleFactChloroA') && ...
                     isfield(g_decArgo_calibInfo.FLNTU, 'DarkCountChloroA'))
                  scaleFactChloroA = double(g_decArgo_calibInfo.FLNTU.ScaleFactChloroA);
                  darkCountChloroA = double(g_decArgo_calibInfo.FLNTU.DarkCountChloroA);
               else
                  fprintf('ERROR: Float #%d: inconsistent CHLA calibration information\n', ...
                     g_decArgo_floatNum);
                  return
               end

               o_param = 'CHLA_FLUORESCENCE';
               o_paramSensor = 'FLUOROMETER_CHLA';
               o_paramUnits = 'ru';
               o_paramAccuracy = '';
               o_paramResolution = '';
               o_preCalibEq = 'CHLA_FLUORESCENCE=(FLUORESCENCE_CHLA-DARK_CHLA)*SCALE_CHLA';
               o_preCalibCoef = sprintf('SCALE_CHLA=%g, DARK_CHLA=%g', ...
                  scaleFactChloroA, darkCountChloroA);
               o_preCalibComment = '';

         end

      case {301, 1015, 1101, 1105, 1110, 1111, 1112, 1114, 1115}
         switch (a_paramName)

            case {'FLUORESCENCE_CHLA'}
               o_param = 'FLUORESCENCE_CHLA';
               o_paramSensor = 'FLUOROMETER_CHLA';
               o_paramUnits = 'count';
               o_paramAccuracy = '';
               o_paramResolution = '';
               o_preCalibEq = 'none';
               o_preCalibCoef = 'none';
               o_preCalibComment = 'Uncalibrated chlorophyll-a fluorescence measurement';

            case {'TEMP_CPU_CHLA'}
               o_param = 'TEMP_CPU_CHLA';
               o_paramSensor = 'FLUOROMETER_CHLA';
               o_paramUnits = 'count';
               o_paramAccuracy = '';
               o_paramResolution = '';
               o_preCalibEq = 'none';
               o_preCalibCoef = 'none';
               o_preCalibComment = 'Thermistor signal from backscattering sensor';

            case {'CHLA'}

               % get calibration information
               if (isempty(g_decArgo_calibInfo))
                  fprintf('ERROR: Float #%d: missing CHLA calibration information\n', ...
                     g_decArgo_floatNum);
                  return
               elseif (isfield(g_decArgo_calibInfo, 'FLBB') && ...
                     isfield(g_decArgo_calibInfo.FLBB, 'ScaleFactChloroA') && ...
                     isfield(g_decArgo_calibInfo.FLBB, 'DarkCountChloroA'))
                  scaleFactChloroA = double(g_decArgo_calibInfo.FLBB.ScaleFactChloroA);
                  darkCountChloroA = double(g_decArgo_calibInfo.FLBB.DarkCountChloroA);
               else
                  fprintf('ERROR: Float #%d: inconsistent CHLA calibration information\n', ...
                     g_decArgo_floatNum);
                  return
               end

               o_param = 'CHLA';
               o_paramSensor = 'FLUOROMETER_CHLA';
               o_paramUnits = 'mg/m3';
               o_paramAccuracy = '0.08 mg/m3';
               o_paramResolution = '0.025 mg/m3';
               o_preCalibEq = 'CHLA=(FLUORESCENCE_CHLA-DARK_CHLA)*SCALE_CHLA';
               o_preCalibCoef = sprintf('SCALE_CHLA=%g, DARK_CHLA=%g', ...
                  scaleFactChloroA, darkCountChloroA);
               o_preCalibComment = '';

            case {'CHLA_FLUORESCENCE'}

               % get calibration information
               if (isempty(g_decArgo_calibInfo))
                  fprintf('ERROR: Float #%d: missing CHLA calibration information\n', ...
                     g_decArgo_floatNum);
                  return
               elseif (isfield(g_decArgo_calibInfo, 'FLBB') && ...
                     isfield(g_decArgo_calibInfo.FLBB, 'ScaleFactChloroA') && ...
                     isfield(g_decArgo_calibInfo.FLBB, 'DarkCountChloroA'))
                  scaleFactChloroA = double(g_decArgo_calibInfo.FLBB.ScaleFactChloroA);
                  darkCountChloroA = double(g_decArgo_calibInfo.FLBB.DarkCountChloroA);
               else
                  fprintf('ERROR: Float #%d: inconsistent CHLA calibration information\n', ...
                     g_decArgo_floatNum);
                  return
               end

               o_param = 'CHLA_FLUORESCENCE';
               o_paramSensor = 'FLUOROMETER_CHLA';
               o_paramUnits = 'ru';
               o_paramAccuracy = '';
               o_paramResolution = '';
               o_preCalibEq = 'CHLA_FLUORESCENCE=(FLUORESCENCE_CHLA-DARK_CHLA)*SCALE_CHLA';
               o_preCalibCoef = sprintf('SCALE_CHLA=%g, DARK_CHLA=%g', ...
                  scaleFactChloroA, darkCountChloroA);
               o_preCalibComment = '';

            case {'FLUORESCENCE_VOLTAGE_CHLA'}
               o_param = 'FLUORESCENCE_VOLTAGE_CHLA';
               o_paramSensor = 'FLUOROMETER_CHLA_2';
               o_paramUnits = 'volt';
               o_paramAccuracy = '';
               o_paramResolution = '';
               o_preCalibEq = 'n/a';
               o_preCalibCoef = 'n/a';
               o_preCalibComment = '';

            case {'CHLA_2'}
               o_param = 'CHLA_2';
               o_paramSensor = 'FLUOROMETER_CHLA_2';
               o_paramUnits = 'mg/m3';
               o_paramAccuracy = '';
               o_paramResolution = '';
               o_preCalibEq = 'n/a';
               o_preCalibCoef = 'n/a';
               o_preCalibComment = '';

         end

      case {1014}
         switch (a_paramName)

            case {'FLUORESCENCE_CHLA'}
               o_param = 'FLUORESCENCE_CHLA';
               o_paramSensor = 'FLUOROMETER_CHLA';
               o_paramUnits = 'count';
               o_paramAccuracy = '';
               o_paramResolution = '';
               o_preCalibEq = 'none';
               o_preCalibCoef = 'none';
               o_preCalibComment = 'Uncalibrated chlorophyll-a fluorescence measurement';

            case {'CHLA'}

               % get calibration information
               if (isempty(g_decArgo_calibInfo))
                  fprintf('ERROR: Float #%d: missing CHLA calibration information\n', ...
                     g_decArgo_floatNum);
                  return
               elseif (isfield(g_decArgo_calibInfo, 'FLNTU') && ...
                     isfield(g_decArgo_calibInfo.FLNTU, 'ScaleFactChloroA') && ...
                     isfield(g_decArgo_calibInfo.FLNTU, 'DarkCountChloroA'))
                  scaleFactChloroA = double(g_decArgo_calibInfo.FLNTU.ScaleFactChloroA);
                  darkCountChloroA = double(g_decArgo_calibInfo.FLNTU.DarkCountChloroA);
               else
                  fprintf('ERROR: Float #%d: inconsistent CHLA calibration information\n', ...
                     g_decArgo_floatNum);
                  return
               end

               o_param = 'CHLA';
               o_paramSensor = 'FLUOROMETER_CHLA';
               o_paramUnits = 'mg/m3';
               o_paramAccuracy = '0.08 mg/m3';
               o_paramResolution = '0.025 mg/m3';
               o_preCalibEq = 'CHLA=(FLUORESCENCE_CHLA-DARK_CHLA)*SCALE_CHLA';
               o_preCalibCoef = sprintf('SCALE_CHLA=%g, DARK_CHLA=%g', ...
                  scaleFactChloroA, darkCountChloroA);
               o_preCalibComment = '';

            case {'CHLA_FLUORESCENCE'}

               % get calibration information
               if (isempty(g_decArgo_calibInfo))
                  fprintf('ERROR: Float #%d: missing CHLA calibration information\n', ...
                     g_decArgo_floatNum);
                  return
               elseif (isfield(g_decArgo_calibInfo, 'FLNTU') && ...
                     isfield(g_decArgo_calibInfo.FLNTU, 'ScaleFactChloroA') && ...
                     isfield(g_decArgo_calibInfo.FLNTU, 'DarkCountChloroA'))
                  scaleFactChloroA = double(g_decArgo_calibInfo.FLNTU.ScaleFactChloroA);
                  darkCountChloroA = double(g_decArgo_calibInfo.FLNTU.DarkCountChloroA);
               else
                  fprintf('ERROR: Float #%d: inconsistent CHLA calibration information\n', ...
                     g_decArgo_floatNum);
                  return
               end

               o_param = 'CHLA_FLUORESCENCE';
               o_paramSensor = 'FLUOROMETER_CHLA';
               o_paramUnits = 'ru';
               o_paramAccuracy = '';
               o_paramResolution = '';
               o_preCalibEq = 'CHLA_FLUORESCENCE=(FLUORESCENCE_CHLA-DARK_CHLA)*SCALE_CHLA';
               o_preCalibCoef = sprintf('SCALE_CHLA=%g, DARK_CHLA=%g', ...
                  scaleFactChloroA, darkCountChloroA);
               o_preCalibComment = '';
         end
   end

else % TRIDENTE sensor

   switch (a_paramName)

      case {'CHLA'}
         o_param = 'CHLA';
         o_paramSensor = 'AUX_FLUOROMETER_CHLA';
         o_paramUnits = 'mg/m3';
         o_paramAccuracy = '';
         o_paramResolution = '';
         o_preCalibEq = 'n/a';
         o_preCalibCoef = 'n/a';
         o_preCalibComment = '';

      case {'CHLA_STD'}
         o_param = 'CHLA_STD';
         o_paramSensor = 'AUX_FLUOROMETER_CHLA';
         o_paramUnits = 'mg/m3';
         o_paramAccuracy = '';
         o_paramResolution = '';
         o_preCalibEq = 'n/a';
         o_preCalibCoef = 'n/a';
         o_preCalibComment = '';

      case {'CHLA_MED'}
         o_param = 'CHLA_MED';
         o_paramSensor = 'AUX_FLUOROMETER_CHLA';
         o_paramUnits = 'mg/m3';
         o_paramAccuracy = '';
         o_paramResolution = '';
         o_preCalibEq = 'n/a';
         o_preCalibCoef = 'n/a';
         o_preCalibComment = '';

   end
end

if (~isempty(g_decArgo_sensorMountedOnFloat) && ismember('TRIDENTE2', g_decArgo_sensorMountedOnFloat))

   switch (a_paramName)

      case {'CHLA_2'}
         o_param = 'CHLA_2';
         o_paramSensor = 'AUX_FLUOROMETER_CHLA_2';
         o_paramUnits = 'mg/m3';
         o_paramAccuracy = '';
         o_paramResolution = '';
         o_preCalibEq = 'n/a';
         o_preCalibCoef = 'n/a';
         o_preCalibComment = '';

      case {'CHLA_2_STD'}
         o_param = 'CHLA_2_STD';
         o_paramSensor = 'AUX_FLUOROMETER_CHLA_2';
         o_paramUnits = 'mg/m3';
         o_paramAccuracy = '';
         o_paramResolution = '';
         o_preCalibEq = 'n/a';
         o_preCalibCoef = 'n/a';
         o_preCalibComment = '';

      case {'CHLA_2_MED'}
         o_param = 'CHLA_2_MED';
         o_paramSensor = 'AUX_FLUOROMETER_CHLA_2';
         o_paramUnits = 'mg/m3';
         o_paramAccuracy = '';
         o_paramResolution = '';
         o_preCalibEq = 'n/a';
         o_preCalibCoef = 'n/a';
         o_preCalibComment = '';

   end
end

switch (a_paramName)

   case {'FLUORESCENCE_CHLA_STD'}
      o_param = 'FLUORESCENCE_CHLA_STD';
      o_paramSensor = 'FLUOROMETER_CHLA';
      o_paramUnits = 'count';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'FLUORESCENCE_CHLA_MED'}
      o_param = 'FLUORESCENCE_CHLA_MED';
      o_paramSensor = 'FLUOROMETER_CHLA';
      o_paramUnits = 'count';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'FLUORESCENCE_VOLTAGE_CHLA_STD'}
      o_param = 'FLUORESCENCE_VOLTAGE_CHLA_STD';
      o_paramSensor = 'FLUOROMETER_CHLA';
      o_paramUnits = 'volt';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'FLUORESCENCE_VOLTAGE_CHLA_MED'}
      o_param = 'FLUORESCENCE_VOLTAGE_CHLA_MED';
      o_paramSensor = 'FLUOROMETER_CHLA';
      o_paramUnits = 'volt';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

end

return

% ------------------------------------------------------------------------------
% Update parameter list for cdom associated parameters.
%
% SYNTAX :
%  [o_metaData] = update_parameter_list_cdom(a_metaData, a_decoderId)
%
% INPUT PARAMETERS :
%   a_metaData  : input meta-data to be updated
%   a_decoderId : float decoder Id
%
% OUTPUT PARAMETERS :
%   o_metaData : output updated meta-data
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   03/24/2017 - RNU - creation
% ------------------------------------------------------------------------------
function [o_metaData] = update_parameter_list_cdom(a_metaData, a_decoderId)

% parameter added "on the fly" to meta-data file
global g_decArgo_addParamListCdom;

% sensor list
global g_decArgo_sensorMountedOnFloat;


paramList = [];
switch (a_decoderId)
   case {105, 106, 107, 110, 111, 112, 113, 114, 116, ...
         121, 122, 123, 124, 125, 126, 127, 128, 129, 130, 134, 135, 136, 138, 139, 141, ...
         1322, 1323, 1121, 1122, 1123, 1124, 1125, 1126, 1127, 1128, 1129, 1130, 1131, 1132}
      if (~isempty(g_decArgo_sensorMountedOnFloat) && ismember('ECO3', g_decArgo_sensorMountedOnFloat))
         paramList = [ ...
            {'FLUORESCENCE_CDOM'} ...
            {'CDOM'} ...
            ];
      end
end

if (~isempty(g_decArgo_addParamListCdom))
   paramList = [paramList g_decArgo_addParamListCdom];
end

% add parameter associated fields
o_metaData = generate_parameter_fields(a_metaData, paramList);

return

% ------------------------------------------------------------------------------
% Update meta-data for cdom associated parameters.
%
% SYNTAX :
%  [o_param, o_paramSensor, o_paramUnits, o_paramAccuracy, o_paramResolution, ...
%    o_preCalibEq, o_preCalibCoef, o_preCalibComment] = get_meta_data_cdom(a_paramName, a_decoderId, a_metaData)
%
% INPUT PARAMETERS :
%   a_paramName : input parameter to be updated
%   a_decoderId : float decoder Id
%   a_metaData  : input meta-data
%
% OUTPUT PARAMETERS :
%   o_param           : output updated PARAMETER information
%   o_paramSensor     : output updated PARAMETER_SENSOR information
%   o_paramUnits      : output updated PARAMETER_UNITS information
%   o_paramAccuracy   : output updated PARAMETER_ACCURACY information
%   o_paramResolution : output updated PARAMETER_RESOLUTION information
%   o_preCalibEq      : output updated PREDEPLOYMENT_CALIB_EQUATION information
%   o_preCalibCoef    : output updated PREDEPLOYMENT_CALIB_COEFFICIENT information
%   o_preCalibComment : output updated PARAMETER_ACCURACY information
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   03/24/2017 - RNU - creation
% ------------------------------------------------------------------------------
function [o_param, o_paramSensor, o_paramUnits, o_paramAccuracy, o_paramResolution, ...
   o_preCalibEq, o_preCalibCoef, o_preCalibComment] = get_meta_data_cdom(a_paramName, a_decoderId, a_metaData)

% output parameters initialization
o_param = '';
o_paramSensor = '';
o_paramUnits = '';
o_paramAccuracy = '';
o_paramResolution = '';
o_preCalibEq = '';
o_preCalibCoef = '';
o_preCalibComment = '';

% current float WMO number
global g_decArgo_floatNum;

% arrays to store calibration information
global g_decArgo_calibInfo;

% sensor list
global g_decArgo_sensorMountedOnFloat;


if ~(~isempty(g_decArgo_sensorMountedOnFloat) && ismember('TRIDENTE', g_decArgo_sensorMountedOnFloat) && ~ismember('TRIDENTE2', g_decArgo_sensorMountedOnFloat))

   switch (a_decoderId)
      case {105, 106, 107, 110, 111, 112, 113, 114, 116, ...
            121, 122, 123, 124, 125, 126, 127, 128, 129, 130, 134, 135, 136, 138, 139, 141, 142, ...
            1322, 1323, 1121, 1122, 1123, 1124, 1125, 1126, 1127, 1128, 1129, 1130, 1131, 1132}
         switch (a_paramName)

            case {'FLUORESCENCE_CDOM'}
               o_param = 'FLUORESCENCE_CDOM';
               o_paramSensor = 'FLUOROMETER_CDOM';
               o_paramUnits = 'count';
               o_paramAccuracy = '';
               o_paramResolution = '';
               o_preCalibEq = 'none';
               o_preCalibCoef = 'none';
               o_preCalibComment = 'Uncalibrated fluorescence from coloured dissolved organic matter sensor';

            case {'CDOM'}

               % get calibration information
               if (isempty(g_decArgo_calibInfo))
                  fprintf('ERROR: Float #%d: missing CDOM calibration information\n', ...
                     g_decArgo_floatNum);
                  return
               elseif (isfield(g_decArgo_calibInfo, 'ECO3') && ...
                     isfield(g_decArgo_calibInfo.ECO3, 'ScaleFactCDOM') && ...
                     isfield(g_decArgo_calibInfo.ECO3, 'DarkCountCDOM'))
                  scaleFactCDOM = double(g_decArgo_calibInfo.ECO3.ScaleFactCDOM);
                  darkCountCDOM = double(g_decArgo_calibInfo.ECO3.DarkCountCDOM);
               else
                  fprintf('ERROR: Float #%d: inconsistent CDOM calibration information\n', ...
                     g_decArgo_floatNum);
                  return
               end

               o_param = 'CDOM';
               o_paramSensor = 'FLUOROMETER_CDOM';
               o_paramUnits = 'ppb';
               o_paramAccuracy = '';
               o_paramResolution = '';
               o_preCalibEq = 'CDOM=(FLUORESCENCE_CDOM-DARK_CDOM)*SCALE_CDOM';
               o_preCalibCoef = sprintf('SCALE_CDOM=%g, DARK_CDOM=%g', ...
                  scaleFactCDOM, darkCountCDOM);
               o_preCalibComment = '';

         end
   end

else % TRIDENTE sensor

   switch (a_paramName)

      case {'CDOM'}
         o_param = 'CDOM';
         o_paramSensor = 'AUX_FLUOROMETER_CDOM';
         o_paramUnits = 'ppb';
         o_paramAccuracy = '';
         o_paramResolution = '';
         o_preCalibEq = 'n/a';
         o_preCalibCoef = 'n/a';
         o_preCalibComment = '';

      case {'CDOM_STD'}
         o_param = 'CDOM_STD';
         o_paramSensor = 'AUX_FLUOROMETER_CDOM';
         o_paramUnits = 'ppb';
         o_paramAccuracy = '';
         o_paramResolution = '';
         o_preCalibEq = 'n/a';
         o_preCalibCoef = 'n/a';
         o_preCalibComment = '';

      case {'CDOM_MED'}
         o_param = 'CDOM_MED';
         o_paramSensor = 'AUX_FLUOROMETER_CDOM';
         o_paramUnits = 'ppb';
         o_paramAccuracy = '';
         o_paramResolution = '';
         o_preCalibEq = 'n/a';
         o_preCalibCoef = 'n/a';
         o_preCalibComment = '';

   end
end

switch (a_paramName)

   case {'FLUORESCENCE_CDOM_STD'}
      o_param = 'FLUORESCENCE_CDOM_STD';
      o_paramSensor = 'FLUOROMETER_CDOM';
      o_paramUnits = 'count';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'FLUORESCENCE_CDOM_MED'}
      o_param = 'FLUORESCENCE_CDOM_MED';
      o_paramSensor = 'FLUOROMETER_CDOM';
      o_paramUnits = 'count';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

end

return

% ------------------------------------------------------------------------------
% Update parameter list for nitrate associated parameters.
%
% SYNTAX :
%  [o_metaData] = update_parameter_list_nitrate(a_metaData, a_decoderId)
%
% INPUT PARAMETERS :
%   a_metaData  : input meta-data to be updated
%   a_decoderId : float decoder Id
%
% OUTPUT PARAMETERS :
%   o_metaData : output updated meta-data
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   06/27/2016 - RNU - creation
% ------------------------------------------------------------------------------
function [o_metaData] = update_parameter_list_nitrate(a_metaData, a_decoderId)

% sensor list
global g_decArgo_sensorMountedOnFloat;


paramList = [];
switch (a_decoderId)
   case {105, 106, 107, 109, 111, 112, 114, 115, ...
         121, 122, 123, 124, 125, 126, 128, 129, 130, 131, 132, 133, 135, 138, 139, 140, 142, 143}
      if (~isempty(g_decArgo_sensorMountedOnFloat) && ismember('SUNA', g_decArgo_sensorMountedOnFloat))
         paramList = [ ...
            {'UV_INTENSITY_NITRATE'} ...
            {'UV_INTENSITY_DARK_NITRATE'} ...
            {'UV_INTENSITY_DARK_NITRATE_STD'} ...
            {'NITRATE'} ...
            {'FIT_ERROR_NITRATE'} ...
            {'TEMP_NITRATE'} ...
            {'TEMP_SPECTROPHOTOMETER_NITRATE'} ...
            {'HUMIDITY_NITRATE'} ...
            ];
      end
   case {110, 113, 116, 127, 134, 136, 137, 141}
      if (~isempty(g_decArgo_sensorMountedOnFloat) && ismember('SUNA', g_decArgo_sensorMountedOnFloat))
         paramList = [ ...
            {'UV_INTENSITY_NITRATE'} ...
            {'UV_INTENSITY_DARK_NITRATE'} ...
            {'UV_INTENSITY_DARK_NITRATE_STD'} ...
            {'NITRATE'} ...
            {'BISULFIDE'} ...
            {'FIT_ERROR_NITRATE'} ...
            {'TEMP_NITRATE'} ...
            {'TEMP_SPECTROPHOTOMETER_NITRATE'} ...
            {'HUMIDITY_NITRATE'} ...
            ];
      end
end

% add parameter associated fields
o_metaData = generate_parameter_fields(a_metaData, paramList);

return

% ------------------------------------------------------------------------------
% Update meta-data for nitrate associated parameters.
%
% SYNTAX :
%  [o_param, o_paramSensor, o_paramUnits, o_paramAccuracy, o_paramResolution, ...
%    o_preCalibEq, o_preCalibCoef, o_preCalibComment] = get_meta_data_nitrate(a_paramName, a_decoderId)
%
% INPUT PARAMETERS :
%   a_paramName : input parameter to be updated
%   a_decoderId : float decoder Id
%
% OUTPUT PARAMETERS :
%   o_param           : output updated PARAMETER information
%   o_paramSensor     : output updated PARAMETER_SENSOR information
%   o_paramUnits      : output updated PARAMETER_UNITS information
%   o_paramAccuracy   : output updated PARAMETER_ACCURACY information
%   o_paramResolution : output updated PARAMETER_RESOLUTION information
%   o_preCalibEq      : output updated PREDEPLOYMENT_CALIB_EQUATION information
%   o_preCalibCoef    : output updated PREDEPLOYMENT_CALIB_COEFFICIENT information
%   o_preCalibComment : output updated PARAMETER_ACCURACY information
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   06/27/2016 - RNU - creation
% ------------------------------------------------------------------------------
function [o_param, o_paramSensor, o_paramUnits, o_paramAccuracy, o_paramResolution, ...
   o_preCalibEq, o_preCalibCoef, o_preCalibComment] = get_meta_data_nitrate(a_paramName, a_decoderId)

% output parameters initialization
o_param = '';
o_paramSensor = '';
o_paramUnits = '';
o_paramAccuracy = '';
o_paramResolution = '';
o_preCalibEq = '';
o_preCalibCoef = '';
o_preCalibComment = '';

% current float WMO number
global g_decArgo_floatNum;

% arrays to store calibration information
global g_decArgo_calibInfo;

% NITRATE coefficients
global g_decArgo_nitrate_a;
global g_decArgo_nitrate_b;
global g_decArgo_nitrate_c;
global g_decArgo_nitrate_d;
global g_decArgo_nitrate_e;
global g_decArgo_nitrate_opticalWavelengthOffset;

% the float where NITRATE&BISULFIDE are processed together
global g_decArgo_decoderIdListNitrateBisulfide;


switch (a_decoderId)
   case {105, 106, 107, 109, 110, 111, 112, 113, 114, 115, 116, ...
         121, 122, 123, 124, 125, 126, 127, 128, 129, 130, 131, 132, 133, 134, 135, 136, 137, 138, 139, 140, 141, 142, 143}
      switch (a_paramName)

         case {'UV_INTENSITY_NITRATE'}
            o_param = 'UV_INTENSITY_NITRATE';
            o_paramSensor = 'SPECTROPHOTOMETER_NITRATE';
            o_paramUnits = 'count';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'none';
            o_preCalibCoef = 'none';
            o_preCalibComment = 'Intensity of ultra violet flux from nitrate sensor';

         case {'UV_INTENSITY_DARK_NITRATE'}
            o_param = 'UV_INTENSITY_NITRATE';
            o_paramSensor = 'SPECTROPHOTOMETER_NITRATE';
            o_paramUnits = 'count';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'none';
            o_preCalibCoef = 'none';
            o_preCalibComment = 'Intensity of ultra violet flux dark measurement from nitrate sensor';

         case {'UV_INTENSITY_DARK_NITRATE_STD'}
            o_param = 'UV_INTENSITY_DARK_NITRATE_STD';
            o_paramSensor = 'SPECTROPHOTOMETER_NITRATE';
            o_paramUnits = 'count';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'none';
            o_preCalibCoef = 'none';
            o_preCalibComment = 'Standard deviation of intensity of ultra violet flux dark measurement from nitrate sensor';

         case {'NITRATE'}

            if (~ismember(a_decoderId, g_decArgo_decoderIdListNitrateBisulfide))

               % get calibration information
               if (isempty(g_decArgo_calibInfo))
                  fprintf('ERROR: Float #%d: missing NITRATE calibration information\n', ...
                     g_decArgo_floatNum);
                  return
               elseif (isfield(g_decArgo_calibInfo, 'SUNA') && ...
                     isfield(g_decArgo_calibInfo.SUNA, 'TabOpticalWavelengthUv') && ...
                     isfield(g_decArgo_calibInfo.SUNA, 'TabENitrate') && ...
                     isfield(g_decArgo_calibInfo.SUNA, 'TabESwaNitrate') && ...
                     isfield(g_decArgo_calibInfo.SUNA, 'TabUvIntensityRefNitrate') && ...
                     isfield(g_decArgo_calibInfo.SUNA, 'TEMP_CAL_NITRATE') && ...
                     isfield(g_decArgo_calibInfo.SUNA, 'SunaVerticalOffset') && ...
                     isfield(g_decArgo_calibInfo.SUNA, 'FloatPixelBegin') && ...
                     isfield(g_decArgo_calibInfo.SUNA, 'FloatPixelEnd'))
                  tabOpticalWavelengthUv = g_decArgo_calibInfo.SUNA.TabOpticalWavelengthUv;
                  tabENitrate = g_decArgo_calibInfo.SUNA.TabENitrate;
                  tabESwaNitrate = g_decArgo_calibInfo.SUNA.TabESwaNitrate;
                  tabUvIntensityRefNitrate = g_decArgo_calibInfo.SUNA.TabUvIntensityRefNitrate;
                  tempCalNitrate = g_decArgo_calibInfo.SUNA.TEMP_CAL_NITRATE;
                  sunaVerticalOffset = g_decArgo_calibInfo.SUNA.SunaVerticalOffset;
                  floatPixelBegin = g_decArgo_calibInfo.SUNA.FloatPixelBegin;
                  floatPixelEnd = g_decArgo_calibInfo.SUNA.FloatPixelEnd;
               else
                  fprintf('ERROR: Float #%d: inconsistent NITRATE calibration information\n', ...
                     g_decArgo_floatNum);
                  return
               end

               if (isempty(floatPixelBegin) || isempty(floatPixelEnd))
                  fprintf('WARNING: Float #%d: SUNA information (PIXEL_BEGIN, PIXEL_END) are missing\n', ...
                     g_decArgo_floatNum);
                  return
               end

               pixelBegin = find(tabOpticalWavelengthUv >= 217, 1, 'first');
               pixelEnd = find(tabOpticalWavelengthUv <= 240, 1, 'last');

               o_param = 'NITRATE';
               o_paramSensor = 'SPECTROPHOTOMETER_NITRATE';
               o_paramUnits = 'umol/kg';
               o_paramAccuracy = '3';
               o_paramResolution = '0.01';

               o_preCalibEq = 'The sensor returns UV_INTENSITY_DARK_NITRATE and UV_INTENSITY_NITRATE(Ntrans), a subset of continuous pixels of UV_INTENSITY_NITRATE(N), N = 1 to 256. The Ntrans indices span the interval [PIXEL_START, PIXEL_END] subset of the original array (1 to 256). Thus Ntrans(i) refers to pixel N = (PIXEL_START+i-1). PIXEL_START and PIXEL_END are defined from calibration data so that the [PIXEL_START, PIXEL_END] interval is the smallest interval of pixels that correspond to the [217 nm, 250 nm] interval of wavelengths. Only a subset of the [PIXEL_START, PIXEL_END] interval is processed to compute nitrate concentration. This subset is defined as the [PIXEL_FIT_START, PIXEL_FIT_END] interval which is the smallest interval of pixels that correspond to the [217 nm, 240 nm] interval of wavelengths (thus PIXEL_FIT_START = PIXEL_START). In the following equations the data are computed for each pixel R = PIXEL_FIT_START to PIXEL_FIT_END; ABSORBANCE_SW(R)=-log10[(UV_INTENSITY_NITRATE(R)-UV_INTENSITY_DARK_NITRATE)/UV_INTENSITY_REF_NITRATE(R)]; DIFF_OPTICAL_WAVELENGTH(R)=OPTICAL_WAVELENGTH_UV(R)-OPTICAL_WAVELENGTH_OFFSET; Tcorr(R,T)=(A*DIFF_OPTICAL_WAVELENGTH(R)^4+B*DIFF_OPTICAL_WAVELENGTH(R)^3+C*DIFF_OPTICAL_WAVELENGTH(R)^2+D*DIFF_OPTICAL_WAVELENGTH(R)+E)*(T-TEMP_CAL_NITRATE); E_SWA_INSITU(R)=E_SWA_NITRATE(R)*exp(Tcorr(R,TEMP)); ABSORBANCE_COR_NITRATE(R)=ABSORBANCE_SW(R)-(E_SWA_INSITU(R)*PSAL)*[1-(0.026*PRES/1000)]; Perform a multilinear regression to get MOLAR_NITRATE with estimated ABSORBANCE_COR_NITRATE(R) with ABSORBANCE_COR_NITRATE(R)=BASELINE_INTERCEPT+BASELINE_SLOPE*OPTICAL_WAVELENGTH_UV(R)+MOLAR_NITRATE*E_NITRATE(R); NITRATE=MOLAR_NITRATE/rho, where rho is the potential density [kg/L] calculated from CTD data';

               % try to set o_preCalibCoef without restriction

               uvIntensityRefNitrateStr = sprintf('%.8f,', tabUvIntensityRefNitrate(floatPixelBegin:floatPixelEnd));
               opticalWavelengthUvStr = sprintf('%.2f,', tabOpticalWavelengthUv(floatPixelBegin:floatPixelEnd));
               eSwaNitrateStr = sprintf('%.8f,', tabESwaNitrate(floatPixelBegin:floatPixelEnd));
               eNitrateStr = sprintf('%.8f,', tabENitrate(floatPixelBegin:floatPixelEnd));
               o_preCalibCoef = [ ...
                  sprintf('PIXEL_START=%d, PIXEL_END=%d, PIXEL_FIT_START=%d, PIXEL_FIT_END=%d; ', ...
                  floatPixelBegin, floatPixelEnd, pixelBegin, pixelEnd) ...
                  'UV_INTENSITY_REF_NITRATE(Ntrans)=[' uvIntensityRefNitrateStr(1:end-1) ']; ' ...
                  sprintf('A=%e, B=%e, C=%e, D=%e, E=%e, OPTICAL_WAVELENGTH_OFFSET=%.1f; ', ...
                  g_decArgo_nitrate_a, g_decArgo_nitrate_b, g_decArgo_nitrate_c, g_decArgo_nitrate_d, g_decArgo_nitrate_e, g_decArgo_nitrate_opticalWavelengthOffset) ...
                  'OPTICAL_WAVELENGTH_UV(Ntrans)=[' opticalWavelengthUvStr(1:end-1) ']; ' ...
                  sprintf('TEMP_CAL_NITRATE=%g; ', tempCalNitrate) ...
                  'E_SWA_NITRATE(Ntrans)=[' eSwaNitrateStr(1:end-1) ']; ' ...
                  'E_NITRATE(Ntrans)=[' eNitrateStr(1:end-1) ']' ...
                  ];

               FORMAT_SIZE = 4096;
               if (length(o_preCalibCoef) > FORMAT_SIZE)

                  % even if these floats only measure NITRATE, their SUNA are
                  % configured to send 90 pixels => we should use the
                  % restrictions of "BISULFIDE floats" to be sure to generate a
                  % PREDEPLOYMENT_CALIB_COEFFICIENT of less than 4096 characters
                  uvIntensityRefNitrateStr = [];
                  opticalWavelengthUvStr = [];
                  eSwaNitrateStr = [];
                  eNitrateStr = [];
                  % for id = floatPixelBegin:floatPixelEnd % with floatPixelBegin:floatPixelEnd PREDEPLOYMENT_CALIB_COEFFICIENT exceeds 4096 characters
                  for id = pixelBegin:pixelEnd
                     val = sprintf('%.3f', tabUvIntensityRefNitrate(id));
                     idP = find(val == '.', 1);
                     if (all(val(idP+1:end) == '0'))
                        val(idP:end) = [];
                     end
                     uvIntensityRefNitrateStr = [uvIntensityRefNitrateStr ',' val];

                     val = sprintf('%.2f', tabOpticalWavelengthUv(id));
                     idP = find(val == '.', 1);
                     if (all(val(idP+1:end) == '0'))
                        val(idP:end) = [];
                     end
                     opticalWavelengthUvStr = [opticalWavelengthUvStr ',' val];

                     val = sprintf('%.8f', tabESwaNitrate(id));
                     idP = find(val == '.', 1);
                     if (all(val(idP+1:end) == '0'))
                        val(idP:end) = [];
                     end
                     idN = find((val ~= '0') & (val ~= '.') & (val ~= '-'), 1, 'first');
                     if (any(val(1:idN) == '.'))
                        nd = length(val(idN:end));
                        format = ['%.' num2str(nd-1) 'e'];
                        val = sprintf(format, str2double(val));
                     end
                     eSwaNitrateStr = [eSwaNitrateStr ',' val];

                     val = sprintf('%.8f', tabENitrate(id));
                     idP = find(val == '.', 1);
                     if (all(val(idP+1:end) == '0'))
                        val(idP:end) = [];
                     end
                     idN = find((val ~= '0') & (val ~= '.') & (val ~= '-'), 1, 'first');
                     if (any(val(1:idN) == '.'))
                        nd = length(val(idN:end));
                        format = ['%.' num2str(nd-1) 'e'];
                        val = sprintf(format, str2double(val));
                     end
                     eNitrateStr = [eNitrateStr ',' val];
                  end
                  o_preCalibCoef = [ ...
                     sprintf('PIXEL_START=%d, PIXEL_END=%d, PIXEL_FIT_START=%d, PIXEL_FIT_END=%d; ', ...
                     floatPixelBegin, floatPixelEnd, pixelBegin, pixelEnd) ...
                     'UV_INTENSITY_REF_NITRATE(PIXEL_FIT_START:PIXEL_FIT_END)=[' uvIntensityRefNitrateStr(2:end) ']; ' ...
                     sprintf('A=%e, B=%e, C=%e, D=%e, E=%e, OPTICAL_WAVELENGTH_OFFSET=%.1f; ', ...
                     g_decArgo_nitrate_a, g_decArgo_nitrate_b, g_decArgo_nitrate_c, g_decArgo_nitrate_d, g_decArgo_nitrate_e, g_decArgo_nitrate_opticalWavelengthOffset) ...
                     'OPTICAL_WAVELENGTH_UV(PIXEL_FIT_START:PIXEL_FIT_END)=[' opticalWavelengthUvStr(2:end) ']; ' ...
                     sprintf('TEMP_CAL_NITRATE=%g; ', tempCalNitrate) ...
                     'E_SWA_NITRATE(PIXEL_FIT_START:PIXEL_FIT_END)=[' eSwaNitrateStr(2:end) ']; ' ...
                     'E_NITRATE(PIXEL_FIT_START:PIXEL_FIT_END)=[' eNitrateStr(2:end) ']' ...
                     ];
               end

               o_preCalibComment = 'Nitrate concentration in umol/kg; see Processing Bio-Argo nitrate concentration at the DAC Level, Version 1.1, March 3rd 2018';
            
            else

               % get calibration information
               if (isempty(g_decArgo_calibInfo))
                  fprintf('ERROR: Float #%d: missing NITRATE calibration information\n', ...
                     g_decArgo_floatNum);
                  return
               elseif (isfield(g_decArgo_calibInfo, 'SUNA') && ...
                     isfield(g_decArgo_calibInfo.SUNA, 'TabOpticalWavelengthUv') && ...
                     isfield(g_decArgo_calibInfo.SUNA, 'TabENitrate') && ...
                     isfield(g_decArgo_calibInfo.SUNA, 'TabESwaNitrate') && ...
                     isfield(g_decArgo_calibInfo.SUNA, 'TabEBisulfide') && ...
                     isfield(g_decArgo_calibInfo.SUNA, 'TabUvIntensityRefNitrate') && ...
                     isfield(g_decArgo_calibInfo.SUNA, 'TEMP_CAL_NITRATE') && ...
                     isfield(g_decArgo_calibInfo.SUNA, 'SunaVerticalOffset') && ...
                     isfield(g_decArgo_calibInfo.SUNA, 'FloatPixelBegin') && ...
                     isfield(g_decArgo_calibInfo.SUNA, 'FloatPixelEnd'))
                  tabOpticalWavelengthUv = g_decArgo_calibInfo.SUNA.TabOpticalWavelengthUv;
                  tabENitrate = g_decArgo_calibInfo.SUNA.TabENitrate;
                  tabESwaNitrate = g_decArgo_calibInfo.SUNA.TabESwaNitrate;
                  tabEBisulfide = g_decArgo_calibInfo.SUNA.TabEBisulfide;
                  tabUvIntensityRefNitrate = g_decArgo_calibInfo.SUNA.TabUvIntensityRefNitrate;
                  tempCalNitrate = g_decArgo_calibInfo.SUNA.TEMP_CAL_NITRATE;
                  sunaVerticalOffset = g_decArgo_calibInfo.SUNA.SunaVerticalOffset;
                  floatPixelBegin = g_decArgo_calibInfo.SUNA.FloatPixelBegin;
                  floatPixelEnd = g_decArgo_calibInfo.SUNA.FloatPixelEnd;
               else
                  fprintf('ERROR: Float #%d: inconsistent NITRATE calibration information\n', ...
                     g_decArgo_floatNum);
                  return
               end

               if (isempty(floatPixelBegin) || isempty(floatPixelEnd))
                  fprintf('WARNING: Float #%d: SUNA information (PIXEL_BEGIN, PIXEL_END) are missing\n', ...
                     g_decArgo_floatNum);
                  return
               end

               pixelBegin = find(tabOpticalWavelengthUv >= 217, 1, 'first');
               if (a_decoderId == 116)
                  pixelEnd = floatPixelEnd;
               else
                  pixelEnd = find(tabOpticalWavelengthUv <= 280, 1, 'last');
               end

               o_param = 'NITRATE';
               o_paramSensor = 'SPECTROPHOTOMETER_NITRATE';
               o_paramUnits = 'umol/kg';
               o_paramAccuracy = '3';
               o_paramResolution = '0.01';

               o_preCalibEq = 'The sensor returns UV_INTENSITY_DARK_NITRATE and UV_INTENSITY_NITRATE(Ntrans), a subset of continuous pixels of UV_INTENSITY_NITRATE(N), N = 1 to 256. The Ntrans indices span the interval [PIXEL_START, PIXEL_END] subset of the original array (1 to 256). Thus Ntrans(i) refers to pixel N = (PIXEL_START+i-1). PIXEL_START and PIXEL_END are defined from calibration data so that the [PIXEL_START, PIXEL_END] interval is the smallest interval of pixels that correspond to the [217 nm, 250 nm] interval of wavelengths. Only a subset of the [PIXEL_START, PIXEL_END] interval is processed to compute nitrate concentration. This subset is defined as the [PIXEL_FIT_START, PIXEL_FIT_END] interval which is the smallest interval of pixels that correspond to the [217 nm, 240 nm] interval of wavelengths (thus PIXEL_FIT_START = PIXEL_START). In the following equations the data are computed for each pixel R = PIXEL_FIT_START to PIXEL_FIT_END; ABSORBANCE_SW(R)=-log10[(UV_INTENSITY_NITRATE(R)-UV_INTENSITY_DARK_NITRATE)/UV_INTENSITY_REF_NITRATE(R)]; DIFF_OPTICAL_WAVELENGTH(R)=OPTICAL_WAVELENGTH_UV(R)-OPTICAL_WAVELENGTH_OFFSET; Tcorr(R,T)=(A*DIFF_OPTICAL_WAVELENGTH(R)^4+B*DIFF_OPTICAL_WAVELENGTH(R)^3+C*DIFF_OPTICAL_WAVELENGTH(R)^2+D*DIFF_OPTICAL_WAVELENGTH(R)+E)*(T-TEMP_CAL_NITRATE); E_SWA_INSITU(R)=E_SWA_NITRATE(R)*exp(Tcorr(R,TEMP)); ABSORBANCE_COR_NITRATE(R)=ABSORBANCE_SW(R)-(E_SWA_INSITU(R)*PSAL)*[1-(0.026*PRES/1000)]; Perform a multilinear regression to get MOLAR_NITRATE with estimated ABSORBANCE_COR_NITRATE(R) with ABSORBANCE_COR_NITRATE(R)=BASELINE_INTERCEPT+BASELINE_SLOPE*OPTICAL_WAVELENGTH_UV(R)+MOLAR_NITRATE*E_NITRATE(R); NITRATE=MOLAR_NITRATE/rho, where rho is the potential density [kg/L] calculated from CTD data';

               % for NITRATE&BISULFIDE we have more pixel and we must squeeze
               % their output as possible
               uvIntensityRefNitrateStr = [];
               opticalWavelengthUvStr = [];
               eSwaNitrateStr = [];
               eNitrateStr = [];
               eBisulfideStr = [];

               for id = pixelBegin:pixelEnd
                  val = sprintf('%.3f', tabUvIntensityRefNitrate(id));
                  idP = find(val == '.', 1);
                  if (all(val(idP+1:end) == '0'))
                     val(idP:end) = [];
                  end
                  uvIntensityRefNitrateStr = [uvIntensityRefNitrateStr ',' val];

                  val = sprintf('%.2f', tabOpticalWavelengthUv(id));
                  idP = find(val == '.', 1);
                  if (all(val(idP+1:end) == '0'))
                     val(idP:end) = [];
                  end
                  opticalWavelengthUvStr = [opticalWavelengthUvStr ',' val];

                  val = sprintf('%.8f', tabESwaNitrate(id));
                  idP = find(val == '.', 1);
                  if (all(val(idP+1:end) == '0'))
                     val(idP:end) = [];
                  end
                  idN = find((val ~= '0') & (val ~= '.') & (val ~= '-'), 1, 'first');
                  if (any(val(1:idN) == '.'))
                     nd = length(val(idN:end));
                     format = ['%.' num2str(nd-1) 'e'];
                     val = sprintf(format, str2double(val));
                  end
                  eSwaNitrateStr = [eSwaNitrateStr ',' val];

                  val = sprintf('%.8f', tabENitrate(id));
                  idP = find(val == '.', 1);
                  if (all(val(idP+1:end) == '0'))
                     val(idP:end) = [];
                  end
                  idN = find((val ~= '0') & (val ~= '.') & (val ~= '-'), 1, 'first');
                  if (any(val(1:idN) == '.'))
                     nd = length(val(idN:end));
                     format = ['%.' num2str(nd-1) 'e'];
                     val = sprintf(format, str2double(val));
                  end
                  eNitrateStr = [eNitrateStr ',' val];

                  val = sprintf('%.8f', tabEBisulfide(id));
                  idP = find(val == '.', 1);
                  if (all(val(idP+1:end) == '0'))
                     val(idP:end) = [];
                  end
                  idN = find((val ~= '0') & (val ~= '.') & (val ~= '-'), 1, 'first');
                  if (any(val(1:idN) == '.'))
                     nd = length(val(idN:end));
                     format = ['%.' num2str(nd-1) 'e'];
                     val = sprintf(format, str2double(val));
                  end
                  eBisulfideStr = [eBisulfideStr ',' val];
               end

               o_preCalibCoef = [ ...
                  sprintf('PIXEL_START=%d, PIXEL_END=%d, PIXEL_FIT_START=%d, PIXEL_FIT_END=%d; ', ...
                  floatPixelBegin, floatPixelEnd, pixelBegin, pixelEnd) ...
                  'UV_INTENSITY_REF_NITRATE(PIXEL_FIT_START:PIXEL_FIT_END)=[' uvIntensityRefNitrateStr(2:end) ']; ' ...
                  sprintf('A=%e, B=%e, C=%e, D=%e, E=%e, OPTICAL_WAVELENGTH_OFFSET=%.1f; ', ...
                  g_decArgo_nitrate_a, g_decArgo_nitrate_b, g_decArgo_nitrate_c, g_decArgo_nitrate_d, g_decArgo_nitrate_e, g_decArgo_nitrate_opticalWavelengthOffset) ...
                  'OPTICAL_WAVELENGTH_UV(PIXEL_FIT_START:PIXEL_FIT_END)=[' opticalWavelengthUvStr(2:end) ']; ' ...
                  sprintf('TEMP_CAL_NITRATE=%g; ', tempCalNitrate) ...
                  'E_SWA_NITRATE(PIXEL_FIT_START:PIXEL_FIT_END)=[' eSwaNitrateStr(2:end) ']; ' ...
                  'E_NITRATE(PIXEL_FIT_START:PIXEL_FIT_END)=[' eNitrateStr(2:end) ']' ...
                  ];

               o_preCalibComment = 'Nitrate concentration in umol/kg; see Processing Bio-Argo nitrate concentration at the DAC Level, Version 1.1, March 3rd 2018';
            end

         case {'BISULFIDE'}

            % get calibration information
            if (isempty(g_decArgo_calibInfo))
               fprintf('ERROR: Float #%d: missing NITRATE calibration information\n', ...
                  g_decArgo_floatNum);
               return
            elseif (isfield(g_decArgo_calibInfo, 'SUNA') && ...
                  isfield(g_decArgo_calibInfo.SUNA, 'TabOpticalWavelengthUv') && ...
                  isfield(g_decArgo_calibInfo.SUNA, 'TabENitrate') && ...
                  isfield(g_decArgo_calibInfo.SUNA, 'TabESwaNitrate') && ...
                  isfield(g_decArgo_calibInfo.SUNA, 'TabEBisulfide') && ...
                  isfield(g_decArgo_calibInfo.SUNA, 'TabUvIntensityRefNitrate') && ...
                  isfield(g_decArgo_calibInfo.SUNA, 'TEMP_CAL_NITRATE') && ...
                  isfield(g_decArgo_calibInfo.SUNA, 'SunaVerticalOffset') && ...
                  isfield(g_decArgo_calibInfo.SUNA, 'FloatPixelBegin') && ...
                  isfield(g_decArgo_calibInfo.SUNA, 'FloatPixelEnd'))
               tabOpticalWavelengthUv = g_decArgo_calibInfo.SUNA.TabOpticalWavelengthUv;
               tabENitrate = g_decArgo_calibInfo.SUNA.TabENitrate;
               tabESwaNitrate = g_decArgo_calibInfo.SUNA.TabESwaNitrate;
               tabEBisulfide = g_decArgo_calibInfo.SUNA.TabEBisulfide;
               tabUvIntensityRefNitrate = g_decArgo_calibInfo.SUNA.TabUvIntensityRefNitrate;
               tempCalNitrate = g_decArgo_calibInfo.SUNA.TEMP_CAL_NITRATE;
               sunaVerticalOffset = g_decArgo_calibInfo.SUNA.SunaVerticalOffset;
               floatPixelBegin = g_decArgo_calibInfo.SUNA.FloatPixelBegin;
               floatPixelEnd = g_decArgo_calibInfo.SUNA.FloatPixelEnd;
            else
               fprintf('ERROR: Float #%d: inconsistent NITRATE calibration information\n', ...
                  g_decArgo_floatNum);
               return
            end

            if (isempty(floatPixelBegin) || isempty(floatPixelEnd))
               fprintf('WARNING: Float #%d: SUNA information (PIXEL_BEGIN, PIXEL_END) are missing\n', ...
                  g_decArgo_floatNum);
               return
            end

            pixelBegin = find(tabOpticalWavelengthUv >= 217, 1, 'first');
            if (a_decoderId == 116)
               pixelEnd = floatPixelEnd;
            else
               pixelEnd = find(tabOpticalWavelengthUv <= 280, 1, 'last');
            end

            o_param = 'BISULFIDE';
            o_paramSensor = 'SPECTROPHOTOMETER_NITRATE';
            o_paramUnits = 'umol/kg';
            o_paramAccuracy = '2 umol/kg';
            o_paramResolution = '0.02 umol/kg';

            o_preCalibEq = 'The sensor returns UV_INTENSITY_DARK_NITRATE and UV_INTENSITY_NITRATE(Ntrans), a subset of continuous pixels of UV_INTENSITY_NITRATE(N), N = 1 to 256. The Ntrans indices span the interval [PIXEL_START, PIXEL_END] subset of the original array (1 to 256). Thus Ntrans(i) refers to pixel N = (PIXEL_START+i-1). PIXEL_START and PIXEL_END are defined from calibration data so that the [PIXEL_START, PIXEL_END] interval is the smallest interval of pixels that correspond to the [217 nm, 250 nm] interval of wavelengths. Only a subset of the [PIXEL_START, PIXEL_END] interval is processed to compute nitrate concentration. This subset is defined as the [PIXEL_FIT_START, PIXEL_FIT_END] interval which is the smallest interval of pixels that correspond to the [217 nm, 240 nm] interval of wavelengths (thus PIXEL_FIT_START = PIXEL_START). In the following equations the data are computed for each pixel R = PIXEL_FIT_START to PIXEL_FIT_END; ABSORBANCE_SW(R)=-log10[(UV_INTENSITY_NITRATE(R)-UV_INTENSITY_DARK_NITRATE)/UV_INTENSITY_REF_NITRATE(R)]; DIFF_OPTICAL_WAVELENGTH(R)=OPTICAL_WAVELENGTH_UV(R)-OPTICAL_WAVELENGTH_OFFSET; Tcorr(R,T)=(A*DIFF_OPTICAL_WAVELENGTH(R)^4+B*DIFF_OPTICAL_WAVELENGTH(R)^3+C*DIFF_OPTICAL_WAVELENGTH(R)^2+D*DIFF_OPTICAL_WAVELENGTH(R)+E)*(T-TEMP_CAL_NITRATE); E_SWA_INSITU(R)=E_SWA_NITRATE(R)*exp(Tcorr(R,TEMP)); ABSORBANCE_COR_NITRATE(R)=ABSORBANCE_SW(R)-(E_SWA_INSITU(R)*PSAL)*[1-(0.026*PRES/1000)]; Perform a multilinear regression to get MOLAR_NITRATE with estimated ABSORBANCE_COR_NITRATE(R) with ABSORBANCE_COR_NITRATE(R)=BASELINE_INTERCEPT+BASELINE_SLOPE*OPTICAL_WAVELENGTH_UV(R)+MOLAR_NITRATE*E_NITRATE(R); NITRATE=MOLAR_NITRATE/rho, where rho is the potential density [kg/L] calculated from CTD data';

            % for NITRATE&BISULFIDE we have more pixel and we must squeeze
            % their output as possible

            uvIntensityRefNitrateStr = [];
            opticalWavelengthUvStr = [];
            eSwaNitrateStr = [];
            eNitrateStr = [];
            eBisulfideStr = [];

            for id = pixelBegin:pixelEnd
               val = sprintf('%.3f', tabUvIntensityRefNitrate(id));
               idP = find(val == '.', 1);
               if (all(val(idP+1:end) == '0'))
                  val(idP:end) = [];
               end
               uvIntensityRefNitrateStr = [uvIntensityRefNitrateStr ',' val];

               val = sprintf('%.2f', tabOpticalWavelengthUv(id));
               idP = find(val == '.', 1);
               if (all(val(idP+1:end) == '0'))
                  val(idP:end) = [];
               end
               opticalWavelengthUvStr = [opticalWavelengthUvStr ',' val];

               val = sprintf('%.8f', tabESwaNitrate(id));
               idP = find(val == '.', 1);
               if (all(val(idP+1:end) == '0'))
                  val(idP:end) = [];
               end
               idN = find((val ~= '0') & (val ~= '.') & (val ~= '-'), 1, 'first');
               if (any(val(1:idN) == '.'))
                  nd = length(val(idN:end));
                  format = ['%.' num2str(nd-1) 'e'];
                  val = sprintf(format, str2double(val));
               end
               eSwaNitrateStr = [eSwaNitrateStr ',' val];

               val = sprintf('%.8f', tabENitrate(id));
               idP = find(val == '.', 1);
               if (all(val(idP+1:end) == '0'))
                  val(idP:end) = [];
               end
               idN = find((val ~= '0') & (val ~= '.') & (val ~= '-'), 1, 'first');
               if (any(val(1:idN) == '.'))
                  nd = length(val(idN:end));
                  format = ['%.' num2str(nd-1) 'e'];
                  val = sprintf(format, str2double(val));
               end
               eNitrateStr = [eNitrateStr ',' val];

               val = sprintf('%.8f', tabEBisulfide(id));
               idP = find(val == '.', 1);
               if (all(val(idP+1:end) == '0'))
                  val(idP:end) = [];
               end
               idN = find((val ~= '0') & (val ~= '.') & (val ~= '-'), 1, 'first');
               if (any(val(1:idN) == '.'))
                  nd = length(val(idN:end));
                  format = ['%.' num2str(nd-1) 'e'];
                  val = sprintf(format, str2double(val));
               end
               eBisulfideStr = [eBisulfideStr ',' val];
            end

            o_preCalibCoef = [ ...
               sprintf('PIXEL_START=%d, PIXEL_END=%d, PIXEL_FIT_START=%d, PIXEL_FIT_END=%d; ', ...
               floatPixelBegin, floatPixelEnd, pixelBegin, pixelEnd) ...
               'UV_INTENSITY_REF_NITRATE(PIXEL_FIT_START:PIXEL_FIT_END)=[' uvIntensityRefNitrateStr(2:end) ']; ' ...
               sprintf('A=%e, B=%e, C=%e, D=%e, E=%e, OPTICAL_WAVELENGTH_OFFSET=%.1f; ', ...
               g_decArgo_nitrate_a, g_decArgo_nitrate_b, g_decArgo_nitrate_c, g_decArgo_nitrate_d, g_decArgo_nitrate_e, g_decArgo_nitrate_opticalWavelengthOffset) ...
               'OPTICAL_WAVELENGTH_UV(PIXEL_FIT_START:PIXEL_FIT_END)=[' opticalWavelengthUvStr(2:end) ']; ' ...
               sprintf('TEMP_CAL_NITRATE=%g; ', tempCalNitrate) ...
               'E_BISULFIDE(PIXEL_FIT_START:PIXEL_FIT_END)=[' eBisulfideStr(2:end) ']' ...
               ];

            o_preCalibComment = 'Bisulfide concentration in umol/kg; see Processing Bio-Argo nitrate concentration at the DAC Level, Version 1.1, March 3rd 2018';

         case {'FIT_ERROR_NITRATE'}
            o_param = 'FIT_ERROR_NITRATE';
            o_paramSensor = 'SPECTROPHOTOMETER_NITRATE';
            o_paramUnits = 'dimensionless';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'none';
            o_preCalibCoef = 'none';
            o_preCalibComment = 'Nitrate fit error (dimensionless)';

         case {'TEMP_NITRATE'}
            o_param = 'TEMP_NITRATE';
            o_paramSensor = 'SPECTROPHOTOMETER_NITRATE';
            o_paramUnits = 'degree_Celsius';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'none';
            o_preCalibCoef = 'none';
            o_preCalibComment = 'Internal temperature of the nitrate sensor';

         case {'TEMP_SPECTROPHOTOMETER_NITRATE'}
            o_param = 'TEMP_SPECTROPHOTOMETER_NITRATE';
            o_paramSensor = 'SPECTROPHOTOMETER_NITRATE';
            o_paramUnits = 'degree_Celsius';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'none';
            o_preCalibCoef = 'none';
            o_preCalibComment = 'Temperature of the spectrophotometer';

         case {'HUMIDITY_NITRATE'}
            o_param = 'HUMIDITY_NITRATE';
            o_paramSensor = 'SPECTROPHOTOMETER_NITRATE';
            o_paramUnits = 'percent';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'none';
            o_preCalibCoef = 'none';
            o_preCalibComment = 'Relative humidity inside the SUNA sensor (If > 50% There is a leak)';
      end
end

return

% ------------------------------------------------------------------------------
% Update parameter list for ph associated parameters.
%
% SYNTAX :
%  [o_metaData] = update_parameter_list_ph(a_metaData, a_decoderId)
%
% INPUT PARAMETERS :
%   a_metaData  : input meta-data to be updated
%   a_decoderId : float decoder Id
%
% OUTPUT PARAMETERS :
%   o_metaData : output updated meta-data
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   01/23/2018 - RNU - creation
% ------------------------------------------------------------------------------
function [o_metaData] = update_parameter_list_ph(a_metaData, a_decoderId)

% parameter added "on the fly" to meta-data file
global g_decArgo_addParamListPh;

% sensor list
global g_decArgo_sensorMountedOnFloat;


paramList = [];
switch (a_decoderId)
   case {121, 122, 123, 124, 125}
      if (~isempty(g_decArgo_sensorMountedOnFloat) && ismember('TRANSISTOR_PH', g_decArgo_sensorMountedOnFloat))
         paramList = [ ...
            {'VRS_PH'} ...
            {'VK_PH'} ...
            {'IK_PH'} ...
            {'IB_PH'} ...
            {'PH_IN_SITU_FREE'} ...
            {'PH_IN_SITU_TOTAL'} ...
            ];
      end
   case {1322, 1323, 1121, 1122, 1123, 1124, 1125, 1126, 1127, 1128, 1129, 1130, 1131, 1132, ...
         111, 113, 114, 115, 116, ...
         126, 127, 128, 134, 136}
      if (~isempty(g_decArgo_sensorMountedOnFloat) && ismember('TRANSISTOR_PH', g_decArgo_sensorMountedOnFloat))
         paramList = [ ...
            {'VRS_PH'} ...
            {'PH_IN_SITU_FREE'} ...
            {'PH_IN_SITU_TOTAL'} ...
            ];
      end
end

if (~isempty(g_decArgo_addParamListPh))
   paramList = [paramList g_decArgo_addParamListPh];
end

% add parameter associated fields
o_metaData = generate_parameter_fields(a_metaData, paramList);

return

% ------------------------------------------------------------------------------
% Update meta-data for ph associated parameters.
%
% SYNTAX :
%  [o_param, o_paramSensor, o_paramUnits, o_paramAccuracy, o_paramResolution, ...
%    o_preCalibEq, o_preCalibCoef, o_preCalibComment] = get_meta_data_ph(a_paramName, a_decoderId)
%
% INPUT PARAMETERS :
%   a_paramName : input parameter to be updated
%   a_decoderId : float decoder Id
%
% OUTPUT PARAMETERS :
%   o_param           : output updated PARAMETER information
%   o_paramSensor     : output updated PARAMETER_SENSOR information
%   o_paramUnits      : output updated PARAMETER_UNITS information
%   o_paramAccuracy   : output updated PARAMETER_ACCURACY information
%   o_paramResolution : output updated PARAMETER_RESOLUTION information
%   o_preCalibEq      : output updated PREDEPLOYMENT_CALIB_EQUATION information
%   o_preCalibCoef    : output updated PREDEPLOYMENT_CALIB_COEFFICIENT information
%   o_preCalibComment : output updated PARAMETER_ACCURACY information
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   01/23/2018 - RNU - creation
% ------------------------------------------------------------------------------
function [o_param, o_paramSensor, o_paramUnits, o_paramAccuracy, o_paramResolution, ...
   o_preCalibEq, o_preCalibCoef, o_preCalibComment] = get_meta_data_ph(a_paramName, a_decoderId)

% output parameters initialization
o_param = '';
o_paramSensor = '';
o_paramUnits = '';
o_paramAccuracy = '';
o_paramResolution = '';
o_preCalibEq = '';
o_preCalibCoef = '';
o_preCalibComment = '';

% current float WMO number
global g_decArgo_floatNum;

% arrays to store calibration information
global g_decArgo_calibInfo;


switch (a_decoderId)
   case {121, 122, 123, 124, 125, 126, 127, 128, 129, 130, 131, 132, 133, 134, 135, 136, 137, 138, 139, 140, 141, 142, 143}
      switch (a_paramName)

         case {'VRS_PH'}
            o_param = 'VRS_PH';
            o_paramSensor = 'TRANSISTOR_PH';
            o_paramUnits = 'volt';
            o_paramAccuracy = '0.000030';
            o_paramResolution = '0.000001';
            o_preCalibEq = 'none';
            o_preCalibCoef = 'none';
            o_preCalibComment = 'Voltage difference between reference and source from pH sensor (in volt)';

         case {'VK_PH'}
            o_param = 'VK_PH';
            o_paramSensor = 'TRANSISTOR_PH';
            o_paramUnits = 'volt';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'none';
            o_preCalibCoef = 'none';
            o_preCalibComment = 'Counter electrode voltage of pH sensor (in volt)';

         case {'IK_PH'}
            o_param = 'IK_PH';
            o_paramSensor = 'TRANSISTOR_PH';
            o_paramUnits = 'nanoampere';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'none';
            o_preCalibCoef = 'none';
            o_preCalibComment = 'Counter electrode current of pH sensor (in nanoampere)';

         case {'IB_PH'}
            o_param = 'IB_PH';
            o_paramSensor = 'TRANSISTOR_PH';
            o_paramUnits = 'nanoampere';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'none';
            o_preCalibCoef = 'none';
            o_preCalibComment = 'Base current of pH sensor (in nanoampere)';

         case {'PH_IN_SITU_FREE'}

            transPhK2 = [];

            % get calibration information
            if (isempty(g_decArgo_calibInfo))
               fprintf('WARNING: Float #%d: missing PH_IN_SITU_FREE calibration information\n', ...
                  g_decArgo_floatNum);
               return
            elseif (~isfield(g_decArgo_calibInfo, 'TRANSISTOR_PH'))
               fprintf('WARNING: Float #%d: missing PH_IN_SITU_FREE calibration information\n', ...
                  g_decArgo_floatNum);
               return
            elseif ((isfield(g_decArgo_calibInfo.TRANSISTOR_PH, 'k0')) && ...
                  (isfield(g_decArgo_calibInfo.TRANSISTOR_PH, 'k2')) && ...
                  (isfield(g_decArgo_calibInfo.TRANSISTOR_PH, 'f0')) && ...
                  (isfield(g_decArgo_calibInfo.TRANSISTOR_PH, 'f1')) && ...
                  (isfield(g_decArgo_calibInfo.TRANSISTOR_PH, 'f2')) && ...
                  (isfield(g_decArgo_calibInfo.TRANSISTOR_PH, 'f3')) && ...
                  (isfield(g_decArgo_calibInfo.TRANSISTOR_PH, 'f4')))
               transPhK0 = double(g_decArgo_calibInfo.TRANSISTOR_PH.k0);
               transPhK2 = double(g_decArgo_calibInfo.TRANSISTOR_PH.k2);
               % transPhF0 = double(g_decArgo_calibInfo.TRANSISTOR_PH.f0);
               transPhF1 = double(g_decArgo_calibInfo.TRANSISTOR_PH.f1);
               transPhF2 = double(g_decArgo_calibInfo.TRANSISTOR_PH.f2);
               transPhF3 = double(g_decArgo_calibInfo.TRANSISTOR_PH.f3);
               transPhF4 = double(g_decArgo_calibInfo.TRANSISTOR_PH.f4);
               transPhF5 = [];
               transPhF6 = [];
               if (isfield(g_decArgo_calibInfo.TRANSISTOR_PH, 'f5'))
                  transPhF5 = double(g_decArgo_calibInfo.TRANSISTOR_PH.f5);
                  if (isfield(g_decArgo_calibInfo.TRANSISTOR_PH, 'f6'))
                     transPhF6 = double(g_decArgo_calibInfo.TRANSISTOR_PH.f6);
                  end
               end
            elseif ((isfield(g_decArgo_calibInfo.TRANSISTOR_PH, 'k0')) && ...
                  (isfield(g_decArgo_calibInfo.TRANSISTOR_PH, 'k2f0')) && ...
                  (isfield(g_decArgo_calibInfo.TRANSISTOR_PH, 'k2f1')) && ...
                  (isfield(g_decArgo_calibInfo.TRANSISTOR_PH, 'k2f2')) && ...
                  (isfield(g_decArgo_calibInfo.TRANSISTOR_PH, 'k2f3')) && ...
                  (isfield(g_decArgo_calibInfo.TRANSISTOR_PH, 'f0')) && ...
                  (isfield(g_decArgo_calibInfo.TRANSISTOR_PH, 'f1')) && ...
                  (isfield(g_decArgo_calibInfo.TRANSISTOR_PH, 'f2')) && ...
                  (isfield(g_decArgo_calibInfo.TRANSISTOR_PH, 'f3')) && ...
                  (isfield(g_decArgo_calibInfo.TRANSISTOR_PH, 'f4')) && ...
                  (isfield(g_decArgo_calibInfo.TRANSISTOR_PH, 'f5')) && ...
                  (isfield(g_decArgo_calibInfo.TRANSISTOR_PH, 'f6')))
               transPhK0 = double(g_decArgo_calibInfo.TRANSISTOR_PH.k0);
               transPhK2F0 = double(g_decArgo_calibInfo.TRANSISTOR_PH.k2f0);
               transPhK2F1 = double(g_decArgo_calibInfo.TRANSISTOR_PH.k2f1);
               transPhK2F2 = double(g_decArgo_calibInfo.TRANSISTOR_PH.k2f2);
               transPhK2F3 = double(g_decArgo_calibInfo.TRANSISTOR_PH.k2f3);
               % transPhF0 = double(g_decArgo_calibInfo.TRANSISTOR_PH.f0);
               transPhF1 = double(g_decArgo_calibInfo.TRANSISTOR_PH.f1);
               transPhF2 = double(g_decArgo_calibInfo.TRANSISTOR_PH.f2);
               transPhF3 = double(g_decArgo_calibInfo.TRANSISTOR_PH.f3);
               transPhF4 = double(g_decArgo_calibInfo.TRANSISTOR_PH.f4);
               transPhF5 = double(g_decArgo_calibInfo.TRANSISTOR_PH.f5);
               transPhF6 = double(g_decArgo_calibInfo.TRANSISTOR_PH.f6);
               transPhF7 = [];
               transPhF8 = [];
               transPhF9 = [];
               transPhF10 = [];
               transPhF11 = [];
               transPhF12 = [];
               if (isfield(g_decArgo_calibInfo.TRANSISTOR_PH, 'f7'))
                  transPhF7 = double(g_decArgo_calibInfo.TRANSISTOR_PH.f7);
                  if (isfield(g_decArgo_calibInfo.TRANSISTOR_PH, 'f8'))
                     transPhF8 = double(g_decArgo_calibInfo.TRANSISTOR_PH.f8);
                     if (isfield(g_decArgo_calibInfo.TRANSISTOR_PH, 'f9'))
                        transPhF9 = double(g_decArgo_calibInfo.TRANSISTOR_PH.f9);
                        if (isfield(g_decArgo_calibInfo.TRANSISTOR_PH, 'f10'))
                           transPhF10 = double(g_decArgo_calibInfo.TRANSISTOR_PH.f10);
                           if (isfield(g_decArgo_calibInfo.TRANSISTOR_PH, 'f11'))
                              transPhF11 = double(g_decArgo_calibInfo.TRANSISTOR_PH.f11);
                              if (isfield(g_decArgo_calibInfo.TRANSISTOR_PH, 'f12'))
                                 transPhF12 = double(g_decArgo_calibInfo.TRANSISTOR_PH.f12);
                              end
                           end
                        end
                     end
                  end
               end
            else
               fprintf('ERROR: Float #%d: inconsistent PH_IN_SITU_FREE calibration information\n', ...
                  g_decArgo_floatNum);
               return
            end

            o_param = 'PH_IN_SITU_FREE';
            o_paramSensor = 'TRANSISTOR_PH';
            o_paramUnits = 'dimensionless';
            o_paramAccuracy = '0.05';
            o_paramResolution = '0.0004';
            if (~isempty(transPhK2))
               if (~isempty(transPhF5))
                  o_preCalibEq = 'k0T=k0+k2*TEMP; pcorr=f1*PRES+f2*PRES^2+f3*PRES^3+f4*PRES^4+f5*PRES^5+f6*PRES^6; k0TP=k0T+pcorr; Tk=273.15+TEMP; Cltotal=(0.99889/35.453*PSAL/1.80655)/(1-0.001005*PSAL); ADH=3.4286e-6*TEMP^2+6.7524e-4*TEMP+0.49172143; IonS=19.924*PSAL/(1000-1.005*PSAL); log10gammaHCl=[-ADH*sqrt(IonS)/(1+1.394*sqrt(IonS))]+[(0.08885-0.000111*TEMP)*IonS]; deltaVHCl=17.85+0.1044*TEMP-0.001316*TEMP^2; log10gammaHCLtP=log10gammaHCl+[deltaVHCl*(PRES/10)/(R*Tk*ln(10))/2/10]; PH_IN_SITU_FREE=[(VRS_PH-k0TP)/(R*Tk/F*ln(10))]+[ln(Cltotal)/ln(10)]+2*log10gammaHCLtP-log10(1-0.001005*PSAL)';
                  o_preCalibCoef = sprintf('R=8.31446; F=96485; k0=%g, k2=%g; f1=%g, f2=%g, f3=%g, f4=%g, f5=%g, f6=%g', ...
                     transPhK0, transPhK2, ...
                     transPhF1, transPhF2, transPhF3, transPhF4, transPhF5, transPhF6);
               else
                  o_preCalibEq = 'k0T=k0+k2*TEMP; pcorr=f1*PRES+f2*PRES^2+f3*PRES^3+f4*PRES^4; k0TP=k0T+pcorr; Tk=273.15+TEMP; Cltotal=(0.99889/35.453*PSAL/1.80655)/(1-0.001005*PSAL); ADH=3.4286e-6*TEMP^2+6.7524e-4*TEMP+0.49172143; IonS=19.924*PSAL/(1000-1.005*PSAL); log10gammaHCl=[-ADH*sqrt(IonS)/(1+1.394*sqrt(IonS))]+[(0.08885-0.000111*TEMP)*IonS]; deltaVHCl=17.85+0.1044*TEMP-0.001316*TEMP^2; log10gammaHCLtP=log10gammaHCl+[deltaVHCl*(PRES/10)/(R*Tk*ln(10))/2/10]; PH_IN_SITU_FREE=[(VRS_PH-k0TP)/(R*Tk/F*ln(10))]+[ln(Cltotal)/ln(10)]+2*log10gammaHCLtP-log10(1-0.001005*PSAL)';
                  o_preCalibCoef = sprintf('R=8.31446; F=96485; k0=%g, k2=%g; f1=%g, f2=%g, f3=%g, f4=%g', ...
                     transPhK0, transPhK2, ...
                     transPhF1, transPhF2, transPhF3, transPhF4);
               end
            else
               if (~isempty(transPhF7))
                  o_preCalibEq = 'k2cor=k2f0+k2f1*PRES+k2f2*PRES^2+k2f3*PRES^3;k0T=k0+k2cor*TEMP; pcorr=f1*PRES+f2*PRES^2+f3*PRES^3+f4*PRES^4+f5*PRES^5+f6*PRES^6+f7*PRES^7+f8*PRES^8+f9*PRES^9+f10*PRES^10+f11*PRES^11+f12*PRES^12; k0TP=k0T+pcorr; Tk=273.15+TEMP; Cltotal=(0.99889/35.453*PSAL/1.80655)/(1-0.001005*PSAL); ADH=3.4286e-6*TEMP^2+6.7524e-4*TEMP+0.49172143; IonS=19.924*PSAL/(1000-1.005*PSAL); log10gammaHCl=[-ADH*sqrt(IonS)/(1+1.394*sqrt(IonS))]+[(0.08885-0.000111*TEMP)*IonS]; deltaVHCl=17.85+0.1044*TEMP-0.001316*TEMP^2; log10gammaHCLtP=log10gammaHCl+[deltaVHCl*(PRES/10)/(R*Tk*ln(10))/2/10]; PH_IN_SITU_FREE=[(VRS_PH-k0TP)/(R*Tk/F*ln(10))]+[ln(Cltotal)/ln(10)]+2*log10gammaHCLtP-log10(1-0.001005*PSAL)';
                  o_preCalibCoef = sprintf('R=8.31446; F=96485; k2f0=%g, k2f1=%g, k2f2=%g, k2f3=%g; k0=%g; f1=%g, f2=%g, f3=%g, f4=%g, f5=%g, f6=%g, f7=%g, f8=%g, f9=%g, f10=%g, f11=%g, f12=%g', ...
                     transPhK2F0, transPhK2F1, transPhK2F2, transPhK2F3, ...
                     transPhK0, ...
                     transPhF1, transPhF2, transPhF3, transPhF4, transPhF5, transPhF6, transPhF7, transPhF8, transPhF9, transPhF10, transPhF11, transPhF12);
               else
                  o_preCalibEq = 'k2cor=k2f0+k2f1*PRES+k2f2*PRES^2+k2f3*PRES^3;k0T=k0+k2cor*TEMP; pcorr=f1*PRES+f2*PRES^2+f3*PRES^3+f4*PRES^4+f5*PRES^5+f6*PRES^6+f7*PRES^7+f8*PRES^8+f9*PRES^9+f10*PRES^10+f11*PRES^11+f12*PRES^12; k0TP=k0T+pcorr; Tk=273.15+TEMP; Cltotal=(0.99889/35.453*PSAL/1.80655)/(1-0.001005*PSAL); ADH=3.4286e-6*TEMP^2+6.7524e-4*TEMP+0.49172143; IonS=19.924*PSAL/(1000-1.005*PSAL); log10gammaHCl=[-ADH*sqrt(IonS)/(1+1.394*sqrt(IonS))]+[(0.08885-0.000111*TEMP)*IonS]; deltaVHCl=17.85+0.1044*TEMP-0.001316*TEMP^2; log10gammaHCLtP=log10gammaHCl+[deltaVHCl*(PRES/10)/(R*Tk*ln(10))/2/10]; PH_IN_SITU_FREE=[(VRS_PH-k0TP)/(R*Tk/F*ln(10))]+[ln(Cltotal)/ln(10)]+2*log10gammaHCLtP-log10(1-0.001005*PSAL)';
                  o_preCalibCoef = sprintf('R=8.31446; F=96485; k2f0=%g, k2f1=%g, k2f2=%g, k2f3=%g; k0=%g; f1=%g, f2=%g, f3=%g, f4=%g, f5=%g, f6=%g', ...
                     transPhK2F0, transPhK2F1, transPhK2F2, transPhK2F3, ...
                     transPhK0, ...
                     transPhF1, transPhF2, transPhF3, transPhF4, transPhF5, transPhF6);
               end
            end
            o_preCalibComment = 'Voltage difference between reference and source from pH sensor (in volt).';

         case {'PH_IN_SITU_TOTAL'}

            o_param = 'PH_IN_SITU_TOTAL';
            o_paramSensor = 'TRANSISTOR_PH';
            o_paramUnits = 'dimensionless';
            o_paramAccuracy = '0.05';
            o_paramResolution = '0.0004';
            o_preCalibEq = 'Stotal=(0.14/96.062)*(PSAL/1.80655); Tk=273.15+TEMP; IonS=19.924*PSAL/(1000-1.005*PSAL); Khso4=exp(-4276.1/Tk+141.328-23.093*ln(Tk)+(-13856/Tk+324.57-47.986*ln(Tk))*IonS^0.5+(35474/Tk-771.54+114.723*ln(Tk))*IonS-2698/Tk*IonS^1.5+1776/Tk*IonS^2+ln(1-0.001005*PSAL)); deltaVHSO4=-18.03+0.0466*TEMP+0.000316*TEMP^2; KappaHSO4=(-4.53+0.09*TEMP)/1000; lnKhso4fac=(-deltaVHSO4+0.5*KappaHSO4*(PRES/10))*(PRES/10)/(R*10*Tk); Khso4TPS=Khso4*exp(lnKhso4fac); PH_IN_SITU_TOTAL=PH_IN_SITU_FREE-log10(1+Stotal/Khso4TPS)';
            o_preCalibCoef = 'R=8.31446';
            o_preCalibComment = '';
      end

   case {1322, 1323, 1121, 1122, 1123, 1124, 1125, 1126, 1127, 1128, 1129, 1130, 1131, 1132, ...
         111, 113, 114, 115}

      switch (a_paramName)

         case {'VRS_PH'}
            o_param = 'VRS_PH';
            o_paramSensor = 'TRANSISTOR_PH';
            o_paramUnits = 'volt';
            o_paramAccuracy = '0.000030';
            o_paramResolution = '0.000001';
            o_preCalibEq = 'none';
            o_preCalibCoef = 'none';
            o_preCalibComment = 'Voltage difference between reference and source from pH sensor (in volt)';


         case {'PH_IN_SITU_FREE'}

            transPhK2 = [];

            % get calibration information
            if (isempty(g_decArgo_calibInfo))
               fprintf('WARNING: Float #%d: missing PH_IN_SITU_FREE calibration information\n', ...
                  g_decArgo_floatNum);
               return
            elseif (~isfield(g_decArgo_calibInfo, 'TRANSISTOR_PH'))
               fprintf('WARNING: Float #%d: missing PH_IN_SITU_FREE calibration information\n', ...
                  g_decArgo_floatNum);
            elseif ((isfield(g_decArgo_calibInfo.TRANSISTOR_PH, 'k0')) && ...
                  (isfield(g_decArgo_calibInfo.TRANSISTOR_PH, 'k2')) && ...
                  (isfield(g_decArgo_calibInfo.TRANSISTOR_PH, 'f0')) && ...
                  (isfield(g_decArgo_calibInfo.TRANSISTOR_PH, 'f1')) && ...
                  (isfield(g_decArgo_calibInfo.TRANSISTOR_PH, 'f2')) && ...
                  (isfield(g_decArgo_calibInfo.TRANSISTOR_PH, 'f3')) && ...
                  (isfield(g_decArgo_calibInfo.TRANSISTOR_PH, 'f4')))
               transPhK0 = double(g_decArgo_calibInfo.TRANSISTOR_PH.k0);
               transPhK2 = double(g_decArgo_calibInfo.TRANSISTOR_PH.k2);
               % transPhF0 = double(g_decArgo_calibInfo.TRANSISTOR_PH.f0);
               transPhF1 = double(g_decArgo_calibInfo.TRANSISTOR_PH.f1);
               transPhF2 = double(g_decArgo_calibInfo.TRANSISTOR_PH.f2);
               transPhF3 = double(g_decArgo_calibInfo.TRANSISTOR_PH.f3);
               transPhF4 = double(g_decArgo_calibInfo.TRANSISTOR_PH.f4);
               transPhF5 = [];
               transPhF6 = [];
               if (isfield(g_decArgo_calibInfo.TRANSISTOR_PH, 'f5'))
                  transPhF5 = double(g_decArgo_calibInfo.TRANSISTOR_PH.f5);
                  if (isfield(g_decArgo_calibInfo.TRANSISTOR_PH, 'f6'))
                     transPhF6 = double(g_decArgo_calibInfo.TRANSISTOR_PH.f6);
                  end
               end
            elseif ((isfield(g_decArgo_calibInfo.TRANSISTOR_PH, 'k0')) && ...
                  (isfield(g_decArgo_calibInfo.TRANSISTOR_PH, 'k2f0')) && ...
                  (isfield(g_decArgo_calibInfo.TRANSISTOR_PH, 'k2f1')) && ...
                  (isfield(g_decArgo_calibInfo.TRANSISTOR_PH, 'k2f2')) && ...
                  (isfield(g_decArgo_calibInfo.TRANSISTOR_PH, 'k2f3')) && ...
                  (isfield(g_decArgo_calibInfo.TRANSISTOR_PH, 'f0')) && ...
                  (isfield(g_decArgo_calibInfo.TRANSISTOR_PH, 'f1')) && ...
                  (isfield(g_decArgo_calibInfo.TRANSISTOR_PH, 'f2')) && ...
                  (isfield(g_decArgo_calibInfo.TRANSISTOR_PH, 'f3')) && ...
                  (isfield(g_decArgo_calibInfo.TRANSISTOR_PH, 'f4')) && ...
                  (isfield(g_decArgo_calibInfo.TRANSISTOR_PH, 'f5')) && ...
                  (isfield(g_decArgo_calibInfo.TRANSISTOR_PH, 'f6')))
               transPhK0 = double(g_decArgo_calibInfo.TRANSISTOR_PH.k0);
               transPhK2F0 = double(g_decArgo_calibInfo.TRANSISTOR_PH.k2f0);
               transPhK2F1 = double(g_decArgo_calibInfo.TRANSISTOR_PH.k2f1);
               transPhK2F2 = double(g_decArgo_calibInfo.TRANSISTOR_PH.k2f2);
               transPhK2F3 = double(g_decArgo_calibInfo.TRANSISTOR_PH.k2f3);
               % transPhF0 = double(g_decArgo_calibInfo.TRANSISTOR_PH.f0);
               transPhF1 = double(g_decArgo_calibInfo.TRANSISTOR_PH.f1);
               transPhF2 = double(g_decArgo_calibInfo.TRANSISTOR_PH.f2);
               transPhF3 = double(g_decArgo_calibInfo.TRANSISTOR_PH.f3);
               transPhF4 = double(g_decArgo_calibInfo.TRANSISTOR_PH.f4);
               transPhF5 = double(g_decArgo_calibInfo.TRANSISTOR_PH.f5);
               transPhF6 = double(g_decArgo_calibInfo.TRANSISTOR_PH.f6);
               transPhF7 = [];
               transPhF8 = [];
               transPhF9 = [];
               transPhF10 = [];
               transPhF11 = [];
               transPhF12 = [];
               if (isfield(g_decArgo_calibInfo.TRANSISTOR_PH, 'f7'))
                  transPhF7 = double(g_decArgo_calibInfo.TRANSISTOR_PH.f7);
                  if (isfield(g_decArgo_calibInfo.TRANSISTOR_PH, 'f8'))
                     transPhF8 = double(g_decArgo_calibInfo.TRANSISTOR_PH.f8);
                     if (isfield(g_decArgo_calibInfo.TRANSISTOR_PH, 'f9'))
                        transPhF9 = double(g_decArgo_calibInfo.TRANSISTOR_PH.f9);
                        if (isfield(g_decArgo_calibInfo.TRANSISTOR_PH, 'f10'))
                           transPhF10 = double(g_decArgo_calibInfo.TRANSISTOR_PH.f10);
                           if (isfield(g_decArgo_calibInfo.TRANSISTOR_PH, 'f11'))
                              transPhF11 = double(g_decArgo_calibInfo.TRANSISTOR_PH.f11);
                              if (isfield(g_decArgo_calibInfo.TRANSISTOR_PH, 'f12'))
                                 transPhF12 = double(g_decArgo_calibInfo.TRANSISTOR_PH.f12);
                              end
                           end
                        end
                     end
                  end
               end
            else
               fprintf('ERROR: Float #%d: inconsistent PH_IN_SITU_FREE calibration information\n', ...
                  g_decArgo_floatNum);
               return
            end

            o_param = 'PH_IN_SITU_FREE';
            o_paramSensor = 'TRANSISTOR_PH';
            o_paramUnits = 'dimensionless';
            o_paramAccuracy = '0.05';
            o_paramResolution = '0.0004';
            if (~isempty(transPhK2))
               if (~isempty(transPhF5))
                  o_preCalibEq = 'k0T=k0+k2*TEMP; pcorr=f1*PRES+f2*PRES^2+f3*PRES^3+f4*PRES^4+f5*PRES^5+f6*PRES^6; k0TP=k0T+pcorr; Tk=273.15+TEMP; Cltotal=(0.99889/35.453*PSAL/1.80655)/(1-0.001005*PSAL); ADH=3.4286e-6*TEMP^2+6.7524e-4*TEMP+0.49172143; IonS=19.924*PSAL/(1000-1.005*PSAL); log10gammaHCl=[-ADH*sqrt(IonS)/(1+1.394*sqrt(IonS))]+[(0.08885-0.000111*TEMP)*IonS]; deltaVHCl=17.85+0.1044*TEMP-0.001316*TEMP^2; log10gammaHCLtP=log10gammaHCl+[deltaVHCl*(PRES/10)/(R*Tk*ln(10))/2/10]; PH_IN_SITU_FREE=[(VRS_PH-k0TP)/(R*Tk/F*ln(10))]+[ln(Cltotal)/ln(10)]+2*log10gammaHCLtP-log10(1-0.001005*PSAL)';
                  o_preCalibCoef = sprintf('R=8.31446; F=96485; k0=%g, k2=%g; f1=%g, f2=%g, f3=%g, f4=%g, f5=%g, f6=%g', ...
                     transPhK0, transPhK2, ...
                     transPhF1, transPhF2, transPhF3, transPhF4, transPhF5, transPhF6);
               else
                  o_preCalibEq = 'k0T=k0+k2*TEMP; pcorr=f1*PRES+f2*PRES^2+f3*PRES^3+f4*PRES^4; k0TP=k0T+pcorr; Tk=273.15+TEMP; Cltotal=(0.99889/35.453*PSAL/1.80655)/(1-0.001005*PSAL); ADH=3.4286e-6*TEMP^2+6.7524e-4*TEMP+0.49172143; IonS=19.924*PSAL/(1000-1.005*PSAL); log10gammaHCl=[-ADH*sqrt(IonS)/(1+1.394*sqrt(IonS))]+[(0.08885-0.000111*TEMP)*IonS]; deltaVHCl=17.85+0.1044*TEMP-0.001316*TEMP^2; log10gammaHCLtP=log10gammaHCl+[deltaVHCl*(PRES/10)/(R*Tk*ln(10))/2/10]; PH_IN_SITU_FREE=[(VRS_PH-k0TP)/(R*Tk/F*ln(10))]+[ln(Cltotal)/ln(10)]+2*log10gammaHCLtP-log10(1-0.001005*PSAL)';
                  o_preCalibCoef = sprintf('R=8.31446; F=96485; k0=%g, k2=%g; f1=%g, f2=%g, f3=%g, f4=%g', ...
                     transPhK0, transPhK2, ...
                     transPhF1, transPhF2, transPhF3, transPhF4);
               end
            else
               if (~isempty(transPhF7))
                  o_preCalibEq = 'k2cor=k2f0+k2f1*PRES+k2f2*PRES^2+k2f3*PRES^3;k0T=k0+k2cor*TEMP; pcorr=f1*PRES+f2*PRES^2+f3*PRES^3+f4*PRES^4+f5*PRES^5+f6*PRES^6+f7*PRES^7+f8*PRES^8+f9*PRES^9+f10*PRES^10+f11*PRES^11+f12*PRES^12; k0TP=k0T+pcorr; Tk=273.15+TEMP; Cltotal=(0.99889/35.453*PSAL/1.80655)/(1-0.001005*PSAL); ADH=3.4286e-6*TEMP^2+6.7524e-4*TEMP+0.49172143; IonS=19.924*PSAL/(1000-1.005*PSAL); log10gammaHCl=[-ADH*sqrt(IonS)/(1+1.394*sqrt(IonS))]+[(0.08885-0.000111*TEMP)*IonS]; deltaVHCl=17.85+0.1044*TEMP-0.001316*TEMP^2; log10gammaHCLtP=log10gammaHCl+[deltaVHCl*(PRES/10)/(R*Tk*ln(10))/2/10]; PH_IN_SITU_FREE=[(VRS_PH-k0TP)/(R*Tk/F*ln(10))]+[ln(Cltotal)/ln(10)]+2*log10gammaHCLtP-log10(1-0.001005*PSAL)';
                  o_preCalibCoef = sprintf('R=8.31446; F=96485; k2f0=%g, k2f1=%g, k2f2=%g, k2f3=%g; k0=%g; f1=%g, f2=%g, f3=%g, f4=%g, f5=%g, f6=%g, f7=%g, f8=%g, f9=%g, f10=%g, f11=%g, f12=%g', ...
                     transPhK2F0, transPhK2F1, transPhK2F2, transPhK2F3, ...
                     transPhK0, ...
                     transPhF1, transPhF2, transPhF3, transPhF4, transPhF5, transPhF6, transPhF7, transPhF8, transPhF9, transPhF10, transPhF11, transPhF12);
               else
                  o_preCalibEq = 'k2cor=k2f0+k2f1*PRES+k2f2*PRES^2+k2f3*PRES^3;k0T=k0+k2cor*TEMP; pcorr=f1*PRES+f2*PRES^2+f3*PRES^3+f4*PRES^4+f5*PRES^5+f6*PRES^6+f7*PRES^7+f8*PRES^8+f9*PRES^9+f10*PRES^10+f11*PRES^11+f12*PRES^12; k0TP=k0T+pcorr; Tk=273.15+TEMP; Cltotal=(0.99889/35.453*PSAL/1.80655)/(1-0.001005*PSAL); ADH=3.4286e-6*TEMP^2+6.7524e-4*TEMP+0.49172143; IonS=19.924*PSAL/(1000-1.005*PSAL); log10gammaHCl=[-ADH*sqrt(IonS)/(1+1.394*sqrt(IonS))]+[(0.08885-0.000111*TEMP)*IonS]; deltaVHCl=17.85+0.1044*TEMP-0.001316*TEMP^2; log10gammaHCLtP=log10gammaHCl+[deltaVHCl*(PRES/10)/(R*Tk*ln(10))/2/10]; PH_IN_SITU_FREE=[(VRS_PH-k0TP)/(R*Tk/F*ln(10))]+[ln(Cltotal)/ln(10)]+2*log10gammaHCLtP-log10(1-0.001005*PSAL)';
                  o_preCalibCoef = sprintf('R=8.31446; F=96485; k2f0=%g, k2f1=%g, k2f2=%g, k2f3=%g; k0=%g; f1=%g, f2=%g, f3=%g, f4=%g, f5=%g, f6=%g', ...
                     transPhK2F0, transPhK2F1, transPhK2F2, transPhK2F3, ...
                     transPhK0, ...
                     transPhF1, transPhF2, transPhF3, transPhF4, transPhF5, transPhF6);
               end
            end
            o_preCalibComment = 'Voltage difference between reference and source from pH sensor (in volt).';

         case {'PH_IN_SITU_TOTAL'}

            o_param = 'PH_IN_SITU_TOTAL';
            o_paramSensor = 'TRANSISTOR_PH';
            o_paramUnits = 'dimensionless';
            o_paramAccuracy = '0.05';
            o_paramResolution = '0.0004';
            o_preCalibEq = 'Stotal=(0.14/96.062)*(PSAL/1.80655); Tk=273.15+TEMP; IonS=19.924*PSAL/(1000-1.005*PSAL); Khso4=exp(-4276.1/Tk+141.328-23.093*ln(Tk)+(-13856/Tk+324.57-47.986*ln(Tk))*IonS^0.5+(35474/Tk-771.54+114.723*ln(Tk))*IonS-2698/Tk*IonS^1.5+1776/Tk*IonS^2+ln(1-0.001005*PSAL)); deltaVHSO4=-18.03+0.0466*TEMP+0.000316*TEMP^2; KappaHSO4=(-4.53+0.09*TEMP)/1000; lnKhso4fac=(-deltaVHSO4+0.5*KappaHSO4*(PRES/10))*(PRES/10)/(R*10*Tk); Khso4TPS=Khso4*exp(lnKhso4fac); PH_IN_SITU_TOTAL=PH_IN_SITU_FREE-log10(1+Stotal/Khso4TPS)';
            o_preCalibCoef = 'R=8.31446';
            o_preCalibComment = '';

         case {'NB_SAMPLE_SFET'}
            o_param = 'NB_SAMPLE_SFET';
            o_paramSensor = 'TRANSISTOR_PH';
            o_paramUnits = 'dimensionless';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'n/a';
            o_preCalibCoef = 'n/a';
            o_preCalibComment = '';

      end
end

switch (a_paramName)

   case {'VRS_PH_STD'}
      o_param = 'VRS_PH_STD';
      o_paramSensor = 'TRANSISTOR_PH';
      o_paramUnits = 'volt';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'VRS_PH_MED'}
      o_param = 'VRS_PH_MED';
      o_paramSensor = 'TRANSISTOR_PH';
      o_paramUnits = 'volt';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'VK_PH_STD'}
      o_param = 'VK_PH_STD';
      o_paramSensor = 'TRANSISTOR_PH';
      o_paramUnits = 'volt';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'VK_PH_MED'}
      o_param = 'VK_PH_MED';
      o_paramSensor = 'TRANSISTOR_PH';
      o_paramUnits = 'volt';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'IK_PH_STD'}
      o_param = 'IK_PH_STD';
      o_paramSensor = 'TRANSISTOR_PH';
      o_paramUnits = 'nanoampere';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'IK_PH_MED'}
      o_param = 'IK_PH_MED';
      o_paramSensor = 'TRANSISTOR_PH';
      o_paramUnits = 'nanoampere';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'IB_PH_STD'}
      o_param = 'IB_PH_STD';
      o_paramSensor = 'TRANSISTOR_PH';
      o_paramUnits = 'nanoampere';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'IB_PH_MED'}
      o_param = 'IB_PH_MED';
      o_paramSensor = 'TRANSISTOR_PH';
      o_paramUnits = 'nanoampere';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

end

return

% ------------------------------------------------------------------------------
% Update parameter list for cp associated parameters.
%
% SYNTAX :
%  [o_metaData] = update_parameter_list_cp(a_metaData, a_decoderId)
%
% INPUT PARAMETERS :
%   a_metaData  : input meta-data to be updated
%   a_decoderId : float decoder Id
%
% OUTPUT PARAMETERS :
%   o_metaData : output updated meta-data
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   01/10/2022 - RNU - creation
% ------------------------------------------------------------------------------
function [o_metaData] = update_parameter_list_cp(a_metaData, a_decoderId)

% lists of managed decoders
global g_decArgo_decoderIdListNkeCts4;
global g_decArgo_decoderIdListNkeCts5Usea;

% parameter added "on the fly" to meta-data file
global g_decArgo_addParamListCp;

% sensor list
global g_decArgo_sensorMountedOnFloat;


paramList = [];
if (ismember(a_decoderId, g_decArgo_decoderIdListNkeCts4))
   if (~isempty(g_decArgo_sensorMountedOnFloat) && ismember('CROVER', g_decArgo_sensorMountedOnFloat))
      paramList = [ ...
         {'CP660'} ...
         ];
   end
elseif (ismember(a_decoderId, g_decArgo_decoderIdListNkeCts5Usea))
   if (~isempty(g_decArgo_sensorMountedOnFloat) && ismember('CROVER', g_decArgo_sensorMountedOnFloat))
      paramList = [ ...
         {'TRANSMITTANCE_PARTICLE_BEAM_ATTENUATION660'} ...
         {'CP660'} ...
         ];
   end
end

if (~isempty(g_decArgo_addParamListCp))
   paramList = [paramList g_decArgo_addParamListCp];
end

% add parameter associated fields
o_metaData = generate_parameter_fields(a_metaData, paramList);

return

% ------------------------------------------------------------------------------
% Update meta-data for cp associated parameters.
%
% SYNTAX :
%  [o_param, o_paramSensor, o_paramUnits, o_paramAccuracy, o_paramResolution, ...
%    o_preCalibEq, o_preCalibCoef, o_preCalibComment] = get_meta_data_cp(a_paramName, a_decoderId)
%
% INPUT PARAMETERS :
%   a_paramName : input parameter to be updated
%   a_decoderId : float decoder Id
%
% OUTPUT PARAMETERS :
%   o_param           : output updated PARAMETER information
%   o_paramSensor     : output updated PARAMETER_SENSOR information
%   o_paramUnits      : output updated PARAMETER_UNITS information
%   o_paramAccuracy   : output updated PARAMETER_ACCURACY information
%   o_paramResolution : output updated PARAMETER_RESOLUTION information
%   o_preCalibEq      : output updated PREDEPLOYMENT_CALIB_EQUATION information
%   o_preCalibCoef    : output updated PREDEPLOYMENT_CALIB_COEFFICIENT information
%   o_preCalibComment : output updated PARAMETER_ACCURACY information
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   01/10/2022 - RNU - creation
% ------------------------------------------------------------------------------
function [o_param, o_paramSensor, o_paramUnits, o_paramAccuracy, o_paramResolution, ...
   o_preCalibEq, o_preCalibCoef, o_preCalibComment] = get_meta_data_cp(a_paramName, a_decoderId)

% output parameters initialization
o_param = '';
o_paramSensor = '';
o_paramUnits = '';
o_paramAccuracy = '';
o_paramResolution = '';
o_preCalibEq = '';
o_preCalibCoef = '';
o_preCalibComment = '';

% lists of managed decoders
global g_decArgo_decoderIdListNkeCts5Usea;

% current float WMO number
global g_decArgo_floatNum;

% arrays to store calibration information
global g_decArgo_calibInfo;


switch (a_paramName)

   case {'TRANSMITTANCE_PARTICLE_BEAM_ATTENUATION660'}
      o_param = 'TRANSMITTANCE_PARTICLE_BEAM_ATTENUATION660';
      o_paramSensor = 'TRANSMISSOMETER_CP660';
      o_paramUnits = 'count';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'CP660'}
      if (ismember(a_decoderId, g_decArgo_decoderIdListNkeCts5Usea))
         % get calibration information
         if (isempty(g_decArgo_calibInfo))
            fprintf('ERROR: Float #%d: missing CP660 calibration information\n', ...
               g_decArgo_floatNum);
            return
         elseif (isfield(g_decArgo_calibInfo, 'CROVER') && ...
               isfield(g_decArgo_calibInfo.CROVER, 'Pathlength_CP660') && ...
               isfield(g_decArgo_calibInfo.CROVER, 'CSCDARK_CP660') && ...
               isfield(g_decArgo_calibInfo.CROVER, 'CSCCAL_CP660'))
            pathLengthCP660 = double(g_decArgo_calibInfo.CROVER.Pathlength_CP660);
            cscDark660 = double(g_decArgo_calibInfo.CROVER.CSCDARK_CP660);
            cscCal660 = double(g_decArgo_calibInfo.CROVER.CSCCAL_CP660);
         else
            fprintf('ERROR: Float #%d: inconsistent CP660 calibration information\n', ...
               g_decArgo_floatNum);
            return
         end

         o_param = 'CP660';
         o_paramSensor = 'TRANSMISSOMETER_CP660';
         o_paramUnits = 'm-1';
         o_paramAccuracy = '';
         o_paramResolution = '';
         o_preCalibEq = 'CP660 = -(1/PATHLENGTH_CP660)*ln((TRANSMITTANCE_PARTICLE_BEAM_ATTENUATION660 - CSCDARK_CP660) / (CSCCAL_CP660 - CSCDARK_CP660))';
         o_preCalibCoef = sprintf('PATHLENGTH_CP660=%g, CSCDARK_CP660=%g, CSCCAL_CP660=%g', ...
            pathLengthCP660, cscDark660, cscCal660);
         o_preCalibComment = '';
      else
         o_param = 'CP660';
         o_paramSensor = 'TRANSMISSOMETER_CP660';
         o_paramUnits = 'm-1';
         o_paramAccuracy = '';
         o_paramResolution = '';
         o_preCalibEq = 'n/a';
         o_preCalibCoef = 'n/a';
         o_preCalibComment = '';
      end

   case {'TRANSMITTANCE_PARTICLE_BEAM_ATTENUATION660_STD'}
      o_param = 'TRANSMITTANCE_PARTICLE_BEAM_ATTENUATION660_STD';
      o_paramSensor = 'TRANSMISSOMETER_CP660';
      o_paramUnits = 'count';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'TRANSMITTANCE_PARTICLE_BEAM_ATTENUATION660_MED'}
      o_param = 'TRANSMITTANCE_PARTICLE_BEAM_ATTENUATION660_MED';
      o_paramSensor = 'TRANSMISSOMETER_CP660';
      o_paramUnits = 'count';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'CP660_STD'}
      o_param = 'CP660_STD';
      o_paramSensor = 'TRANSMISSOMETER_CP660';
      o_paramUnits = 'm-1';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'CP660_MED'}
      o_param = 'CP660_MED';
      o_paramSensor = 'TRANSMISSOMETER_CP660';
      o_paramUnits = 'm-1';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

end

return

% ------------------------------------------------------------------------------
% Update parameter list for turbidity associated parameters.
%
% SYNTAX :
%  [o_metaData] = update_parameter_list_turbidity(a_metaData, a_decoderId)
%
% INPUT PARAMETERS :
%   a_metaData  : input meta-data to be updated
%   a_decoderId : float decoder Id
%
% OUTPUT PARAMETERS :
%   o_metaData : output updated meta-data
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   01/10/2022 - RNU - creation
% ------------------------------------------------------------------------------
function [o_metaData] = update_parameter_list_turbidity(a_metaData, a_decoderId)

% lists of managed decoders
global g_decArgo_decoderIdListNkeCts4;
global g_decArgo_decoderIdListNkeCts5Usea;

% parameter added "on the fly" to meta-data file
global g_decArgo_addParamListTurbidity;

% sensor list
global g_decArgo_sensorMountedOnFloat;


paramList = [];
if (ismember(a_decoderId, g_decArgo_decoderIdListNkeCts4))
   if (~isempty(g_decArgo_sensorMountedOnFloat) && ismember('FLNTU', g_decArgo_sensorMountedOnFloat))
      paramList = [ ...
         {'SIDE_SCATTERING_TURBIDITY'} ...
         {'TURBIDITY'} ...
         ];
   end
elseif (ismember(a_decoderId, g_decArgo_decoderIdListNkeCts5Usea))
   if (~isempty(g_decArgo_sensorMountedOnFloat) && ismember('ECO_FLNTU', g_decArgo_sensorMountedOnFloat))
      paramList = [ ...
         {'SIDE_SCATTERING_TURBIDITY'} ...
         {'TURBIDITY'} ...
         ];
   end
elseif (ismember(a_decoderId, [302 303]))
   if (~isempty(g_decArgo_sensorMountedOnFloat) && ismember('FLNTU', g_decArgo_sensorMountedOnFloat))
      paramList = [ ...
         {'SIDE_SCATTERING_TURBIDITY'} ...
         {'TURBIDITY'} ...
         ];
   end
   if (~isempty(g_decArgo_sensorMountedOnFloat) && ismember('SEAPOINT', g_decArgo_sensorMountedOnFloat))
      paramList = [ ...
         {'VOLTAGE_TURBIDITY'} ...
         {'TURBIDITY_2'} ...
         ];
   end
elseif (ismember(a_decoderId, [1014]))
   paramList = [ ...
      {'SIDE_SCATTERING_TURBIDITY'} ...
      {'TURBIDITY'} ...
      ];
end

if (~isempty(g_decArgo_addParamListTurbidity))
   paramList = [paramList g_decArgo_addParamListTurbidity];
end

% add parameter associated fields
o_metaData = generate_parameter_fields(a_metaData, paramList);

return

% ------------------------------------------------------------------------------
% Update meta-data for turbidity associated parameters.
%
% SYNTAX :
%  [o_param, o_paramSensor, o_paramUnits, o_paramAccuracy, o_paramResolution, ...
%    o_preCalibEq, o_preCalibCoef, o_preCalibComment] = get_meta_data_turbidity(a_paramName, a_decoderId)
%
% INPUT PARAMETERS :
%   a_paramName : input parameter to be updated
%   a_decoderId : float decoder Id
%
% OUTPUT PARAMETERS :
%   o_param           : output updated PARAMETER information
%   o_paramSensor     : output updated PARAMETER_SENSOR information
%   o_paramUnits      : output updated PARAMETER_UNITS information
%   o_paramAccuracy   : output updated PARAMETER_ACCURACY information
%   o_paramResolution : output updated PARAMETER_RESOLUTION information
%   o_preCalibEq      : output updated PREDEPLOYMENT_CALIB_EQUATION information
%   o_preCalibCoef    : output updated PREDEPLOYMENT_CALIB_COEFFICIENT information
%   o_preCalibComment : output updated PARAMETER_ACCURACY information
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   01/10/2022 - RNU - creation
% ------------------------------------------------------------------------------
function [o_param, o_paramSensor, o_paramUnits, o_paramAccuracy, o_paramResolution, ...
   o_preCalibEq, o_preCalibCoef, o_preCalibComment] = get_meta_data_turbidity(a_paramName, a_decoderId)

% output parameters initialization
o_param = '';
o_paramSensor = '';
o_paramUnits = '';
o_paramAccuracy = '';
o_paramResolution = '';
o_preCalibEq = '';
o_preCalibCoef = '';
o_preCalibComment = '';

% lists of managed decoders
global g_decArgo_decoderIdListNkeCts5Usea;

% current float WMO number
global g_decArgo_floatNum;

% arrays to store calibration information
global g_decArgo_calibInfo;


switch (a_paramName)

   case {'SIDE_SCATTERING_TURBIDITY'}
      o_param = 'SIDE_SCATTERING_TURBIDITY';
      o_paramSensor = 'BACKSCATTERINGMETER_TURBIDITY';
      o_paramUnits = 'count';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'TURBIDITY'}

      if (ismember(a_decoderId, g_decArgo_decoderIdListNkeCts5Usea))
         % get calibration information
         if (isempty(g_decArgo_calibInfo))
            fprintf('ERROR: Float #%d: missing ECO_FLNTU calibration information\n', ...
               g_decArgo_floatNum);
            return
         elseif (isfield(g_decArgo_calibInfo, 'ECO_FLNTU') && ...
               isfield(g_decArgo_calibInfo.ECO_FLNTU, 'ScaleFactTurbi') && ...
               isfield(g_decArgo_calibInfo.ECO_FLNTU, 'DarkCountTurbi'))
            scaleFactTurbi = double(g_decArgo_calibInfo.ECO_FLNTU.ScaleFactTurbi);
            darkCountTurbi = double(g_decArgo_calibInfo.ECO_FLNTU.DarkCountTurbi);
         else
            fprintf('ERROR: Float #%d: inconsistent ECO_FLNTU calibration information\n', ...
               g_decArgo_floatNum);
            return
         end

         o_param = 'TURBIDITY';
         o_paramSensor = 'BACKSCATTERINGMETER_TURBIDITY';
         o_paramUnits = 'ntu';
         o_paramAccuracy = '';
         o_paramResolution = '';
         o_preCalibEq = 'TURBIDITY=(SIDE_SCATTERING_TURBIDITY-DARK_TURBIDITY)*SCALE_TURBIDITY';
         o_preCalibCoef = sprintf('SCALE_TURBIDITY=%g, DARK_TURBIDITY=%g', ...
            scaleFactTurbi, darkCountTurbi);
         o_preCalibComment = '';
      else
         o_param = 'TURBIDITY';
         o_paramSensor = 'BACKSCATTERINGMETER_TURBIDITY';
         o_paramUnits = 'ntu';
         o_paramAccuracy = '';
         o_paramResolution = '';
         o_preCalibEq = 'n/a';
         o_preCalibCoef = 'n/a';
         o_preCalibComment = '';
      end

   case {'VOLTAGE_TURBIDITY'}
      o_param = 'VOLTAGE_TURBIDITY';
      o_paramSensor = 'AUX_BACKSCATTERINGMETER_TURBIDITY_2';
      o_paramUnits = 'volt';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'TURBIDITY_2'}
      o_param = 'TURBIDITY_2';
      o_paramSensor = 'AUX_BACKSCATTERINGMETER_TURBIDITY_2';
      o_paramUnits = 'ntu';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'SIDE_SCATTERING_TURBIDITY_STD'}
      o_param = 'SIDE_SCATTERING_TURBIDITY_STD';
      o_paramSensor = 'BACKSCATTERINGMETER_TURBIDITY';
      o_paramUnits = 'count';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'SIDE_SCATTERING_TURBIDITY_MED'}
      o_param = 'SIDE_SCATTERING_TURBIDITY_MED';
      o_paramSensor = 'BACKSCATTERINGMETER_TURBIDITY';
      o_paramUnits = 'count';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'VOLTAGE_TURBIDITY_STD'}
      o_param = 'VOLTAGE_TURBIDITY_STD';
      o_paramSensor = 'AUX_BACKSCATTERINGMETER_TURBIDITY_2';
      o_paramUnits = 'volt';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'VOLTAGE_TURBIDITY_MED'}
      o_param = 'VOLTAGE_TURBIDITY_MED';
      o_paramSensor = 'AUX_BACKSCATTERINGMETER_TURBIDITY_2';
      o_paramUnits = 'volt';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

end

return

% ------------------------------------------------------------------------------
% Update parameter list for rafos associated parameters.
%
% SYNTAX :
%  [o_metaData] = update_parameter_list_rafos(a_metaData, a_decoderId)
%
% INPUT PARAMETERS :
%   a_metaData  : input meta-data to be updated
%   a_decoderId : float decoder Id
%
% OUTPUT PARAMETERS :
%   o_metaData : output updated meta-data
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   03/24/2021 - RNU - creation
% ------------------------------------------------------------------------------
function [o_metaData] = update_parameter_list_rafos(a_metaData, a_decoderId)

% sensor list
global g_decArgo_sensorMountedOnFloat;


paramList = [];
switch (a_decoderId)
   case {1125, 1128, 1129, 1130, 1131, 1132}
      if (~isempty(g_decArgo_sensorMountedOnFloat) && ismember('RAFOS', g_decArgo_sensorMountedOnFloat))
         paramList = [ ...
            {'COR'} ...
            {'RAW_TOA'} ...
            {'TOA'} ...
            {'RAFOS_RTC_TIME'} ...
            ];
      end
end

% add parameter associated fields
o_metaData = generate_parameter_fields(a_metaData, paramList);

return

% ------------------------------------------------------------------------------
% Update meta-data for rafos associated parameters.
%
% SYNTAX :
%  [o_param, o_paramSensor, o_paramUnits, o_paramAccuracy, o_paramResolution, ...
%    o_preCalibEq, o_preCalibCoef, o_preCalibComment] = get_meta_data_rafos(a_paramName, a_decoderId)
%
% INPUT PARAMETERS :
%   a_paramName : input parameter to be updated
%   a_decoderId : float decoder Id
%
% OUTPUT PARAMETERS :
%   o_param           : output updated PARAMETER information
%   o_paramSensor     : output updated PARAMETER_SENSOR information
%   o_paramUnits      : output updated PARAMETER_UNITS information
%   o_paramAccuracy   : output updated PARAMETER_ACCURACY information
%   o_paramResolution : output updated PARAMETER_RESOLUTION information
%   o_preCalibEq      : output updated PREDEPLOYMENT_CALIB_EQUATION information
%   o_preCalibCoef    : output updated PREDEPLOYMENT_CALIB_COEFFICIENT information
%   o_preCalibComment : output updated PARAMETER_ACCURACY information
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   03/24/2021 - RNU - creation
% ------------------------------------------------------------------------------
function [o_param, o_paramSensor, o_paramUnits, o_paramAccuracy, o_paramResolution, ...
   o_preCalibEq, o_preCalibCoef, o_preCalibComment] = get_meta_data_rafos(a_paramName, a_decoderId)

% output parameters initialization
o_param = '';
o_paramSensor = '';
o_paramUnits = '';
o_paramAccuracy = '';
o_paramResolution = '';
o_preCalibEq = '';
o_preCalibCoef = '';
o_preCalibComment = '';

% current float WMO number
global g_decArgo_floatNum;

% arrays to store calibration information
global g_decArgo_calibInfo;


switch (a_decoderId)
   case {1125, 1128, 1129, 1130, 1131, 1132}
      switch (a_paramName)

         case {'COR'}
            o_param = 'COR';
            o_paramSensor = 'AUX_ACOUSTIC_GEOLOCATION';
            o_paramUnits = '';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'none';
            o_preCalibCoef = 'none';
            o_preCalibComment = '';

         case {'RAW_TOA'}
            o_param = 'RAW_TOA';
            o_paramSensor = 'AUX_ACOUSTIC_GEOLOCATION';
            o_paramUnits = '';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'none';
            o_preCalibCoef = 'none';
            o_preCalibComment = '';

         case {'TOA'}
            o_param = 'TOA';
            o_paramSensor = 'AUX_ACOUSTIC_GEOLOCATION';
            o_paramUnits = '';
            o_paramAccuracy = '';
            o_paramResolution = '';

            % get calibration information
            if (isempty(g_decArgo_calibInfo))
               fprintf('WARNING: Float #%d: missing TOA calibration information\n', ...
                  g_decArgo_floatNum);
               return
            elseif ((isfield(g_decArgo_calibInfo, 'RAFOS')) && ...
                  (isfield(g_decArgo_calibInfo.RAFOS, 'SlopeRafosTOA')) && ...
                  (isfield(g_decArgo_calibInfo.RAFOS, 'OffsetRafosTOA')))
               slopeRafosTOA = double(g_decArgo_calibInfo.RAFOS.SlopeRafosTOA);
               offsetRafosTOA = double(g_decArgo_calibInfo.RAFOS.OffsetRafosTOA);
            else
               fprintf('ERROR: Float #%d: inconsistent TOA calibration information\n', ...
                  g_decArgo_floatNum);
               return
            end

            o_preCalibEq = 'TOA = RAW_TOA*SlopeRafosTOA + OffsetRafosTOA';
            o_preCalibCoef = sprintf('SlopeRafosTOA=%.4f; OffsetRafosTOA=%d', ...
               slopeRafosTOA, offsetRafosTOA);
            o_preCalibComment = '';

         case {'RAFOS_RTC_TIME'}
            o_param = 'RAFOS_RTC_TIME';
            o_paramSensor = 'AUX_RAFOS_CLOCK';
            o_paramUnits = '';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'none';
            o_preCalibCoef = 'none';
            o_preCalibComment = '';
      end
end

return

% ------------------------------------------------------------------------------
% Update parameter list for uvp associated parameters.
%
% SYNTAX :
%  [o_metaData] = update_parameter_list_uvp(a_metaData, a_decoderId)
%
% INPUT PARAMETERS :
%   a_metaData  : input meta-data to be updated
%   a_decoderId : float decoder Id
%
% OUTPUT PARAMETERS :
%   o_metaData : output updated meta-data
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   01/04/2023 - RNU - creation
% ------------------------------------------------------------------------------
function [o_metaData] = update_parameter_list_uvp(a_metaData, a_decoderId)

paramList = [];

% current float WMO number
global g_decArgo_floatNum;

% json meta-data
global g_decArgo_jsonMetaData;

% sensor list
global g_decArgo_sensorMountedOnFloat;


if (~isempty(g_decArgo_sensorMountedOnFloat) && ismember('UVP', g_decArgo_sensorMountedOnFloat))

   if (isfield(g_decArgo_jsonMetaData, 'META_AUX_UVP_FIRMWARE_VERSION'))
      uvpFirmVersion = g_decArgo_jsonMetaData.META_AUX_UVP_FIRMWARE_VERSION;
   else
      fprintf('ERROR: Float #%d: ''META_AUX_UVP_FIRMWARE_VERSION'' information not found in META.jon file\n', ...
         g_decArgo_floatNum);
      return
   end

   switch (uvpFirmVersion)
      case '2022.01'
         switch (a_decoderId)
            case {129, 130, 131, 132, 133, 135, 137, 138, 139, 140, 141, 142}
               paramList = [ ...
                  {'NB_IMAGE_PARTICLES'} ... % LPM_V2
                  {'TEMP_PARTICLES'} ... % LPM_V2
                  {'NB_SIZE_SPECTRA_PARTICLES'} ... % LPM_V2
                  {'GREY_SIZE_SPECTRA_PARTICLES'} ... % LPM_V2
                  {'BLACK_NB_IMAGE_PARTICLES'} ... % BLACK_V2
                  {'BLACK_TEMP_PARTICLES'} ... % BLACK_V2
                  {'BLACK_NB_SIZE_SPECTRA_PARTICLES'} ... % BLACK_V2
                  {'NB_IMAGE_CATEGORY'} ... % TAXO_V2
                  {'NB_CATEGORY'} ... % TAXO_V2
                  {'INDEX_CATEGORY'} ... % TAXO_V2
                  {'NB_OBJECT_CATEGORY'} ... % TAXO_V2
                  {'OBJECT_MEAN_VOLUME_CATEGORY'} ... % TAXO_V2
                  {'OBJECT_MEAN_GREY_LEVEL_CATEGORY'} ... % TAXO_V2
                  {'ECOTAXA_CATEGORY_ID'} ... % computed
                  {'CONCENTRATION_LPM'} ... % computed
                  {'CONCENTRATION_CATEGORY'} ... % computed
                  {'BIOVOLUME_CATEGORY'} ... % computed
                  ];
            otherwise
               fprintf('ERROR: Float #%d: UVP parameter list not defined yet for decId %d\n', ...
                  g_decArgo_floatNum, a_decoderId);
         end
      case '2020.01'
         switch (a_decoderId)
            case {124}
               paramList = [ ...
                  {'NB_IMAGE_PARTICLES'} ... % LPM
                  {'TEMP_PARTICLES'} ... % LPM
                  {'NB_SIZE_SPECTRA_PARTICLES_PER_IMAGE'} ... % LPM
                  {'GREY_SIZE_SPECTRA_PARTICLES'} ... % LPM
                  ];
            case {126, 127, 128, 134, 136}
               paramList = [ ...
                  {'NB_IMAGE_PARTICLES'} ... % LPM
                  {'TEMP_PARTICLES'} ... % LPM
                  {'NB_SIZE_SPECTRA_PARTICLES_PER_IMAGE'} ... % LPM
                  {'GREY_SIZE_SPECTRA_PARTICLES'} ... % LPM
                  {'BLACK_TEMP_PARTICLES'} ... % BLACK
                  {'BLACK_NB_SIZE_SPECTRA_PARTICLES'} ... % BLACK
                  {'CONCENTRATION_LPM'} ... % computed
                  ];
            otherwise
               fprintf('ERROR: Float #%d: UVP parameter list not defined yet for decId %d\n', ...
                  g_decArgo_floatNum, a_decoderId);
         end
      otherwise
         fprintf('ERROR: Float #%d: Not managed UVP firmware version (''%s'') - ASK FOR AN UPDATE OF THE DECODER\n', ...
            g_decArgo_floatNum, uvpFirmVersion);
   end
end

% add parameter associated fields
o_metaData = generate_parameter_fields(a_metaData, paramList);

return


% ------------------------------------------------------------------------------
% Update meta-data for uvp associated parameters.
%
% SYNTAX :
%  [o_param, o_paramSensor, o_paramUnits, o_paramAccuracy, o_paramResolution, ...
%    o_preCalibEq, o_preCalibCoef, o_preCalibComment] = get_meta_data_uvp(a_paramName, a_decoderId)
%
% INPUT PARAMETERS :
%   a_paramName : input parameter to be updated
%   a_decoderId : float decoder Id
%
% OUTPUT PARAMETERS :
%   o_param           : output updated PARAMETER information
%   o_paramSensor     : output updated PARAMETER_SENSOR information
%   o_paramUnits      : output updated PARAMETER_UNITS information
%   o_paramAccuracy   : output updated PARAMETER_ACCURACY information
%   o_paramResolution : output updated PARAMETER_RESOLUTION information
%   o_preCalibEq      : output updated PREDEPLOYMENT_CALIB_EQUATION information
%   o_preCalibCoef    : output updated PREDEPLOYMENT_CALIB_COEFFICIENT information
%   o_preCalibComment : output updated PARAMETER_ACCURACY information
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   01/04/2023 - RNU - creation
% ------------------------------------------------------------------------------
function [o_param, o_paramSensor, o_paramUnits, o_paramAccuracy, o_paramResolution, ...
   o_preCalibEq, o_preCalibCoef, o_preCalibComment] = get_meta_data_uvp(a_paramName, a_decoderId)

% output parameters initialization
o_param = '';
o_paramSensor = '';
o_paramUnits = '';
o_paramAccuracy = '';
o_paramResolution = '';
o_preCalibEq = '';
o_preCalibCoef = '';
o_preCalibComment = '';

% current float WMO number
global g_decArgo_floatNum;

% arrays to store calibration information
global g_decArgo_calibInfo;

% json meta-data
global g_decArgo_jsonMetaData;


switch (a_paramName)

   case {'NB_IMAGE_PARTICLES'}
      o_param = 'NB_IMAGE_PARTICLES';
      o_paramSensor = 'AUX_PARTICLES_PLANKTON_CAMERA';
      o_paramUnits = '';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'TEMP_PARTICLES'}
      o_param = 'TEMP_PARTICLES';
      o_paramSensor = 'AUX_PARTICLES_PLANKTON_CAMERA';
      o_paramUnits = '';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'NB_SIZE_SPECTRA_PARTICLES'}
      o_param = 'NB_SIZE_SPECTRA_PARTICLES';
      o_paramSensor = 'AUX_PARTICLES_PLANKTON_CAMERA';
      o_paramUnits = '';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'GREY_SIZE_SPECTRA_PARTICLES'}
      o_param = 'GREY_SIZE_SPECTRA_PARTICLES';
      o_paramSensor = 'AUX_PARTICLES_PLANKTON_CAMERA';
      o_paramUnits = '';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'BLACK_NB_IMAGE_PARTICLES'}
      o_param = 'BLACK_NB_IMAGE_PARTICLES';
      o_paramSensor = 'AUX_PARTICLES_PLANKTON_CAMERA';
      o_paramUnits = '';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'BLACK_TEMP_PARTICLES'}
      o_param = 'BLACK_TEMP_PARTICLES';
      o_paramSensor = 'AUX_PARTICLES_PLANKTON_CAMERA';
      o_paramUnits = '';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'BLACK_NB_SIZE_SPECTRA_PARTICLES'}
      o_param = 'BLACK_NB_SIZE_SPECTRA_PARTICLES';
      o_paramSensor = 'AUX_PARTICLES_PLANKTON_CAMERA';
      o_paramUnits = '';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'NB_IMAGE_CATEGORY'}
      o_param = 'NB_IMAGE_CATEGORY';
      o_paramSensor = 'AUX_PARTICLES_PLANKTON_CAMERA';
      o_paramUnits = '';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'NB_CATEGORY'}
      o_param = 'NB_CATEGORY';
      o_paramSensor = 'AUX_PARTICLES_PLANKTON_CAMERA';
      o_paramUnits = '';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'INDEX_CATEGORY'}
      o_param = 'INDEX_CATEGORY';
      o_paramSensor = 'AUX_PARTICLES_PLANKTON_CAMERA';
      o_paramUnits = '';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'NB_OBJECT_CATEGORY'}
      o_param = 'NB_OBJECT_CATEGORY';
      o_paramSensor = 'AUX_PARTICLES_PLANKTON_CAMERA';
      o_paramUnits = '';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'OBJECT_MEAN_VOLUME_CATEGORY'}
      o_param = 'OBJECT_MEAN_VOLUME_CATEGORY';
      o_paramSensor = 'AUX_PARTICLES_PLANKTON_CAMERA';
      o_paramUnits = '';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'OBJECT_MEAN_GREY_LEVEL_CATEGORY'}
      o_param = 'OBJECT_MEAN_GREY_LEVEL_CATEGORY';
      o_paramSensor = 'AUX_PARTICLES_PLANKTON_CAMERA';
      o_paramUnits = '';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = '';

   case {'ECOTAXA_CATEGORY_ID'}
      o_param = 'ECOTAXA_CATEGORY_ID';
      o_paramSensor = 'AUX_PARTICLES_PLANKTON_CAMERA';
      o_paramUnits = '';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'n/a';
      o_preCalibCoef = 'n/a';
      o_preCalibComment = 'computed from INDEX_CATEGORY and configuration information';

   case {'CONCENTRATION_LPM'}

      % get calibration information
      if (isempty(g_decArgo_calibInfo))
         fprintf('ERROR: Float #%d: missing UVP calibration information\n', ...
            g_decArgo_floatNum);
         return
      elseif (isfield(g_decArgo_calibInfo, 'UVP') && ...
            isfield(g_decArgo_calibInfo.UVP, 'ImageVolume'))
         imageVolume = str2double(g_decArgo_calibInfo.UVP.ImageVolume);
      else
         fprintf('ERROR: Float #%d: inconsistent UVP sensor calibration information\n', ...
            g_decArgo_floatNum);
         return
      end

      % get UVP firmware version
      if (isfield(g_decArgo_jsonMetaData, 'META_AUX_UVP_FIRMWARE_VERSION'))
         uvpFirmVersion = g_decArgo_jsonMetaData.META_AUX_UVP_FIRMWARE_VERSION;
      else
         fprintf('ERROR: Float #%d: ''META_AUX_UVP_FIRMWARE_VERSION'' information not found in META.jon file\n', ...
            g_decArgo_floatNum);
         return
      end

      switch (uvpFirmVersion)
         case '2022.01'
            o_param = 'CONCENTRATION_LPM';
            o_paramSensor = 'AUX_PARTICLES_PLANKTON_CAMERA';
            o_paramUnits = '';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'CONCENTRATION_LPM = NB_SIZE_SPECTRA_PARTICLES / (NB_IMAGE_PARTICLES * UvpImageVolume)';
            o_preCalibCoef = sprintf('UvpImageVolume=%g', imageVolume);
            o_preCalibComment = '';
         case '2020.01'
            o_param = 'CONCENTRATION_LPM';
            o_paramSensor = 'AUX_PARTICLES_PLANKTON_CAMERA';
            o_paramUnits = '';
            o_paramAccuracy = '';
            o_paramResolution = '';
            o_preCalibEq = 'CONCENTRATION_LPM = NB_SIZE_SPECTRA_PARTICLES_PER_IMAGE / UvpImageVolume';
            o_preCalibCoef = sprintf('UvpImageVolume=%g', imageVolume);
            o_preCalibComment = '';
         otherwise
            fprintf('ERROR: Float #%d: Not managed UVP firmware version (''%s'') - ASK FOR AN UPDATE OF THE DECODER\n', ...
               g_decArgo_floatNum, uvpFirmVersion);
      end

   case {'CONCENTRATION_CATEGORY'}

      % get calibration information
      if (isempty(g_decArgo_calibInfo))
         fprintf('ERROR: Float #%d: missing UVP calibration information\n', ...
            g_decArgo_floatNum);
         return
      elseif (isfield(g_decArgo_calibInfo, 'UVP') && ...
            isfield(g_decArgo_calibInfo.UVP, 'ImageVolume'))
         imageVolume = str2double(g_decArgo_calibInfo.UVP.ImageVolume);
      else
         fprintf('ERROR: Float #%d: inconsistent UVP sensor calibration information\n', ...
            g_decArgo_floatNum);
         return
      end

      o_param = 'CONCENTRATION_CATEGORY';
      o_paramSensor = 'AUX_PARTICLES_PLANKTON_CAMERA';
      o_paramUnits = '';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'CONCENTRATION_CATEGORY = NB_OBJECT_CATEGORY / (NB_IMAGE_CATEGORY * UvpImageVolume)';
      o_preCalibCoef = sprintf('UvpImageVolume=%g', imageVolume);
      o_preCalibComment = '';

   case {'BIOVOLUME_CATEGORY'}

      % get calibration information
      if (isempty(g_decArgo_calibInfo))
         fprintf('ERROR: Float #%d: missing UVP calibration information\n', ...
            g_decArgo_floatNum);
         return
      elseif (isfield(g_decArgo_calibInfo, 'UVP') && ...
            isfield(g_decArgo_calibInfo.UVP, 'PixelSize'))
         pixelSize = str2double(g_decArgo_calibInfo.UVP.PixelSize);
      else
         fprintf('ERROR: Float #%d: inconsistent UVP sensor calibration information\n', ...
            g_decArgo_floatNum);
         return
      end

      o_param = 'BIOVOLUME_CATEGORY';
      o_paramSensor = 'AUX_PARTICLES_PLANKTON_CAMERA';
      o_paramUnits = '';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'BIOVOLUME_CATEGORY = CONCENTRATION_CATEGORY * OBJECT_MEAN_VOLUME_CATEGORY * UvpPixelSize^3 / 1000';
      o_preCalibCoef = sprintf('UvpPixelSize=%g', pixelSize);
      o_preCalibComment = '';

end

return

% ------------------------------------------------------------------------------
% Update parameter list for RAMSES_ACC associated parameters.
%
% SYNTAX :
%  [o_metaData] = update_parameter_list_ramses_acc(a_metaData, a_decoderId)
%
% INPUT PARAMETERS :
%   a_metaData  : input meta-data to be updated
%   a_decoderId : float decoder Id
%
% OUTPUT PARAMETERS :
%   o_metaData : output updated meta-data
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   03/20/2026 - RNU - creation
% ------------------------------------------------------------------------------
function [o_metaData] = update_parameter_list_ramses_acc(a_metaData, a_decoderId)

% parameter added "on the fly" to meta-data file
global g_decArgo_addParamListRamsesAcc;

% sensor list
global g_decArgo_sensorMountedOnFloat;

% lists of managed decoders
global g_decArgo_decoderIdListNke;
global g_decArgo_decoderIdListApex;


paramList = [];
if (~isempty(g_decArgo_sensorMountedOnFloat) && ismember('RAMSES', g_decArgo_sensorMountedOnFloat))
   if (ismember(a_decoderId, g_decArgo_decoderIdListNke))
      paramList = [ ...
         {'RAW_DOWNWELLING_IRRADIANCE_SPECTRUM'} ...
         {'RADIOMETER_DOWN_IRR_INTEGRATION_TIME'} ...
         {'RADIOMETER_DOWN_IRR_BEFORE_PRES'} ...
         {'RADIOMETER_DOWN_IRR_AFTER_PRES'} ...
         {'RADIOMETER_DOWN_IRR_BEFORE_INCLINATION'} ...
         {'RADIOMETER_DOWN_IRR_AFTER_INCLINATION'} ...
         {'RADIOMETER_DOWN_IRR_DARK_AVERAGE'} ...
         {'DOWN_IRRADIANCE_SPECTRUM'} ...
         ];
   elseif (ismember(a_decoderId, g_decArgo_decoderIdListApex))
      paramList = [ ...
         {'RAW_DOWNWELLING_IRRADIANCE_SPECTRUM'} ...
         {'RADIOMETER_DOWN_IRR_INTEGRATION_TIME'} ...
         {'RADIOMETER_DOWN_IRR_BEFORE_PRES'} ...
         {'RADIOMETER_DOWN_IRR_BEFORE_INCLINATION'} ...
         {'RADIOMETER_DOWN_IRR_AFTER_INCLINATION'} ...
         {'RADIOMETER_DOWN_IRR_TEMP'} ...
         {'DOWN_IRRADIANCE_SPECTRUM'} ...
         ];
   end
end

if (~isempty(g_decArgo_addParamListRamsesAcc))
   paramList = [paramList g_decArgo_addParamListRamsesAcc];
end

% add parameter associated fields
o_metaData = generate_parameter_fields(a_metaData, paramList);

return

% ------------------------------------------------------------------------------
% Update meta-data for RAMSES_ACC associated parameters.
%
% SYNTAX :
%  [o_param, o_paramSensor, o_paramUnits, o_paramAccuracy, o_paramResolution, ...
%    o_preCalibEq, o_preCalibCoef, o_preCalibComment] = get_meta_data_ramses_acc(a_paramName, a_decoderId)
%
% INPUT PARAMETERS :
%   a_paramName : input parameter to be updated
%   a_decoderId : float decoder Id
%
% OUTPUT PARAMETERS :
%   o_param           : output updated PARAMETER information
%   o_paramSensor     : output updated PARAMETER_SENSOR information
%   o_paramUnits      : output updated PARAMETER_UNITS information
%   o_paramAccuracy   : output updated PARAMETER_ACCURACY information
%   o_paramResolution : output updated PARAMETER_RESOLUTION information
%   o_preCalibEq      : output updated PREDEPLOYMENT_CALIB_EQUATION information
%   o_preCalibCoef    : output updated PREDEPLOYMENT_CALIB_COEFFICIENT information
%   o_preCalibComment : output updated PARAMETER_ACCURACY information
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   03/20/2026 - RNU - creation
% ------------------------------------------------------------------------------
function [o_param, o_paramSensor, o_paramUnits, o_paramAccuracy, o_paramResolution, ...
   o_preCalibEq, o_preCalibCoef, o_preCalibComment] = get_meta_data_ramses_acc(a_paramName, a_decoderId)

% output parameters initialization
o_param = '';
o_paramSensor = '';
o_paramUnits = '';
o_paramAccuracy = '';
o_paramResolution = '';
o_preCalibEq = '';
o_preCalibCoef = '';
o_preCalibComment = '';

% current float WMO number
global g_decArgo_floatNum;

% arrays to store calibration information
global g_decArgo_calibInfo;

% lists of managed decoders
global g_decArgo_decoderIdListNke;
global g_decArgo_decoderIdListApex;


switch (a_paramName)

   case {'RAW_DOWNWELLING_IRRADIANCE_SPECTRUM'}
      o_param = 'RAW_DOWNWELLING_IRRADIANCE_SPECTRUM';
      o_paramSensor = 'AUX_RADIOMETER_DOWN_IRR';
      o_paramUnits = 'count';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'none';
      o_preCalibCoef = 'none';
      o_preCalibComment = '';

   case {'RADIOMETER_DOWN_IRR_BEFORE_PRES'}
      o_param = 'RADIOMETER_DOWN_IRR_BEFORE_PRES';
      o_paramSensor = 'AUX_RADIOMETER_DOWN_IRR';
      o_paramUnits = 'decibar';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'none';
      o_preCalibCoef = 'none';
      o_preCalibComment = '';

   case {'RADIOMETER_DOWN_IRR_AFTER_PRES'}
      o_param = 'RADIOMETER_DOWN_IRR_AFTER_PRES';
      o_paramSensor = 'AUX_RADIOMETER_DOWN_IRR';
      o_paramUnits = 'decibar';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'none';
      o_preCalibCoef = 'none';
      o_preCalibComment = '';

   case {'RADIOMETER_DOWN_IRR_BEFORE_INCLINATION'}
      o_param = 'RADIOMETER_DOWN_IRR_BEFORE_INCLINATION';
      o_paramSensor = 'AUX_RADIOMETER_DOWN_IRR';
      o_paramUnits = 'degree';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'none';
      o_preCalibCoef = 'none';
      o_preCalibComment = '';

   case {'RADIOMETER_DOWN_IRR_AFTER_INCLINATION'}
      o_param = 'RADIOMETER_DOWN_IRR_AFTER_INCLINATION';
      o_paramSensor = 'AUX_RADIOMETER_DOWN_IRR';
      o_paramUnits = 'degree';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'none';
      o_preCalibCoef = 'none';
      o_preCalibComment = '';

   case {'RADIOMETER_DOWN_IRR_INTEGRATION_TIME'}
      o_param = 'RADIOMETER_DOWN_IRR_INTEGRATION_TIME';
      o_paramSensor = 'AUX_RADIOMETER_DOWN_IRR';
      o_paramUnits = 'msec';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'none';
      o_preCalibCoef = 'none';
      o_preCalibComment = '';

   case {'RADIOMETER_DOWN_IRR_DARK_AVERAGE'}
      o_param = 'RADIOMETER_DOWN_IRR_DARK_AVERAGE';
      o_paramSensor = 'AUX_RADIOMETER_DOWN_IRR';
      o_paramUnits = 'count';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'none';
      o_preCalibCoef = 'none';
      o_preCalibComment = '';

   case {'RADIOMETER_DOWN_IRR_TIME_OFFSET'}
      o_param = 'RADIOMETER_DOWN_IRR_TIME_OFFSET';
      o_paramSensor = 'AUX_RADIOMETER_DOWN_IRR';
      o_paramUnits = 'days';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'none';
      o_preCalibCoef = 'none';
      o_preCalibComment = '';

   case {'RADIOMETER_DOWN_IRR_TEMP'}
      o_param = 'RADIOMETER_DOWN_IRR_TEMP';
      o_paramSensor = 'AUX_RADIOMETER_DOWN_IRR';
      o_paramUnits = 'degree_Celsius';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'none';
      o_preCalibCoef = 'none';
      o_preCalibComment = '';

   case {'DOWN_IRRADIANCE_SPECTRUM'}
      if (ismember(a_decoderId, g_decArgo_decoderIdListNke))

         % get calibration information
         if (isempty(g_decArgo_calibInfo))
            fprintf('ERROR: Float #%d: missing DOWN_IRRADIANCE_SPECTRUM calibration information\n', ...
               g_decArgo_floatNum);
            return
         elseif (isfield(g_decArgo_calibInfo, 'RAMSES_ACC') && ...
               isfield(g_decArgo_calibInfo.RAMSES_ACC, 'CisCoef') && ...
               isfield(g_decArgo_calibInfo.RAMSES_ACC, 'Wavelength') && ...
               isfield(g_decArgo_calibInfo.RAMSES_ACC, 'Back1') && ...
               isfield(g_decArgo_calibInfo.RAMSES_ACC, 'Back2') && ...
               isfield(g_decArgo_calibInfo.RAMSES_ACC, 'Back1Dark') && ...
               isfield(g_decArgo_calibInfo.RAMSES_ACC, 'Back2Dark') && ...
               isfield(g_decArgo_calibInfo.RAMSES_ACC, 'CalAq') && ...
               isfield(g_decArgo_calibInfo.RAMSES_ACC, 'RamsesAccVerticalOffset'))
            cisCoef = g_decArgo_calibInfo.RAMSES_ACC.CisCoef;
            wavelength = g_decArgo_calibInfo.RAMSES_ACC.Wavelength;
            back1 = g_decArgo_calibInfo.RAMSES_ACC.Back1;
            back2 = g_decArgo_calibInfo.RAMSES_ACC.Back2;
            back1Dark = g_decArgo_calibInfo.RAMSES_ACC.Back1Dark;
            back2Dark = g_decArgo_calibInfo.RAMSES_ACC.Back2Dark;
            calAq = g_decArgo_calibInfo.RAMSES_ACC.CalAq;
            ramsesAccVerticalOffset = g_decArgo_calibInfo.RAMSES_ACC.RamsesAccVerticalOffset;
         else
            fprintf('ERROR: Float #%d: inconsistent DOWN_IRRADIANCE_SPECTRUM calibration information\n', ...
               g_decArgo_floatNum);
            return
         end

         o_param = 'DOWN_IRRADIANCE_SPECTRUM';
         o_paramSensor = 'AUX_RADIOMETER_DOWN_IRR';
         o_paramUnits = 'W/m^2/nm';
         o_paramAccuracy = '';
         o_paramResolution = '';

         o_preCalibEq = 'For i=1 to 255, WAVELENGTH_DOWN_IRR(i) = c0s+c1s(i+1)+c2s(i+1)^2+c3s(i+1)^3+c4s(i+1)^4; The wavelength region of interest is chosen by using the configuration parameters: imin=CONFIG_RamsesAccOutputPixelBegin_NUMBER, imax=CONFIG_RamsesAccOutputPixelEnd_NUMBER. The spectral resolution is reduced by using the configuration parameter Nbin=CONFIG_RamsesAccOutputBinningSize_NUMBER; N_VALUES= (imax - imin + 1) / Nbin; For ib=1 to N_VALUES, WAVELENGTH_DOWN_IRR(ib)=(1/Nbin)*SUM( WAVELENGTH_DOWN_IRR(i), (i=imin+(ib-1)*Nbin;i=imin+ib*Nbin-1)); For ib=1 to N_VALUES, Back1(ib)=(1/Nbin)*SUM(Back1(i), (i=imin+(ib-1)*Nbin; i=imin+ib*Nbin-1)); For ib=1 to N_VALUES, Back2(ib)=(1/Nbin)*SUM(Back2(i), (i=imin+(ib-1)*Nbin; i=imin+ib*Nbin-1)); For ib=1 to N_VALUES, CalAQ(ib)=(1/Nbin)*SUM(CalAQ(i), (i=imin+(ib-1)*Nbin; i=imin+ib*Nbin-1)); For ib=1 to N_VALUES, BACK(ib) = Back1(ib) + Back2(ib) * RADIOMETER_DOWN_IRR_INTEGRATION_TIME/8192; For ib=1 to N_VALUES, S1(ib) = RAW_DOWNWELLING_IRRADIANCE(ib)/65535 – BACK(ib); BACK_DARK is the average of BACK(idark) for all pixels with idark from configuration parameters idarkmin=CONFIG_RamsesAccDarkPixelBegin to idarkmax=CONFIG_RamsesAccDarkPixelEnd; S1_DARK_AVERAGE=RADIOMETER_DOWN_IRR_DARK_AVERAGE/65535 – BACK_DARK; For ib=1 to N_VALUES, DOWN_IRRADIANCE_SPECTRUM(ib)=0.01* [S1(ib) – S1_DARK_AVERAGE ]/CalAQ(ib) * 8192 / RADIOMETER_DOWN_IRR_INTEGRATION_TIME';
         calAqStr = sprintf('%.8f,', calAq);
         back1Str = sprintf('%.8f,', back1);
         back2Str = sprintf('%.8f,', back2);

         o_preCalibCoef = [ ...
            sprintf('c0s=%g, c1s=%g, c2s=%g, c3s=%g, c4s=%g; ', ...
            cisCoef.c0s, cisCoef.c1s , cisCoef.c2s, cisCoef.c3s, cisCoef.c4s), ...
            'CalAQ=[', calAqStr(1:end-1), ']; ' ...
            'Back1=[', back1Str(1:end-1), ']; ' ...
            'Back2=[', back2Str(1:end-1), ']' ...
            ];

         o_preCalibComment = '';

      elseif (ismember(a_decoderId, g_decArgo_decoderIdListApex))

         % get calibration information
         if (isempty(g_decArgo_calibInfo))
            fprintf('ERROR: Float #%d: missing DOWN_IRRADIANCE_SPECTRUM calibration information\n', ...
               g_decArgo_floatNum);
            return
         elseif (isfield(g_decArgo_calibInfo, 'RAMSES_ACC') && ...
               isfield(g_decArgo_calibInfo.RAMSES_ACC, 'CisCoef') && ...
               isfield(g_decArgo_calibInfo.RAMSES_ACC, 'Wavelength') && ...
               isfield(g_decArgo_calibInfo.RAMSES_ACC, 'Back1') && ...
               isfield(g_decArgo_calibInfo.RAMSES_ACC, 'Back2') && ...
               isfield(g_decArgo_calibInfo.RAMSES_ACC, 'CalAq') && ...
               isfield(g_decArgo_calibInfo.RAMSES_ACC, 'RamsesAccVerticalOffset') && ...
               isfield(g_decArgo_calibInfo.RAMSES_ACC, 'RamsesAccDarkPixelBegin') && ...
               isfield(g_decArgo_calibInfo.RAMSES_ACC, 'RamsesAccDarkPixelEnd'))
            cisCoef = g_decArgo_calibInfo.RAMSES_ACC.CisCoef; % unused because WAVELENGTH_DOWN_IRR is not provided anymore
            wavelength = g_decArgo_calibInfo.RAMSES_ACC.Wavelength;
            back1 = g_decArgo_calibInfo.RAMSES_ACC.Back1;
            back2 = g_decArgo_calibInfo.RAMSES_ACC.Back2;
            calAq = g_decArgo_calibInfo.RAMSES_ACC.CalAq;
            ramsesAccVerticalOffset = g_decArgo_calibInfo.RAMSES_ACC.RamsesAccVerticalOffset;
            ramsesAccDarkPixelBegin = g_decArgo_calibInfo.RAMSES_ACC.RamsesAccDarkPixelBegin;
            ramsesAccDarkPixelEnd = g_decArgo_calibInfo.RAMSES_ACC.RamsesAccDarkPixelEnd;
         else
            fprintf('ERROR: Float #%d: inconsistent DOWN_IRRADIANCE_SPECTRUM calibration information\n', ...
               g_decArgo_floatNum);
            return
         end

         o_param = 'DOWN_IRRADIANCE_SPECTRUM';
         o_paramSensor = 'AUX_RADIOMETER_DOWN_IRR';
         o_paramUnits = 'W/m^2/nm';
         o_paramAccuracy = '';
         o_paramResolution = '';

         o_preCalibEq = 'N_VALUES=255; For i=1 to N_VALUES, WAVELENGTH_DOWN_IRR(i) = c0s+c1s(i+1)+c2s(i+1)^2+c3s(i+1)^3+c4s(i+1)^4; For i=1 to N_VALUES, BACK(i) = Back1(i) + Back2(i) * RADIOMETER_DOWN_IRR_INTEGRATION_TIME/8192; For i=1 to N_VALUES, S1(i) = RAW_DOWNWELLING_IRRADIANCE(i)/65535 – BACK(i); S1_DARK_AVERAGE is the average of S1(idark) for all pixels with idark from configuration parameters idarkmin=CONFIG_RamsesAccDarkPixelBegin to idarkmax=CONFIG_RamsesAccDarkPixelEnd; For i=1 to N_VALUES, DOWN_IRRADIANCE_SPECTRUM(i)=0.01 * [S1(i) – S1_DARK_AVERAGE ]/CalAQ(i) * 8192 / RADIOMETER_DOWN_IRR_INTEGRATION_TIME';
         calAqStr = sprintf('%.8f,', calAq);
         back1Str = sprintf('%.8f,', back1);
         back2Str = sprintf('%.8f,', back2);

         o_preCalibCoef = [ ...
            sprintf('c0s=%g, c1s=%g, c2s=%g, c3s=%g, c4s=%g; ', ...
            cisCoef.c0s, cisCoef.c1s , cisCoef.c2s, cisCoef.c3s, cisCoef.c4s), ...
            'CalAQ=[', calAqStr(1:end-1), ']; ' ...
            'Back1=[', back1Str(1:end-1), ']; ' ...
            'Back2=[', back2Str(1:end-1), ']' ...
            ];

         o_preCalibComment = '';

      end
end

return

% ------------------------------------------------------------------------------
% Update parameter list for PAL associated parameters.
%
% SYNTAX :
%  [o_metaData] = update_parameter_list_pal(a_metaData, a_decoderId)
%
% INPUT PARAMETERS :
%   a_metaData  : input meta-data to be updated
%   a_decoderId : float decoder Id
%
% OUTPUT PARAMETERS :
%   o_metaData : output updated meta-data
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   03/20/2026 - RNU - creation
% ------------------------------------------------------------------------------
function [o_metaData] = update_parameter_list_pal(a_metaData, a_decoderId)

% parameter added "on the fly" to meta-data file
global g_decArgo_addParamListPal;

% sensor list
global g_decArgo_sensorMountedOnFloat;


paramList = [];
if (~isempty(g_decArgo_sensorMountedOnFloat) && ismember('PAL', g_decArgo_sensorMountedOnFloat))
   paramList = [ ...
      {'PASSIVE_ACOUSTICS_THIRD_OCTAVE_LEVEL_SPECTRUM'} ...
      ];
end

if (~isempty(g_decArgo_addParamListPal))
   paramList = [paramList g_decArgo_addParamListPal];
end

% add parameter associated fields
o_metaData = generate_parameter_fields(a_metaData, paramList);

return

% ------------------------------------------------------------------------------
% Update meta-data for PAL associated parameters.
%
% SYNTAX :
%  [o_param, o_paramSensor, o_paramUnits, o_paramAccuracy, o_paramResolution, ...
%    o_preCalibEq, o_preCalibCoef, o_preCalibComment] = get_meta_data_pal(a_paramName, a_decoderId)
%
% INPUT PARAMETERS :
%   a_paramName : input parameter to be updated
%   a_decoderId : float decoder Id
%
% OUTPUT PARAMETERS :
%   o_param           : output updated PARAMETER information
%   o_paramSensor     : output updated PARAMETER_SENSOR information
%   o_paramUnits      : output updated PARAMETER_UNITS information
%   o_paramAccuracy   : output updated PARAMETER_ACCURACY information
%   o_paramResolution : output updated PARAMETER_RESOLUTION information
%   o_preCalibEq      : output updated PREDEPLOYMENT_CALIB_EQUATION information
%   o_preCalibCoef    : output updated PREDEPLOYMENT_CALIB_COEFFICIENT information
%   o_preCalibComment : output updated PARAMETER_ACCURACY information
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   03/20/2026 - RNU - creation
% ------------------------------------------------------------------------------
function [o_param, o_paramSensor, o_paramUnits, o_paramAccuracy, o_paramResolution, ...
   o_preCalibEq, o_preCalibCoef, o_preCalibComment] = get_meta_data_pal(a_paramName, a_decoderId)

% output parameters initialization
o_param = '';
o_paramSensor = '';
o_paramUnits = '';
o_paramAccuracy = '';
o_paramResolution = '';
o_preCalibEq = '';
o_preCalibCoef = '';
o_preCalibComment = '';


switch (a_paramName)

   case {'PASSIVE_ACOUSTICS_THIRD_OCTAVE_LEVEL_SPECTRUM'}
      o_param = 'PASSIVE_ACOUSTICS_THIRD_OCTAVE_LEVEL_SPECTRUM';
      o_paramSensor = 'AUX_HYDROPHONE';
      o_paramUnits = 'dB';
      o_paramAccuracy = '';
      o_paramResolution = '0.5';
      o_preCalibEq = 'none';
      o_preCalibCoef = 'none';
      o_preCalibComment = '';

   case {'PASSIVE_ACOUSTICS_BAND_VARIANCE_CLASSIFICATION'}
      o_param = 'PASSIVE_ACOUSTICS_BAND_VARIANCE_CLASSIFICATION';
      o_paramSensor = 'AUX_HYDROPHONE';
      o_paramUnits = 'dimensionless';
      o_paramAccuracy = '';
      o_paramResolution = '';
      o_preCalibEq = 'none';
      o_preCalibCoef = 'none';
      o_preCalibComment = '';

end

return

% ------------------------------------------------------------------------------
% Update parameter list for IMU (mounted on Arvor PFV2) associated parameters.
%
% SYNTAX :
%  [o_metaData] = update_parameter_list_imu(a_metaData, a_decoderId)
%
% INPUT PARAMETERS :
%   a_metaData  : input meta-data to be updated
%   a_decoderId : float decoder Id
%
% OUTPUT PARAMETERS :
%   o_metaData : output updated meta-data
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   07/09/2026 - RNU - creation
% ------------------------------------------------------------------------------
function [o_metaData] = update_parameter_list_imu(a_metaData, a_decoderId)

% parameter added "on the fly" to meta-data file
global g_decArgo_addParamListImu;

% sensor list
global g_decArgo_sensorMountedOnFloat;


paramList = [];
if (~isempty(g_decArgo_addParamListImu))
   paramList = [paramList g_decArgo_addParamListImu];
end

% add parameter associated fields
o_metaData = generate_parameter_fields(a_metaData, paramList);

return

% ------------------------------------------------------------------------------
% Update meta-data for PAL associated parameters.
%
% SYNTAX :
%  [o_param, o_paramSensor, o_paramUnits, o_paramAccuracy, o_paramResolution, ...
%    o_preCalibEq, o_preCalibCoef, o_preCalibComment] = get_meta_data_pal(a_paramName, a_decoderId)
%
% INPUT PARAMETERS :
%   a_paramName : input parameter to be updated
%   a_decoderId : float decoder Id
%
% OUTPUT PARAMETERS :
%   o_param           : output updated PARAMETER information
%   o_paramSensor     : output updated PARAMETER_SENSOR information
%   o_paramUnits      : output updated PARAMETER_UNITS information
%   o_paramAccuracy   : output updated PARAMETER_ACCURACY information
%   o_paramResolution : output updated PARAMETER_RESOLUTION information
%   o_preCalibEq      : output updated PREDEPLOYMENT_CALIB_EQUATION information
%   o_preCalibCoef    : output updated PREDEPLOYMENT_CALIB_COEFFICIENT information
%   o_preCalibComment : output updated PARAMETER_ACCURACY information
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   07/09/2026 - RNU - creation
% ------------------------------------------------------------------------------
function [o_param, o_paramSensor, o_paramUnits, o_paramAccuracy, o_paramResolution, ...
   o_preCalibEq, o_preCalibCoef, o_preCalibComment] = get_meta_data_imu(a_paramName, a_decoderId)

% output parameters initialization
o_param = '';
o_paramSensor = '';
o_paramUnits = '';
o_paramAccuracy = '';
o_paramResolution = '';
o_preCalibEq = '';
o_preCalibCoef = '';
o_preCalibComment = '';


if (a_decoderId == 404)
   switch (a_paramName)

      case {'TILT'}
         o_param = 'TILT';
         o_paramSensor = 'AUX_INERTIAL_SENSOR';
         o_paramUnits = 'degree';
         o_paramAccuracy = '';
         o_paramResolution = '';
         o_preCalibEq = 'none';
         o_preCalibCoef = 'none';
         o_preCalibComment = '';

   end
end

return

% ------------------------------------------------------------------------------
% Generate fields associated to each parameter of a provided list.
%
% SYNTAX :
%  [o_metaData] = generate_parameter_fields(a_metaData, a_paramList)
%
% INPUT PARAMETERS :
%   a_metaData  : input meta-data to be updated
%   a_paramList : list of parameters
%
% OUTPUT PARAMETERS :
%   o_metaData : output updated meta-data
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   03/27/2017 - RNU - creation
% ------------------------------------------------------------------------------
function [o_metaData] = generate_parameter_fields(a_metaData, a_paramList)

% output parameters initialization
o_metaData = a_metaData;

% current float WMO number
global g_decArgo_floatNum;


if (~isempty(a_paramList))

   fieldList = [ ...
      {'PARAMETER_SENSOR'} ...
      {'PARAMETER_UNITS'} ...
      {'PARAMETER_ACCURACY'} ...
      {'PARAMETER_RESOLUTION'} ...
      {'PREDEPLOYMENT_CALIB_EQUATION'} ...
      {'PREDEPLOYMENT_CALIB_COEFFICIENT'} ...
      {'PREDEPLOYMENT_CALIB_COMMENT'} ...
      ];

   for idP = 1:length(a_paramList)
      idF = find(strcmp(a_paramList{idP}, struct2cell(o_metaData.PARAMETER)) == 1, 1);
      if (isempty(idF))
         fprintf('INFO: Float #%d: adding ''%s'' to float parameter list\n', ...
            g_decArgo_floatNum, a_paramList{idP});

         nbParam = length(struct2cell(o_metaData.PARAMETER)) + 1;
         o_metaData.PARAMETER.(['PARAMETER_' num2str(nbParam)]) = a_paramList{idP};
         for id = 1:length(fieldList)
            o_metaData.(fieldList{id}).([fieldList{id} '_' num2str(nbParam)]) = '';
         end
      end
   end
end

return
