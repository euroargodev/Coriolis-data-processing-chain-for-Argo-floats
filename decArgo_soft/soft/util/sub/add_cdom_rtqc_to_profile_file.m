% ------------------------------------------------------------------------------
% Add the real time QCs to NetCDF mono and multi profile files and adjust CHLA
% data.
%
% SYNTAX :
%  add_cdom_rtqc_to_profile_file(a_floatNum, ...
%    a_ncMonoProfInputPathFileName, a_ncMonoProfOutputPathFileName, ...
%    a_ncMultiProfInputPathFileName, a_ncMultiProfOutputPathFileName, ...
%    a_testToPerformList, a_testMetaData, a_update_file_flag, a_justAfterDecodingFlag)
%
% INPUT PARAMETERS :
%   a_floatNum                      : float WMO number
%   a_ncMonoProfInputPathFileName   : input c mono profile file path name
%   a_ncMonoProfOutputPathFileName  : output c mono profile file path name
%   a_ncMultiProfInputPathFileName  : input c multi profile file path name
%   a_ncMultiProfOutputPathFileName : output c multi profile file path name
%   a_testToPerformList             : list of tests to perform
%   a_testMetaData                  : additionnal information associated to list
%                                     of tests
%   a_update_file_flag              : file to update or not the file
%   a_justAfterDecodingFlag         : 1 if this function is called by
%                                     add_rtqc_flags_to_netcdf_profile_and_trajectory_data
%                                     (just after decoding), 0 otherwise
%                                     (if set to 1, we keep Qc values set by the
%                                     decoder)
%
% OUTPUT PARAMETERS :
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   04/13/2026 - RNU - V C1.0: creation:
%                              - add_cdom_rtqc_to_profile_file is copied from
%                              V 7.11 of add_cdom_rtqc_to_profile_file
% ------------------------------------------------------------------------------
function add_cdom_rtqc_to_profile_file(a_floatNum, ...
   a_ncMonoProfInputPathFileName, a_ncMonoProfOutputPathFileName, ...
   a_ncMultiProfInputPathFileName, a_ncMultiProfOutputPathFileName, ...
   a_testToPerformList, a_testMetaData, a_update_file_flag, a_justAfterDecodingFlag)

% default values
global g_decArgo_janFirst1950InMatlab;

% QC flag values
global g_decArgo_qcStrDef;           % ' '
global g_decArgo_qcStrNoQc;          % '0'
global g_decArgo_qcStrGood;          % '1'
global g_decArgo_qcStrProbablyGood;  % '2'
global g_decArgo_qcStrCorrectable;   % '3'
global g_decArgo_qcStrBad;           % '4'
global g_decArgo_qcStrInterpolated;  % '8'
global g_decArgo_qcStrMissing;       % '9'

% global measurement codes
global g_MC_DescProf;
global g_MC_DescProfDeepestBin;
global g_MC_AscProfDeepestBin;
global g_MC_AscProf;

% lists of managed decoders
global g_decArgo_decoderIdListNke;
global g_decArgo_decoderIdListNova;
global g_decArgo_decoderIdListAll;
global g_decArgo_decoderIdListProfWithDatedLev;

% list of parameters that have an extra dimension (N_VALUESx)
global g_decArgo_paramWithExtraDimList;

% temporary trajectory data
global g_rtqc_trajData;

% report information structure
global g_copq_floatNum;
global g_copq_reportData;

% update or not the files
global g_copq_doItFlag;


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% CHECK INPUTS
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% check input mono profile file exists
if ~(exist(a_ncMonoProfInputPathFileName, 'file') == 2)
   fprintf('RTQC_ERROR: Float #%d: No input mono profile nc file to perform RTQC (%s)\n', ...
      a_floatNum, a_ncMonoProfInputPathFileName);
   return
end
ncMonoProfInputPathFileName = a_ncMonoProfInputPathFileName;

% look for input B mono profile file
cdomDataInFileFlag = 0;
monoBProfFileFlag = 0;
[filePath, fileName, fileExt] = fileparts(ncMonoProfInputPathFileName);
ncMonoBProfInputPathFileName = [filePath '/' 'B' fileName fileExt];
if ~(exist(ncMonoBProfInputPathFileName, 'file') == 2)
   if (fileName(1) == 'R')
      ncMonoBProfInputPathFileName = [filePath '/' 'BD' fileName(2:end) fileExt];
   else
      ncMonoBProfInputPathFileName = [filePath '/' 'BR' fileName(2:end) fileExt];
   end
end
if (exist(ncMonoBProfInputPathFileName, 'file') == 2)
   monoBProfFileFlag = 1;

   cdomDataInFileFlag = cdom_data_in_file(ncMonoBProfInputPathFileName);
   if ((g_copq_doItFlag == 0) && (cdomDataInFileFlag == 1))

      % store the information for the XML report
      g_copq_reportData.float = [g_copq_reportData.float g_copq_floatNum];
      g_copq_reportData.monoProfFile = [g_copq_reportData.monoProfFile {ncMonoBProfInputPathFileName}];
   end
end

if ((cdomDataInFileFlag == 0) && (monoBProfFileFlag == 1))
   fprintf('RTQC_INFO: Float #%d: No CDOM data in file (%s)\n', ...
      a_floatNum, ncMonoBProfInputPathFileName);
   return
end

if (g_copq_doItFlag == 0)
   return
end

% set mono profile output file names
ncMonoProfOutputPathFileName = a_ncMonoProfOutputPathFileName;
if (isempty(ncMonoProfOutputPathFileName))
   ncMonoProfOutputPathFileName = ncMonoProfInputPathFileName;
end
if (monoBProfFileFlag == 1)
   [filePath, ~, fileExt] = fileparts(ncMonoProfOutputPathFileName);
   [~, fileName, ~] = fileparts(ncMonoBProfInputPathFileName);
   ncMonoBProfOutputPathFileName = [filePath '/' fileName fileExt];
end

% list of possible tests
expectedTestList = [ ...
   {'TEST001_PLATFORM_IDENTIFICATION'} ...
   {'TEST002_IMPOSSIBLE_DATE'} ...
   {'TEST003_IMPOSSIBLE_LOCATION'} ...
   {'TEST004_POSITION_ON_LAND'} ...
   {'TEST005_IMPOSSIBLE_SPEED'} ...
   {'TEST006_GLOBAL_RANGE'} ...
   {'TEST007_REGIONAL_RANGE'} ...
   {'TEST008_PRESSURE_INCREASING'} ...
   {'TEST009_SPIKE'} ...
   {'TEST011_GRADIENT'} ...
   {'TEST012_DIGIT_ROLLOVER'} ...
   {'TEST013_STUCK_VALUE'} ...
   {'TEST014_DENSITY_INVERSION'} ...
   {'TEST015_EXCLUSION_LIST'} ...
   {'TEST016_GROSS_SALINITY_OR_TEMPERATURE_SENSOR_DRIFT'} ...
   {'TEST018_FROZEN_PRESSURE'} ...
   {'TEST019_DEEPEST_PRESSURE'} ...
   {'TEST021_NS_UNPUMPED_SALINITY'} ...
   {'TEST022_NS_MIXED_AIR_WATER'} ...
   {'TEST023_DEEP_FLOAT'} ...
   {'TEST024_RBR_FLOAT'} ...
   {'TEST025_MEDD'} ...
   {'TEST026_TEMP_CNDC'} ...
   {'TEST056_PH'} ...
   {'TEST057_DOXY'} ...
   {'TEST058_CDOM'} ...
   {'TEST059_NITRATE'} ...
   {'TEST060_PAR'} ...
   {'TEST061_IRRADIANCE'} ...
   {'TEST062_BBP'} ...
   {'TEST063_CHLA'} ...
   ];

% retrieve the test to apply
lastTestNum = 63;
testFlagList = zeros(lastTestNum, 1);
for idT = 1:length(expectedTestList)
   testName = expectedTestList{idT};
   testId = find(strcmp(testName, a_testToPerformList) == 1);
   if (~isempty(testId))
      testFlag = a_testToPerformList{testId+1};
      if (testFlag == 1)
         testFlagList(str2num(testName(5:7))) = 1;
      end
   end
end

% retrieve float decoder Id
floatDecoderId = '';
floatDecoderIdId = find(strcmp('TEST000_FLOAT_DECODER_ID', a_testMetaData) == 1);
if (~isempty(floatDecoderIdId))
   floatDecoderId = a_testMetaData{floatDecoderIdId+1};
end
if (~isempty(floatDecoderIdId))
   % check that the current float decoder Id is in the lists
   if (~ismember(floatDecoderId, g_decArgo_decoderIdListAll))
      fprintf('ERROR: Float #%d: decoderId=%d is not present in the check list of the add_cdom_rtqc_to_profile_file function\n', ...
         a_floatNum, floatDecoderId);
      return
   end
else
   fprintf('ERROR: Missing float decoder Id for float #%d\n', a_floatNum);
   return
end

if (testFlagList(15) == 1)
   % for supplemental sensor exclusion list test, we need the exclusion list file path name
   testExclusionListId = find(strcmp('TEST015_EXCLUSION_LIST_FILE', a_testMetaData) == 1);
   if (~isempty(testExclusionListId))
      exclusionListPathFileName = a_testMetaData{testExclusionListId+1};
      if ~(exist(exclusionListPathFileName, 'file') == 2)
         fprintf('RTQC_WARNING: TEST015: Float #%d: Exclusion list file (%s) not found - test #15 not performed\n', ...
            a_floatNum, exclusionListPathFileName);
         testFlagList(15) = 0;
      end
   else
      fprintf('RTQC_WARNING: TEST015: Float #%d: Exclusion list file needed to perform test #15 - test #15 not performed\n', ...
         a_floatNum);
      testFlagList(15) = 0;
   end
end

% check if any test has to be performed
if (isempty(find(testFlagList == 1, 1)))
   fprintf('RTQC_INFO: Float #%d: No RTQC test to perform\n', a_floatNum);
   return
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% DATA STRUCTURE
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

dataStruct = '';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% READ MONO PROFILE DATA
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% retrieve parameter fill values
paramJuld = get_netcdf_param_attributes('JULD');

% retrieve the data from the core mono profile file
wantedVars = [ ...
   {'CYCLE_NUMBER'} ...
   {'DIRECTION'} ...
   {'DATA_MODE'} ...
   {'JULD'} ...
   {'JULD_QC'} ...
   {'JULD_LOCATION'} ...
   {'LATITUDE'} ...
   {'LONGITUDE'} ...
   {'POSITION_QC'} ...
   {'VERTICAL_SAMPLING_SCHEME'} ...
   {'STATION_PARAMETERS'} ...
   ];

[ncMonoProfData] = get_data_from_nc_file(ncMonoProfInputPathFileName, wantedVars);

cycleNumber = get_data_from_name('CYCLE_NUMBER', ncMonoProfData)';
direction = get_data_from_name('DIRECTION', ncMonoProfData)';
dataModeCFile = get_data_from_name('DATA_MODE', ncMonoProfData)';
juld = get_data_from_name('JULD', ncMonoProfData)';
juldQc = get_data_from_name('JULD_QC', ncMonoProfData)';
juldLocation = get_data_from_name('JULD_LOCATION', ncMonoProfData)';
latitude = get_data_from_name('LATITUDE', ncMonoProfData)';
longitude = get_data_from_name('LONGITUDE', ncMonoProfData)';
positionQc = get_data_from_name('POSITION_QC', ncMonoProfData)';

% create the list of vertical sampling schemes
verticalSamplingScheme = get_data_from_name('VERTICAL_SAMPLING_SCHEME', ncMonoProfData)';
vssList = [];
for idProf = 1:size(verticalSamplingScheme, 1)
   vssList{end+1} = deblank(verticalSamplingScheme(idProf, :));
end

% create the list of parameters
stationParametersNcMono = get_data_from_name('STATION_PARAMETERS', ncMonoProfData);
[~, nParam, nProf] = size(stationParametersNcMono);
ncParamNameList = [];
ncParamAdjNameList = [];
paramDataMode = cell(nProf*nParam, 3);
cpt = 1;
for idProf = 1:nProf
   if (dataModeCFile(idProf) ~= 'D')
      for idParam = 1:nParam
         paramName = deblank(stationParametersNcMono(:, idParam, idProf)');
         if (~isempty(paramName))
            ncParamNameList{end+1} = paramName;
            paramInfo = get_netcdf_param_attributes(paramName);
            if (paramInfo.adjAllowed == 1)
               ncParamAdjNameList = [ncParamAdjNameList ...
                  {[paramName '_ADJUSTED']} ...
                  ];
            end
            %             paramDataMode = [paramDataMode; [idProf {paramName} {dataModeCFile(idProf)}]];
            paramDataMode(cpt, :) = [idProf {paramName} {dataModeCFile(idProf)}];
            cpt = cpt + 1;
         end
      end
   end
end
paramDataMode(cpt:end, :) = [];
ncParamNameList = unique(ncParamNameList, 'stable'); % we use 'stable' because the sort function switch PRES_2 and PRES_2_ADJUSTED
ncParamAdjNameList = unique(ncParamAdjNameList, 'stable'); % we use 'stable' because the sort function switch PRES_2 and PRES_2_ADJUSTED

% retrieve the data
ncParamNameQcList = [];
wantedVars = [];
for idParam = 1:length(ncParamNameList)
   paramName = ncParamNameList{idParam};
   paramNameQc = [paramName '_QC'];
   ncParamNameQcList{end+1} = paramNameQc;
   wantedVars = [ ...
      wantedVars ...
      {paramName} ...
      {paramNameQc} ...
      ];
end
ncParamAdjNameQcList = [];
for idParam = 1:length(ncParamAdjNameList)
   paramAdjName = ncParamAdjNameList{idParam};
   paramAdjNameQc = [paramAdjName '_QC'];
   ncParamAdjNameQcList{end+1} = paramAdjNameQc;
   wantedVars = [ ...
      wantedVars ...
      {paramAdjName} ...
      {paramAdjNameQc} ...
      ];
end

[ncMonoProfData] = get_data_from_nc_file(ncMonoProfInputPathFileName, wantedVars);

ncParamDataList = [];
ncParamDataQcList = [];
ncParamFillValueList = [];
nLevelsCFile = '';
for idParam = 1:length(ncParamNameList)
   paramName = ncParamNameList{idParam};
   paramNameData = lower(paramName);
   ncParamDataList{end+1} = paramNameData;
   paramNameQc = ncParamNameQcList{idParam};
   paramNameQcData = lower(paramNameQc);
   ncParamDataQcList{end+1} = paramNameQcData;
   paramInfo = get_netcdf_param_attributes(paramName);
   ncParamFillValueList{end+1} = paramInfo.fillValue;

   data = get_data_from_name(paramName, ncMonoProfData)';
   nLevelsCFile = size(data, 2);
   dataQc = get_data_from_name(paramNameQc, ncMonoProfData)';

   dataStruct.(paramNameData) = data;
   dataStruct.(paramNameQcData) = dataQc;
end
ncParamAdjDataList = [];
ncParamAdjDataQcList = [];
ncParamAdjFillValueList = [];
for idParam = 1:length(ncParamAdjNameList)
   paramAdjName = ncParamAdjNameList{idParam};
   paramAdjNameData = lower(paramAdjName);
   ncParamAdjDataList{end+1} = paramAdjNameData;
   paramAdjNameQc = ncParamAdjNameQcList{idParam};
   paramAdjNameQcData = lower(paramAdjNameQc);
   ncParamAdjDataQcList{end+1} = paramAdjNameQcData;
   adjPos = strfind(paramAdjName, '_ADJUSTED');
   paramName = paramAdjName(1:adjPos-1);
   paramInfo = get_netcdf_param_attributes(paramName);
   ncParamAdjFillValueList{end+1} = paramInfo.fillValue;

   data = get_data_from_name(paramAdjName, ncMonoProfData)';
   dataQc = get_data_from_name(paramAdjNameQc, ncMonoProfData)';

   dataStruct.(paramAdjNameData) = data;
   dataStruct.(paramAdjNameQcData) = dataQc;
end

% retrieve the data from the B mono profile file
if (monoBProfFileFlag == 1)

   % retrieve the parameter list
   wantedVars = [ ...
      {'PARAMETER_DATA_MODE'} ...
      {'STATION_PARAMETERS'} ...
      ];

   [ncMonoBProfData] = get_data_from_nc_file(ncMonoBProfInputPathFileName, wantedVars);

   paramDataModeBFile = get_data_from_name('PARAMETER_DATA_MODE', ncMonoBProfData)';

   % create the list of parameters
   stationParametersNcMonoB = get_data_from_name('STATION_PARAMETERS', ncMonoBProfData);
   [~, nParam, nProf] = size(stationParametersNcMonoB);
   ncBParamNameList = [];
   ncBParamAdjNameList = [];
   ncBParamNameId = [];
   for idProf = 1:nProf
      for idParam = 1:nParam
         if (paramDataModeBFile(idProf, idParam) ~= 'D')
            paramName = deblank(stationParametersNcMonoB(:, idParam, idProf)');
            ncBParamNameId = [ncBParamNameId; ...
               {paramName} {idParam} {idProf}];
            if (~isempty(paramName))
               ncBParamNameList{end+1} = paramName;
               paramInfo = get_netcdf_param_attributes(paramName);
               if ((paramInfo.adjAllowed == 1) && (paramInfo.paramType ~= 'c') && (paramInfo.paramType ~= 'j'))
                  ncBParamAdjNameList = [ncBParamAdjNameList ...
                     {[paramName '_ADJUSTED']} ...
                     ];
               end
               if (~strcmp(paramName, 'PRES'))
                  paramDataMode = [paramDataMode; [idProf {paramName} {paramDataModeBFile(idProf, idParam)}]];
               end
            end
         end
      end
   end
   ncBParamNameList = unique(ncBParamNameList);
   ncBParamNameList(find(strcmp(ncBParamNameList, 'PRES') == 1)) = [];
   ncBParamNameList(find(strcmp(ncBParamNameList, 'PRES2') == 1)) = [];
   ncBParamNameList(find(strcmp(ncBParamNameList, 'PRES_2') == 1)) = [];
   ncBParamNameList(find(strcmp(ncBParamNameList, 'PRES3') == 1)) = [];
   ncBParamNameList(find(strcmp(ncBParamNameList, 'PRES_3') == 1)) = [];
   ncBParamAdjNameList = unique(ncBParamAdjNameList);

   % retrieve the data
   ncBParamNameQcList = [];
   wantedVars = [];
   for idParam = 1:length(ncBParamNameList)
      paramName = ncBParamNameList{idParam};
      paramNameQc = [paramName '_QC'];
      ncBParamNameQcList{end+1} = paramNameQc;
      wantedVars = [ ...
         wantedVars ...
         {paramName} ...
         {paramNameQc} ...
         ];
   end
   ncBParamAdjNameQcList = [];
   for idParam = 1:length(ncBParamAdjNameList)
      paramAdjName = ncBParamAdjNameList{idParam};
      paramAdjNameQc = [paramAdjName '_QC'];
      ncBParamAdjNameQcList{end+1} = paramAdjNameQc;
      wantedVars = [ ...
         wantedVars ...
         {paramAdjName} ...
         {paramAdjNameQc} ...
         ];
   end

   [ncMonoBProfData] = get_data_from_nc_file(ncMonoBProfInputPathFileName, wantedVars);

   ncBParamDataList = [];
   ncBParamDataQcList = [];
   ncBParamFillValueList = [];
   for idParam = 1:length(ncBParamNameList)
      paramName = ncBParamNameList{idParam};
      paramNameData = lower(paramName);
      ncBParamDataList{end+1} = paramNameData;
      paramNameQc = ncBParamNameQcList{idParam};
      paramNameQcData = lower(paramNameQc);
      ncBParamDataQcList{end+1} = paramNameQcData;
      paramInfo = get_netcdf_param_attributes(paramName);
      ncBParamFillValueList{end+1} = paramInfo.fillValue;

      data = get_data_from_name(paramName, ncMonoBProfData);
      data = permute(data, ndims(data):-1:1);
      dataQc = get_data_from_name(paramNameQc, ncMonoBProfData)';
      nLevels = size(data, 2);
      if (nLevels ~= nLevelsCFile)
         nbLinesToAdd = nLevelsCFile - nLevels;
         if (ndims(data) == 2)
            data = cat(2, data, ones(size(data, 1), nbLinesToAdd)*paramInfo.fillValue);
         elseif (ndims(data) == 3)
            data = cat(2, data, ones(size(data, 1), nbLinesToAdd, size(data, 3))*paramInfo.fillValue);
         end
         dataQc = cat(2, dataQc, repmat(g_decArgo_qcStrDef, size(data, 1), nbLinesToAdd));
      end

      dataStruct.(paramNameData) = data;
      dataStruct.(paramNameQcData) = dataQc;
   end
   ncBParamAdjDataList = [];
   ncBParamAdjDataQcList = [];
   ncBParamAdjFillValueList = [];
   for idParam = 1:length(ncBParamAdjNameList)
      paramAdjName = ncBParamAdjNameList{idParam};
      paramAdjNameData = lower(paramAdjName);
      ncBParamAdjDataList{end+1} = paramAdjNameData;
      paramAdjNameQc = ncBParamAdjNameQcList{idParam};
      paramAdjNameQcData = lower(paramAdjNameQc);
      ncBParamAdjDataQcList{end+1} = paramAdjNameQcData;
      adjPos = strfind(paramAdjName, '_ADJUSTED');
      paramName = paramAdjName(1:adjPos-1);
      paramInfo = get_netcdf_param_attributes(paramName);
      ncBParamAdjFillValueList{end+1} = paramInfo.fillValue;

      data = get_data_from_name(paramAdjName, ncMonoBProfData);
      data = permute(data, ndims(data):-1:1);
      dataQc = get_data_from_name(paramAdjNameQc, ncMonoBProfData)';
      nLevels = size(data, 2);
      if (nLevels ~= nLevelsCFile)
         nbLinesToAdd = nLevelsCFile - nLevels;
         if (ndims(data) == 2)
            data = cat(2, data, ones(size(data, 1), nbLinesToAdd)*paramInfo.fillValue);
         elseif (ndims(data) == 3)
            data = cat(2, data, ones(size(data, 1), nbLinesToAdd, size(data, 3))*paramInfo.fillValue);
         end
         dataQc = cat(2, dataQc, repmat(g_decArgo_qcStrDef, size(data, 1), nbLinesToAdd));
      end

      dataStruct.(paramAdjNameData) = data;
      dataStruct.(paramAdjNameQcData) = dataQc;
   end

   ncParamNameList = [ncParamNameList ncBParamNameList];
   ncParamNameQcList = [ncParamNameQcList ncBParamNameQcList];
   ncParamDataList = [ncParamDataList ncBParamDataList];
   ncParamDataQcList = [ncParamDataQcList ncBParamDataQcList];
   ncParamFillValueList = [ncParamFillValueList ncBParamFillValueList];

   ncParamAdjNameList = [ncParamAdjNameList ncBParamAdjNameList];
   ncParamAdjNameQcList = [ncParamAdjNameQcList ncBParamAdjNameQcList];
   ncParamAdjDataList = [ncParamAdjDataList ncBParamAdjDataList];
   ncParamAdjDataQcList = [ncParamAdjDataQcList ncBParamAdjDataQcList];
   ncParamAdjFillValueList = [ncParamAdjFillValueList ncBParamAdjFillValueList];
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% DATA STRUCTURE
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% if all profiles in 'D' mode
if (isempty(paramDataMode))
   clear variables;
   return
end

dataStruct.paramDataMode = paramDataMode;

dataStruct.ncParamNameList = ncParamNameList;
dataStruct.ncParamAdjNameList = ncParamAdjNameList;

dataStruct.ncParamNameQcList = ncParamNameQcList;
dataStruct.ncParamAdjNameQcList = ncParamAdjNameQcList;

dataStruct.ncParamDataList = ncParamDataList;
dataStruct.ncParamDataQcList = ncParamDataQcList;
dataStruct.ncParamFillValueList = ncParamFillValueList;

dataStruct.ncParamAdjDataList = ncParamAdjDataList;
dataStruct.ncParamAdjDataQcList = ncParamAdjDataQcList;
dataStruct.ncParamAdjFillValueList = ncParamAdjFillValueList;

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% APPLY RTQC TESTS
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

testDoneList = zeros(lastTestNum, length(juld));
testFailedList = zeros(lastTestNum, length(juld));
testDoneListForTraj = cell(lastTestNum, length(juld));
testFailedListForTraj = cell(lastTestNum, length(juld));

% data QC initialization
% set QC = ' ' for unused values, QC = '0' for existing values and QC = '9' for
% missing values

cdomParamList = [ ...
   {'CDOM'} ...
   ];

% to detect missing values, we must check the data by profile
[~, nParam, nProf] = size(stationParametersNcMono);
for idProf = 1:nProf
   % if (dataModeCFile(idProf) ~= 'D')
      % one loop for <PARAM> and one loop for <PARAM>_ADJUSTED
      for idD = 1:2
         if (idD == 1)
            % non adjusted data processing

            % set the name list
            ncParamXNameList = ncParamNameList;
            ncParamXDataList = ncParamDataList;
            ncParamXDataQcList = ncParamDataQcList;
            ncParamXFillValueList = ncParamFillValueList;
         else
            % adjusted data processing

            % set the name list
            ncParamXNameList = ncParamAdjNameList;
            ncParamXDataList = ncParamAdjDataList;
            ncParamXDataQcList = ncParamAdjDataQcList;
            ncParamXFillValueList = ncParamAdjFillValueList;
         end

         % first loop to find the number of levels of the profile
         % this should be done on all non adjusted values of the profile
         if (idD == 1)
            nLevelsParam = -1;
            idNoDefAll = [];
            for idP = 1:nParam
               paramName = deblank(stationParametersNcMono(:, idP, idProf)');
               if (~isempty(paramName))
                  idParam = find(strcmp(paramName, ncParamXNameList) == 1, 1);
                  if (~isempty(idParam))
                     data = dataStruct.(ncParamXDataList{idParam});
                     paramFillValue = ncParamXFillValueList{idParam};
                     if (~isempty(data))
                        idNoDef = find(data(idProf, :) ~= paramFillValue);
                        idNoDefAll = [idNoDefAll idNoDef];
                     end
                  end
               end
            end

            if (monoBProfFileFlag == 1)
               [~, nParamB, ~] = size(stationParametersNcMonoB);
               for idP = 1:nParamB
                  paramName = deblank(stationParametersNcMonoB(:, idP, idProf)');
                  if (~isempty(paramName))
                     idParam = find(strcmp(paramName, ncParamXNameList) == 1, 1);
                     if (~isempty(idParam))
                        data = dataStruct.(ncParamXDataList{idParam});
                        paramFillValue = ncParamXFillValueList{idParam};
                        if (~isempty(data))
                           if (length(size(data)) < 3)
                              % parameter with (N_PROF, N_LEVELS) dimension
                              idNoDef = find(data(idProf, :) ~= paramFillValue);
                           else
                              % parameter with (N_PROF, N_LEVELS, N_VALUESXX) dimension
                              idNoDef = [];
                              for idL = 1:size(data, 2)
                                 if ~(sum(data(idProf, idL, :) == paramFillValue) == size(data, 3))
                                    idNoDef = [idNoDef idL];
                                 end
                              end
                           end
                           idNoDefAll = [idNoDefAll idNoDef];
                        end
                     end
                  end
               end
            end
            if (~isempty(idNoDefAll))
               nLevelsParam = max(idNoDefAll);
            end
         end

         % second loop to initialize QC values for parameters of the profile
         for idP = 1:nParam
            paramName = deblank(stationParametersNcMono(:, idP, idProf)');
            if (~isempty(paramName))

               if (~ismember(paramName, cdomParamList))
                  continue
               end

               if (idD == 2)
                  paramName = [paramName '_ADJUSTED'];
               end
               idParam = find(strcmp(paramName, ncParamXNameList) == 1, 1);
               if (~isempty(idParam))
                  data = dataStruct.(ncParamXDataList{idParam});
                  dataQc = dataStruct.(ncParamXDataQcList{idParam});
                  paramFillValue = ncParamXFillValueList{idParam};

                  % initialize Qc flags
                  if ~((dataModeCFile(idProf) == 'R') && (idD == 2))
                     if (a_justAfterDecodingFlag == 1)
                        % initialize Qc flags to g_decArgo_qcStrNoQc except for
                        % those which have been set by the decoder (in
                        % update_qc_from_sensor_state_ir_rudics_sbd2)
                        dataQc(idProf, 1:nLevelsParam) = set_qc(dataQc(idProf, 1:nLevelsParam), g_decArgo_qcStrNoQc);
                     else
                        % initialize Qc flags to g_decArgo_qcStrNoQc
                        dataQc(idProf, :) = g_decArgo_qcStrDef;
                        dataQc(idProf, 1:nLevelsParam) = g_decArgo_qcStrNoQc;
                     end
                     idDef = find(data(idProf, 1:nLevelsParam) == paramFillValue);
                     if (~isempty(idDef))
                        dataQc(idProf, idDef) = set_qc(dataQc(idProf, idDef), g_decArgo_qcStrMissing);
                     end
                  else
                     % if data mode is 'R' <PARAM>_ADJUSTED_QC should be set to
                     % g_decArgo_qcStrDef
                     dataQc(idProf, :) = g_decArgo_qcStrDef;
                  end
                  dataStruct.(ncParamXDataQcList{idParam}) = dataQc;
               end
            end
         end

         if (monoBProfFileFlag == 1)
            for idP = 1:nParamB
               paramName = deblank(stationParametersNcMonoB(:, idP, idProf)');

               if (~ismember(paramName, cdomParamList))
                  continue
               end

               if (idD == 2)
                  % we must consider filled adjusted variables
                  if (paramDataModeBFile(idProf, idP) == 'R')
                     continue
                  end
                  paramName = [paramName '_ADJUSTED'];
               end
               if (~isempty(paramName))
                  idParam = find(strcmp(paramName, ncParamXNameList) == 1, 1);
                  if (~isempty(idParam))
                     data = dataStruct.(ncParamXDataList{idParam});
                     dataQc = dataStruct.(ncParamXDataQcList{idParam});
                     paramFillValue = ncParamXFillValueList{idParam};

                     % initialize Qc flags
                     if (length(size(data)) < 3)
                        % parameter with (N_PROF, N_LEVELS) dimension
                        if (a_justAfterDecodingFlag == 1)
                           % initialize Qc flags to g_decArgo_qcStrNoQc except for
                           % those which have been set by the decoder (in
                           % update_qc_from_sensor_state_ir_rudics_sbd2)
                           dataQc(idProf, 1:nLevelsParam) = set_qc(dataQc(idProf, 1:nLevelsParam), g_decArgo_qcStrNoQc);

                           % initialize NITRATE_QC to g_decArgo_qcStrCorrectable
                           % initialize NITRATE_ADJUSTED_QC to g_decArgo_qcStrProbablyGood
                           if (strcmp(paramName, 'NITRATE'))
                              dataQc(idProf, 1:nLevelsParam) = set_qc(dataQc(idProf, 1:nLevelsParam), g_decArgo_qcStrCorrectable);
                           elseif (strcmp(paramName, 'NITRATE_ADJUSTED'))
                              dataQc(idProf, 1:nLevelsParam) = set_qc(dataQc(idProf, 1:nLevelsParam), g_decArgo_qcStrProbablyGood);
                           end
                        else
                           % initialize Qc flags to g_decArgo_qcStrNoQc
                           dataQc(idProf, :) = g_decArgo_qcStrDef;
                           dataQc(idProf, 1:nLevelsParam) = g_decArgo_qcStrNoQc;

                           % initialize NITRATE_QC to g_decArgo_qcStrCorrectable
                           % initialize NITRATE_ADJUSTED_QC to g_decArgo_qcStrProbablyGood
                           if (strcmp(paramName, 'NITRATE'))
                              dataQc(idProf, 1:nLevelsParam) = g_decArgo_qcStrCorrectable;
                           elseif (strcmp(paramName, 'NITRATE_ADJUSTED'))
                              dataQc(idProf, 1:nLevelsParam) = g_decArgo_qcStrProbablyGood;
                           end
                        end
                        idDef = find(data(idProf, 1:nLevelsParam) == paramFillValue);
                        if (~isempty(idDef))
                           dataQc(idProf, idDef) = set_qc(dataQc(idProf, idDef), g_decArgo_qcStrMissing);
                        end
                        dataStruct.(ncParamXDataQcList{idParam}) = dataQc;
                     else
                        % parameter with (N_PROF, N_LEVELS, N_VALUESXX) dimension
                        if (a_justAfterDecodingFlag == 1)
                           % initialize Qc flags to g_decArgo_qcStrNoQc except for%
                           % those which have been set by the decoder (in
                           % update_qc_from_sensor_state_ir_rudics_sbd2)
                           dataQc(idProf, 1:nLevelsParam) = set_qc(dataQc(idProf, 1:nLevelsParam), g_decArgo_qcStrNoQc);
                        else
                           % initialize Qc flags to g_decArgo_qcStrNoQc
                           dataQc(idProf, :) = g_decArgo_qcStrDef;
                           dataQc(idProf, 1:nLevelsParam) = g_decArgo_qcStrNoQc;
                        end
                        idDef = [];
                        for idL = 1:nLevelsParam
                           if (sum(data(idProf, idL, :) == paramFillValue) == size(data, 3))
                              idDef = [idDef idL];
                           end
                        end
                        if (~isempty(idDef))
                           dataQc(idProf, idDef) = set_qc(dataQc(idProf, idDef), g_decArgo_qcStrMissing);
                        end
                        dataStruct.(ncParamXDataQcList{idParam}) = dataQc;
                     end
                  end
               end
            end
         end
      end
   % end
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% List of parameters that have at least one RTQC test (see
% g_decArgo_paramWithRtqcTest)
%
%    {'PRES'} ...
%    {'PRES2'} ...
%    {'PRES_2'} ...
%    {'PRES3'} ...
%    {'PRES_3'} ...
%    {'TEMP'} ...
%    {'TEMP2'} ...
%    {'TEMP_2'} ...
%    {'TEMP3'} ...
%    {'TEMP_3'} ...
%    {'PSAL'} ...
%    {'PSAL2'} ...
%    {'PSAL_2'} ...
%    {'PSAL3'} ...
%    {'PSAL_3'} ...
%    {'CNDC'} ...
%    {'TEMP_CNDC'} ...
%    {'DOXY'} ...
%    {'DOXY2'} ...
%    {'DOXY_2'} ...
%    {'TEMP_DOXY'} ...
%    {'TEMP_DOXY2'} ...
%    {'TEMP_DOXY_2'} ...
%    {'CHLA'} ...
%    {'CHLA2'} ...
%    {'CHLA_2'} ...
%    {'CHLA_FLUORESCENCE'} ...
%    {'CHLA_FLUORESCENCE2'} ...
%    {'CHLA_FLUORESCENCE_2'} ...
%    {'BBP700'} ...
%    {'PH_IN_SITU_TOTAL'} ...
%    {'NITRATE'} ...
%    {'DOWN_IRRADIANCE380'} ...
%    {'DOWN_IRRADIANCE412'} ...
%    {'DOWN_IRRADIANCE443'} ...
%    {'DOWN_IRRADIANCE490'} ...
%    {'DOWN_IRRADIANCE555'} ...
%    {'DOWN_IRRADIANCE665'} ...
%    {'DOWN_IRRADIANCE670'} ...
%    {'DOWNWELLING_PAR'} ...
%    {'CDOM'} ...
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Specific profiles generated by the Coriolis decoder
%
% PRES2, TEMP2, PSAL2 (SUNA sensor of Provor CTS5)
% PRES2, TEMP2, PSAL2 (for Arvor Deep 2T prototype, decId 229)
% PRES, TEMP, PSAL, TEMP_DOXY2, DOXY2 (Apex Ir (1201) i.e. Navis, Arvor 2-DO (209, 230))
% PRES, CHLA2, CHLA_FLUORESCENCE2 (CYCLOPS sensor of Arvor CM (303))
% (PRES2, TEMP2, PSAL2) and (PRES3, TEMP3, PSAL3, TEMP_CNDC) (for Arvor Deep 3T prototype, decId 228)
% (PRES2, TEMP2, PSAL2) (for Arvor Deep 2T prototype, decId 229)
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% TEST 1: platform identification test
%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% TEST 2: impossible date test
%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% TEST 3: impossible location test
%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% TEST 4: position on land test
%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% TEST 5: impossible speed test
%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% TEST 15: supplemental sensor exclusion list test
%
if (testFlagList(15) == 1)

   % list of parameters managed by RTQC
   rtqcParameterList = [ ...
      {'CDOM'} ...
      ];

   for idProf = 1:length(juld)
      if (juld(idProf) ~= paramJuld.fillValue)

         % read exclusion list file
         fId = fopen(exclusionListPathFileName, 'r');
         if (fId == -1)
            fprintf('RTQC_WARNING: TEST015: Float #%d Cycle #%d: Unable to open exclusion list file (%s) - test #15 not performed\n', ...
               a_floatNum, cycleNumber(idProf), exclusionListPathFileName);
         else
            fileContents = textscan(fId, '%s', 'delimiter', ',');
            fclose(fId);
            fileContents = fileContents{:};
            if (rem(size(fileContents, 1), 7) ~= 0)
               fprintf('RTQC_WARNING: TEST015: Float #%d Cycle #%d: Unable to parse exclusion list file (%s) - test #15 not performed\n', ...
                  a_floatNum, cycleNumber(idProf), exclusionListPathFileName);
            else

               exclusionListInfo = reshape(fileContents, 7, size(fileContents, 1)/7)';

               % retrieve information for the current float
               idF = find(strcmp(num2str(a_floatNum), exclusionListInfo(:, 1)) == 1);

               % apply the exclusion list information
               for id = 1:length(idF)

                  if (~ismember(exclusionListInfo{idF(id), 2}, rtqcParameterList))
                     continue
                  end
                  
                  for idD = 1:2
                     if (idD == 1)
                        % non adjusted data processing

                        % set the name list
                        ncParamXNameList = ncParamNameList;
                        ncParamXDataList = ncParamDataList;
                        ncParamXDataQcList = ncParamDataQcList;
                        ncParamXFillValueList = ncParamFillValueList;

                        % retrieve exclusion listed parameter name
                        paramName = exclusionListInfo{idF(id), 2};
                     else
                        % adjusted data processing

                        % set the name list
                        ncParamXNameList = ncParamAdjNameList;
                        ncParamXDataList = ncParamAdjDataList;
                        ncParamXDataQcList = ncParamAdjDataQcList;
                        ncParamXFillValueList = ncParamAdjFillValueList;

                        % retrieve exclusion listed parameter adjusted name
                        paramName = [exclusionListInfo{idF(id), 2} '_ADJUSTED'];
                     end

                     startDate = exclusionListInfo{idF(id), 3};
                     endDate = exclusionListInfo{idF(id), 4};
                     qcVal = exclusionListInfo{idF(id), 5};

                     startDateJuld = datenum(startDate, 'yyyymmdd') - g_decArgo_janFirst1950InMatlab;
                     endDateJuld = '';
                     if (~isempty(endDate))
                        endDateJuld = datenum(endDate, 'yyyymmdd') - g_decArgo_janFirst1950InMatlab;
                     end

                     if (((isempty(endDateJuld)) && (juld(idProf) >= startDateJuld)) || ...
                           ((juld(idProf) >= startDateJuld) && (juld(idProf) <= endDateJuld)))

                        idParam = find(strcmp(paramName, ncParamXNameList) == 1, 1);
                        if (~isempty(idParam))
                           paramData = dataStruct.(ncParamXDataList{idParam});
                           paramDataQc = dataStruct.(ncParamXDataQcList{idParam});
                           paramDataFillValue = ncParamXFillValueList{idParam};

                           if (~isempty(paramData))
                              if (ndims(paramData) == 2)
                                 profParamData = paramData(idProf, :);
                                 idNoDef = find(profParamData ~= paramDataFillValue);
                              else
                                 idNoDef = [];
                                 for idL = 1: size(paramData, 2)
                                    uParamDataL = unique(paramData(idProf, idL, :));
                                    if ~((length(uParamDataL) == 1) && (uParamDataL == paramDataFillValue))
                                       idNoDef = [idNoDef idL];
                                    end
                                 end
                              end

                              % apply the test
                              paramDataQc(idProf, idNoDef) = set_qc(paramDataQc(idProf, idNoDef), qcVal);
                              dataStruct.(ncParamXDataQcList{idParam}) = paramDataQc;
                              testFailedList(15, idProf) = 1;
                           end
                        end
                     end
                  end
               end
               testDoneList(15, idProf) = 1;
            end
         end
      end
   end
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% TEST 19: deepest pressure test
%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% TEST 21: near-surface unpumped CTD salinity test
%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% TEST 22: near-surface mixed air/water test
%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% TEST 6: global range test
%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% TEST 7: regional range test
%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% TEST 8: pressure increasing test
%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% TEST 9: spike test
%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% OBSOLETE REPLACED BY TEST 25 (EXCEPT FOR DOXY)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% TEST 11: gradient test
%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% TEST 25: MEDian with a Distance (MEDD) test
%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% TEST 12: digit rollover test
%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% TEST 13: stuck value test
%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% TEST 14: density inversion test
%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% TEST 16: gross salinity or temperature sensor drift test
%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% TEST 18: frozen profile test
%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% TEST 26: TEMP_CNDC test
%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% TEST 24: pre-april 2021 RBR floats
%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% TEST 23: deep float with data deeper than 2000 dbar test
%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% TEST 56: PH specific test
%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% TEST 57: DOXY specific test
%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% TEST 58: CDOM specific test
%
if (testFlagList(58) == 1)

   %%%%%%%%%%%%%%%%%%%%%%
   % CDOM specific test:
   % set CDOM_QC = '3'

   if (ismember('CDOM', ncParamNameList))

      cdomProfIdList = [];

      % list of parameters concerned by this test
      test58ParameterList = [ ...
         {'CDOM'} ...
         ];

      for idP = 1:length(test58ParameterList)
         paramName = test58ParameterList{idP};
         if (ismember(paramName, ncParamNameList))

            for idProf = 1:length(juld)

               % retrieve PARAM data
               [paramData, paramDataQc, paramDataFillValue, ~, paramDataQcName] = ...
                  get_param_data(paramName, dataStruct, idProf, 'R');

               if (~isempty(paramData))

                  profParam = paramData(idProf, :);

                  % initialize Qc flags (with QC = '3')
                  idNoDefParam = find(profParam ~= paramDataFillValue);
                  paramDataQc(idProf, idNoDefParam) = set_qc(paramDataQc(idProf, idNoDefParam), g_decArgo_qcStrCorrectable);
                  dataStruct.(paramDataQcName) = paramDataQc;

                  testDoneList(58, idProf) = 1;
                  testDoneListForTraj{58, idProf} = [testDoneListForTraj{58, idProf} idNoDefParam];

                  testFailedList(58, idProf) = 1;
                  testFailedListForTraj{58, idProf} = [testFailedListForTraj{58, idProf} idNoDefParam];

                  cdomProfIdList = [cdomProfIdList idProf];
               end
            end
         end
      end

      % apply general rule: if PRES_QC=4 then <PARAM>_QC=4 for CDOM parameter
      if (~isempty(cdomProfIdList))
         [dataStruct, testFailedList, ~] = update_cdom_qc_for_bad_pres( ...
            dataStruct, cdomProfIdList, testFailedList, [], 15);
      end
   end
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% TEST 59: NITRATE specific test
%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% TEST 60: PAR specific test
%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% TEST 61: IRRADIANCE specific test
%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% TEST 62: BBP specific test
%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% TEST 63: CHLA specific test
%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% CNDC floats
%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% update <PARAM>_ADJUSTED and <PARAM>_ADJUSTED_QC
%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% update multi profile QC data
%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% REPORT PROFILE QC IN TRAJECTORY DATA
%
if (~isempty(g_rtqc_trajData))

   % create the list of MCs concerned by this report

   profMeasCode = [];
   if (direction(1) == 'A')
      profMeasCode = g_MC_AscProfDeepestBin;
   elseif (ismember(floatDecoderId, [g_decArgo_decoderIdListNke g_decArgo_decoderIdListNova]))
      profMeasCode = g_MC_DescProfDeepestBin;
   end

   if (ismember(floatDecoderId, g_decArgo_decoderIdListProfWithDatedLev))
      if (direction(1) == 'A')
         profMeasCode = [profMeasCode g_MC_AscProf];
      elseif (ismember(floatDecoderId, [g_decArgo_decoderIdListNke g_decArgo_decoderIdListNova]))
         profMeasCode = [profMeasCode g_MC_DescProf];
      end
   end

   if (~isempty(profMeasCode))

      % link profile and trajectory data

      % create the sorted list of profile and trajectory common parameters
      ncProfTrajNameList = intersect(ncParamNameList, g_rtqc_trajData.ncTrajParamNameList);
      ncProfTrajAdjNameList = intersect(ncParamAdjNameList, g_rtqc_trajData.ncTrajParamAdjNameList);

      % link profile and trajectory data for concerned MC

      % as RT adjustments (stored in the data-base) are applied on PROF data
      % only (not on TRAJ data) we should link PROF and TRAJ data with non
      % adjusted data only

      % collect prof and traj data

      % collect profile data
      dataProf = [];
      dimNValuesProf = [];
      for idProf = 1:length(juld)
         dataBis = [];
         for idP = 1:length(ncProfTrajNameList)
            idParam = find(strcmp(ncProfTrajNameList{idP}, ncParamNameList) == 1, 1);
            data = dataStruct.(ncParamDataList{idParam});
            if (ismember(ncProfTrajNameList{idP}, g_decArgo_paramWithExtraDimList))
               dimNValuesProf = [dimNValuesProf size(data, 3)];
            end
            if (ndims(data) == 3)
               dataBis = [dataBis permute(data(idProf, :, :), [2 3 1])];
            else
               dataBis = [dataBis data(idProf, :)'];
            end
         end
         dataProf{idProf} = dataBis;
      end
      dimNValuesProf = unique(dimNValuesProf);

      % collect traj data
      dataTraj = [];
      dataTrajFillValue = [];
      for idP = 1:length(ncProfTrajNameList)
         idParam = find(strcmp(ncProfTrajNameList{idP}, g_rtqc_trajData.ncTrajParamNameList) == 1, 1);
         data = g_rtqc_trajData.(g_rtqc_trajData.ncTrajParamDataList{idParam});
         if (ismember(ncProfTrajNameList{idP}, g_decArgo_paramWithExtraDimList))
            dimNValuesTraj = size(data, 2);
            if (dimNValuesTraj > dimNValuesProf)
               % anomaly in Remocean floats (Ex:6901440 #10)
               % N_VALUES = 45 for some profiles instead of 42
               % - N_VALUES = 45 in traj file - we do not consider additional
               % data
               data = data(:, 1:dimNValuesProf);
               fprintf('RTQC_WARNING: Float #%d: N_VALUES = %d in PROF file and N_VALUES = %d in TRAJ file - additional TRAJ data are ignored in the comparison\n', ...
                  a_floatNum, dimNValuesProf, dimNValuesTraj);
            end
         end
         dataFillValue = g_rtqc_trajData.ncTrajParamFillValueList{idParam};
         dataTraj = [dataTraj data];
         dataTrajFillValue = [dataTrajFillValue repmat(dataFillValue, 1, size(data, 2))];
      end

      % link profile and trajectory data for concerned MC

      profNmeasIndex = zeros(length(profMeasCode), length(dataProf), size(dataProf{1}, 1));
      uCycleNumber = unique(cycleNumber);
      idTrajFromProf = find( ...
         (g_rtqc_trajData.cycleNumber == uCycleNumber) & ...
         (ismember(g_rtqc_trajData.measurementCode, profMeasCode)));
      for id = 1:length(idTrajFromProf)
         found = 0;
         idMeas = idTrajFromProf(id);
         if (any(dataTraj(idMeas, :) ~= dataTrajFillValue))
            for idProf = 1:size(profNmeasIndex, 2)
               profData = dataProf{idProf};
               idLev = find(sum(profData == dataTraj(idMeas, :), 2) == size(profData, 2), 1, 'first');
               if (~isempty(idLev))
                  idLength = 1;
                  while ((idLength <= size(profNmeasIndex, 1)) && ...
                        (profNmeasIndex(idLength, idProf, idLev) ~= 0))
                     idLength = idLength + 1;
                  end
                  if (idLength > size(profNmeasIndex, 1))
                     profNmeasIndex = cat(1, profNmeasIndex, ...
                        zeros(1, length(dataProf), size(dataProf{1}, 1)));
                  end
                  profNmeasIndex(idLength, idProf, idLev) = idMeas;
                  found = 1;
                  break
               end
            end
            if (found == 0)
               % print the following warning for <PARAM> parameters
               % only because <PARAM>_ADJUSTED parameter
               % measurements may be computed from RT adjustment
               % (not performed on TRAJ data)
               if (idD == 1)
                  fprintf('RTQC_WARNING: Float #%d: One trajectory data (N_MEAS #%d) cannot be linked to an associated profile one (probably due to parameter RT adjustment)\n', ...
                     a_floatNum, idMeas);
               end
            end
         end
      end

      profNmeasAdjIndex = profNmeasIndex; % USE THE SAME LINKS FOR ADJUSTED VALUES

      % arrays to report RTQC on prof data in traj data
      g_rtqc_trajData.testDoneList = zeros(lastTestNum, 1);
      g_rtqc_trajData.testFailedList = zeros(lastTestNum, 1);

      % report profile Qc in trajectory data
      for idD = 1:2
         if (idD == 1)
            % non adjusted data processing

            % set the name list
            ncProfParamXNameList = ncParamNameList;
            ncTrajParamXNameList = g_rtqc_trajData.ncTrajParamNameList;
            ncProfParamXDataQcList = ncParamDataQcList;
            ncTrajParamXDataQcList = g_rtqc_trajData.ncTrajParamDataQcList;
            profNmeasXIndex = profNmeasIndex;
            ncProfTrajXNameList = ncProfTrajNameList;
         else
            % adjusted data processing

            % set the name list
            ncProfParamXNameList = ncParamAdjNameList;
            ncTrajParamXNameList = g_rtqc_trajData.ncTrajParamAdjNameList;
            ncProfParamXDataQcList = ncParamAdjDataQcList;
            ncTrajParamXDataQcList = g_rtqc_trajData.ncTrajParamAdjDataQcList;
            profNmeasXIndex = profNmeasAdjIndex;
            ncProfTrajXNameList = ncProfTrajAdjNameList;
         end

         if (~isempty(g_rtqc_trajData) && ~isempty(profNmeasXIndex) && ...
               ~isempty(find(profNmeasXIndex > 0, 1)))
            for idProf = 1:length(juld)
               for idLength = 1:size(profNmeasXIndex, 1)
                  idList = find(profNmeasXIndex(idLength, idProf, :) > 0);
                  if (~isempty(idList))
                     idMeas = squeeze(profNmeasXIndex(idLength, idProf, idList));

                     for idP = 1:length(ncProfTrajXNameList)
                        idParamProf = find(strcmp(ncProfTrajXNameList{idP}, ncProfParamXNameList) == 1, 1);
                        idParamTraj = find(strcmp(ncProfTrajXNameList{idP}, ncTrajParamXNameList) == 1, 1);
                        profQcData = dataStruct.(ncProfParamXDataQcList{idParamProf});
                        if (any(profQcData(idProf, idList) ~= g_decArgo_qcStrDef))
                           idToReport = find(profQcData(idProf, idList) ~= g_decArgo_qcStrDef);
                           g_rtqc_trajData.(ncTrajParamXDataQcList{idParamTraj})(idMeas(idToReport)) = ...
                              profQcData(idProf, idList(idToReport));
                        end
                     end
                  end
               end
            end
            for idTest = 1:size(testDoneListForTraj, 1)
               for idProf = 1:size(testDoneListForTraj, 2)
                  for idLength = 1:size(profNmeasXIndex, 1)
                     idLevInProf = testDoneListForTraj{idTest, idProf};
                     if (~isempty(idLevInProf))
                        if (~isempty(find(profNmeasXIndex(idLength, idProf, idLevInProf) > 0, 1)))
                           g_rtqc_trajData.testDoneList(idTest) = 1;
                        end
                     end
                     idLevInProf = testFailedListForTraj{idTest, idProf};
                     if (~isempty(idLevInProf))
                        if (~isempty(find(profNmeasXIndex(idLength, idProf, idLevInProf) > 0, 1)))
                           g_rtqc_trajData.testFailedList(idTest) = 1;
                        end
                     end
                  end
               end
            end
         end
      end
   end
end

if (a_update_file_flag == 0)
   clear variables;
   return
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% COMPUTE THE REPORT HEX VALUES
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% update test done/failed lists according to C and B file tests
testDoneListCFile = testDoneList;
testDoneListCFile([11 56 57:63], :) = 0;
testDoneListBFile = testDoneList;
testDoneListBFile([8 14 24 25 26], :) = 0;
testFailedListCFile = testFailedList;
testFailedListCFile([11 56 57:63], :) = 0;
testFailedListBFile = testFailedList;
testFailedListBFile([8 14 24 25 26], :) = 0;

% compute the report hex values
testDoneCHex = repmat({''}, length(juld), 1);
testFailedCHex = repmat({''}, length(juld), 1);
testDoneBHex = repmat({''}, length(juld), 1);
testFailedBHex = repmat({''}, length(juld), 1);
for idProf = 1:length(juld)
   testDoneCHex{idProf} = compute_qctest_hex(find(testDoneListCFile(:, idProf) == 1));
   testFailedCHex{idProf} = compute_qctest_hex(find(testFailedListCFile(:, idProf) == 1));
   testDoneBHex{idProf} = compute_qctest_hex(find(testDoneListBFile(:, idProf) == 1));
   testFailedBHex{idProf} = compute_qctest_hex(find(testFailedListBFile(:, idProf) == 1));
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% UPDATE THE NETCDF FILES
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% directory to store temporary files
[monoProfInputPath, ~, ~] = fileparts(ncMonoProfInputPathFileName);
DIR_TMP_FILE = [monoProfInputPath '/../tmp/'];

% delete the temp directory
remove_directory(DIR_TMP_FILE);

% create the temp directory
mkdir(DIR_TMP_FILE);

% make a copy of the input mono profile file(s) to be updated
[~, fileName, fileExtension] = fileparts(ncMonoProfOutputPathFileName);
tmpNcMonoProfOutputPathFileName = [DIR_TMP_FILE '/' fileName fileExtension];
copy_file(ncMonoProfInputPathFileName, tmpNcMonoProfOutputPathFileName);

tmpNcMonoBProfOutputPathFileName = '';
if (monoBProfFileFlag == 1)
   [~, fileName, fileExtension] = fileparts(ncMonoBProfOutputPathFileName);
   tmpNcMonoBProfOutputPathFileName = [DIR_TMP_FILE '/' fileName fileExtension];
   copy_file(ncMonoBProfInputPathFileName, tmpNcMonoBProfOutputPathFileName);
end

% create the list of data Qc to store in the NetCDF mono profile files
dataQcList = [ ...
   {'JULD_QC'} {juldQc} ...
   {'POSITION_QC'} {positionQc} ...
   ];
for idParam = 1:length(ncParamNameList)
   dataQcList = [dataQcList ...
      {upper(ncParamDataQcList{idParam})} {dataStruct.(ncParamDataQcList{idParam})} ...
      ];
end
for idParam = 1:length(ncParamAdjNameList)
   dataQcList = [dataQcList ...
      {upper(ncParamAdjDataQcList{idParam})} {dataStruct.(ncParamAdjDataQcList{idParam})} ...
      ];
end

% create the list of data to store in the NetCDF mono profile files
dataList = [ ...
   {'JULD_LOCATION'} {juldLocation} ...
   {'LATITUDE'} {latitude} ...
   {'LONGITUDE'} {longitude} ...
   ];
for idParam = 1:length(ncParamAdjNameList)
   dataList = [dataList ...
      {upper(ncParamAdjDataList{idParam})} {dataStruct.(ncParamAdjDataList{idParam})} ...
      ];
end

% update the input file(s)
[ok] = nc_update_file( ...
   tmpNcMonoProfOutputPathFileName, tmpNcMonoBProfOutputPathFileName, ...
   '', '', ...
   dataQcList, testDoneCHex, testFailedCHex, testDoneBHex, testFailedBHex, ...
   [], [], ...
   dataList, [], ...
   [], [], ...
   [], []);

if (ok == 1)
   % if the update succeeded move the file(s) in the output directory

   % mono profile file(s)
   % [monoProfOutputPath, ~, ~] = fileparts(ncMonoProfOutputPathFileName);
   % [~, fileName, fileExtension] = fileparts(tmpNcMonoProfOutputPathFileName);
   % move_file(tmpNcMonoProfOutputPathFileName, [monoProfOutputPath '/' fileName fileExtension]);

   if (monoBProfFileFlag == 1)
      [monoProfOutputPath, ~, ~] = fileparts(ncMonoProfOutputPathFileName);
      [~, fileName, fileExtension] = fileparts(tmpNcMonoBProfOutputPathFileName);
      move_file(tmpNcMonoBProfOutputPathFileName, [monoProfOutputPath '/' fileName fileExtension]);

      % store the information for the XML report
      g_copq_reportData.float = [g_copq_reportData.float g_copq_floatNum];
      g_copq_reportData.monoProfFile = [g_copq_reportData.monoProfFile {[monoProfOutputPath '/' fileName fileExtension]}];
   end
end

% delete the temp directory
remove_directory(DIR_TMP_FILE);

clear variables;

% ellapsedTime = toc;
% fprintf('done (Elapsed time is %.1f seconds)\n', ellapsedTime);

return

% ------------------------------------------------------------------------------
% Check if a location is in a given region (defined by a list of rectangles).
%
% SYNTAX :
%  [o_inRegionFlag] = location_in_region(a_lon, a_lat, a_region)
%
% INPUT PARAMETERS :
%   a_lon    : location longitude
%   a_lat    : location latitude
%   a_region : region
%
% OUTPUT PARAMETERS :
%   o_inRegionFlag : in region flag (1 if in region, 0 otherwise)
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   01/21/2015 - RNU - creation
% ------------------------------------------------------------------------------
function [o_inRegionFlag] = location_in_region(a_lon, a_lat, a_region)

% output parameters initialization
o_inRegionFlag = -1;

for idR = 1:length(a_region)
   region = a_region(idR, :);
   if ((a_lat >= region(1)) && (a_lat <= region(2)) && (a_lon >= region(3)) && (a_lon <= region(4)));
      o_inRegionFlag = 1;
      return
   end
end

o_inRegionFlag = 0;

return

% function [o_inRegionFlag] = location_in_region(a_lon, a_lat, a_region)
%
% % output parameters initialization
% o_inRegionFlag = -1;
%
%
% % we use the 'inpolygon' matlab function in x,y mercator projected coordinates
%
% regionLon = a_region(:,1);
% regionLat = a_region(:,2);
%
% % define the projection
% m_proj('mercator', 'latitudes', [min(regionLat) max(regionLat)], 'longitudes', [min(regionLon) max(regionLon)]);
%
% % create the coordinates of the polygon defined by the region
% xRegion = [];
% yRegion = [];
% for id = 1:length(regionLon)
%    [xR, yR] = m_ll2xy(regionLon(id), regionLat(id));
%    xRegion = [xRegion; xR];
%    yRegion = [yRegion; yR];
% end
%
% % check the location in the polygon or in its boundary
% [xLoc, yLoc] = m_ll2xy(a_lon, a_lat);
% [o_inRegionFlag] = inpolygon(xLoc, yLoc, xRegion, yRegion);
%
% return

% ------------------------------------------------------------------------------
% Update NetCDF files after RTQC and CHLA adjustment have been performed.
%
% SYNTAX :
% [o_ok] = nc_update_file( ...
%    a_cMonoFileName, a_bMonoFileName, ...
%    a_cMultiFileName, a_bMultiFileName, ...
%    a_dataQc, a_testDoneCHex, a_testFailedCHex, a_testDoneBHex, a_testFailedBHex, ...
%    a_dataQcM, a_idProfM, ...
%    a_data, a_dataM, ...
%    a_chlaProfIdList, a_chlaAdjInfo, ...
%    a_bbpProfIdList, a_bbpAdjInfo)
%
% INPUT PARAMETERS :
%   a_cMonoFileName  : c mono profile file path name to update
%   a_bMonoFileName  : b mono profile file path name to update
%   a_cMultiFileName : c multi profile file path name to update
%   a_bMultiFileName : b multi profile file path name to update
%   a_dataQc         : QC data to store in the mono profile file
%   a_testDoneCHex   : HEX code of test performed for the c file
%   a_testFailedCHex : HEX code of test failed for the c file
%   a_testDoneBHex   : HEX code of test performed for the b file
%   a_testFailedBHex : HEX code of test failed for the b file
%   a_dataQcM        : QC data to store in the multi profile file
%   a_idProfM        : multi profile id list
%   a_data           : adjusted data to store in the mono profile file
%   a_dataM          : adjusted data to store in the multi profile file
%   a_chlaProfIdList : CHLA adjusted profile id list
%   a_chlaAdjInfo    : additionnal information on CHLA adjustment (for the
%                      SCIENTIFIC_CALIB records)
%   a_bbpProfIdList  : BBP adjusted profile id list
%   a_bbpAdjInfo     : additionnal information on BBP adjustment (for the
%                      SCIENTIFIC_CALIB records)
%
% OUTPUT PARAMETERS :
%   o_ok : ok flag (1 if in the update succeeded, 0 otherwise)
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   01/21/2015 - RNU - creation
% ------------------------------------------------------------------------------
function [o_ok] = nc_update_file( ...
   a_cMonoFileName, a_bMonoFileName, ...
   a_cMultiFileName, a_bMultiFileName, ...
   a_dataQc, a_testDoneCHex, a_testFailedCHex, a_testDoneBHex, a_testFailedBHex, ...
   a_dataQcM, a_idProfM, ...
   a_data, a_dataM, ...
   a_chlaProfIdList, a_chlaAdjInfo, ...
   a_bbpProfIdList, a_bbpAdjInfo)

% output parameters initialization
o_ok = 0;

% program version
global g_copq_addDoRtqcToProfAndTrajVersion;

% QC flag values
global g_decArgo_qcStrDef;           % ' '


% list of parameters managed by RTQC
cdomQcParameterList = [ ...
   {'CDOM_QC'} ...
   {'CDOM_ADJUSTED_QC'} ...
   ];

% date of the file update
dateUpdate = datestr(now_utc, 'yyyymmddHHMMSS');

% update the mono profile file(s)
profIdListC = [];
profIdListB = [];
for idFile = 1:2
   if (idFile == 1)
      % c file update
      fileName = a_cMonoFileName;
   else
      % b file update
      if (isempty(a_bMonoFileName))
         continue
      end
      fileName = a_bMonoFileName;
   end

   % retrieve data from profile file
   wantedVars = [ ...
      {'DATE_CREATION'} ...
      {'PRES'} ...
      {'STATION_PARAMETERS'} ...
      {'DATA_STATE_INDICATOR'} ...
      {'HISTORY_INSTITUTION'} ...
      ];
   [ncProfData] = get_data_from_nc_file(fileName, wantedVars);

   % retrieve the N_LEVELS dimension
   pres = get_data_from_name('PRES', ncProfData);
   nLevels = size(pres, 1);

   % open the file to update
   fCdf = netcdf.open(fileName, 'NC_WRITE');
   if (isempty(fCdf))
      fprintf('RTQC_ERROR: Unable to open NetCDF file: %s\n', fileName);
      return
   end

   try

      % update misc data (JULD_QC and POSITION_QC), <PARAM>_QC and PROFILE_<PARAM>_QC values
      for idParamQc = 1:2:length(a_dataQc)
         paramQcName = a_dataQc{idParamQc};

         if (~ismember(paramQcName, cdomQcParameterList))
            continue
         end

         if (var_is_present_dec_argo(fCdf, paramQcName))

            % <PARAM>_QC values
            dataQc = a_dataQc{idParamQc+1};
            if (size(dataQc, 2) > nLevels)
               dataQc = dataQc(:, 1:nLevels);
            end
            netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, paramQcName), dataQc');

            % PROFILE_<PARAM>_QC values
            % the <PARAM>_ADJUSTED_QC values are after the <PARAM>_QC values in
            % the a_dataQc list. So, if <PARAM>_ADJUSTED_QC values differ from
            % FillValue, they will be used to compute PROFILE_<PARAM>_QC values.
            profParamQcName = ['PROFILE_' paramQcName];
            if (var_is_present_dec_argo(fCdf, profParamQcName))
               % compute PROFILE_<PARAM>_QC from <PARAM>_QC values
               newProfParamQc = repmat(g_decArgo_qcStrDef, 1, size(dataQc, 1));
               for idProf = 1:size(dataQc, 1)
                  newProfParamQc(idProf) = compute_profile_quality_flag(dataQc(idProf, :));
               end
               netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, profParamQcName), newProfParamQc);
            else
               if (~isempty(strfind(paramQcName, '_ADJUSTED_QC')))
                  profParamQcName = ['PROFILE_' regexprep(paramQcName, '_ADJUSTED', '')];
                  if (var_is_present_dec_argo(fCdf, profParamQcName))
                     % compute PROFILE_<PARAM>_QC from <PARAM>_ADJUSTED_QC values
                     for idProf = 1:size(dataQc, 1)
                        if (any(dataQc(idProf, :) ~= g_decArgo_qcStrDef))
                           % the parameter is adjusted
                           newProfParamQc = compute_profile_quality_flag(dataQc(idProf, :));
                           netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, profParamQcName), idProf-1, newProfParamQc);
                        end
                     end
                  end
               end
            end
         end
      end

      % update miscellaneous information

      % retrieve the creation date of the file
      dateCreation = get_data_from_name('DATE_CREATION', ncProfData)';
      if (isempty(deblank(dateCreation)))
         dateCreation = dateUpdate;
      end

      % set the 'history' global attribute
      globalVarId = netcdf.getConstant('NC_GLOBAL');
      globalHistoryText = [datestr(datenum(dateCreation, 'yyyymmddHHMMSS'), 'yyyy-mm-ddTHH:MM:SSZ') ' creation; '];
      globalHistoryText = [globalHistoryText ...
         datestr(datenum(dateUpdate, 'yyyymmddHHMMSS'), 'yyyy-mm-ddTHH:MM:SSZ') ' last update (coriolis COPQ software)'];
      netcdf.reDef(fCdf);
      netcdf.putAtt(fCdf, globalVarId, 'history', globalHistoryText);
      netcdf.endDef(fCdf);

      % upate date
      netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'DATE_UPDATE'), dateUpdate);

      % list of profiles with CDOM parameter
      cdomParamList = [ ...
         {'CDOM'} ...
         ];

      stationParameters = get_data_from_name('STATION_PARAMETERS', ncProfData);
      [~, nParam, nProf] = size(stationParameters);
      profIdList = [];
      for idProf = 1:nProf
         for idParam = 1:nParam
            paramName = deblank(stationParameters(:, idParam, idProf)');
            if (~isempty(paramName))
               if (ismember(paramName, cdomParamList))
                  profIdList = [profIdList idProf];
                  break
               end
            end
         end
      end
      profIdListB = profIdList;

      % update history information
      historyInstitution = get_data_from_name('HISTORY_INSTITUTION', ncProfData);
      [~, ~, nHistory] = size(historyInstitution);
      histoInstitution = 'IF';
      histoStep = 'ARGQ';
      histoSoftware = 'COPQ';
      histoSoftwareRelease = g_copq_addDoRtqcToProfAndTrajVersion;

      for idHisto = 1:2
         if (idHisto == 1)
            histoAction = 'QCP$';
         else
            nHistory = nHistory + 1;
            histoAction = 'QCF$';
         end
         for idProf = 1:length(profIdList)
            if (idHisto == 1)
               if (idFile == 1)
                  histoQcTest = a_testDoneCHex{profIdList(idProf)};
               else
                  histoQcTest = a_testDoneBHex{profIdList(idProf)};
               end
            else
               if (idFile == 1)
                  histoQcTest = a_testFailedCHex{profIdList(idProf)};
               else
                  histoQcTest = a_testFailedBHex{profIdList(idProf)};
               end
            end
            netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'HISTORY_INSTITUTION'), ...
               fliplr([nHistory profIdList(idProf)-1 0]), ...
               fliplr([1 1 length(histoInstitution)]), histoInstitution');
            netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'HISTORY_STEP'), ...
               fliplr([nHistory profIdList(idProf)-1 0]), ...
               fliplr([1 1 length(histoStep)]), histoStep');
            netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'HISTORY_SOFTWARE'), ...
               fliplr([nHistory profIdList(idProf)-1 0]), ...
               fliplr([1 1 length(histoSoftware)]), histoSoftware');
            netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'HISTORY_SOFTWARE_RELEASE'), ...
               fliplr([nHistory profIdList(idProf)-1 0]), ...
               fliplr([1 1 length(histoSoftwareRelease)]), histoSoftwareRelease');
            netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'HISTORY_DATE'), ...
               fliplr([nHistory profIdList(idProf)-1 0]), ...
               fliplr([1 1 length(dateUpdate)]), dateUpdate');
            netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'HISTORY_ACTION'), ...
               fliplr([nHistory profIdList(idProf)-1 0]), ...
               fliplr([1 1 length(histoAction)]), histoAction');
            netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'HISTORY_QCTEST'), ...
               fliplr([nHistory profIdList(idProf)-1 0]), ...
               fliplr([1 1 length(histoQcTest)]), histoQcTest');
         end
      end

      netcdf.close(fCdf);

   catch MException
      netcdf.close(fCdf);
      rethrow(MException)
   end
end

% update the multi profile file(s)
if (~isempty(a_cMultiFileName))
   if (~isempty(find(a_idProfM ~= -1, 1)))

      for idFile = 1:2
         if (idFile == 1)
            % c file update
            fileName = a_cMultiFileName;
            profIdList = profIdListC;
         else
            % b file update
            if (isempty(a_bMultiFileName))
               continue
            end
            fileName = a_bMultiFileName;
            profIdList = profIdListB;
            if (isempty(profIdList))
               continue
            end
         end

         % retrieve data from profile file
         wantedVars = [ ...
            {'PRES'} ...
            {'HISTORY_INSTITUTION'} ...
            ];
         [ncProfData] = get_data_from_nc_file(fileName, wantedVars);

         % retrieve the N_LEVELS dimension
         pres = get_data_from_name('PRES', ncProfData);
         nLevels = size(pres, 1);

         % open the file to update
         fCdf = netcdf.open(fileName, 'NC_WRITE');
         if (isempty(fCdf))
            fprintf('RTQC_ERROR: Unable to open NetCDF file: %s\n', fileName);
            return
         end

         try

            for idProf = 1:length(a_idProfM)
               if (a_idProfM(idProf) ~= -1)
                  idProfM = a_idProfM(idProf);

                  % update misc data (JULD_QC and POSITION_QC), <PARAM>_QC and PROFILE_<PARAM>_QC values
                  for idParamQcM = 1:2:length(a_dataQcM)
                     paramQcName = a_dataQcM{idParamQcM};

                     if (~ismember(paramQcName, cdomQcParameterList))
                        continue
                     end

                     if (var_is_present_dec_argo(fCdf, paramQcName))

                        % <PARAM>_QC values
                        dataQc = a_dataQcM{idParamQcM+1};
                        dataQc = dataQc(idProfM, :);
                        if (size(dataQc, 2) > nLevels)
                           dataQc = dataQc(:, 1:nLevels);
                        end
                        netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, paramQcName), ...
                           fliplr([idProfM-1 0]), fliplr([1 length(dataQc)]), dataQc');

                        % PROFILE_<PARAM>_QC values
                        % the <PARAM>_ADJUSTED_QC values are after the <PARAM>_QC
                        % values in the a_dataQc list. So, if <PARAM>_ADJUSTED_QC
                        % values differ from FillValue, they will be used to
                        % compute PROFILE_<PARAM>_QC values.
                        profParamQcName = ['PROFILE_' paramQcName];
                        if (var_is_present_dec_argo(fCdf, profParamQcName))
                           % compute PROFILE_<PARAM>_QC from <PARAM>_QC values
                           newProfParamQc = compute_profile_quality_flag(dataQc);
                           netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, profParamQcName), ...
                              idProfM-1, 1, newProfParamQc);
                        else
                           if (~isempty(strfind(paramQcName, '_ADJUSTED_QC')))
                              if ~((length(unique(dataQc)) == 1) && (unique(dataQc) == g_decArgo_qcStrDef))
                                 profParamQcName = ['PROFILE_' regexprep(paramQcName, '_ADJUSTED', '')];
                                 if (var_is_present_dec_argo(fCdf, profParamQcName))
                                    % compute PROFILE_<PARAM>_QC from
                                    % <PARAM>_ADJUSTED_QC values
                                    newProfParamQc = compute_profile_quality_flag(dataQc);
                                    netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, profParamQcName), ...
                                       idProfM-1, 1, newProfParamQc);
                                 end
                              end
                           end
                        end
                     end
                  end

                  % update miscellaneous information

                  % upate date
                  netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'DATE_UPDATE'), dateUpdate);

                  % update history information
                  historyInstitution = get_data_from_name('HISTORY_INSTITUTION', ncProfData);
                  [~, ~, nHistory] = size(historyInstitution);
                  histoInstitution = 'IF';
                  histoStep = 'ARGQ';
                  histoSoftware = 'COPQ';
                  histoSoftwareRelease = g_copq_addDoRtqcToProfAndTrajVersion;

                  for idHisto = 1:2
                     if (idHisto == 1)
                        histoAction = 'QCP$';
                        if (idFile == 1)
                           histoQcTest = a_testDoneCHex{profIdList(idProf)};
                        else
                           histoQcTest = a_testDoneBHex{profIdList(idProf)};
                        end
                     else
                        nHistory = nHistory + 1;
                        histoAction = 'QCF$';
                        if (idFile == 1)
                           histoQcTest = a_testFailedCHex{profIdList(idProf)};
                        else
                           histoQcTest = a_testFailedBHex{profIdList(idProf)};
                        end
                     end

                     netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'HISTORY_INSTITUTION'), ...
                        fliplr([nHistory idProfM-1 0]), ...
                        fliplr([1 1 length(histoInstitution)]), histoInstitution');
                     netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'HISTORY_STEP'), ...
                        fliplr([nHistory idProfM-1 0]), ...
                        fliplr([1 1 length(histoStep)]), histoStep');
                     netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'HISTORY_SOFTWARE'), ...
                        fliplr([nHistory idProfM-1 0]), ...
                        fliplr([1 1 length(histoSoftware)]), histoSoftware');
                     netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'HISTORY_SOFTWARE_RELEASE'), ...
                        fliplr([nHistory idProfM-1 0]), ...
                        fliplr([1 1 length(histoSoftwareRelease)]), histoSoftwareRelease');
                     netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'HISTORY_DATE'), ...
                        fliplr([nHistory idProfM-1 0]), ...
                        fliplr([1 1 length(dateUpdate)]), dateUpdate');
                     netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'HISTORY_DATE'), ...
                        fliplr([nHistory idProfM-1 0]), ...
                        fliplr([1 1 length(dateUpdate)]), dateUpdate');
                     netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'HISTORY_ACTION'), ...
                        fliplr([nHistory idProfM-1 0]), ...
                        fliplr([1 1 length(histoAction)]), histoAction');
                     netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'HISTORY_QCTEST'), ...
                        fliplr([nHistory idProfM-1 0]), ...
                        fliplr([1 1 length(histoQcTest)]), histoQcTest');
                  end
               end
            end
            
            netcdf.close(fCdf);

         catch MException
            netcdf.close(fCdf);
            rethrow(MException)
         end
      end
   end
end

o_ok = 1;

return

% ------------------------------------------------------------------------------
% Retrieve parameter data from the data structure according to its data mode.
%
% SYNTAX :
%  [o_paramData, o_paramDataQc, o_paramDataFillValue, ...
%    o_paramDataMode, o_paramDataQcName] = ...
%    get_param_data(a_paramName, a_dataStruct, a_profId, a_wantedDataMode)
%
% INPUT PARAMETERS :
%   a_paramName      : name of the parameter data
%   a_dataStruct     : data structure
%   a_profId         : profile Id
%   a_wantedDataMode : data mode of the parameter to retrieve
%
% OUTPUT PARAMETERS :
%   o_paramData          : parameter data
%   o_paramDataQc        : parameter data QC
%   o_paramDataFillValue : parameter data Fill Value
%   o_paramDataMode      : parameter data mode
%   o_paramDataQcName    : parameter data QC field name in the data structure
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   11/15/2020 - RNU - creation
% ------------------------------------------------------------------------------
function [o_paramData, o_paramDataQc, o_paramDataFillValue, ...
   o_paramDataMode, o_paramDataQcName] = ...
   get_param_data(a_paramName, a_dataStruct, a_profId, a_wantedDataMode)

% output parameters initialization
o_paramData = [];
o_paramDataQc = [];
o_paramDataFillValue = '';
o_paramDataMode = '';
o_paramDataQcName = '';

% retrieve PARAM data from the data structure
paramDataModeAll = a_dataStruct.paramDataMode;
if (~isempty(a_wantedDataMode))

   % retrieve the data with the data mode a_wantedDataMode
   idF = find(([paramDataModeAll{:, 1}]' == a_profId) & (strcmp(paramDataModeAll(:, 2), a_paramName)));
   if (~isempty(idF))

      dataMode = paramDataModeAll{idF, 3};
      if ((dataMode == 'R') && (a_wantedDataMode == 'A'))
         return
      end

      idParam = '';
      if (a_wantedDataMode == 'R')
         idParam = find(strcmp(a_paramName, a_dataStruct.ncParamNameList) == 1, 1);
         if (~isempty(idParam))
            ncParamXDataList = a_dataStruct.ncParamDataList;
            ncParamXDataQcList = a_dataStruct.ncParamDataQcList;
            ncParamXFillValueList = a_dataStruct.ncParamFillValueList;
         end
      elseif (a_wantedDataMode == 'A')
         idParam = find(strcmp([a_paramName '_ADJUSTED'], a_dataStruct.ncParamAdjNameList) == 1, 1);
         if (~isempty(idParam))
            ncParamXDataList = a_dataStruct.ncParamAdjDataList;
            ncParamXDataQcList = a_dataStruct.ncParamAdjDataQcList;
            ncParamXFillValueList = a_dataStruct.ncParamAdjFillValueList;
         end
      end

      if (~isempty(idParam))
         o_paramData = a_dataStruct.(ncParamXDataList{idParam});
         o_paramDataQc = a_dataStruct.(ncParamXDataQcList{idParam});
         o_paramDataFillValue = ncParamXFillValueList{idParam};
         o_paramDataQcName = ncParamXDataQcList{idParam};
      end
   end
else

   % retrieve the data with the current data mode
   idF = find(([paramDataModeAll{:, 1}]' == a_profId) & (strcmp(paramDataModeAll(:, 2), a_paramName)));
   if (~isempty(idF))

      idParam = '';
      o_paramDataMode = paramDataModeAll{idF, 3};
      if (o_paramDataMode == 'R')
         idParam = find(strcmp(a_paramName, a_dataStruct.ncParamNameList) == 1, 1);
         if (~isempty(idParam))
            ncParamXDataList = a_dataStruct.ncParamDataList;
            ncParamXDataQcList = a_dataStruct.ncParamDataQcList;
            ncParamXFillValueList = a_dataStruct.ncParamFillValueList;
         end
      elseif (o_paramDataMode == 'A')
         idParam = find(strcmp([a_paramName '_ADJUSTED'], a_dataStruct.ncParamAdjNameList) == 1, 1);
         if (~isempty(idParam))
            ncParamXDataList = a_dataStruct.ncParamAdjDataList;
            ncParamXDataQcList = a_dataStruct.ncParamAdjDataQcList;
            ncParamXFillValueList = a_dataStruct.ncParamAdjFillValueList;
         end
      end

      if (~isempty(idParam))
         o_paramData = a_dataStruct.(ncParamXDataList{idParam});
         o_paramDataQc = a_dataStruct.(ncParamXDataQcList{idParam});
         o_paramDataFillValue = ncParamXFillValueList{idParam};
         o_paramDataQcName = ncParamXDataQcList{idParam};
      end
   end
end

return

% ------------------------------------------------------------------------------
% Apply general rule: if PRES_QC=4 then <PARAM>_QC=4 for CDOM parameter.
%
% SYNTAX :
% [o_dataStruct, o_testFailedList, o_testFailedListForTraj] = ...
%   update_cdom_qc_for_bad_pres(a_dataStruct, a_profIdList, a_testFailedList, a_testFailedListForTraj, a_testNum)
%
% INPUT PARAMETERS :
%   a_dataStruct            : input data structure
%   a_profIdList            : list of profile Id with any CDOM data
%   a_testFailedList        : input profile test report list
%   a_testFailedListForTraj : input trajectory test report list
%   a_testNum               : test number
% OUTPUT PARAMETERS :
%   o_dataStruct            : output data structure
%   o_testFailedList        : output profile test report list
%   o_testFailedListForTraj : output trajectory test report list
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   01/19/2024 - RNU - creation
% ------------------------------------------------------------------------------
function [o_dataStruct, o_testFailedList, o_testFailedListForTraj] = ...
   update_cdom_qc_for_bad_pres(a_dataStruct, a_profIdList, a_testFailedList, a_testFailedListForTraj, a_testNum)

% output parameters initialization
o_dataStruct = a_dataStruct;
o_testFailedList = a_testFailedList;
o_testFailedListForTraj = a_testFailedListForTraj;

% QC flag values
global g_decArgo_qcStrBad;           % '4'


if (~isempty(a_profIdList))

   ncParamNameList = o_dataStruct.ncParamNameList;

   presNameList = [ ...
      {'PRES'}; ...
      {'PRES2'}; ...
      {'PRES_2'}; ...
      {'PRES3'}; ...
      {'PRES_3'}; ...
      ];

   for idPres = 1:length(presNameList)
      presName = presNameList{idPres};

      for idProf = a_profIdList

         for idDM = 1:2
            if (idDM == 1)
               dataMode = 'R';
               cdomParamList = [ ...
                  {'CDOM'} ...
                  ];
            else
               dataMode = 'A';
               cdomParamList = [ ...
                  {'CDOM_ADJUSTED'} ...
                  ];
            end

            % retrieve PRES data
            [presData, presDataQc, ~, ~, ~] = ...
               get_param_data(presName, o_dataStruct, idProf, dataMode);

            if (~isempty(presData))
               profPresQc = presDataQc(idProf, :);
               idToFlag = find(profPresQc == g_decArgo_qcStrBad);
               if (~isempty(idToFlag))
                  for idP = 1:length(ncParamNameList)
                     paramName = ncParamNameList{idP};

                     if (~ismember(paramName, cdomParamList))
                        continue
                     end

                     if (~strncmp(paramName, 'PRES', length('PRES')))
                        [paramData, paramDataQc, paramDataFillValue, ~, paramDataQcName] = ...
                           get_param_data(paramName, o_dataStruct, idProf, dataMode);
                        if (~isempty(paramData))
                           profParam = paramData(idProf, :);
                           idNoDef = find((profParam(idToFlag) ~= paramDataFillValue));

                           if (~isempty(idNoDef))
                              % set QC 4
                              paramDataQc(idProf, idToFlag(idNoDef)) = set_qc(paramDataQc(idProf, idToFlag(idNoDef)), g_decArgo_qcStrBad);
                              o_dataStruct.(paramDataQcName) = paramDataQc;
                              if (~isempty(o_testFailedList))
                                 o_testFailedList(a_testNum, idProf) = 1;
                              end
                              if (~isempty(o_testFailedListForTraj))
                                 o_testFailedListForTraj{a_testNum, idProf} = [o_testFailedListForTraj{13, idProf} idToFlag(idNoDef)];
                              end
                           end
                        end
                     end
                  end
               end
            end
         end
      end
   end
end

return

% ------------------------------------------------------------------------------
% Check if a NetCDF file contains CDOM data.
%
% SYNTAX :
%  [o_cdomDataFlag] = cdom_data_in_file(a_filePathName)
%
% INPUT PARAMETERS :
%   a_filePathName : NetCDF file path name to check
%
% OUTPUT PARAMETERS :
%   o_cdomDataFlag : CDOM data flag (1 if CDOM data is stored in the file, 0 otherwise)
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   04/13/2026 - RNU - creation
% ------------------------------------------------------------------------------
function [o_cdomDataFlag] = cdom_data_in_file(a_filePathName)

% output parameters initialization
o_cdomDataFlag = 0;

% liste of managed CDOM parameters
cdomParamList = [ ...
   {'CDOM'} ...
   ];

[ncData] = get_data_from_nc_file(a_filePathName, cdomParamList);

% check if CDOM data is present
for idDoParam = 1:length(cdomParamList)
   paramName = cdomParamList{idDoParam};
   paramData = get_data_from_name(paramName, ncData);
   if (~isempty(paramData))
      o_cdomDataFlag = 1;
      break
   end
end

return
