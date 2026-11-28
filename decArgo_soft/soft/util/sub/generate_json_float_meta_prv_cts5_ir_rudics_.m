% ------------------------------------------------------------------------------
% Process meta-data exported from Coriolis data base and save it in individual
% json files.
%
% SYNTAX :
%  generate_json_float_meta_prv_cts5_ir_rudics_( ...
%    a_floatMetaFileName, a_sensorListFileName, a_floatListFileName, ...
%    a_calibFileName, a_configDirName, ...
%    a_ctdConfigDirName, a_sunaConfigDirName, a_ramsesConfigDirName, ...
%    a_outputDirName, a_logDirName, a_rtVersionFlag)
%
% INPUT PARAMETERS :
%   a_floatMetaFileName   : meta-data file exported from Coriolis data base
%   a_sensorListFileName  : list of sensors mounted on floats
%   a_floatListFileName   : list of concerned floats
%   a_calibFileName       : list of calibration coefficient (retrieved from
%                           decoded data)
%   a_configDirName       : directory of float configuration at launch files
%   a_ctdConfigDirName    : directory of CTD configuration files
%   a_sunaConfigDirName   : directory of SUNA configuration files
%   a_ramsesConfigDirName : directory of RAMSES configuration files
%   a_outputDirName       : directory of individual json float meta-data files
%   a_logDirName          : directory of log file
%   a_rtVersionFlag       : 1 if it is the RT version of the tool, 0 otherwise
%
% OUTPUT PARAMETERS :
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   02/21/2017 - RNU - creation
%   09/04/2017 - RNU - RT version added
% ------------------------------------------------------------------------------
function generate_json_float_meta_prv_cts5_ir_rudics_( ...
   a_floatMetaFileName, a_sensorListFileName, a_floatListFileName, ...
   a_calibFileName, a_configDirName, ...
   a_ctdConfigDirName, a_sunaConfigDirName, a_ramsesConfigDirName, ...
   a_outputDirName, a_logDirName, a_rtVersionFlag)

% report information structure
global g_cogj_reportData;

% CSV output files
global g_cogj_csvFileBddId;
global g_cogj_csvFileBddPathName;
global g_cogj_csvFileCoefId;
global g_cogj_csvFileCoefPathName;

% list of experimental sensors (used to add EXPERIMENTAL_PARAMETER in
% SPECIAL_FEATURES)
global g_decArgo_experimentalSensorList;


% check inputs
fprintf('Generating json meta-data files from input file: \n FLOAT_META_FILE_NAME = %s\n', a_floatMetaFileName);
if ~(exist(a_floatMetaFileName, 'file') == 2)
   fprintf('ERROR: Meta-data file not found: %s\n', a_floatMetaFileName);
   return
end

fprintf('Using sensor list from file: \n SENSOR_LIST_FILE_NAME = %s\n', a_sensorListFileName);
if ~(exist(a_sensorListFileName, 'file') == 2)
   fprintf('ERROR: Sensor list file not found: %s\n', a_sensorListFileName);
   return
end

fprintf('Generating json meta-data files for floats of the list: \n FLOAT_LIST_FILE_NAME = %s\n', a_floatListFileName);
if ~(exist(a_floatListFileName, 'file') == 2)
   fprintf('ERROR: Float file list not found: %s\n', a_floatListFileName);
   return
end

fprintf('Calibration coefficient file: \n CALIB_FILE_NAME = %s\n', a_calibFileName);
if ~(exist(a_calibFileName, 'file') == 2)
   fprintf('ERROR: Float file list not found: %s\n', a_calibFileName);
   return
end

fprintf('Directory of float launch configuration files used: \n CONFIG_DIR_NAME = %s\n', a_configDirName);
if ~(exist(a_configDirName, 'dir') == 7)
   fprintf('ERROR: Directory not found: %s\n', a_configDirName);
   return
end

fprintf('Directory of CTD configuration files used: \n CTD_CONFIG_DIR_NAME = %s\n', a_ctdConfigDirName);
if ~(exist(a_ctdConfigDirName, 'dir') == 7)
   fprintf('ERROR: Directory not found: %s\n', a_ctdConfigDirName);
   return
end

fprintf('Directory of SUNA calibration files used: \n SUNA_CALIB_DIR_NAME = %s\n', a_sunaConfigDirName);
if ~(exist(a_sunaConfigDirName, 'dir') == 7)
   fprintf('ERROR: Directory not found: %s\n', a_sunaConfigDirName);
   return
end

fprintf('Directory of RAMSES calibration files used: \n RAMSES_CALIB_DIR_NAME = %s\n', a_ramsesConfigDirName);
if ~(exist(a_ramsesConfigDirName, 'dir') == 7)
   fprintf('ERROR: Directory not found: %s\n', a_ramsesConfigDirName);
   return
end

fprintf('Output directory of json meta-data files: \n OUTPUT_DIR_NAME = %s\n', a_outputDirName);

% lists of mandatory meta-data
% FLOAT_SERIAL_NO and SENSOR_SERIAL_NO should not be in the following list
% (only the database can set these mandatory values to 'n/a')
mandatoryList1 = [ ...
   {'BATTERY_TYPE'} ...
   {'CONTROLLER_BOARD_SERIAL_NO_PRIMARY'} ...
   {'CONTROLLER_BOARD_TYPE_PRIMARY'} ...
   {'DAC_FORMAT_ID'} ...
   {'FIRMWARE_VERSION'} ...
   {'MANUAL_VERSION'} ...
   {'PI_NAME'} ...
   {'PREDEPLOYMENT_CALIB_COEFFICIENT'} ...
   {'PREDEPLOYMENT_CALIB_EQUATION'} ...
   {'PTT'} ...
   {'PARAMETER_UNITS'} ...
   {'PARAMETER_SENSOR'} ...
   {'STANDARD_FORMAT_ID'} ...
   {'TRANS_FREQUENCY'} ...
   {'TRANS_SYSTEM_ID'} ...
   {'WMO_INST_TYPE'} ...
   ];
mandatoryList2 = [ ...
   {'SENSOR_MAKER'} ...
   {'SENSOR_MODEL'} ...
   ];

% get DB meta-data
fId = fopen(a_floatMetaFileName, 'r');
if (fId == -1)
   fprintf('ERROR: Unable to open file: %s\n', a_floatMetaFileName);
   return
end
fileContents = textscan(fId, '%s', 'delimiter', '\t');
fileContents = fileContents{:};
fclose(fId);

fileContents = regexprep(fileContents, '"', '');

metaData = reshape(fileContents, 5, size(fileContents, 1)/5)';
metaData(:,4)=(cellfun(@strtrim, metaData(:, 4), 'UniformOutput', 0))';

% read calib file
fId = fopen(a_calibFileName, 'r');
if (fId == -1)
   fprintf('ERROR: Unable to open file: %s\n', a_calibFileName);
   return
end
calibData = textscan(fId, '%s');
calibData = calibData{:};
fclose(fId);

calibData = reshape(calibData, 4, size(calibData, 1)/4)';

% get sensor list
[wmoSensorList, nameSensorList] = get_sensor_list(a_sensorListFileName);

% get the mapping structure
metaBddStruct = get_meta_bdd_struct();
metaBddStructNames = fieldnames(metaBddStruct);

% items with multiple entries to be concatenated
multiInputs = [ ...
   {'PROJECT_NAME'}, ...
   {'PI_NAME'}, ...
   ];

% process the meta-data to fill the structure
% wmoList = str2num(cell2mat(metaData(:, 1))); % works only if all raws have the same number of digits
% dimLevlist = str2num(cell2mat(metaData(:, 3))); % works only if all raws have the same number of digits
wmoList = metaData(:, 1);
for id = 1:length(wmoList)
   if (isempty(str2num(wmoList{id})))
      fprintf('%s is not a valid WMO number\n', wmoList{id});
      return
   end
end
S = sprintf('%s*', wmoList{:});
wmoList = sscanf(S, '%f*');
dimLevlist = metaData(:, 3);
S = sprintf('%s*', dimLevlist{:});
dimLevlist = sscanf(S, '%f*');
floatList = unique(wmoList);

% check needed floats against DB contents
refFloatList = load(a_floatListFileName);

floatList = sort(intersect(floatList, refFloatList));
% floatList = [6901032 6901440];
% floatList = [4901803];

notFoundFloat = setdiff(refFloatList, floatList);
if (~isempty(notFoundFloat))
   fprintf('WARNING: Meta-data not found for float: %d\n', notFoundFloat);
end

% process floats
g_cogj_csvFileBddId = '';
g_cogj_csvFileBddPathName = '';
g_cogj_csvFileCoefId = '';
g_cogj_csvFileCoefPathName = '';
for idFloat = 1:length(floatList)
   
   skipFloat = 0;
   floatNum = floatList(idFloat);
   fprintf('%2d/%2d %d\n', idFloat, length(floatList), floatNum);
   
   % initialize the structure to be filled
   metaStruct = get_meta_init_struct();
   
   metaStruct.PLATFORM_NUMBER = num2str(floatNum);
   metaStruct.ARGO_USER_MANUAL_VERSION = '3.1';
   
   % direct conversion data
   idForWmo = find(wmoList == floatNum);
   for idBSN = 1:length(metaBddStructNames)
      metaBddStructField = metaBddStructNames{idBSN};
      if (strcmp(metaBddStructField, 'NEW_DARK_FOR_FLUOROMETER_CHLA') || ...
            strcmp(metaBddStructField, 'NEW_DARK_FOR_FLUOROMETER_CDOM') || ...
            strcmp(metaBddStructField, 'NEW_DARK_FOR_SCATTEROMETER_BBP'))
         continue
      end
      metaBddStructValue = metaBddStruct.(metaBddStructField);
      if (~isempty(metaBddStructValue))
         idF = find(strcmp(metaData(idForWmo, 5), metaBddStructValue));
         if (~isempty(idF))
            if (length(idF) > 1)
               if (any(strcmp(metaBddStructField, multiInputs)))
                  [~, idSort] = sort(metaData(idF, 3));
                  multiValStr = sprintf('%s,', metaData{idF(idSort), 4});
                  metaStruct.(metaBddStructField) = multiValStr(1:end-1);
               end
            else
               metaStruct.(metaBddStructField) = metaData{idForWmo(idF), 4};
            end
         else
            if (~isempty(find(strcmp(mandatoryList1, metaBddStructField), 1)))
               metaStruct.(metaBddStructField) = 'n/a';
               %                fprintf('Empty mandatory meta-data ''%s'' set to ''n/a''\n', metaBddStructValue);
            elseif (~isempty(find(strcmp(mandatoryList2, metaBddStructField), 1)))
               metaStruct.(metaBddStructField) = 'UNKNOWN';
            end
            if (strcmp(metaBddStructField, 'FLOAT_SERIAL_NO'))
               fprintf('ERROR: Float #%d: FLOAT_SERIAL_NO (''%s'') is mandatory - no json file generated\n', ...
                  floatNum, metaBddStructValue);
               skipFloat = 1;
            end
         end
      end
   end
   
   % retrieve DAC_FORMAT_ID
   dacFormatId = metaStruct.DAC_FORMAT_ID;
   if (isempty(dacFormatId))
      fprintf('ERROR: DAC_FORMAT_ID (from PR_VERSION) is missing for float %d - no json file generated\n', ...
         floatNum);
      continue
   end

   % check if the float version is concerned by this tool
   if (~ismember(dacFormatId, [ ...
         {'7.01'} {'7.02'} {'7.03'} {'7.04'} {'7.05'} ...
         {'7.11'} {'7.12'} {'7.13'} {'7.14'} {'7.15'} {'7.16'} {'7.17'} ...
         {'7.18'} {'7.19'} {'7.20'} {'7.21'} {'7.22'} {'7.23'} {'7.24'} ...
         {'7.25'} {'7.26'} {'7.27'} {'7.28'} {'7.29'}]))
      fprintf('INFO: Float %d is not managed by this tool (DAC_FORMAT_ID (from PR_VERSION) : ''%s'')\n', ...
         floatNum, dacFormatId);
      continue
   end
      
   % multi dim data
   itemList = [ ...
      {'TRANS_SYSTEM'} ...
      {'TRANS_SYSTEM_ID'} ...
      {'TRANS_FREQUENCY'} ...
      ];
   [metaStruct] = add_multi_dim_data( ...
      itemList, ...
      metaData, idForWmo, dimLevlist, ...
      metaStruct, mandatoryList1, mandatoryList2);
   
   [metaStruct] = add_multi_dim_data( ...
      {'POSITIONING_SYSTEM'}, ...
      metaData, idForWmo, dimLevlist, ...
      metaStruct, mandatoryList1, mandatoryList2);
   
   itemList = [ ...
      {'SENSOR'} ...
      {'SENSOR_MAKER'} ...
      {'SENSOR_MODEL'} ...
      {'SENSOR_SERIAL_NO'} ...
      {'SENSOR_FIRMWARE_VERSION'} ...
      ];
   [metaStruct] = add_multi_dim_data( ...
      itemList, ...
      metaData, idForWmo, dimLevlist, ...
      metaStruct, mandatoryList1, mandatoryList2);
   
   % check that SENSOR_SERIAL_NO is set
   if (~isempty(metaStruct.SENSOR_SERIAL_NO))
      for idS = 1:length(metaStruct.SENSOR_SERIAL_NO)
         if (isempty(metaStruct.SENSOR_SERIAL_NO{idS}))
            fprintf('ERROR: Float #%d: SENSOR_SERIAL_NO is mandatory (for SENSOR=''%s'' SENSOR_MODEL=''%s'' SENSOR_MAKER=''%s'') - no json file generated\n', ...
               floatNum, ...
               metaStruct.SENSOR{idS}, ...
               metaStruct.SENSOR_MODEL{idS}, ...
               metaStruct.SENSOR_MAKER{idS});
            skipFloat = 1;
         end
      end
   else
      fprintf('ERROR: Float #%d: SENSOR_SERIAL_NO is mandatory - no json file generated\n', ...
         floatNum);
      skipFloat = 1;
   end
   
   itemList = [ ...
      {'PARAMETER'} ...
      {'PARAMETER_SENSOR'} ...
      {'PARAMETER_UNITS'} ...
      {'PARAMETER_ACCURACY'} ...
      {'PARAMETER_RESOLUTION'} ...
      {'PREDEPLOYMENT_CALIB_EQUATION'} ...
      {'PREDEPLOYMENT_CALIB_COEFFICIENT'} ...
      {'PREDEPLOYMENT_CALIB_COMMENT'} ...
      ];
   [metaStruct] = add_multi_dim_data( ...
      itemList, ...
      metaData, idForWmo, dimLevlist, ...
      metaStruct, mandatoryList1, mandatoryList2);
   
   itemList = [ ...
      {'CALIB_RT_PARAMETER'} ...
      {'CALIB_RT_EQUATION'} ...
      {'CALIB_RT_COEFFICIENT'} ...
      {'CALIB_RT_COMMENT'} ...
      {'CALIB_RT_DATE'} ...
      {'CALIB_RT_DATE_APPLY'} ...
      {'CALIB_RT_ADJUSTED_ERROR'} ...
      {'CALIB_RT_ADJ_ERROR_METHOD'} ...
      ];
   [metaStruct] = add_multi_dim_data( ...
      itemList, ...
      metaData, idForWmo, dimLevlist, ...
      metaStruct, mandatoryList1, mandatoryList2);
   
   % float login name
   if (~isempty(metaStruct.PTT))
      loginName = metaStruct.PTT;
   else
      fprintf('ERROR: login name not found for float %d - not considered\n', floatNum);
      continue
   end
   
   % add the list of the sensor mounted on the float (because SENSOR variable is
   % not correctly filled yet), this list is used by the decoder to check the
   % expected data
   idSensor = find(wmoSensorList == floatNum);
   if (isempty(idSensor))
      fprintf('ERROR: Unknown sensor list for float #%d - nothing done for this float (PLEASE UPDATE "%s" file)\n', ...
         floatNum, a_sensorListFileName);
      continue
   end
   sensorList = nameSensorList(idSensor);
   if (length(sensorList) ~= length(unique(sensorList)))
      fprintf('ERROR: Duplicated sensors for float #%d - nothing done for this float (PLEASE CHECK "%s" file)\n', ...
         floatNum, a_sensorListFileName);
      continue
   end
   metaStruct.SENSOR_MOUNTED_ON_FLOAT = sensorList;
   
   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   % add the calibration coefficients for ECO3, ECO2 and OCR sensors (coming
   % from the a_calibFileName file)
      
   idF = find(strcmp(calibData(:, 1), num2str(floatNum)));
   dataStruct = [];
   for id = 1:length(idF)
      fieldName1 = calibData{idF(id), 2};
      %       dataStruct.(fieldName1) = [];
      fieldName2 = calibData{idF(id), 3};
      dataStruct.(fieldName1).(fieldName2) = calibData{idF(id), 4};
   end
   metaStruct.CALIBRATION_COEFFICIENT = dataStruct;

   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   % add the calibration information for CTD sensor (coming from dedicated
   % files stored in a_ctdConfigDirName directory)

   metaStruct = add_ctd_meta_data(metaStruct, a_ctdConfigDirName, floatNum);

   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   % add the calibration coefficients for OPTODE sensor (coming from the data
   % base)

   switch (dacFormatId)
      case {'7.01', '7.02', '7.04', '7.11', '7.12', '7.13', '7.14', '7.15', ...
            '7.16', '7.17', '7.18', '7.19', '7.20', '7.21', '7.22', '7.23', ...
            '7.24', '7.25', '7.26', '7.27', '7.28', '7.29'}
         idF = find((strncmp(metaData(idForWmo, 5), 'AANDERAA_OPTODE_COEF_C', length('AANDERAA_OPTODE_COEF_C')) == 1) | ...
            (strncmp(metaData(idForWmo, 5), 'AANDERAA_OPTODE_PHASE_COEF_', length('AANDERAA_OPTODE_PHASE_COEF_')) == 1) | ...
            (strncmp(metaData(idForWmo, 5), 'AANDERAA_OPTODE_TEMP_COEF_', length('AANDERAA_OPTODE_TEMP_COEF_')) == 1));
         calibDataDb = [];
         for id = 1:length(idF)
            calibName = metaData{idForWmo(idF(id)), 5};
            if (strncmp(calibName, 'AANDERAA_OPTODE_COEF_C', length('AANDERAA_OPTODE_COEF_C')) == 1)
               fieldName = ['SVUFoilCoef' num2str(str2num(calibName(end)))];
            elseif (strncmp(calibName, 'AANDERAA_OPTODE_PHASE_COEF_', length('AANDERAA_OPTODE_PHASE_COEF_')) == 1)
               fieldName = ['PhaseCoef' calibName(end)];
            elseif (strncmp(calibName, 'AANDERAA_OPTODE_TEMP_COEF_', length('AANDERAA_OPTODE_TEMP_COEF_')) == 1)
               fieldName = ['TempCoef' calibName(end)];
            end
            calibDataDb.(fieldName) = metaData{idForWmo(idF(id)), 4};
         end
         if (~isempty(calibDataDb))
            metaStruct.CALIBRATION_COEFFICIENT.OPTODE = calibDataDb;
         end
         
      case {'7.03', '7.05'}
         idF = find((strncmp(metaData(idForWmo, 5), 'AANDERAA_OPTODE_TEMP_COEF_', length('AANDERAA_OPTODE_TEMP_COEF_')) == 1) | ...
            (strncmp(metaData(idForWmo, 5), 'AANDERAA_OPTODE_PHASE_COEF_', length('AANDERAA_OPTODE_PHASE_COEF_')) == 1) | ...
            (strncmp(metaData(idForWmo, 5), 'AANDERAA_OPTODE_CONC_COEF_', length('AANDERAA_OPTODE_CONC_COEF_')) == 1) | ...
            (strncmp(metaData(idForWmo, 5), 'AANDERAA_OPTODE_FOIL_COEFF_A', length('AANDERAA_OPTODE_FOIL_COEFF_A')) == 1) | ...
            (strncmp(metaData(idForWmo, 5), 'AANDERAA_OPTODE_FOIL_COEFF_B', length('AANDERAA_OPTODE_FOIL_COEFF_B')) == 1) | ...
            (strncmp(metaData(idForWmo, 5), 'AANDERAA_OPTODE_FOIL_POLYDEG_T', length('AANDERAA_OPTODE_FOIL_POLYDEG_T')) == 1) | ...
            (strncmp(metaData(idForWmo, 5), 'AANDERAA_OPTODE_FOIL_POLYDEG_O', length('AANDERAA_OPTODE_FOIL_POLYDEG_O')) == 1));
         calibDataDb = [];
         for id = 1:length(idF)
            calibName = metaData{idForWmo(idF(id)), 5};
            if (strncmp(calibName, 'AANDERAA_OPTODE_TEMP_COEF_', length('AANDERAA_OPTODE_TEMP_COEF_')) == 1)
               fieldName = ['TempCoef' calibName(end)];
            elseif (strncmp(calibName, 'AANDERAA_OPTODE_PHASE_COEF_', length('AANDERAA_OPTODE_PHASE_COEF_')) == 1)
               fieldName = ['PhaseCoef' calibName(end)];
            elseif (strncmp(calibName, 'AANDERAA_OPTODE_CONC_COEF_', length('AANDERAA_OPTODE_CONC_COEF_')) == 1)
               fieldName = ['ConcCoef' calibName(end)];
            elseif (strncmp(calibName, 'AANDERAA_OPTODE_FOIL_COEFF_A', length('AANDERAA_OPTODE_FOIL_COEFF_A')) == 1)
               fieldName = ['FoilCoefA' calibName(length('AANDERAA_OPTODE_FOIL_COEFF_A')+1:end)];
            elseif (strncmp(calibName, 'AANDERAA_OPTODE_FOIL_COEFF_B', length('AANDERAA_OPTODE_FOIL_COEFF_B')) == 1)
               fieldName = ['FoilCoefB' calibName(length('AANDERAA_OPTODE_FOIL_COEFF_B')+1:end)];
            elseif (strncmp(calibName, 'AANDERAA_OPTODE_FOIL_POLYDEG_T', length('AANDERAA_OPTODE_FOIL_POLYDEG_T')) == 1)
               fieldName = ['FoilPolyDegT' calibName(length('AANDERAA_OPTODE_FOIL_POLYDEG_T')+1:end)];
            elseif (strncmp(calibName, 'AANDERAA_OPTODE_FOIL_POLYDEG_O', length('AANDERAA_OPTODE_FOIL_POLYDEG_O')) == 1)
               fieldName = ['FoilPolyDegO' calibName(length('AANDERAA_OPTODE_FOIL_POLYDEG_O')+1:end)];
            end
            calibDataDb.(fieldName) = metaData{idForWmo(idF(id)), 4};
         end
         if (~isempty(calibDataDb))
            metaStruct.CALIBRATION_COEFFICIENT.OPTODE = calibDataDb;
         end         
   end

   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   % add the calibration information for SUNA sensor (coming from dedicated
   % files stored in a_sunaConfigDirName directory)

   if (any(strcmp(metaStruct.SENSOR_MOUNTED_ON_FLOAT, 'SUNA')))
      
      % find the SUNA calibration file
      files = dir([a_sunaConfigDirName '/' num2str(floatNum) '_*.cal']);
      if (isempty(files))
         files = dir([a_sunaConfigDirName '/' num2str(floatNum) '_*.CAL']);
      end
      if (length(files) == 1)
         
         sunaCalibFileName = [a_sunaConfigDirName '/' files(1).name];
         [creationDate, TEMP_CAL_NITRATE, ...
            OPTICAL_WAVELENGTH_UV, E_NITRATE, E_SWA_NITRATE, E_BISULFIDE, ...
            UV_INTENSITY_REF_NITRATE] = read_suna_calib_file(sunaCalibFileName, dacFormatId, floatNum);

         if (~isempty(TEMP_CAL_NITRATE))
            
            sunaCalibData = [];
            sunaCalibData.TEMP_CAL_NITRATE = TEMP_CAL_NITRATE;
            for id = 1:length(OPTICAL_WAVELENGTH_UV)
               sunaCalibData.(['OPTICAL_WAVELENGTH_UV_' num2str(id)]) = OPTICAL_WAVELENGTH_UV{id};
            end
            for id = 1:length(E_NITRATE)
               sunaCalibData.(['E_NITRATE_' num2str(id)]) = E_NITRATE{id};
            end
            for id = 1:length(E_SWA_NITRATE)
               sunaCalibData.(['E_SWA_NITRATE_' num2str(id)]) = E_SWA_NITRATE{id};
            end
            for id = 1:length(E_BISULFIDE)
               sunaCalibData.(['E_BISULFIDE_' num2str(id)]) = E_BISULFIDE{id};
            end
            for id = 1:length(UV_INTENSITY_REF_NITRATE)
               sunaCalibData.(['UV_INTENSITY_REF_NITRATE_' num2str(id)]) = UV_INTENSITY_REF_NITRATE{id};
            end
            
            metaStruct.CALIBRATION_COEFFICIENT.SUNA = sunaCalibData;

         end
      elseif (isempty(files))
         fprintf('ERROR: SUNA calibration file is missing for float %d\n', ...
            floatNum);
      else
         fprintf('ERROR: many SUNA calibration files for float %d - ignored\n', ...
            floatNum);
      end
   end
   
   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   % add the calibration information for TRANSISTOR_PH sensor (coming from the
   % data base)

   if (any(strcmp(metaStruct.SENSOR_MOUNTED_ON_FLOAT, 'TRANSISTOR_PH')))
      
      idF = find((strncmp(metaData(idForWmo, 5), 'SBE_TRANSISTOR_PH_', length('SBE_TRANSISTOR_PH_')) == 1));
      phCalibData = [];
      for id = 1:length(idF)
         calibName = metaData{idForWmo(idF(id)), 5};
         if (strcmp(calibName, 'SBE_TRANSISTOR_PH_K0'))
            fieldName = 'k0';
         elseif (strncmp(calibName, 'SBE_TRANSISTOR_PH_K2_F', length('SBE_TRANSISTOR_PH_K2_F')) == 1)
            fieldName = ['k2f' calibName(end)];
         elseif (strcmp(calibName, 'SBE_TRANSISTOR_PH_K2'))
            fieldName = 'k2';
         elseif (strncmp(calibName, 'SBE_TRANSISTOR_PH_F', length('SBE_TRANSISTOR_PH_F')) == 1)
            idS = strfind(calibName, '_F');
            fieldName = ['f' calibName(idS+2:end)];
         end
         phCalibData.(fieldName) = metaData{idForWmo(idF(id)), 4};
      end
      if (~isempty(phCalibData))
         metaStruct.CALIBRATION_COEFFICIENT.TRANSISTOR_PH = phCalibData;
      end
   end
   
   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   % add the calibration information for CROVER sensor (coming from the
   % data base)

   % add the calibration information for CROVER sensor
   if (any(strcmp(metaStruct.SENSOR_MOUNTED_ON_FLOAT, 'CROVER')))

      croverCalibData = [];
      idF = find(strcmp(metaData(idForWmo, 5), 'Pathlength_CP660'));
      if (~isempty(idF))
         croverCalibData.Pathlength_CP660 = metaData{idForWmo(idF), 4};
      end
      idF = find(strcmp(metaData(idForWmo, 5), 'CSCDARK_CP660'));
      if (~isempty(idF))
         croverCalibData.CSCDARK_CP660 = metaData{idForWmo(idF), 4};
      end
      idF = find(strcmp(metaData(idForWmo, 5), 'CSCCAL_CP660'));
      if (~isempty(idF))
         croverCalibData.CSCCAL_CP660 = metaData{idForWmo(idF), 4};
      end
      if (~isempty(croverCalibData))
         metaStruct.CALIBRATION_COEFFICIENT.CROVER = croverCalibData;
      end
   end

   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   % add the calibration information for RAMSES_ACC sensor (coming from
   % dedicated files stored in a_ramsesConfigDirName directory)
   
   ramsesAccCalibData = [];
   if (any(strcmp(metaStruct.SENSOR_MOUNTED_ON_FLOAT, 'RAMSES')))

      dirs = dir([a_ramsesConfigDirName '/' num2str(floatNum) '_ACC_*']);
      if (length(dirs) == 1)
         floatRamsesConfigDirName = [a_ramsesConfigDirName '/' dirs.name];

         [darkPixel, cisCoef, wavelength, back1, back2, calAq] = ...
            read_ramses_calib_files(floatRamsesConfigDirName, floatNum);

         ramsesAccCalibData.c0s = cisCoef.c0s;
         ramsesAccCalibData.c1s = cisCoef.c1s;
         ramsesAccCalibData.c2s = cisCoef.c2s;
         ramsesAccCalibData.c3s = cisCoef.c3s;
         ramsesAccCalibData.c4s = cisCoef.c4s;
         ramsesAccCalibData.darkPixelBegin = darkPixel.begin;
         ramsesAccCalibData.darkPixelEnd = darkPixel.end;
         for id = 1:length(wavelength)
            ramsesAccCalibData.(['WAVELENGTH_' num2str(id)]) = wavelength{id};
         end
         for id = 1:length(back1)
            ramsesAccCalibData.(['BACK1_' num2str(id)]) = back1{id};
         end
         for id = 1:length(back2)
            ramsesAccCalibData.(['BACK2_' num2str(id)]) = back2{id};
         end
         for id = 1:length(calAq)
            ramsesAccCalibData.(['CAL_AQ_' num2str(id)]) = calAq{id};
         end

         metaStruct.CALIBRATION_COEFFICIENT.RAMSES = ramsesAccCalibData;

      elseif (isempty(dirs))
         fprintf('ERROR: RAMSES_ACC calibration directory is missing for float %d\n', ...
            floatNum);
      else
         fprintf('ERROR: many RAMSES_ACC calibration directories for float %d - ignored\n', ...
            floatNum);
      end
   end

   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   % add the calibration information for RAMSES_ARC sensor (coming from
   % dedicated files stored in a_ramsesConfigDirName directory)

   ramsesArcCalibData = [];
   if (any(strcmp(metaStruct.SENSOR_MOUNTED_ON_FLOAT, 'RAMSES_ARC')))

      dirs = dir([a_ramsesConfigDirName '/' num2str(floatNum) '_ARC_*']);
      if (length(dirs) == 1)
         floatRamsesConfigDirName = [a_ramsesConfigDirName '/' dirs.name];

         [darkPixel, cisCoef, wavelength, back1, back2, calAq] = ...
            read_ramses_calib_files(floatRamsesConfigDirName, floatNum);

         ramsesArcCalibData.c0s = cisCoef.c0s;
         ramsesArcCalibData.c1s = cisCoef.c1s;
         ramsesArcCalibData.c2s = cisCoef.c2s;
         ramsesArcCalibData.c3s = cisCoef.c3s;
         ramsesArcCalibData.c4s = cisCoef.c4s;
         ramsesArcCalibData.darkPixelBegin = darkPixel.begin;
         ramsesArcCalibData.darkPixelEnd = darkPixel.end;
         for id = 1:length(wavelength)
            ramsesArcCalibData.(['WAVELENGTH_' num2str(id)]) = wavelength{id};
         end
         for id = 1:length(back1)
            ramsesArcCalibData.(['BACK1_' num2str(id)]) = back1{id};
         end
         for id = 1:length(back2)
            ramsesArcCalibData.(['BACK2_' num2str(id)]) = back2{id};
         end
         for id = 1:length(calAq)
            ramsesArcCalibData.(['CAL_AQ_' num2str(id)]) = calAq{id};
         end

         metaStruct.CALIBRATION_COEFFICIENT.RAMSES_ARC = ramsesArcCalibData;

      elseif (isempty(dirs))
         fprintf('ERROR: RAMSES_ARC calibration directory is missing for float %d\n', ...
            floatNum);
      else
         fprintf('ERROR: many RAMSES_ARC calibration directories for float %d - ignored\n', ...
            floatNum);
      end
   end

   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

   % configuration parameters
   
   % retrieve configuration names and values at launch from configuration
   % commands report files
   if (ismember(floatNum, [6902671, 6902953, 6904117, 6904226]))
      configReportFileName = [a_configDirName '/' loginName '_' num2str(floatNum) '.txt'];
   else
      configReportFileName = [a_configDirName '/' loginName '.txt'];
   end
   [configParamNames, configParamValues] = get_conf_at_launch_cts5(configReportFileName, dacFormatId);
      
   % add static configuration parameters stored in the data base

   dbConfigParamNameCode = [ ...
      {'CONFIG_IceGuardType_NUMBER'}       {'CONFIG_PX_0_0_0_0_3'}; ...
      {'CONFIG_IceGuardHeightOffset_cm'}   {'CONFIG_PX_0_0_0_0_4'}; ...
      {'OPTODE_VERTICAL_PRES_OFFSET'}      {'CONFIG_PX_1_1_0_0_0'}; ...
      {'OPTODE_IN_AIR_MEASUREMENT'}        {'CONFIG_PX_1_1_0_0_7'}; ...
      {'OPTODE_TIME_PRESSURE_OFFSET'}      {'CONFIG_PX_1_1_0_0_8'}; ...
      {'OCR_DOWN_IRR_BANDWIDTH'}           {'CONFIG_PX_3_2_0_<I>_3'}; ...
      {'OCR_DOWN_IRR_WAVELENGTH'}          {'CONFIG_PX_3_2_0_<I>_2'}; ...
      {'OCR_VERTICAL_PRES_OFFSET'}         {'CONFIG_PX_1_2_0_0_0'}; ...
      {'ECO_BETA_ANGLE'}                   {'CONFIG_PX_1_3_0_0_2'}; ...
      {'ECO_BETA_BANDWIDTH'}               {'CONFIG_PX_3_3_0_<I>_1'}; ...
      {'ECO_BETA_WAVELENGTH'}              {'CONFIG_PX_3_3_0_<I>_0'}; ...
      {'ECO_CDOM_FLUO_EMIS_BANDWIDTH'}     {'CONFIG_PX_2_3_1_0_3'}; ...
      {'ECO_CDOM_FLUO_EMIS_WAVELENGTH'}    {'CONFIG_PX_2_3_1_0_1'}; ...
      {'ECO_CDOM_FLUO_EXCIT_BANDWIDTH'}    {'CONFIG_PX_2_3_1_0_2'}; ...
      {'ECO_CDOM_FLUO_EXCIT_WAVELENGTH'}   {'CONFIG_PX_2_3_1_0_0'}; ...
      {'ECO_CHLA_FLUO_EMIS_BANDWIDTH'}     {'CONFIG_PX_2_3_0_0_3'}; ...
      {'ECO_CHLA_FLUO_EMIS_WAVELENGTH'}    {'CONFIG_PX_2_3_0_0_1'}; ...
      {'ECO_CHLA_FLUO_EXCIT_BANDWIDTH'}    {'CONFIG_PX_2_3_0_0_2'}; ...
      {'ECO_CHLA_FLUO_EXCIT_WAVELENGTH'}   {'CONFIG_PX_2_3_0_0_0'}; ...
      {'ECO_CHLA435_FLUO_EMIS_BANDWIDTH'}  {'CONFIG_PX_2_3_3_0_3'}; ...
      {'ECO_CHLA435_FLUO_EMIS_WAVELGTH'}   {'CONFIG_PX_2_3_3_0_1'}; ...
      {'ECO_CHLA435_FLUO_EXCIT_BANDWIDTH'} {'CONFIG_PX_2_3_3_0_2'}; ...
      {'ECO_CHLA435_FLUO_EXCIT_WAVELGTH'}  {'CONFIG_PX_2_3_3_0_0'}; ...
      {'ECO_VERTICAL_PRES_OFFSET'}         {'CONFIG_PX_1_3_0_0_0'}; ...
      {'CROVER_VERTICAL_PRES_OFFSET'}      {'CONFIG_PX_1_5_0_0_0'}; ...
      {'SUNA_APF_OUTPUT_PIXEL_BEGIN'}      {'CONFIG_PX_1_6_0_0_3'}; ...
      {'SUNA_APF_OUTPUT_PIXEL_END'}        {'CONFIG_PX_1_6_0_0_4'}; ...
      {'SUNA_VERTICAL_PRES_OFFSET'}        {'CONFIG_PX_1_6_0_0_0'}; ...
      {'SUNA_WITH_SCOOP'}                  {'CONFIG_PX_1_6_0_0_5'}; ...
      {'UVP_VERTICAL_PRES_OFFSET'}         {'CONFIG_PX_1_10_0_0_0'}; ...
      {'RAMSES_ACC_VERTICAL_PRES_OFFSET'}  {'CONFIG_PX_1_11_0_0_0'}; ...
      {'RAMSES_ARC_VERTICAL_PRES_OFFSET'}  {'CONFIG_PX_1_12_0_0_0'}; ...
      {'MPE_VERTICAL_PRES_OFFSET'}         {'CONFIG_PX_1_13_0_0_0'}; ...
      {'RAMSES_ACC_DARK_PIXEL_BEGIN'}      {'CONFIG_PX_1_11_0_0_1'}; ...
      {'RAMSES_ACC_DARK_PIXEL_END'}        {'CONFIG_PX_1_11_0_0_2'}; ...
      {'RAMSES_ARC_DARK_PIXEL_BEGIN'}      {'CONFIG_PX_1_12_0_0_1'}; ...
      {'RAMSES_ARC_DARK_PIXEL_END'}        {'CONFIG_PX_1_12_0_0_2'}; ...
      ];
   
   dbConfigParamName = dbConfigParamNameCode(:, 1);
   configParamCode = dbConfigParamNameCode(:, 2);
   for idConfParam = 1:length(dbConfigParamName)
      [dbConfigParamNames, dbConfigParamValues] = get_conf_param_from_db( ...
         dbConfigParamName{idConfParam}, configParamCode{idConfParam}, ...
         metaData, idForWmo, dimLevlist, floatNum);
      if (~isempty(dbConfigParamNames))
         configParamNames = [configParamNames dbConfigParamNames'];
         configParamValues = [configParamValues dbConfigParamValues'];
      elseif (strcmp(dbConfigParamName{idConfParam}, 'RAMSES_ACC_DARK_PIXEL_BEGIN'))
         if (isfield(ramsesAccCalibData, 'darkPixelBegin') && ~isempty(ramsesAccCalibData.darkPixelBegin))
            configParamNames = [configParamNames configParamCode{idConfParam}];
            configParamValues = [configParamValues ramsesAccCalibData.darkPixelBegin];
         end
      elseif (strcmp(dbConfigParamName{idConfParam}, 'RAMSES_ACC_DARK_PIXEL_END'))
         if (isfield(ramsesAccCalibData, 'darkPixelEnd') && ~isempty(ramsesAccCalibData.darkPixelEnd))
            configParamNames = [configParamNames configParamCode{idConfParam}];
            configParamValues = [configParamValues ramsesAccCalibData.darkPixelEnd];
         end
      elseif (strcmp(dbConfigParamName{idConfParam}, 'RAMSES_ARC_DARK_PIXEL_BEGIN'))
         if (isfield(ramsesArcCalibData, 'darkPixelBegin') && ~isempty(ramsesArcCalibData.darkPixelBegin))
            configParamNames = [configParamNames configParamCode{idConfParam}];
            configParamValues = [configParamValues ramsesArcCalibData.darkPixelBegin];
         end
      elseif (strcmp(dbConfigParamName{idConfParam}, 'RAMSES_ARC_DARK_PIXEL_END'))
         if (isfield(ramsesArcCalibData, 'darkPixelEnd') && ~isempty(ramsesArcCalibData.darkPixelEnd))
            configParamNames = [configParamNames configParamCode{idConfParam}];
            configParamValues = [configParamValues ramsesArcCalibData.darkPixelEnd];
         end
      end
   end

   % CONFIG_PARAMETER_NAME
   metaStruct.CONFIG_PARAMETER_NAME = configParamNames';
   
   % CONFIG_PARAMETER_VALUE
   metaStruct.CONFIG_PARAMETER_VALUE = configParamValues';
   
   metaStruct.CONFIG_MISSION_NUMBER = {'0'};

   if (length(metaStruct.CONFIG_PARAMETER_NAME) ~= length(metaStruct.CONFIG_PARAMETER_VALUE))
      fprintf('ERROR: length of CONFIG_PARAMETER_NAME and CONFIG_PARAMETER_VALUE differ (%d vs %d) for float %d\n', ...
         length(metaStruct.CONFIG_PARAMETER_NAME), ...
         length(metaStruct.CONFIG_PARAMETER_VALUE), ...
         floatNum);
   end
   
   % for CTS5-USEA only
   if (ismember(dacFormatId, [{'7.11'}, {'7.12'}, {'7.13'}, {'7.14'}, {'7.15'}, ...
         {'7.16'}, {'7.17'}, {'7.18'}, {'7.19'}, {'7.20'}, {'7.21'}, {'7.22'}, ...
         {'7.23'}, {'7.24'}, {'7.25'}, {'7.26'}, {'7.27'}, {'7.28'}, {'7.29'}]))
      
      % remove unused sensors from configuration
      
      sensorListNum = [];
      sensorListName = [];
      for id = 1:length(sensorList)
         sensorName = sensorList{id};
         switch (sensorName)
            case 'CTD'
               sensorListNum = [sensorListNum 1];
               sensorListName = [sensorListName {'CONFIG_APMT_SBE41_'}];
            case 'OPTODE'
               sensorListNum = [sensorListNum 2];
               sensorListName = [sensorListName {'CONFIG_APMT_DO_'}];
            case 'OCR'
               sensorListNum = [sensorListNum 3];
               sensorListName = [sensorListName {'CONFIG_APMT_OCR_'}];
            case {'ECO3', 'ECO2', 'ECO_FLNTU'}
               sensorListNum = [sensorListNum 4];
               sensorListName = [sensorListName {'CONFIG_APMT_ECO_'}];
            case 'TRANSISTOR_PH'
               sensorListNum = [sensorListNum 5];
               sensorListName = [sensorListName {'CONFIG_APMT_SBEPH_'}];
            case 'CROVER'
               sensorListNum = [sensorListNum 6];
               sensorListName = [sensorListName {'CONFIG_APMT_CROVER_'}];
            case 'SUNA'
               sensorListNum = [sensorListNum 7];
               sensorListName = [sensorListName {'CONFIG_APMT_SUNA_'}];
            case 'UVP'
               sensorListNum = [sensorListNum 8];
               sensorListName = [sensorListName {'CONFIG_APMT_UVP6_'}];
            case 'RAMSES'
               sensorListNum = [sensorListNum 14];
               sensorListName = [sensorListName {'CONFIG_APMT_RAMSES_'}];
            case 'OPUS'
               sensorListNum = [sensorListNum 15];
               sensorListName = [sensorListName {'CONFIG_APMT_OPUS_'}];
            case 'MPE'
               sensorListNum = [sensorListNum 17];
               sensorListName = [sensorListName {'CONFIG_APMT_MPE_'}];
            case 'HYDROC'
               sensorListNum = [sensorListNum 18];
               sensorListName = [sensorListName {'CONFIG_APMT_HYDROC_'}];
            case 'IMU'
               sensorListNum = [sensorListNum 20];
               sensorListName = [sensorListName {'CONFIG_APMT_IMU_'}];
            case 'RAMSES_ARC'
               sensorListNum = [sensorListNum 21];
               sensorListName = [sensorListName {'CONFIG_APMT_RAMSES_ARC_'}];
            case 'FLOATRIDER'
               sensorListNum = [sensorListNum 22];
               sensorListName = [sensorListName {'CONFIG_APMT_FLTRIDER_'}];
            case 'PAL'
               sensorListNum = [sensorListNum 23];
               sensorListName = [sensorListName {'CONFIG_APMT_PAL_'}];
            case 'TRIDENTE'
               sensorListNum = [sensorListNum 24];
               sensorListName = [sensorListName {'CONFIG_APMT_TRIDENTE_'}];
            case 'TRIDENTE2'
               sensorListNum = [sensorListNum 24];
               sensorListName = [sensorListName {'CONFIG_APMT_TRIDENTE_'}];
            otherwise
               fprintf('ERROR: unknown sensor name (%s) for float %d\n', ...
                  sensorName, floatNum);
         end
      end
      
      idDel = [];
      for id = 1:length(configParamNames)
         configParamName = configParamNames{id};
         if ((length(configParamName) > length('CONFIG_APMT_SENSOR_')) && ...
               (strncmp(configParamName, 'CONFIG_APMT_SENSOR_', length('CONFIG_APMT_SENSOR_'))))
            sensorNum = str2double(configParamName(20:21));
            if (~ismember(sensorNum, sensorListNum))
               idDel = [idDel id];
            end
         elseif ((length(configParamName) > length('CONFIG_APMT_SBE41_')) && ...
               (strncmp(configParamName, 'CONFIG_APMT_SBE41_', length('CONFIG_APMT_SBE41_'))))
            if (~ismember('CONFIG_APMT_SBE41_', sensorListName))
               idDel = [idDel id];
            end
         elseif ((length(configParamName) > length('CONFIG_APMT_DO_')) && ...
               (strncmp(configParamName, 'CONFIG_APMT_DO_', length('CONFIG_APMT_DO_'))))
            if (~ismember('CONFIG_APMT_DO_', sensorListName))
               idDel = [idDel id];
            end
         elseif ((length(configParamName) > length('CONFIG_APMT_OCR_')) && ...
               (strncmp(configParamName, 'CONFIG_APMT_OCR_', length('CONFIG_APMT_OCR_'))))
            if (~ismember('CONFIG_APMT_OCR_', sensorListName))
               idDel = [idDel id];
            end
         elseif ((length(configParamName) > length('CONFIG_APMT_ECO_')) && ...
               (strncmp(configParamName, 'CONFIG_APMT_ECO_', length('CONFIG_APMT_ECO_'))))
            if (~ismember('CONFIG_APMT_ECO_', sensorListName))
               idDel = [idDel id];
            end
         elseif ((length(configParamName) > length('CONFIG_APMT_SBEPH_')) && ...
               (strncmp(configParamName, 'CONFIG_APMT_SBEPH_', length('CONFIG_APMT_SBEPH_'))))
            if (~ismember('CONFIG_APMT_SBEPH_', sensorListName))
               idDel = [idDel id];
            end
         elseif ((length(configParamName) > length('CONFIG_APMT_CROVER_')) && ...
               (strncmp(configParamName, 'CONFIG_APMT_CROVER_', length('CONFIG_APMT_CROVER_'))))
            if (~ismember('CONFIG_APMT_CROVER_', sensorListName))
               idDel = [idDel id];
            end
         elseif ((length(configParamName) > length('CONFIG_APMT_SUNA_')) && ...
               (strncmp(configParamName, 'CONFIG_APMT_SUNA_', length('CONFIG_APMT_SUNA_'))))
            if (~ismember('CONFIG_APMT_SUNA_', sensorListName))
               idDel = [idDel id];
            end
         elseif ((length(configParamName) > length('CONFIG_APMT_UVP6_')) && ...
               (strncmp(configParamName, 'CONFIG_APMT_UVP6_', length('CONFIG_APMT_UVP6_'))))
            if (~ismember('CONFIG_APMT_UVP6_', sensorListName))
               idDel = [idDel id];
            end
         elseif ((length(configParamName) > length('CONFIG_APMT_OPUS_')) && ...
               (strncmp(configParamName, 'CONFIG_APMT_OPUS_', length('CONFIG_APMT_OPUS_'))))
            if (~ismember('CONFIG_APMT_OPUS_', sensorListName))
               idDel = [idDel id];
            end
         elseif ((length(configParamName) > length('CONFIG_APMT_MPE_')) && ...
               (strncmp(configParamName, 'CONFIG_APMT_MPE_', length('CONFIG_APMT_MPE_'))))
            if (~ismember('CONFIG_APMT_MPE_', sensorListName))
               idDel = [idDel id];
            end
         elseif ((length(configParamName) > length('CONFIG_APMT_HYDROC_')) && ...
               (strncmp(configParamName, 'CONFIG_APMT_HYDROC_', length('CONFIG_APMT_HYDROC_'))))
            if (~ismember('CONFIG_APMT_HYDROC_', sensorListName))
               idDel = [idDel id];
            end
         elseif ((length(configParamName) > length('CONFIG_APMT_IMU_')) && ...
               (strncmp(configParamName, 'CONFIG_APMT_IMU_', length('CONFIG_APMT_IMU_'))))
            if (~ismember('CONFIG_APMT_IMU_', sensorListName))
               idDel = [idDel id];
            end
         elseif ((length(configParamName) > length('CONFIG_APMT_RAMSES_ARC_')) && ...
               (strncmp(configParamName, 'CONFIG_APMT_RAMSES_ARC_', length('CONFIG_APMT_RAMSES_ARC_'))))
            if (~ismember('CONFIG_APMT_RAMSES_ARC_', sensorListName))
               idDel = [idDel id];
            end
         end
      end
      
      configParamNames(idDel) = [];
      configParamValues(idDel) = [];
      
      % consider XML meta-data file
      if (ismember(floatNum, [6902671, 6902953, 6904117, 6904226]))
         metaDataFileName = [a_configDirName '/' loginName '_' num2str(floatNum) '_metadata.xml'];
      else
         metaDataFileName = [a_configDirName '/' loginName '_metadata.xml'];
      end
      [metaStruct] = get_meta_data_cts5(metaDataFileName, metaStruct, sensorListNum, ...
         floatNum, a_logDirName, a_rtVersionFlag, dacFormatId);

      % check and parse UVP configuration frames
      if (any(sensorListNum == 8))
         metaStruct = get_uvp_configuration_frames(metaStruct, floatNum);
      end

   elseif (ismember(dacFormatId, [{'7.04'}]))
      metaStruct.META_AUX_UVP_FIRMWARE_VERSION = '2020.01';
   end

   % RT_OFFSET
   if (any(strcmp(metaData(idForWmo, 5), 'CALIB_RT_PARAMETER')))
      metaStruct.RT_OFFSET = get_rt_offset(metaData, idForWmo);
   end

   % add auxiliary sensor tags in SPECIAL_FEATURES
   auxSensorList = get_aux_sensor_list(metaStruct.SENSOR_MOUNTED_ON_FLOAT);
   if (~isempty(auxSensorList))
      specialFeaturesStr = strtrim(metaStruct.SPECIAL_FEATURES);
      if (isempty(specialFeaturesStr))
         auxSensorListStr = sprintf('AUXILIARY_SENSOR_%s;', auxSensorList{:});
         metaStruct.SPECIAL_FEATURES = auxSensorListStr(1:end-1);
      else
         auxSensorListStr = '';
         for idS = 1:length(auxSensorList)
            label = sprintf('AUXILIARY_SENSOR_%s', auxSensorList{idS});
            if (~any(strfind(specialFeaturesStr, label)))
               if (isempty(auxSensorListStr))
                  auxSensorListStr = label;
               else
                  auxSensorListStr = [auxSensorListStr ';' label];
               end
            end
         end
         if (~isempty(auxSensorListStr))
            if (specialFeaturesStr(end) ~= ';')
               specialFeaturesStr = [specialFeaturesStr ';'];
            end
            specialFeaturesStr = [specialFeaturesStr auxSensorListStr];
            metaStruct.SPECIAL_FEATURES = specialFeaturesStr;
         end
      end
   end

   if (~check_json_meta_data(metaStruct, floatNum))
      skipFloat = 1;
   end
   
   if (skipFloat)
      continue
   end
   
   % create the directory of json output files
   if ~(exist(a_outputDirName, 'dir') == 7)
      mkdir(a_outputDirName);
   end
   
   % create json output file
   outputFileName = [a_outputDirName '/' sprintf('%d_meta.json', floatNum)];
   ok = generate_json_file(outputFileName, metaStruct);
   if (~ok)
      return
   end
   g_cogj_reportData{end+1} = outputFileName;

end

diary off;

return

% ------------------------------------------------------------------------------
% Get the list of BDD variables associated to float meta-data.
%
% SYNTAX :
%  [o_metaStruct] = get_meta_bdd_struct()
%
% INPUT PARAMETERS :
%
% OUTPUT PARAMETERS :
%   o_metaStruct : list of BDD variables
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   02/21/2017 - RNU - creation
%   09/04/2017 - RNU - RT version added
% ------------------------------------------------------------------------------
function [o_metaStruct] = get_meta_bdd_struct()

% output parameters initialization
o_metaStruct = struct( ...
   'ARGO_USER_MANUAL_VERSION', '', ...
   'PLATFORM_NUMBER', '', ...
   'PTT', 'PTT', ...
   'IMEI', 'IMEI', ...
   'TRANS_SYSTEM', 'TRANS_SYSTEM', ...
   'TRANS_SYSTEM_ID', 'TRANS_SYSTEM_ID', ...
   'TRANS_FREQUENCY', 'TRANS_FREQUENCY', ...
   'POSITIONING_SYSTEM', 'POSITIONING_SYSTEM', ...
   'PLATFORM_FAMILY', 'PLATFORM_FAMILY', ...
   'PLATFORM_TYPE', 'PLATFORM_TYPE', ...
   'PLATFORM_MAKER', 'PLATFORM_MAKER', ...
   'FIRMWARE_VERSION', 'FIRMWARE_VERSION', ...
   'MANUAL_VERSION', 'MANUAL_VERSION', ...
   'FLOAT_SERIAL_NO', 'INST_REFERENCE', ...
   'STANDARD_FORMAT_ID', 'STANDARD_FORMAT_ID', ...
   'DAC_FORMAT_ID', 'PR_VERSION', ...
   'WMO_INST_TYPE', 'PR_PROBE_CODE', ...
   'PROJECT_NAME', 'PR_EXPERIMENT_ID', ...
   'DATA_CENTRE', 'DATA_CENTRE', ...
   'PI_NAME', 'PI_NAME', ...
   'ANOMALY', 'ANOMALY', ...
   'BATTERY_TYPE', 'BATTERY_TYPE', ...
   'BATTERY_PACKS', 'BATTERY_PACKS', ...
   'CONTROLLER_BOARD_TYPE_PRIMARY', 'CONTROLLER_BOARD_TYPE_PRIMARY', ...
   'CONTROLLER_BOARD_TYPE_SECONDARY', 'CONTROLLER_BOARD_TYPE_SECONDARY', ...
   'CONTROLLER_BOARD_SERIAL_NO_PRIMARY', 'CONTROLLER_BOARD_SERIAL_NO_PRIMA', ...
   'CONTROLLER_BOARD_SERIAL_NO_SECONDARY', 'CONTROLLER_BOARD_SERIAL_NO_SECON', ...
   'SPECIAL_FEATURES', 'SPECIAL_FEATURES', ...
   'PROGRAM_NAME', 'PROGRAM_NAME', ...
   'FLOAT_OWNER', 'FLOAT_OWNER', ...
   'OPERATING_INSTITUTION', 'OPERATING_INSTITUTION', ...
   'CUSTOMISATION', 'CUSTOMISATION', ...
   'LAUNCH_DATE', 'PR_LAUNCH_DATETIME', ...
   'LAUNCH_LATITUDE', 'PR_LAUNCH_LATITUDE', ...
   'LAUNCH_LONGITUDE', 'PR_LAUNCH_LONGITUDE', ...
   'LAUNCH_QC', 'LAUNCH_QC', ...
   'START_DATE', 'START_DATE', ...
   'START_DATE_QC', 'START_DATE_QC', ...
   'STARTUP_DATE', 'STARTUP_DATE', ...
   'STARTUP_DATE_QC', 'STARTUP_DATE_QC', ...
   'DEPLOYMENT_PLATFORM', 'DEPLOY_PLATFORM', ...
   'DEPLOYMENT_CRUISE_ID', 'CRUISE_NAME', ...
   'DEPLOYMENT_REFERENCE_STATION_ID', 'DEPLOY_AVAILABLE_PROFILE_ID', ...
   'END_MISSION_DATE', 'END_MISSION_DATE', ...
   'END_MISSION_STATUS', 'END_MISSION_STATUS', ...
   'END_DECODING_DATE', 'END_DECODING_DATE', ...
   'PREDEPLOYMENT_CALIB_EQUATION', 'PREDEPLOYMENT_CALIB_EQUATION', ...
   'PREDEPLOYMENT_CALIB_COEFFICIENT', 'PREDEPLOYMENT_CALIB_COEFFICIENT', ...
   'PREDEPLOYMENT_CALIB_COMMENT', 'PREDEPLOYMENT_CALIB_COMMENT', ...
   'CALIB_RT_PARAMETER', 'CALIB_RT_PARAMETER', ...
   'CALIB_RT_EQUATION', 'CALIB_RT_EQUATION', ...
   'CALIB_RT_COEFFICIENT', 'CALIB_RT_COEFFICIENT', ...
   'CALIB_RT_COMMENT', 'CALIB_RT_COMMENT', ...
   'CALIB_RT_DATE', 'CALIB_RT_DATE', ...
   'CALIB_RT_ADJUSTED_ERROR', 'CALIB_RT_ADJUSTED_ERROR', ...
   'CALIB_RT_ADJ_ERROR_METHOD', 'CALIB_RT_ADJ_ERROR_METHOD', ...
   'SENSOR_MOUNTED_ON_FLOAT', '', ...
   'CALIBRATION_COEFFICIENT', '', ...
   'FIRST_CYCLE_TO_PROCESS', 'FIRST_CYCLE_TO_PROCESS', ...
   'NEW_DARK_FOR_FLUOROMETER_CHLA', 'NEW_DARK_FOR_FLUOROMETER_CHLA', ...
   'NEW_DARK_FOR_FLUOROMETER_CDOM', 'NEW_DARK_FOR_FLUOROMETER_CDOM', ...
   'NEW_DARK_FOR_SCATTEROMETER_BBP', 'NEW_DARK_FOR_SCATTEROMETER_BBP');

return
