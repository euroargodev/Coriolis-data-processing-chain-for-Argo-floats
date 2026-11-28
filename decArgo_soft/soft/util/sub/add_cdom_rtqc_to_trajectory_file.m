% ------------------------------------------------------------------------------
% Add the real time QCs to NetCDF trajectory files.
%
% SYNTAX :
%  add_cdom_rtqc_to_trajectory_file(a_floatNum, ...
%    a_ncTrajInputFilePathName, a_ncTrajOutputFilePathName, ...
%    a_testToPerformList, a_testMetaData, ...
%    a_partialRtqcFlag, a_update_file_flag, a_justAfterDecodingFlag)
%
% INPUT PARAMETERS :
%   a_floatNum                 : float WMO number
%   a_ncTrajInputFilePathName  : input c trajectory file path name
%   a_ncTrajOutputFilePathName : output c trajectory file path name
%   a_testToPerformList        : list of tests to perform
%   a_testMetaData             : additionnal information associated to list of
%                                tests
%   a_partialRtqcFlag          : flag to perform only RTQC test on times and
%                                locations (and to store the results in a
%                                global variable)
%   a_update_file_flag         : file to update or not the file
%   a_justAfterDecodingFlag    : 1 if this function is called by
%                                add_rtqc_flags_to_netcdf_profile_and_trajectory_data
%                                (just after decoding), 0 otherwise
%                                (if set to 1, we keep Qc values set by the
%                                decoder)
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
%                              - add_cdom_rtqc_to_trajectory_file is copied from
%                              V 4.5 of add_rtqc_to_trajectory_file
% ------------------------------------------------------------------------------
function add_cdom_rtqc_to_trajectory_file(a_floatNum, ...
   a_ncTrajInputFilePathName, a_ncTrajOutputFilePathName, ...
   a_testToPerformList, a_testMetaData, ...
   a_partialRtqcFlag, a_update_file_flag, a_justAfterDecodingFlag)

% default values
global g_decArgo_janFirst1950InMatlab;

% QC flag values
global g_decArgo_qcStrDef;           % ' '
global g_decArgo_qcStrNoQc;          % '0'
global g_decArgo_qcStrGood;          % '1'
global g_decArgo_qcStrProbablyGood;  % '2'
global g_decArgo_qcStrCorrectable;   % '3'

% temporary trajectory data
global g_rtqc_trajData;

% report information structure
global g_copq_floatNum;
global g_copq_reportData;

% update or not the files
global g_copq_doItFlag;


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% INFORMATION
% From version 4.0 this code is supposed to process TRAJ 3.2 only; moreover only
% RT TRAJ files are processed (no 'D' in DATA_MODE arrays).
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% CHECK INPUTS
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% check input trajectory file exists
if ~(exist(a_ncTrajInputFilePathName, 'file') == 2)
   fprintf('RTQC_ERROR: Float #%d: No input trajectory nc file to perform RTQC (%s)\n', ...
      a_floatNum, a_ncTrajInputFilePathName);
   return
end
ncTrajInputFilePathName = a_ncTrajInputFilePathName;

% check trajectory format version is 3.2
wantedVars = [ ...
   {'FORMAT_VERSION'} ...
   {'TRAJECTORY_PARAMETER_DATA_MODE'} ...
   ];
ncTrajData = get_data_from_nc_file(ncTrajInputFilePathName, wantedVars);
ncTrajInputFileFormatVersion = str2double(get_data_from_name('FORMAT_VERSION', ncTrajData));
if (ncTrajInputFileFormatVersion ~= 3.2)
   fprintf('RTQC_ERROR: Float #%d: Trajectory file is expected to be in format version 3.2 (while format version is %.1f for input file %s)\n', ...
      a_floatNum, ncTrajInputFileFormatVersion, ncTrajInputFilePathName);
   return
end
trajectoryParameterDataMode = get_data_from_name('TRAJECTORY_PARAMETER_DATA_MODE', ncTrajData);
if (any(trajectoryParameterDataMode == 'D'))
   fprintf('RTQC_ERROR: Float #%d: Trajectory file is expected to be in ''R'' or ''A'' DATA_MODE (some ''D'' are present in file %s)\n', ...
      a_floatNum, ncTrajInputFilePathName);
   return
end

% check if CDOM is present is the TRAJ file
cdomDataInFileFlag = cdom_data_in_file(ncTrajInputFilePathName);
if ((g_copq_doItFlag == 0) && (cdomDataInFileFlag == 1) && (a_partialRtqcFlag == 1))

   % store the information for the XML report
   g_copq_reportData.float = [g_copq_reportData.float g_copq_floatNum];
   g_copq_reportData.trajFile = [g_copq_reportData.trajFile {ncTrajInputFilePathName}];
end

if (cdomDataInFileFlag == 0)
   if (a_partialRtqcFlag == 1)
      fprintf('RTQC_INFO: Float #%d: No CDOM data in file (%s)\n', ...
         a_floatNum, ncTrajInputFilePathName);
   end
   return
end

if (g_copq_doItFlag == 0)
   return
end

% set trajectory output file name
ncTrajOutputFilePathName = a_ncTrajOutputFilePathName;
if (isempty(ncTrajOutputFilePathName))
   ncTrajOutputFilePathName = ncTrajInputFilePathName;
end

% list of possible tests
expectedTestList = [ ...
   {'TEST001_PLATFORM_IDENTIFICATION'} ...
   {'TEST002_IMPOSSIBLE_DATE'} ...
   {'TEST003_IMPOSSIBLE_LOCATION'} ...
   {'TEST004_POSITION_ON_LAND'} ...
   {'TEST006_GLOBAL_RANGE'} ...
   {'TEST007_REGIONAL_RANGE'} ...
   {'TEST015_EXCLUSION_LIST'} ...
   {'TEST020_QUESTIONABLE_ARGOS_POSITION'} ...
   {'TEST021_NS_UNPUMPED_SALINITY'} ...
   {'TEST022_NS_MIXED_AIR_WATER'} ...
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
lastTestNum = 63; % since profile tests can be reported in traj tests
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

% retrieve test additional information
if (testFlagList(15) == 1)
   % for supplemental sensor exclusion list test, we need the exclusion list file path name
   testMetaId = find(strcmp('TEST015_EXCLUSION_LIST_FILE', a_testMetaData) == 1);
   if (~isempty(testMetaId))
      exclusionListPathFileName = a_testMetaData{testMetaId+1};
      if ~(exist(exclusionListPathFileName, 'file') == 2)
         fprintf('RTQC_WARNING: TEST015: Float #%d: Exclusion list file (%s) not found - test #15 not performed\n', ...
            a_floatNum, exclusionListPathFileName);
         testFlagList(15) = 0;
      end
   else
      fprintf('RTQC_WARNING: TEST005: Float #%d: Exclusion list file needed to perform test #15 - test #15 not performed\n', ...
         a_floatNum);
      testFlagList(15) = 0;
   end
end

% check if any test has to be performed
% if (isempty(find(testFlagList == 1, 1)))
%    fprintf('RTQC_INFO: Float #%d: No RTQC test to perform\n', a_floatNum);
%    return
% end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% DATA STRUCTURE
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

dataStruct = '';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% READ TRAJECTORY DATA
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% retrieve parameter fill values
paramJuld = get_netcdf_param_attributes('JULD');
paramLat = get_netcdf_param_attributes('LATITUDE');
paramLon = get_netcdf_param_attributes('LONGITUDE');

% retrieve the data from the core trajectory file
wantedVars = [ ...
   {'TRAJECTORY_PARAMETERS'} ...
   {'JULD'} ...
   {'JULD_QC'} ...
   {'JULD_ADJUSTED'} ...
   {'JULD_ADJUSTED_QC'} ...
   {'LATITUDE'} ...
   {'LONGITUDE'} ...
   {'POSITION_ACCURACY'} ...
   {'POSITION_QC'} ...
   {'CYCLE_NUMBER'} ...
   {'MEASUREMENT_CODE'} ...
   {'AXES_ERROR_ELLIPSE_MAJOR'} ...
   ];
ncTrajData = get_data_from_nc_file(ncTrajInputFilePathName, wantedVars);

trajectoryParameters = get_data_from_name('TRAJECTORY_PARAMETERS', ncTrajData);
juld = get_data_from_name('JULD', ncTrajData);
juldQc = get_data_from_name('JULD_QC', ncTrajData)';
juldAdj = get_data_from_name('JULD_ADJUSTED', ncTrajData);
juldAdjQc = get_data_from_name('JULD_ADJUSTED_QC', ncTrajData)';
latitude = get_data_from_name('LATITUDE', ncTrajData);
longitude = get_data_from_name('LONGITUDE', ncTrajData);
positionAccuracy = get_data_from_name('POSITION_ACCURACY', ncTrajData)';
positionQc = get_data_from_name('POSITION_QC', ncTrajData)';
cycleNumber = get_data_from_name('CYCLE_NUMBER', ncTrajData);
measurementCode = get_data_from_name('MEASUREMENT_CODE', ncTrajData);
axesErrorEllipseMajor = get_data_from_name('AXES_ERROR_ELLIPSE_MAJOR', ncTrajData);

% create the list of parameters
[~, nParam] = size(trajectoryParameters);
ncTrajParamNameList = [];
ncTrajParamAdjNameList = [];
for idParam = 1:nParam
   paramName = deblank(trajectoryParameters(:, idParam)');
   if (~isempty(paramName))
      if (~any(strcmp(paramName, ncTrajParamNameList)))
         ncTrajParamNameList{end+1} = paramName;
         paramInfo = get_netcdf_param_attributes(paramName);
         if (paramInfo.adjAllowed == 1)
            ncTrajParamAdjNameList = [ncTrajParamAdjNameList ...
               {[paramName '_ADJUSTED']} ...
               ];
         end
      end
   end
end

% retrieve the data
ncTrajParamNameQcList = [];
wantedVars = [];
for idParam = 1:length(ncTrajParamNameList)
   paramName = ncTrajParamNameList{idParam};
   paramNameQc = [paramName '_QC'];
   ncTrajParamNameQcList{end+1} = paramNameQc;
   wantedVars = [ ...
      wantedVars ...
      {paramName} ...
      {paramNameQc} ...
      ];
end
ncTrajParamAdjNameQcList = [];
for idParam = 1:length(ncTrajParamAdjNameList)
   paramAdjName = ncTrajParamAdjNameList{idParam};
   paramAdjNameQc = [paramAdjName '_QC'];
   ncTrajParamAdjNameQcList{end+1} = paramAdjNameQc;
   wantedVars = [ ...
      wantedVars ...
      {paramAdjName} ...
      {paramAdjNameQc} ...
      ];
end

ncTrajData = get_data_from_nc_file(ncTrajInputFilePathName, wantedVars);

ncTrajParamDataList = [];
ncTrajParamDataQcList = [];
ncTrajParamFillValueList = [];
for idParam = 1:length(ncTrajParamNameList)
   paramName = ncTrajParamNameList{idParam};
   paramNameData = lower(paramName);
   ncTrajParamDataList{end+1} = paramNameData;
   paramNameQc = ncTrajParamNameQcList{idParam};
   paramNameQcData = lower(paramNameQc);
   ncTrajParamDataQcList{end+1} = paramNameQcData;
   paramInfo = get_netcdf_param_attributes(paramName);
   ncTrajParamFillValueList{end+1} = paramInfo.fillValue;

   data = get_data_from_name(paramName, ncTrajData);
   if (size(data, 2) > 1)
      data = permute(data, ndims(data):-1:1);
   end
   dataQc = get_data_from_name(paramNameQc, ncTrajData)';

   dataStruct.(paramNameData) = data;
   dataStruct.(paramNameQcData) = dataQc;
end
ncTrajParamAdjDataList = [];
ncTrajParamAdjDataQcList = [];
ncTrajParamAdjFillValueList = [];
for idParam = 1:length(ncTrajParamAdjNameList)
   paramAdjName = ncTrajParamAdjNameList{idParam};
   paramAdjNameData = lower(paramAdjName);
   ncTrajParamAdjDataList{end+1} = paramAdjNameData;
   paramAdjNameQc = ncTrajParamAdjNameQcList{idParam};
   paramAdjNameQcData = lower(paramAdjNameQc);
   ncTrajParamAdjDataQcList{end+1} = paramAdjNameQcData;
   paramInfo = get_netcdf_param_attributes(paramAdjName(1:end-9));
   ncTrajParamAdjFillValueList{end+1} = paramInfo.fillValue;

   data = get_data_from_name(paramAdjName, ncTrajData);
   if (size(data, 2) > 1)
      data = permute(data, ndims(data):-1:1);
   end
   dataQc = get_data_from_name(paramAdjNameQc, ncTrajData)';

   dataStruct.(paramAdjNameData) = data;
   dataStruct.(paramAdjNameQcData) = dataQc;
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% DATA STRUCTURE
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

dataStruct.cycleNumber = cycleNumber;
dataStruct.measurementCode = measurementCode;

dataStruct.ncTrajParamNameList = ncTrajParamNameList;
dataStruct.ncTrajParamNameQcList = ncTrajParamNameQcList;

dataStruct.ncTrajParamDataList = ncTrajParamDataList;
dataStruct.ncTrajParamDataQcList = ncTrajParamDataQcList;
dataStruct.ncTrajParamFillValueList = ncTrajParamFillValueList;

dataStruct.ncTrajParamAdjNameList = ncTrajParamAdjNameList;
dataStruct.ncTrajParamAdjNameQcList = ncTrajParamAdjNameQcList;

dataStruct.ncTrajParamAdjDataList = ncTrajParamAdjDataList;
dataStruct.ncTrajParamAdjDataQcList = ncTrajParamAdjDataQcList;
dataStruct.ncTrajParamAdjFillValueList = ncTrajParamAdjFillValueList;

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% APPLY RTQC TESTS
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% test lists initialization
testDoneList = zeros(lastTestNum, 1);
testFailedList = zeros(lastTestNum, 1);

% data QC initialization
% set QC = ' ' for unused values and QC = '0' for existing values

% one loop for <PARAM> and one loop for <PARAM>_ADJUSTED
for idD = 1:2
   if (idD == 1)
      % non adjusted data processing

      % set the name list
      ncTrajParamXNameList = ncTrajParamNameList;
      ncTrajParamXDataList = ncTrajParamDataList;
      ncTrajParamXDataQcList = ncTrajParamDataQcList;
      ncTrajParamXFillValueList = ncTrajParamFillValueList;

      cdomParamList = [ ...
         {'CDOM'} ...
         ];      
   else
      % adjusted data processing

      % set the name list
      ncTrajParamXNameList = ncTrajParamAdjNameList;
      ncTrajParamXDataList = ncTrajParamAdjDataList;
      ncTrajParamXDataQcList = ncTrajParamAdjDataQcList;
      ncTrajParamXFillValueList = ncTrajParamAdjFillValueList;

      cdomParamList = [ ...
         {'CDOM_ADJUSTED'} ...
         ];      
   end

   for idParam = 1:length(ncTrajParamXNameList)
      paramName = ncTrajParamXNameList{idParam};

      if (~ismember(paramName, cdomParamList))
         continue
      end

      data = dataStruct.(ncTrajParamXDataList{idParam});
      dataQc = dataStruct.(ncTrajParamXDataQcList{idParam});
      paramFillValue = ncTrajParamXFillValueList{idParam};

      if (~isempty(data))
         if (size(data, 2) == 1)
            idNoDef = find(data ~= paramFillValue);
         else
            idNoDef = [];
            for idL = 1: size(data, 1)
               uDataL = unique(data(idL, :));
               if ~((length(uDataL) == 1) && (uDataL == paramFillValue))
                  idNoDef = [idNoDef idL];
               end
            end
         end

         % initialize Qc flags
         if (a_justAfterDecodingFlag == 1)
            % initialize Qc flags to g_decArgo_qcStrNoQc except for those which
            % have been set by the decoder (in
            % update_qc_from_sensor_state_ir_rudics_sbd2)
            dataQc(idNoDef) = set_qc(dataQc(idNoDef), g_decArgo_qcStrNoQc);
         else
            % initialize Qc flags to g_decArgo_qcStrNoQc
            dataQc = repmat(g_decArgo_qcStrDef, size(dataQc));
            dataQc(idNoDef) = g_decArgo_qcStrNoQc;
         end
         dataStruct.(ncTrajParamXDataQcList{idParam}) = dataQc;
      end
   end
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% REPORT RTQC PROFILE TEST RESULTS IN TRAJ DATA
%
if (~isempty(g_rtqc_trajData))

   % initialize parameter Qc with profile RTQC results

   % one loop for <PARAM> and one loop for <PARAM>_ADJUSTED
   for idD = 1:2
      if (idD == 1)
         % non adjusted data processing

         % set the name list
         ncTrajParamXDataQcList = ncTrajParamDataQcList;
      else
         % adjusted data processing

         % set the name list
         ncTrajParamXDataQcList = ncTrajParamAdjDataQcList;
      end

      for idParam = 1:length(ncTrajParamXDataQcList)
         if (isfield(g_rtqc_trajData, ncTrajParamXDataQcList{idParam}))
            dataStruct.(ncTrajParamXDataQcList{idParam}) = g_rtqc_trajData.(ncTrajParamXDataQcList{idParam});
         end
      end
      if (isfield(g_rtqc_trajData, 'testDoneList'))
         testDoneList = g_rtqc_trajData.testDoneList;
         testFailedList = g_rtqc_trajData.testFailedList;
      end
   end
end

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
% TEST 20: questionable Argos position test
%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% STORE PARTIAL RTQC IN GLOBAL VARIABLE
%

if (a_partialRtqcFlag == 1)

   % update the global variable to report traj data
   g_rtqc_trajData = [];

   % data for test 5/20 on profile location
   g_rtqc_trajData.juld = juld;
   g_rtqc_trajData.juldQc = juldQc;
   g_rtqc_trajData.juldAdj = juldAdj;
   g_rtqc_trajData.juldAdjQc = juldAdjQc;
   g_rtqc_trajData.latitude = latitude;
   g_rtqc_trajData.longitude = longitude;
   g_rtqc_trajData.positionAccuracy = positionAccuracy;
   g_rtqc_trajData.positionQc = positionQc;

   % data to report profile Qc in traj data
   g_rtqc_trajData.cycleNumber = cycleNumber;
   g_rtqc_trajData.measurementCode = measurementCode;

   % one loop for <PARAM> and one loop for <PARAM>_ADJUSTED
   for idD = 1:2
      if (idD == 1)
         % non adjusted data processing

         % set the name list
         ncTrajParamXNameList = ncTrajParamNameList;
         ncTrajParamXDataList = ncTrajParamDataList;
         ncTrajParamXDataQcList = ncTrajParamDataQcList;

         g_rtqc_trajData.ncTrajParamNameList = ncTrajParamNameList;
         g_rtqc_trajData.ncTrajParamDataList = ncTrajParamDataList;
         g_rtqc_trajData.ncTrajParamDataQcList = ncTrajParamDataQcList;
         g_rtqc_trajData.ncTrajParamFillValueList = ncTrajParamFillValueList;
      else
         % adjusted data processing

         % set the name list
         ncTrajParamXNameList = ncTrajParamAdjNameList;
         ncTrajParamXDataList = ncTrajParamAdjDataList;
         ncTrajParamXDataQcList = ncTrajParamAdjDataQcList;

         g_rtqc_trajData.ncTrajParamAdjNameList = ncTrajParamAdjNameList;
         g_rtqc_trajData.ncTrajParamAdjDataList = ncTrajParamAdjDataList;
         g_rtqc_trajData.ncTrajParamAdjDataQcList = ncTrajParamAdjDataQcList;
         g_rtqc_trajData.ncTrajParamAdjFillValueList = ncTrajParamAdjFillValueList;
      end

      for idParam = 1:length(ncTrajParamXNameList)
         g_rtqc_trajData.(ncTrajParamXDataList{idParam}) = dataStruct.(ncTrajParamXDataList{idParam});
         g_rtqc_trajData.(ncTrajParamXDataQcList{idParam}) = dataStruct.(ncTrajParamXDataQcList{idParam});
      end
   end

   clear variables;
   return
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% TEST 15: supplemental sensor exclusion list test
%
if (testFlagList(15) == 1)

   % read exclusion list file
   fId = fopen(exclusionListPathFileName, 'r');
   if (fId == -1)
      fprintf('RTQC_WARNING: TEST015: Float #%d: Unable to open exclusion list file (%s) - test #15 not performed\n', ...
         a_floatNum, exclusionListPathFileName);
   else
      fileContents = textscan(fId, '%s', 'delimiter', ',');
      fclose(fId);
      fileContents = fileContents{:};
      if (rem(size(fileContents, 1), 7) ~= 0)
         fprintf('RTQC_WARNING: TEST015: Float #%d: Unable to parse exclusion list file (%s) - test #15 not performed\n', ...
            a_floatNum, exclusionListPathFileName);
      else

         exclusionListInfo = reshape(fileContents, 7, size(fileContents, 1)/7)';

         % retrieve information for the current float
         idF = find(strcmp(num2str(a_floatNum), exclusionListInfo(:, 1)) == 1);

         % apply the exclusion list information
         for id = 1:length(idF)

            startDate = exclusionListInfo{idF(id), 3};
            endDate = exclusionListInfo{idF(id), 4};
            qcVal = exclusionListInfo{idF(id), 5};

            startDateJuld = datenum(startDate, 'yyyymmdd') - g_decArgo_janFirst1950InMatlab;
            endDateJuld = '';
            if (~isempty(endDate))
               endDateJuld = datenum(endDate, 'yyyymmdd') - g_decArgo_janFirst1950InMatlab;
            end

            for idD = 1:2
               if (idD == 1)
                  % non adjusted data processing

                  % set the name list
                  ncTrajParamXNameList = ncTrajParamNameList;
                  ncTrajParamXDataList = ncTrajParamDataList;
                  ncTrajParamXDataQcList = ncTrajParamDataQcList;
                  ncTrajParamXFillValueList = ncTrajParamFillValueList;
                  juldX = juld;
                  juldXQc = juldQc;

                  % retrieve exclusion listed parameter name
                  paramName = exclusionListInfo{idF(id), 2};

                  if (~strcmp(paramName, 'CDOM'))
                     continue
                  end
               else
                  % adjusted data processing

                  % set the name list
                  ncTrajParamXNameList = ncTrajParamAdjNameList;
                  ncTrajParamXDataList = ncTrajParamAdjDataList;
                  ncTrajParamXDataQcList = ncTrajParamAdjDataQcList;
                  ncTrajParamXFillValueList = ncTrajParamAdjFillValueList;
                  juldX = juldAdj;
                  juldXQc = juldAdjQc;

                  % retrieve exclusion listed parameter adjusted name
                  paramName = [exclusionListInfo{idF(id), 2} '_ADJUSTED'];

                  if (~strcmp(paramName, 'CDOM_ADJUSTED'))
                     continue
                  end
               end

               cyclelist = [];
               idFirstMeas = find( ...
                  ((juldXQc == g_decArgo_qcStrGood)' | ...
                  (juldXQc == g_decArgo_qcStrProbablyGood)') & ...
                  (juldX >= startDateJuld), 1, 'first');
               if (~isempty(idFirstMeas))
                  firstCycle = cycleNumber(idFirstMeas);

                  lastCycle = [];
                  if (~isempty(endDateJuld))
                     idLastMeas = find( ...
                        ((juldXQc == g_decArgo_qcStrGood)' | ...
                        (juldXQc == g_decArgo_qcStrProbablyGood)') & ...
                        (juldX <= endDateJuld), 1, 'last');
                     if (~isempty(idLastMeas))
                        lastCycle = cycleNumber(idLastMeas);
                     end
                  end

                  if (isempty(lastCycle))
                     cyclelist = [firstCycle:max(cycleNumber)];
                  else
                     cyclelist = [firstCycle:lastCycle];
                  end
               end
               if (~isempty(cyclelist))
                  idParam = find(strcmp(paramName, ncTrajParamXNameList), 1);
                  if (~isempty(idParam))
                     data = dataStruct.(ncTrajParamXDataList{idParam});
                     dataQc = dataStruct.(ncTrajParamXDataQcList{idParam});
                     paramFillValue = ncTrajParamXFillValueList{idParam};

                     idMeas = find( ...
                        (data ~= paramFillValue) & ...
                        ismember(cycleNumber, cyclelist));

                     % apply the test
                     dataQc(idMeas) = set_qc(dataQc(idMeas), qcVal);
                     dataStruct.(ncTrajParamXDataQcList{idParam}) = dataQc;

                     testDoneList(15) = 1;
                     testFailedList(15) = 1;
                  end
               end
            end
         end
      end
   end
end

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

   if (ismember('CDOM', ncTrajParamNameList))

      % list of parameters concerned by this test
      test58ParameterList = [ ...
         {'CDOM'} ...
         ];

      for idP = 1:length(test58ParameterList)
         paramName = test58ParameterList{idP};
         if (ismember(paramName, ncTrajParamNameList))

            % retrieve PARAM data
            [paramData, paramDataQc, paramDataFillValue, paramDataQcName] = ...
               get_param_data(paramName, dataStruct, 'R');
            idNoDefParam = find(paramData ~= paramDataFillValue);
            if (~isempty(idNoDefParam))
               testDoneList(58) = 1;

               % initialize Qc flags (with QC = '3')
               paramDataQc(idNoDefParam) = set_qc(paramDataQc(idNoDefParam), g_decArgo_qcStrCorrectable);
               dataStruct.(paramDataQcName) = paramDataQc;

               testFailedList(58) = 1;
            end
         end
      end
   end
end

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
% apply general rule: if PRES_QC=4 then <PARAM>_QC=4 for CDOM parameter

dataStruct = update_cdom_qc_for_bad_pres(dataStruct);

if (a_update_file_flag == 0)
   clear variables;
   return
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% COMPUTE THE REPORT HEX VALUES
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% compute the report hex values
testDoneHex = compute_qctest_hex(find(testDoneList == 1));
testFailedHex = compute_qctest_hex(find(testFailedList == 1));

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% UPDATE THE NETCDF FILES
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% directory to store temporary files
[ncTrajInputPath, ~, ~] = fileparts(ncTrajInputFilePathName);
DIR_TMP_FILE = [ncTrajInputPath '/tmp/'];

% delete the temp directory
remove_directory(DIR_TMP_FILE);

% create the temp directory
mkdir(DIR_TMP_FILE);

% make a copy of the input trajectory file to be updated
[~, fileName, fileExtension] = fileparts(ncTrajOutputFilePathName);
tmpNcTrajOutputPathFileName = [DIR_TMP_FILE '/' fileName fileExtension];
copy_file(ncTrajInputFilePathName, tmpNcTrajOutputPathFileName);

% create the list of data Qc to store in the NetCDF trajectory
dataQcList = [ ...
   {'JULD_QC'} {juldQc} ...
   {'JULD_ADJUSTED_QC'} {juldAdjQc} ...
   {'POSITION_QC'} {positionQc} ...
   ];
for idParam = 1:length(ncTrajParamNameList)
   dataQcList = [dataQcList ...
      {upper(ncTrajParamDataQcList{idParam})} {dataStruct.(ncTrajParamDataQcList{idParam})} ...
      ];
end
for idParam = 1:length(ncTrajParamAdjNameList)
   dataQcList = [dataQcList ...
      {upper(ncTrajParamAdjDataQcList{idParam})} {dataStruct.(ncTrajParamAdjDataQcList{idParam})} ...
      ];
end

% update the input file(s)
ok = nc_update_file(tmpNcTrajOutputPathFileName, dataQcList, testDoneHex, testFailedHex);

if (ok == 1)

   % if the update succeeded move the file in the output directory

   [ncTrajOutputPath, ~, ~] = fileparts(ncTrajOutputFilePathName);
   [~, fileName, fileExtension] = fileparts(tmpNcTrajOutputPathFileName);
   move_file(tmpNcTrajOutputPathFileName, [ncTrajOutputPath '/' fileName fileExtension]);

   % store the information for the XML report
   g_copq_reportData.float = [g_copq_reportData.float g_copq_floatNum];
   g_copq_reportData.trajFile = [g_copq_reportData.trajFile {[ncTrajOutputPath '/' fileName fileExtension]}];
end

% delete the temp directory
remove_directory(DIR_TMP_FILE);

% clear data from workspace
clear variables;

return

% ------------------------------------------------------------------------------
% Retrieve parameter data from the data structure according to its data mode.
%
% SYNTAX :
% [o_paramData, o_paramDataQc, o_paramDataFillValue, o_paramDataQcName] = ...
%   get_param_data(a_paramName, a_dataStruct, a_wantedDataMode)
%
% INPUT PARAMETERS :
%   a_paramName      : name of the parameter data
%   a_dataStruct     : data structure
%   a_wantedDataMode : data mode of the parameter to retrieve
%
% OUTPUT PARAMETERS :
%   o_paramData          : parameter data
%   o_paramDataQc        : parameter data QC
%   o_paramDataFillValue : parameter data Fill Value
%   o_paramDataQcName    : parameter data QC field name in the data structure
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   02/06/2024 - RNU - creation
% ------------------------------------------------------------------------------
function [o_paramData, o_paramDataQc, o_paramDataFillValue, o_paramDataQcName] = ...
   get_param_data(a_paramName, a_dataStruct, a_wantedDataMode)

% output parameters initialization
o_paramData = [];
o_paramDataQc = [];
o_paramDataFillValue = '';
o_paramDataQcName = '';


% retrieve PARAM data from the data structure
idParam = '';
if (a_wantedDataMode == 'R')
   idParam = find(strcmp(a_paramName, a_dataStruct.ncTrajParamNameList), 1);
   if (~isempty(idParam))
      ncTrajParamXDataList = a_dataStruct.ncTrajParamDataList;
      ncTrajParamXDataQcList = a_dataStruct.ncTrajParamDataQcList;
      ncTrajParamXFillValueList = a_dataStruct.ncTrajParamFillValueList;
   end
elseif (a_wantedDataMode == 'A')
   idParam = find(strcmp([a_paramName '_ADJUSTED'], a_dataStruct.ncTrajParamAdjNameList), 1);
   if (~isempty(idParam))
      ncTrajParamXDataList = a_dataStruct.ncTrajParamAdjDataList;
      ncTrajParamXDataQcList = a_dataStruct.ncTrajParamAdjDataQcList;
      ncTrajParamXFillValueList = a_dataStruct.ncTrajParamAdjFillValueList;
   end
end

if (~isempty(idParam))
   o_paramData = a_dataStruct.(ncTrajParamXDataList{idParam});
   o_paramDataQc = a_dataStruct.(ncTrajParamXDataQcList{idParam});
   o_paramDataFillValue = ncTrajParamXFillValueList{idParam};
   o_paramDataQcName = ncTrajParamXDataQcList{idParam};
end

return

% ------------------------------------------------------------------------------
% Apply general rule: if PRES_QC=4 then <PARAM>_QC=4 for CDOM parameter.
%
% SYNTAX :
% [o_dataStruct] = update_cdom_qc_for_bad_pres(a_dataStruct)
%
% INPUT PARAMETERS :
%   a_dataStruct : input data structure
%
% OUTPUT PARAMETERS :
%   o_dataStruct : output data structure
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   04/13/2026 - RNU - creation
% ------------------------------------------------------------------------------
function [o_dataStruct] = update_cdom_qc_for_bad_pres(a_dataStruct)

% output parameters initialization
o_dataStruct = a_dataStruct;

% QC flag values
global g_decArgo_qcStrBad;           % '4'


% list of possible PRES parameter names
presNameList = [ ...
   {'PRES'}; ...
   {'PRES2'}; ...
   {'PRES_2'}; ...
   {'PRES3'}; ...
   {'PRES_3'}; ...
   ];

for idParamPres = 1:length(presNameList)
   presName = presNameList{idParamPres};

   for idD = 1:2
      if (idD == 1)
         % non adjusted data processing

         % set the name list
         ncTrajParamXNameList = o_dataStruct.ncTrajParamNameList;
         ncTrajParamXDataList = o_dataStruct.ncTrajParamDataList;
         ncTrajParamXDataQcList = o_dataStruct.ncTrajParamDataQcList;
         ncTrajParamXFillValueList = o_dataStruct.ncTrajParamFillValueList;

         cdomParamList = [ ...
            {'CDOM'} ...
            ];
      else
         % adjusted data processing

         % set the name list
         ncTrajParamXNameList = o_dataStruct.ncTrajParamAdjNameList;
         ncTrajParamXDataList = o_dataStruct.ncTrajParamAdjDataList;
         ncTrajParamXDataQcList = o_dataStruct.ncTrajParamAdjDataQcList;
         ncTrajParamXFillValueList = o_dataStruct.ncTrajParamAdjFillValueList;

         presName = [presName '_ADJUSTED'];

         cdomParamList = [ ...
            {'CDOM_ADJUSTED'} ...
            ];
      end

      idPres = find(strcmp(presName, ncTrajParamXNameList), 1);
      if (~isempty(idPres))
         presDataQc = o_dataStruct.(ncTrajParamXDataQcList{idPres});

         idToFlag = find(presDataQc == g_decArgo_qcStrBad);
         if (~isempty(idToFlag))

            for idParam = 1:length(ncTrajParamXNameList)
               paramName = ncTrajParamXNameList{idParam};

               if (~ismember(paramName, cdomParamList))
                  continue
               end

               if (~strcmp(paramName, presName))

                  paramData = o_dataStruct.(ncTrajParamXDataList{idParam});
                  paramDataQc = o_dataStruct.(ncTrajParamXDataQcList{idParam});
                  paramFillValue = ncTrajParamXFillValueList{idParam};
                  idNoDef = find((paramData(idToFlag) ~= paramFillValue));
                  if (~isempty(idNoDef))
                     % set QC 4
                     paramDataQc(idToFlag(idNoDef)) = set_qc(paramDataQc(idToFlag(idNoDef)), g_decArgo_qcStrBad);
                     o_dataStruct.(ncTrajParamXDataQcList{idParam}) = paramDataQc;
                  end
               end
            end
         end
      end
   end
end

return

% ------------------------------------------------------------------------------
% Update NetCDF files after RTQC has been performed.
%
% SYNTAX :
% [o_ok] = nc_update_file(a_trajFileName, a_dataQc, a_testDoneHex, a_testFailedHex)
%
% INPUT PARAMETERS :
%   a_trajFileName  : trajectory file path name to update
%   a_dataQc        : QC data to store in the trajectory file
%   a_testDoneHex   : HEX code of test performed
%   a_testFailedHex : HEX code of test failed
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
%   02/10/2016 - RNU - V 1.0: creation
% ------------------------------------------------------------------------------
function [o_ok] = nc_update_file(a_trajFileName, a_dataQc, a_testDoneHex, a_testFailedHex)

% output parameters initialization
o_ok = 0;

% program version
global g_copq_addDoRtqcToProfAndTrajVersion;

% QC flag values
global g_decArgo_qcStrDef;           % ' '

% list of parameters that have an extra dimension (N_VALUESx)
global g_decArgo_paramWithExtraDimList;


% list of parameters managed by RTQC
cdomQcParameterList = [ ...
   {'CDOM_QC'} ...
   {'CDOM_ADJUSTED_QC'} ...
   ];

% retrieve data from trajectory file
wantedVars = [ ...
   {'DATE_CREATION'} ...
   {'MEASUREMENT_CODE'} ...
   {'HISTORY_INSTITUTION'} ...
   ];

% retrieve parameter data to decide wich QC value should be set
for idParamQc = 1:2:length(a_dataQc)
   paramQcName = a_dataQc{idParamQc};

   if (~ismember(paramQcName, cdomQcParameterList))
      continue
   end

   wantedVars = [wantedVars ...
      {paramQcName(1:end-3)} ...
      ];
end

ncTrajData = get_data_from_nc_file(a_trajFileName, wantedVars);

% check that 2 additionnal N_HISTORY set of arrays are available
need = 0;
historyInstitution = get_data_from_name('HISTORY_INSTITUTION', ncTrajData);
if (isempty(historyInstitution))
   need = 2;
elseif (size(historyInstitution, 2) == 1)
   if (~isempty(strtrim(historyInstitution(:, end))))
      need = 2;
   else
      need = 1;
   end
elseif (size(historyInstitution, 2) >= 2)
   if (~isempty(strtrim(historyInstitution(:, end-1))) && ~isempty(strtrim(historyInstitution(:, end))))
      need = 2;
   elseif (~isempty(strtrim(historyInstitution(:, end-1))))
      need = 1;
   end
end

% modify the N_HISTORY dimension of the traj file
if (need ~= 0)
   ok = update_n_history_dim_in_traj_file(a_trajFileName, need);
   if (ok == 0)
      fprintf('RTQC_ERROR: Unable to update the N_HISTORY dimension of the NetCDF file: %s\n', a_trajFileName);
      return
   end
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% update the trajectory file

% retrieve the N_MEASUREMENT dimension
measurementCode = get_data_from_name('MEASUREMENT_CODE', ncTrajData);
nMeasurement = size(measurementCode, 1);

% open the file to update
fCdf = netcdf.open(a_trajFileName, 'NC_WRITE');
if (isempty(fCdf))
   fprintf('RTQC_ERROR: Unable to open NetCDF file: %s\n', a_trajFileName);
   return
end

try

   % update <PARAM>_QC values
   for idParamQc = 1:2:length(a_dataQc)
      paramQcName = a_dataQc{idParamQc};

      if (~ismember(paramQcName, cdomQcParameterList))
         continue
      end
      paramName = paramQcName(1:end-3);

      if (var_is_present_dec_argo(fCdf, paramQcName))

         dataQc = a_dataQc{idParamQc+1};
         if (size(dataQc, 2) > nMeasurement)
            dataQc = dataQc(:, 1:nMeasurement);
         elseif (size(dataQc, 2) < nMeasurement)
            nbColToAdd = nMeasurement - size(dataQc, 2);
            dataQc = cat(2, dataQc, repmat(g_decArgo_qcStrDef, 1, nbColToAdd));
         end

         paramName2 = paramName;
         idF = strfind(paramName2, '_ADJUSTED');
         if (~isempty(idF))
            paramName2 = paramName2(1:idF-1);
         end
         paramInfo = get_netcdf_param_attributes(paramName2);
         paramData = get_data_from_name(paramName, ncTrajData);

         if (~ismember(paramName2, g_decArgo_paramWithExtraDimList))
            idF = find(paramData == paramInfo.fillValue);
            dataQc(idF) = g_decArgo_qcStrDef;
         else
            idF = [];
            for idLev = 1:size(paramData, 2)
               if (~any(paramData(:, idLev) ~= paramInfo.fillValue))
                  idF = [idF idLev];
               end
            end
            dataQc(idF) = g_decArgo_qcStrDef;
         end

         netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, paramQcName), dataQc');
      end
   end

   % update miscellaneous information

   % date of the file update
   dateUpdate = datestr(now_utc, 'yyyymmddHHMMSS');

   % retrieve the creation date of the file
   dateCreation = get_data_from_name('DATE_CREATION', ncTrajData)';
   if (isempty(deblank(dateCreation)))
      dateCreation = dateUpdate;
   end

   % set the 'history' global attribute
   globalVarId = netcdf.getConstant('NC_GLOBAL');
   globalHistoryText = [datestr(datenum(dateCreation, 'yyyymmddHHMMSS'), 'yyyy-mm-ddTHH:MM:SSZ') ' creation; '];
   globalHistoryText = [globalHistoryText ...
      datestr(datenum(dateUpdate, 'yyyymmddHHMMSS'), 'yyyy-mm-ddTHH:MM:SSZ') ' last update (coriolis COPQ software)'];
   netcdf.putAtt(fCdf, globalVarId, 'history', globalHistoryText);

   % upate date
   netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'DATE_UPDATE'), dateUpdate);

   % data state indicator
   dataStateIndicator = '2B';
   netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'DATA_STATE_INDICATOR'), 0, length(dataStateIndicator), dataStateIndicator);

   % update history information
   historyInstitution = get_data_from_name('HISTORY_INSTITUTION', ncTrajData);
   [~, nHistory] = size(historyInstitution); % original dimension
   nHistory = nHistory + need; % if the dimension has been modified (but not already in size(historyInstitution))
   nHistoryId = nHistory - 2;
   histoInstitution = 'IF';
   histoStep = 'ARGQ';
   histoSoftware = 'COPQ';
   histoSoftwareRelease = g_copq_addDoRtqcToProfAndTrajVersion;

   for idHisto = 1:2
      if (idHisto == 1)
         histoAction = 'QCP$';
         histoQcTest = a_testDoneHex;
      else
         nHistoryId = nHistoryId + 1;
         histoAction = 'QCF$';
         histoQcTest = a_testFailedHex;
      end
      netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'HISTORY_INSTITUTION'), ...
         fliplr([nHistoryId 0]), ...
         fliplr([1 length(histoInstitution)]), histoInstitution');
      netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'HISTORY_STEP'), ...
         fliplr([nHistoryId 0]), ...
         fliplr([1 length(histoStep)]), histoStep');
      netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'HISTORY_SOFTWARE'), ...
         fliplr([nHistoryId 0]), ...
         fliplr([1 length(histoSoftware)]), histoSoftware');
      netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'HISTORY_SOFTWARE_RELEASE'), ...
         fliplr([nHistoryId 0]), ...
         fliplr([1 length(histoSoftwareRelease)]), histoSoftwareRelease');
      netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'HISTORY_DATE'), ...
         fliplr([nHistoryId 0]), ...
         fliplr([1 length(dateUpdate)]), dateUpdate');
      netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'HISTORY_DATE'), ...
         fliplr([nHistoryId 0]), ...
         fliplr([1 length(dateUpdate)]), dateUpdate');
      netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'HISTORY_ACTION'), ...
         fliplr([nHistoryId 0]), ...
         fliplr([1 length(histoAction)]), histoAction');
      netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'HISTORY_QCTEST'), ...
         fliplr([nHistoryId 0]), ...
         fliplr([1 length(histoQcTest)]), histoQcTest');
   end

   netcdf.close(fCdf);

catch MException
   netcdf.close(fCdf);
   rethrow(MException)
end

o_ok = 1;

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
