% ------------------------------------------------------------------------------
% Create NetCDF MONO-TRAJECTORY c and b files.
%
% SYNTAX :
%  create_nc_traj_file_3_2( ...
%    a_decoderId, a_tabTrajNMeas, a_tabTrajNCycle, a_metaDataFromJson)
%
% INPUT PARAMETERS :
%   a_decoderId        : float decoder Id
%   a_tabTrajNMeas     : N_MEASUREMENT trajectory data
%   a_tabTrajNCycle    : N_CYCLE trajectory data
%   a_metaDataFromJson : additional information retrieved from JSON meta-data
%                        file
%
% OUTPUT PARAMETERS :
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   06/28/2021 - RNU - creation
% ------------------------------------------------------------------------------
function create_nc_traj_file_3_2( ...
   a_decoderId, a_tabTrajNMeas, a_tabTrajNCycle, a_metaDataFromJson)

% current float WMO number
global g_decArgo_floatNum;

% QC flag values (char)
global g_decArgo_qcStrDef;
global g_decArgo_qcStrNoQc;

% QC flag values (numerical)
global g_decArgo_qcDef;           % -1
global g_decArgo_qcNoQc;          % 0

% configuration values
global g_decArgo_applyRtqc;
global g_decArgo_dirOutputNetcdfFile;

% temporary directory used to store generated NetCDF files
global g_decArgo_ncTempDir;

% list of NetCDF files to move at the end of the run
global g_decArgo_filesToMove;

% decoder version
global g_decArgo_decoderVersion;

% mode processing flags
global g_decArgo_realtimeFlag;
global g_decArgo_delayedModeFlag;

% report information structure
global g_decArgo_reportStruct;

% common long_name for nc files
global g_decArgo_longNameOfParamAdjErr;

% global default values
global g_decArgo_ncDateDef;

% to store information on PARAM adjustment
global g_decArgo_paramTrajAdjInfo;

% to store information on JULD adjustment
global g_decArgo_juldTrajAdjInfo;

% generate NetCDF-4 flag for TRAJ_AUX file
global g_decArgo_netCDF4FlagForTraj;

% deflate level to use
global g_decArgo_netCDFDeflateLevel;

% estimated default chunk size
global g_decArgo_defaultChunkSize;

% json meta-data
global g_decArgo_jsonMetaData;


% verbose mode flag
VERBOSE_MODE = 1;

% select Auxiliary trajectory data
tabTrajAuxNMeas = [];
idDel = [];
for idNM = 1:length(a_tabTrajNMeas)
   nMeas = a_tabTrajNMeas(idNM);
   if (~isempty(nMeas.tabMeas))
      sensorNumList = [nMeas.tabMeas.sensorNumber];
      idDataAux = find(sensorNumList > 100);
      if (~isempty(idDataAux))
         nMeasAux = nMeas;
         nMeasAux.tabMeas = nMeas.tabMeas(idDataAux);
         tabTrajAuxNMeas = [tabTrajAuxNMeas nMeasAux];

         nMeas.tabMeas(idDataAux) = [];
         if (isempty(nMeas.tabMeas))
            idDel = [idDel idNM];
         else
            a_tabTrajNMeas(idNM) = nMeas;
         end
      end
   end
end
a_tabTrajNMeas(idDel) = [];

% process Auxiliary trajectory data
if (~isempty(tabTrajAuxNMeas))
   create_nc_traj_aux_file( ...
      a_decoderId, tabTrajAuxNMeas, a_tabTrajNCycle, a_metaDataFromJson);
end

% no data to save
if (isempty(a_tabTrajNMeas) && isempty(a_tabTrajNCycle))
   return
end

% retrieve history institution from META.json file
histoInstitutionMeta = '';
if (~isempty(g_decArgo_jsonMetaData))
   if (isfield(g_decArgo_jsonMetaData, 'DATA_CENTRE'))
      if (~isempty(g_decArgo_jsonMetaData.DATA_CENTRE))
         histoInstitutionMeta = strtrim(g_decArgo_jsonMetaData.DATA_CENTRE); % case of a RTQC after a decoding session
      end
   end
end
if (isempty(histoInstitutionMeta))
   histoInstitutionMeta = 'IF';
end

% collect information on trajectory
measUniqueParamName = [];

NB_COL = 100000;
paramNameSubLevelsAll = cell(1, NB_COL);
measSubLevelsAll = nan(1, NB_COL);
cptSubLevelsAll = 1;

paramQcNameSubLevelsAll = cell(1, NB_COL);
measQcSubLevelsAll = nan(1, NB_COL);
cptQcSubLevelsAll = 1;

for idNM = 1:length(a_tabTrajNMeas)
   nMeas = a_tabTrajNMeas(idNM);
   if (~isempty(nMeas.tabMeas))
      measParamList = [nMeas.tabMeas.paramList];
      if (~isempty(measParamList))
         measParamNameList = {measParamList.name};
         measUniqueParamName = unique([measUniqueParamName measParamNameList], 'stable');

         idWithSubLevels = find(~cellfun(@isempty, {nMeas.tabMeas.paramNumberWithSubLevels}));
         if (~isempty(idWithSubLevels))
            for idWSL = 1:length(idWithSubLevels)
               measParamSubLevList = nMeas.tabMeas(idWithSubLevels(idWSL)).paramNumberWithSubLevels;
               measParamNameList = {nMeas.tabMeas(idWithSubLevels(idWSL)).paramList.name};

               if (size(paramNameSubLevelsAll, 2) < cptSubLevelsAll - 1 + length(measParamSubLevList))
                  paramNameSubLevelsAll = cat(2, paramNameSubLevelsAll, cell(1, NB_COL));
                  measSubLevelsAll = cat(2, measSubLevelsAll, nan(1, NB_COL));
               end

               paramNameSubLevelsAll(cptSubLevelsAll:cptSubLevelsAll+length(measParamSubLevList)-1) = measParamNameList(measParamSubLevList);
               measSubLevelsAll(cptSubLevelsAll:cptSubLevelsAll+length(measParamSubLevList)-1) = nMeas.tabMeas(idWithSubLevels(idWSL)).paramNumberOfSubLevels;
               cptSubLevelsAll = cptSubLevelsAll + length(measParamSubLevList);
            end
         end

         idWithQcSubLevels = find(~cellfun(@isempty, {nMeas.tabMeas.paramQcNumberWithSubLevels}));
         if (~isempty(idWithQcSubLevels))
            for idWQSL = 1:length(idWithQcSubLevels)
               measParamQcSubLevList = nMeas.tabMeas(idWithQcSubLevels(idWQSL)).paramQcNumberWithSubLevels;
               measParamQcNameList = {nMeas.tabMeas(idWithQcSubLevels(idWQSL)).paramList.name};

               if (size(paramQcNameSubLevelsAll, 2) < cptQcSubLevelsAll - 1 + length(measParamQcSubLevList))
                  paramQcNameSubLevelsAll = cat(2, paramQcNameSubLevelsAll, cell(1, NB_COL));
                  measQcSubLevelsAll = cat(2, measQcSubLevelsAll, nan(1, NB_COL));
               end

               paramQcNameSubLevelsAll(cptQcSubLevelsAll:cptQcSubLevelsAll+length(measParamQcSubLevList)-1) = measParamQcNameList(measParamQcSubLevList);
               measQcSubLevelsAll(cptQcSubLevelsAll:cptQcSubLevelsAll+length(measParamQcSubLevList)-1) = nMeas.tabMeas(idWithQcSubLevels(idWQSL)).paramQcNumberOfSubLevels;
               cptQcSubLevelsAll = cptQcSubLevelsAll + length(measParamQcSubLevList);
            end
         end
      end
   end
end
paramNameSubLevelsAll(cptSubLevelsAll:end) = [];
measSubLevelsAll(cptSubLevelsAll:end) = [];
paramQcNameSubLevelsAll(cptQcSubLevelsAll:end) = [];
measQcSubLevelsAll(cptQcSubLevelsAll:end) = [];
nbMeasParam = length(measUniqueParamName);

% due to erroneous received data, the number of sublevels can vary for a same
% parameter
paramSubLevels = unique(paramNameSubLevelsAll, 'stable');
dimSubLevels = [];
for idParamSL = 1:length(paramSubLevels)
   dimSubLevels = [dimSubLevels ...
      max(measSubLevelsAll(find(strcmp(paramNameSubLevelsAll, paramSubLevels{idParamSL}))))];
end
measSubLevels = sort(unique(dimSubLevels), 'descend');

paramQcSubLevels = unique(paramQcNameSubLevelsAll, 'stable');
dimQcSubLevels = [];
for idParamQcSL = 1:length(paramQcSubLevels)
   dimQcSubLevels = [dimQcSubLevels ...
      max(measQcSubLevelsAll(find(strcmp(paramQcNameSubLevelsAll, paramQcSubLevels{idParamQcSL}))))];
end
measQcSubLevels = sort(unique(dimQcSubLevels), 'descend');

% mandatory parameter list
mandatoryParamList = [ ...
   {'PRES'} ...
   {'TEMP'} ...
   ];
measAddParamName = [];
for idParam = 1:length(mandatoryParamList)
   if (~any(strcmp(measUniqueParamName, mandatoryParamList{idParam})))
      measAddParamName = [measAddParamName mandatoryParamList(idParam)];
   end
end
nbMeasAddParam = length(measAddParamName);

% compute cycle number list and N_CYCLE dimension
cycles = [];
nCycle = 0;
if (~isempty(a_tabTrajNCycle))
   cycles =  sort(unique([a_tabTrajNCycle.outputCycleNumber]));
   nCycle = length(cycles);
end
if (nCycle == 0)
   nCycle = 1;
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% create output file pathname

floatNumStr = num2str(g_decArgo_floatNum);
outputDirName = [g_decArgo_dirOutputNetcdfFile '/' floatNumStr '/'];
if ~(exist(outputDirName, 'dir') == 7)
   mkdir(outputDirName);
end

ncFileName = [floatNumStr '_Rtraj.nc'];
ncPathFileName = [outputDirName  ncFileName];
if (g_decArgo_realtimeFlag == 1)
   tmpNcPathFileName = [g_decArgo_ncTempDir  ncFileName];
else
   tmpNcPathFileName = ncPathFileName;
end

% information to retrieve from a possible existing trajectory file
ncCreationDate = '';
ncCycleNumberIndex = '';
histoToCopyListId = [];
if (exist(ncPathFileName, 'file') == 2)

   % retrieve information from existing file
   wantedTrajVars = [ ...
      {'DATE_CREATION'} ...
      {'CYCLE_NUMBER_INDEX'} ...
      {'HISTORY_INSTITUTION'} ...
      {'HISTORY_STEP'} ...
      {'HISTORY_SOFTWARE'} ...
      {'HISTORY_SOFTWARE_RELEASE'} ...
      {'HISTORY_REFERENCE'} ...
      {'HISTORY_DATE'} ...
      {'HISTORY_ACTION'} ...
      {'HISTORY_PARAMETER'} ...
      {'HISTORY_QCTEST'} ...
      {'HISTORY_PREVIOUS_VALUE'} ...
      {'HISTORY_INDEX_DIMENSION'} ...
      {'HISTORY_START_INDEX'} ...
      {'HISTORY_STOP_INDEX'} ...
      ];

   % retrieve information from TRAJ netCDF file
   [trajData] = get_data_from_nc_file(ncPathFileName, wantedTrajVars);

   ncCreationDate = get_data_from_name('DATE_CREATION', trajData)';
   ncCycleNumberIndex = get_data_from_name('CYCLE_NUMBER_INDEX', trajData);
   histoInstitution = get_data_from_name('HISTORY_INSTITUTION', trajData);
   histoStep = get_data_from_name('HISTORY_STEP', trajData);
   histoSoftware = get_data_from_name('HISTORY_SOFTWARE', trajData);
   histoSoftwareRelease = get_data_from_name('HISTORY_SOFTWARE_RELEASE', trajData);
   histoReference = get_data_from_name('HISTORY_REFERENCE', trajData);
   histoDate = get_data_from_name('HISTORY_DATE', trajData);
   histoAction = get_data_from_name('HISTORY_ACTION', trajData);
   histoParameter = get_data_from_name('HISTORY_PARAMETER', trajData);
   histoQcTest = get_data_from_name('HISTORY_QCTEST', trajData);
   histoPreviousValue = get_data_from_name('HISTORY_PREVIOUS_VALUE', trajData);
   histoIndexDimension = get_data_from_name('HISTORY_INDEX_DIMENSION', trajData);
   histoStartIndex = get_data_from_name('HISTORY_START_INDEX', trajData);
   histoStopIndex = get_data_from_name('HISTORY_STOP_INDEX', trajData);

   if (length(ncCycleNumberIndex) <= length(cycles))

      % collect list of existing N_HISTORY Ids
      [~, nHistory] = size(histoInstitution);
      for idH = 1:nHistory
         % no need to check HISTORY_PREVIOUS_VALUE, HISTORY_INDEX_DIMENSION,
         % HISTORY_START_INDEX, HISTORY_STOP_INDEX once HISTORY_PARAMETER is
         % checked
         if ~(isempty(strtrim(histoInstitution(:, idH)')) && ...
               isempty(strtrim(histoStep(:, idH)')) && ...
               isempty(strtrim(histoSoftware(:, idH)')) && ...
               isempty(strtrim(histoSoftwareRelease(:, idH)')) && ...
               isempty(strtrim(histoReference(:, idH)')) && ...
               isempty(strtrim(histoDate(:, idH)')) && ...
               isempty(strtrim(histoAction(:, idH)')) && ...
               isempty(strtrim(histoParameter(:, idH)')) && ...
               isempty(strtrim(histoQcTest(:, idH)')))
            histoToCopyListId = [histoToCopyListId idH];
         end
      end
   end

   if ((VERBOSE_MODE == 1) || (VERBOSE_MODE == 2))
      fprintf('Updating NetCDF TRAJECTORY file (%s) ...\n', ncFileName);
   end

else
   if ((VERBOSE_MODE == 1) || (VERBOSE_MODE == 2))
      fprintf('Creating NetCDF TRAJECTORY file (%s) ...\n', ncFileName);
   end
end

currentDate = datestr(now_utc, 'yyyymmddHHMMSS');

% create and open NetCDF file
mode = netcdf.getConstant('NC_CLOBBER');
if (g_decArgo_netCDF4FlagForTraj)
   mode = bitor(mode, netcdf.getConstant('NETCDF4'));
   mode = bitor(mode, netcdf.getConstant('CLASSIC_MODEL'));
end
fCdf = netcdf.create(tmpNcPathFileName, mode);
if (isempty(fCdf))
   fprintf('ERROR: Unable to create NetCDF output file: %s\n', tmpNcPathFileName);
   return
end

try
   
   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   % DEFINE MODE BEGIN
   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

   if (VERBOSE_MODE == 2)
      fprintf('START DEFINE MODE\n');
   end

   % create dimensions
   dateTimeDimId = netcdf.defDim(fCdf, 'DATE_TIME', 14);
   string256DimId = netcdf.defDim(fCdf, 'STRING256', 256);
   string64DimId = netcdf.defDim(fCdf, 'STRING64', 64);
   paramNameLength = 64;
   string32DimId = netcdf.defDim(fCdf, 'STRING32', 32);
   string16DimId = netcdf.defDim(fCdf, 'STRING16', 16);
   string8DimId = netcdf.defDim(fCdf, 'STRING8', 8);
   string4DimId = netcdf.defDim(fCdf, 'STRING4', 4);
   string2DimId = netcdf.defDim(fCdf, 'STRING2', 2);

   nParamDimId = netcdf.defDim(fCdf, 'N_PARAM', nbMeasParam+nbMeasAddParam);

   nMeasurementDimId = netcdf.defDim(fCdf, 'N_MEASUREMENT', netcdf.getConstant('NC_UNLIMITED'));

   measSubLevelsAll = sort(unique([measSubLevels measQcSubLevels]), 'descend');
   for idSL = 1:length(measSubLevelsAll)
      netcdf.defDim(fCdf, sprintf('N_VALUES%d', measSubLevelsAll(idSL)), measSubLevelsAll(idSL));
   end

   nCycleDimId = netcdf.defDim(fCdf, 'N_CYCLE', nCycle);

   nbCalibParam = max(1, size(g_decArgo_paramTrajAdjInfo, 1));
   nCalibParamDimId = netcdf.defDim(fCdf, 'N_CALIB_PARAM', nbCalibParam);

   nbCalibJuld = max(1, size(g_decArgo_juldTrajAdjInfo, 1));
   nCalibJuldDimId = netcdf.defDim(fCdf, 'N_CALIB_JULD', nbCalibJuld);

   % determine the N_HISTORY dimension
   % we create a trajectory file with 2 additionnal N_HISTORY set of arrays (to
   % speed up the RTQC phase)
   nHistoryDim = length(histoToCopyListId) + 3;
   nHistoryDimId = netcdf.defDim(fCdf, 'N_HISTORY', nHistoryDim);

   if (VERBOSE_MODE == 2)
      fprintf('N_PARAM = %d\n', nbMeasParam+nbMeasAddParam);
      fprintf('N_CYCLE = %d\n', nCycle);
      for idSL = 1:length(measSubLevelsAll)
         fprintf('N_SUBLEVELS%d = %d\n', measSubLevelsAll(idSL), measSubLevelsAll(idSL));
      end
   end

   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   % global attributes

   globalVarId = netcdf.getConstant('NC_GLOBAL');
   netcdf.putAtt(fCdf, globalVarId, 'title', 'Argo float trajectory file');
   institution = '';
   idVal = find(strcmp('DATA_CENTRE', a_metaDataFromJson) == 1);
   if (~isempty(idVal))
      dataCentre = char(a_metaDataFromJson{idVal+1});
      institution = get_institution_from_data_centre(dataCentre, 1);
   end
   if (isempty(institution))
      institution = 'CORIOLIS';
   end
   netcdf.putAtt(fCdf, globalVarId, 'institution', institution);
   netcdf.putAtt(fCdf, globalVarId, 'source', 'Argo float');
   if (isempty(ncCreationDate))
      globalHistoryText = [datestr(datenum(currentDate, 'yyyymmddHHMMSS'), 'yyyy-mm-ddTHH:MM:SSZ') ' creation; '];
   else
      globalHistoryText = [datestr(datenum(ncCreationDate, 'yyyymmddHHMMSS'), 'yyyy-mm-ddTHH:MM:SSZ') ' creation; '];
   end
   globalHistoryText = [globalHistoryText ...
      datestr(datenum(currentDate, 'yyyymmddHHMMSS'), 'yyyy-mm-ddTHH:MM:SSZ') ' last update (coriolis float real time data processing)'];
   netcdf.putAtt(fCdf, globalVarId, 'history', globalHistoryText);
   netcdf.putAtt(fCdf, globalVarId, 'references', 'http://www.argodatamgt.org/Documentation');
   netcdf.putAtt(fCdf, globalVarId, 'user_manual_version', '3.4');
   netcdf.putAtt(fCdf, globalVarId, 'Conventions', 'Argo-3.2 CF-1.6');
   netcdf.putAtt(fCdf, globalVarId, 'featureType', 'trajectory');
   netcdf.putAtt(fCdf, globalVarId, 'decoder_version', sprintf('CODA_%s', g_decArgo_decoderVersion));
   netcdf.putAtt(fCdf, globalVarId, 'id', 'https://doi.org/10.17882/42182');

   resGlobalComment = get_global_comment_on_resolution(a_decoderId);
   if (~isempty(resGlobalComment))
      netcdf.putAtt(fCdf, globalVarId, 'comment_on_resolution', resGlobalComment);
   end

   measGlobalComment = get_global_comment_on_measurement_code(a_decoderId);
   if (~isempty(measGlobalComment))
      netcdf.putAtt(fCdf, globalVarId, 'comment_on_measurement_code', measGlobalComment);
   end

   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   % general information on the trajectory file

   dataTypeVarId = netcdf.defVar(fCdf, 'DATA_TYPE', 'NC_CHAR', string16DimId);
   netcdf.putAtt(fCdf, dataTypeVarId, 'long_name', 'Data type');
   netcdf.putAtt(fCdf, dataTypeVarId, 'conventions', 'Argo reference table 1');
   netcdf.putAtt(fCdf, dataTypeVarId, '_FillValue', ' ');

   formatVersionVarId = netcdf.defVar(fCdf, 'FORMAT_VERSION', 'NC_CHAR', string4DimId);
   netcdf.putAtt(fCdf, formatVersionVarId, 'long_name', 'File format version');
   netcdf.putAtt(fCdf, formatVersionVarId, '_FillValue', ' ');

   handbookVersionVarId = netcdf.defVar(fCdf, 'HANDBOOK_VERSION', 'NC_CHAR', string4DimId);
   netcdf.putAtt(fCdf, handbookVersionVarId, 'long_name', 'Data handbook version');
   netcdf.putAtt(fCdf, handbookVersionVarId, '_FillValue', ' ');

   referenceDateTimeVarId = netcdf.defVar(fCdf, 'REFERENCE_DATE_TIME', 'NC_CHAR', dateTimeDimId);
   netcdf.putAtt(fCdf, referenceDateTimeVarId, 'long_name', 'Date of reference for Julian days');
   netcdf.putAtt(fCdf, referenceDateTimeVarId, 'conventions', 'YYYYMMDDHHMISS');
   netcdf.putAtt(fCdf, referenceDateTimeVarId, '_FillValue', ' ');

   dateCreationVarId = netcdf.defVar(fCdf, 'DATE_CREATION', 'NC_CHAR', dateTimeDimId);
   netcdf.putAtt(fCdf, dateCreationVarId, 'long_name', 'Date of file creation');
   netcdf.putAtt(fCdf, dateCreationVarId, 'conventions', 'YYYYMMDDHHMISS');
   netcdf.putAtt(fCdf, dateCreationVarId, '_FillValue', ' ');

   dateUpdateVarId = netcdf.defVar(fCdf, 'DATE_UPDATE', 'NC_CHAR', dateTimeDimId);
   netcdf.putAtt(fCdf, dateUpdateVarId, 'long_name', 'Date of update of this file');
   netcdf.putAtt(fCdf, dateUpdateVarId, 'conventions', 'YYYYMMDDHHMISS');
   netcdf.putAtt(fCdf, dateUpdateVarId, '_FillValue', ' ');

   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   % general information on the float

   platformNumberVarId = netcdf.defVar(fCdf, 'PLATFORM_NUMBER', 'NC_CHAR', string8DimId);
   netcdf.putAtt(fCdf, platformNumberVarId, 'long_name', 'Float unique identifier');
   netcdf.putAtt(fCdf, platformNumberVarId, 'conventions', 'WMO float identifier : A9IIIII');
   netcdf.putAtt(fCdf, platformNumberVarId, '_FillValue', ' ');

   projectNameVarId = netcdf.defVar(fCdf, 'PROJECT_NAME', 'NC_CHAR', string64DimId);
   netcdf.putAtt(fCdf, projectNameVarId, 'long_name', 'Name of the project');
   netcdf.putAtt(fCdf, projectNameVarId, '_FillValue', ' ');

   piNameVarId = netcdf.defVar(fCdf, 'PI_NAME', 'NC_CHAR', string64DimId);
   netcdf.putAtt(fCdf, piNameVarId, 'long_name', 'Name of the principal investigator');
   netcdf.putAtt(fCdf, piNameVarId, '_FillValue', ' ');

   trajectoryParametersVarId = netcdf.defVar(fCdf, 'TRAJECTORY_PARAMETERS', 'NC_CHAR', fliplr([nParamDimId string64DimId]));
   netcdf.putAtt(fCdf, trajectoryParametersVarId, 'long_name', 'List of available parameters');
   netcdf.putAtt(fCdf, trajectoryParametersVarId, 'conventions', 'Argo reference table 3');
   netcdf.putAtt(fCdf, trajectoryParametersVarId, '_FillValue', ' ');

   dataCentreVarId = netcdf.defVar(fCdf, 'DATA_CENTRE', 'NC_CHAR', string2DimId);
   netcdf.putAtt(fCdf, dataCentreVarId, 'long_name', 'Data centre in charge of float data processing');
   netcdf.putAtt(fCdf, dataCentreVarId, 'conventions', 'Argo reference table 4');
   netcdf.putAtt(fCdf, dataCentreVarId, '_FillValue', ' ');

   dataStateIndicatorVarId = netcdf.defVar(fCdf, 'DATA_STATE_INDICATOR', 'NC_CHAR', string4DimId);
   netcdf.putAtt(fCdf, dataStateIndicatorVarId, 'long_name', 'Degree of processing the data have passed through');
   netcdf.putAtt(fCdf, dataStateIndicatorVarId, 'conventions', 'Argo reference table 6');
   netcdf.putAtt(fCdf, dataStateIndicatorVarId, '_FillValue', ' ');

   platformTypeVarId = netcdf.defVar(fCdf, 'PLATFORM_TYPE', 'NC_CHAR', string32DimId);
   netcdf.putAtt(fCdf, platformTypeVarId, 'long_name', 'Type of float');
   netcdf.putAtt(fCdf, platformTypeVarId, 'conventions', 'Argo reference table 23');
   netcdf.putAtt(fCdf, platformTypeVarId, '_FillValue', ' ');

   floatSerialNoVarId = netcdf.defVar(fCdf, 'FLOAT_SERIAL_NO', 'NC_CHAR', string32DimId);
   netcdf.putAtt(fCdf, floatSerialNoVarId, 'long_name', 'Serial number of the float');
   netcdf.putAtt(fCdf, floatSerialNoVarId, '_FillValue', ' ');

   firmwareVersionVarId = netcdf.defVar(fCdf, 'FIRMWARE_VERSION', 'NC_CHAR', string64DimId);
   netcdf.putAtt(fCdf, firmwareVersionVarId, 'long_name', 'Instrument firmware version');
   netcdf.putAtt(fCdf, firmwareVersionVarId, '_FillValue', ' ');

   wmoInstTypeVarId = netcdf.defVar(fCdf, 'WMO_INST_TYPE', 'NC_CHAR', string4DimId);
   netcdf.putAtt(fCdf, wmoInstTypeVarId, 'long_name', 'Coded instrument type');
   netcdf.putAtt(fCdf, wmoInstTypeVarId, 'conventions', 'Argo reference table 8');
   netcdf.putAtt(fCdf, wmoInstTypeVarId, '_FillValue', ' ');

   positioningSystemVarId = netcdf.defVar(fCdf, 'POSITIONING_SYSTEM', 'NC_CHAR', string8DimId);
   netcdf.putAtt(fCdf, positioningSystemVarId, 'long_name', 'Positioning system');
   netcdf.putAtt(fCdf, positioningSystemVarId, '_FillValue', ' ');

   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   % locations and measurements from the float
   % N_MEASUREMENT variables

   juldVarId = netcdf.defVar(fCdf, 'JULD', 'NC_DOUBLE', nMeasurementDimId);
   netcdf.putAtt(fCdf, juldVarId, 'long_name', 'Julian day (UTC) of each measurement relative to REFERENCE_DATE_TIME');
   netcdf.putAtt(fCdf, juldVarId, 'standard_name', 'time');
   netcdf.putAtt(fCdf, juldVarId, 'units', 'days since 1950-01-01 00:00:00 UTC');
   netcdf.putAtt(fCdf, juldVarId, 'conventions', 'Relative julian days with decimal part (as parts of day)');
   [resNominal, resComment] = get_param_comment_on_resolution('JULD', a_decoderId);
   netcdf.putAtt(fCdf, juldVarId, 'resolution', resNominal);
   netcdf.putAtt(fCdf, juldVarId, '_FillValue', double(999999));
   netcdf.putAtt(fCdf, juldVarId, 'axis', 'T');
   if (~isempty(resComment))
      netcdf.putAtt(fCdf, juldVarId, 'comment_on_resolution', resComment);
   end

   juldStatusVarId = netcdf.defVar(fCdf, 'JULD_STATUS', 'NC_CHAR', nMeasurementDimId);
   netcdf.putAtt(fCdf, juldStatusVarId, 'long_name', 'Status of the date and time');
   netcdf.putAtt(fCdf, juldStatusVarId, 'conventions', 'Argo reference table 19');
   netcdf.putAtt(fCdf, juldStatusVarId, '_FillValue', ' ');

   juldQcVarId = netcdf.defVar(fCdf, 'JULD_QC', 'NC_CHAR', nMeasurementDimId);
   netcdf.putAtt(fCdf, juldQcVarId, 'long_name', 'Quality on date and time');
   netcdf.putAtt(fCdf, juldQcVarId, 'conventions', 'Argo reference table 2');
   netcdf.putAtt(fCdf, juldQcVarId, '_FillValue', ' ');

   juldAdjustedVarId = netcdf.defVar(fCdf, 'JULD_ADJUSTED', 'NC_DOUBLE', nMeasurementDimId);
   netcdf.putAtt(fCdf, juldAdjustedVarId, 'long_name', 'Adjusted julian day (UTC) of each measurement relative to REFERENCE_DATE_TIME');
   netcdf.putAtt(fCdf, juldAdjustedVarId, 'standard_name', 'time');
   netcdf.putAtt(fCdf, juldAdjustedVarId, 'units', 'days since 1950-01-01 00:00:00 UTC');
   netcdf.putAtt(fCdf, juldAdjustedVarId, 'conventions', 'Relative julian days with decimal part (as parts of day)');
   [resNominal, resComment] = get_param_comment_on_resolution('JULD_ADJUSTED', a_decoderId);
   netcdf.putAtt(fCdf, juldAdjustedVarId, 'resolution', resNominal);
   netcdf.putAtt(fCdf, juldAdjustedVarId, '_FillValue', double(999999));
   netcdf.putAtt(fCdf, juldAdjustedVarId, 'axis', 'T');
   if (~isempty(resComment))
      netcdf.putAtt(fCdf, juldAdjustedVarId, 'comment_on_resolution', resComment);
   end

   juldAdjustedStatusVarId = netcdf.defVar(fCdf, 'JULD_ADJUSTED_STATUS', 'NC_CHAR', nMeasurementDimId);
   netcdf.putAtt(fCdf, juldAdjustedStatusVarId, 'long_name', 'Status of the JULD_ADJUSTED date');
   netcdf.putAtt(fCdf, juldAdjustedStatusVarId, 'conventions', 'Argo reference table 19');
   netcdf.putAtt(fCdf, juldAdjustedStatusVarId, '_FillValue', ' ');

   juldAdjustedQcVarId = netcdf.defVar(fCdf, 'JULD_ADJUSTED_QC', 'NC_CHAR', nMeasurementDimId);
   netcdf.putAtt(fCdf, juldAdjustedQcVarId, 'long_name', 'Quality on adjusted date and time');
   netcdf.putAtt(fCdf, juldAdjustedQcVarId, 'conventions', 'Argo reference table 2');
   netcdf.putAtt(fCdf, juldAdjustedQcVarId, '_FillValue', ' ');

   juldDataModeVarId = netcdf.defVar(fCdf, 'JULD_DATA_MODE', 'NC_CHAR', nMeasurementDimId);
   netcdf.putAtt(fCdf, juldDataModeVarId, 'long_name', 'Delayed mode or real time data');
   netcdf.putAtt(fCdf, juldDataModeVarId, 'conventions', 'R : real time; D : delayed mode; A : real time with adjustment');
   netcdf.putAtt(fCdf, juldDataModeVarId, '_FillValue', ' ');

   latitudeVarId = netcdf.defVar(fCdf, 'LATITUDE', 'NC_DOUBLE', nMeasurementDimId);
   netcdf.putAtt(fCdf, latitudeVarId, 'long_name', 'Latitude of each location');
   netcdf.putAtt(fCdf, latitudeVarId, 'standard_name', 'latitude');
   netcdf.putAtt(fCdf, latitudeVarId, 'units', 'degree_north');
   netcdf.putAtt(fCdf, latitudeVarId, '_FillValue', double(99999));
   netcdf.putAtt(fCdf, latitudeVarId, 'valid_min', double(-90));
   netcdf.putAtt(fCdf, latitudeVarId, 'valid_max', double(90));
   netcdf.putAtt(fCdf, latitudeVarId, 'axis', 'Y');

   longitudeVarId = netcdf.defVar(fCdf, 'LONGITUDE', 'NC_DOUBLE', nMeasurementDimId);
   netcdf.putAtt(fCdf, longitudeVarId, 'long_name', 'Longitude of each location');
   netcdf.putAtt(fCdf, longitudeVarId, 'standard_name', 'longitude');
   netcdf.putAtt(fCdf, longitudeVarId, 'units', 'degree_east');
   netcdf.putAtt(fCdf, longitudeVarId, '_FillValue', double(99999));
   netcdf.putAtt(fCdf, longitudeVarId, 'valid_min', double(-180));
   netcdf.putAtt(fCdf, longitudeVarId, 'valid_max', double(180));
   netcdf.putAtt(fCdf, longitudeVarId, 'axis', 'X');

   positionAccuracyVarId = netcdf.defVar(fCdf, 'POSITION_ACCURACY', 'NC_CHAR', nMeasurementDimId);
   netcdf.putAtt(fCdf, positionAccuracyVarId, 'long_name', 'Estimated accuracy in latitude and longitude');
   netcdf.putAtt(fCdf, positionAccuracyVarId, 'conventions', 'Argo reference table 5');
   netcdf.putAtt(fCdf, positionAccuracyVarId, '_FillValue', ' ');

   positionQcVarId = netcdf.defVar(fCdf, 'POSITION_QC', 'NC_CHAR', nMeasurementDimId);
   netcdf.putAtt(fCdf, positionQcVarId, 'long_name', 'Quality on position');
   netcdf.putAtt(fCdf, positionQcVarId, 'conventions', 'Argo reference table 2');
   netcdf.putAtt(fCdf, positionQcVarId, '_FillValue', ' ');

   axesErrorEllipseMajorVarId = netcdf.defVar(fCdf, 'AXES_ERROR_ELLIPSE_MAJOR', 'NC_FLOAT', nMeasurementDimId);
   netcdf.putAtt(fCdf, axesErrorEllipseMajorVarId, 'long_name', 'Semi-major axis of error ellipse from positioning system');
   netcdf.putAtt(fCdf, axesErrorEllipseMajorVarId, 'units', 'meters');
   netcdf.putAtt(fCdf, axesErrorEllipseMajorVarId, '_FillValue', single(99999));

   axesErrorEllipseMinorVarId = netcdf.defVar(fCdf, 'AXES_ERROR_ELLIPSE_MINOR', 'NC_FLOAT', nMeasurementDimId);
   netcdf.putAtt(fCdf, axesErrorEllipseMinorVarId, 'long_name', 'Semi-minor axis of error ellipse from positioning system');
   netcdf.putAtt(fCdf, axesErrorEllipseMinorVarId, 'units', 'meters');
   netcdf.putAtt(fCdf, axesErrorEllipseMinorVarId, '_FillValue', single(99999));

   axesErrorEllipseAngleVarId = netcdf.defVar(fCdf, 'AXES_ERROR_ELLIPSE_ANGLE', 'NC_FLOAT', nMeasurementDimId);
   netcdf.putAtt(fCdf, axesErrorEllipseAngleVarId, 'long_name', 'Angle of error ellipse from positioning system');
   netcdf.putAtt(fCdf, axesErrorEllipseAngleVarId, 'units', 'Degrees (from North when heading East)');
   netcdf.putAtt(fCdf, axesErrorEllipseAngleVarId, '_FillValue', single(99999));

   satelliteNameVarId = netcdf.defVar(fCdf, 'SATELLITE_NAME', 'NC_CHAR', nMeasurementDimId);
   netcdf.putAtt(fCdf, satelliteNameVarId, 'long_name', 'Satellite name from positioning system');
   netcdf.putAtt(fCdf, satelliteNameVarId, '_FillValue', ' ');

   cycleNumberVarId = netcdf.defVar(fCdf, 'CYCLE_NUMBER', 'NC_INT', nMeasurementDimId);
   netcdf.putAtt(fCdf, cycleNumberVarId, 'long_name', 'Float cycle number of the measurement');
   netcdf.putAtt(fCdf, cycleNumberVarId, 'conventions', '0...N, 0 : launch cycle, 1 : first complete cycle');
   netcdf.putAtt(fCdf, cycleNumberVarId, '_FillValue', int32(99999));

   cycleNumberAdjustedVarId = netcdf.defVar(fCdf, 'CYCLE_NUMBER_ADJUSTED', 'NC_INT', nMeasurementDimId);
   netcdf.putAtt(fCdf, cycleNumberAdjustedVarId, 'long_name', 'Adjusted float cycle number of the measurement');
   netcdf.putAtt(fCdf, cycleNumberAdjustedVarId, 'conventions', '0...N, 0 : launch cycle, 1 : first complete cycle');
   netcdf.putAtt(fCdf, cycleNumberAdjustedVarId, '_FillValue', int32(99999));

   measurementCodeVarId = netcdf.defVar(fCdf, 'MEASUREMENT_CODE', 'NC_INT', nMeasurementDimId);
   netcdf.putAtt(fCdf, measurementCodeVarId, 'long_name', 'Flag referring to a measurement event in the cycle');
   netcdf.putAtt(fCdf, measurementCodeVarId, 'conventions', 'Argo reference table 15');
   netcdf.putAtt(fCdf, measurementCodeVarId, '_FillValue', int32(99999));

   trajectoryParameterDataModeVarId = netcdf.defVar(fCdf, 'TRAJECTORY_PARAMETER_DATA_MODE', 'NC_CHAR', fliplr([nMeasurementDimId nParamDimId]));
   netcdf.putAtt(fCdf, trajectoryParameterDataModeVarId, 'long_name', 'Delayed mode or real time data');
   netcdf.putAtt(fCdf, trajectoryParameterDataModeVarId, 'conventions', 'R : real time; D : delayed mode; A : real time with adjustment');
   netcdf.putAtt(fCdf, trajectoryParameterDataModeVarId, '_FillValue', ' ');

   % parameter variables
   paramNameInFileAll = [];
   paramNameInFile = [];
   doubleTypeInFile = 0;
   for idNM = 1:length(a_tabTrajNMeas)
      nMeas = a_tabTrajNMeas(idNM);
      for idM = 1:length(nMeas.tabMeas)
         meas = nMeas.tabMeas(idM);
         measParamList = meas.paramList;
         for idParam = 1:length(measParamList)
            measParam = measParamList(idParam);
            measParamName = measParam.name;
            measParamNcType = measParam.paramNcType;

            if (~any(strcmp(measParamName, paramNameInFileAll)))

               paramNameInFileAll{end+1} = measParamName;
               paramNameInFile{end+1} = measParamName;

               % find if this parameter has sublevels
               paramWithSubLevels = 0;
               if (~isempty(meas.paramNumberWithSubLevels))
                  if (any(meas.paramNumberWithSubLevels == idParam))
                     paramWithSubLevels = 1;
                     paramSubLevelsDim = dimSubLevels(find(strcmp(measParamName, paramSubLevels), 1));
                     nValuesDimId = netcdf.inqDimID(fCdf, sprintf('N_VALUES%d', paramSubLevelsDim));
                  end
               end

               % create parameter variable and attributes
               if (strcmp(measParamNcType, 'NC_DOUBLE'))
                  doubleTypeInFile = 1;
               end
               if (paramWithSubLevels == 0)
                  measParamVarId = netcdf.defVar(fCdf, measParamName, measParamNcType, nMeasurementDimId);
               else
                  measParamVarId = netcdf.defVar(fCdf, measParamName, measParamNcType, fliplr([nMeasurementDimId nValuesDimId]));
               end

               if (~isempty(measParam.longName))
                  netcdf.putAtt(fCdf, measParamVarId, 'long_name', measParam.longName);
               end
               if (~isempty(measParam.standardName))
                  netcdf.putAtt(fCdf, measParamVarId, 'standard_name', measParam.standardName);
               end
               if (~isempty(measParam.fillValue))
                  netcdf.putAtt(fCdf, measParamVarId, '_FillValue', measParam.fillValue);
               end
               if (~isempty(measParam.units))
                  netcdf.putAtt(fCdf, measParamVarId, 'units', measParam.units);
               end
               if (~isempty(measParam.validMin))
                  netcdf.putAtt(fCdf, measParamVarId, 'valid_min', measParam.validMin);
               end
               if (~isempty(measParam.validMax))
                  netcdf.putAtt(fCdf, measParamVarId, 'valid_max', measParam.validMax);
               end

               [cFormat, fortranFormat] = get_param_output_format(measParamName, a_decoderId);
               if (isempty(cFormat))
                  if (~isempty(measParam.cFormat))
                     netcdf.putAtt(fCdf, measParamVarId, 'C_format', measParam.cFormat);
                  end
               else
                  netcdf.putAtt(fCdf, measParamVarId, 'C_format', cFormat);
               end
               if (isempty(fortranFormat))
                  if (~isempty(measParam.fortranFormat))
                     netcdf.putAtt(fCdf, measParamVarId, 'FORTRAN_format', measParam.fortranFormat);
                  end
               else
                  netcdf.putAtt(fCdf, measParamVarId, 'FORTRAN_format', fortranFormat);
               end

               [resNominal, resComment] = get_param_comment_on_resolution(measParamName, a_decoderId);
               if (isempty(resNominal))
                  if (~isempty(measParam.resolution))
                     netcdf.putAtt(fCdf, measParamVarId, 'resolution', measParam.resolution);
                  end
               else
                  netcdf.putAtt(fCdf, measParamVarId, 'resolution', resNominal);
               end
               if (~isempty(resComment))
                  netcdf.putAtt(fCdf, measParamVarId, 'comment_on_resolution', resComment);
               end

               if (~isempty(measParam.axis))
                  netcdf.putAtt(fCdf, measParamVarId, 'axis', measParam.axis);
               end

               % parameter QC variable and attributes
               measParamQcName = [measParamName '_QC'];
               if (~any(strcmp(measParamQcName, paramNameInFileAll)))

                  paramNameInFileAll{end+1} = measParamQcName;

                  % find if this parameter QC has sublevels
                  paramQcWithSubLevels = 0;
                  if (~isempty(meas.paramQcNumberWithSubLevels))
                     if (any(meas.paramQcNumberWithSubLevels == idParam))
                        paramQcWithSubLevels = 1;
                        paramQcSubLevelsDim = dimQcSubLevels(find(strcmp(measParamName, paramQcSubLevels), 1));
                        nValuesDimId = netcdf.inqDimID(fCdf, sprintf('N_VALUES%d', paramQcSubLevelsDim));
                     end
                  end

                  if (paramQcWithSubLevels == 0)
                     measParamQcVarId = netcdf.defVar(fCdf, measParamQcName, 'NC_CHAR', nMeasurementDimId);

                     netcdf.putAtt(fCdf, measParamQcVarId, 'long_name', 'quality flag');
                     netcdf.putAtt(fCdf, measParamQcVarId, 'conventions', 'Argo reference table 2');
                     netcdf.putAtt(fCdf, measParamQcVarId, '_FillValue', ' ');
                  else
                     % measParamQcVarId = netcdf.defVar(fCdf, measParamQcName, 'NC_BYTE', fliplr([nMeasurementDimId nValuesDimId]));
                     % 
                     % netcdf.putAtt(fCdf, measParamQcVarId, 'long_name', 'quality flag');
                     % netcdf.putAtt(fCdf, measParamQcVarId, 'flag_values', '0, 1, 2, 3, 4, 5, 8, 9');
                     % netcdf.putAtt(fCdf, measParamQcVarId, 'flag_meanings', 'no_qc_performed good_data probably_good_data bad_data_that_are_potentially_correctable bad_data value_changed interpolated_value missing_value');
                     % netcdf.putAtt(fCdf, measParamQcVarId, '_FillValue', intmin('int8'));
                  
                     measParamQcVarId = netcdf.defVar(fCdf, measParamQcName, 'NC_CHAR', fliplr([nMeasurementDimId nValuesDimId]));

                     netcdf.putAtt(fCdf, measParamQcVarId, 'long_name', 'quality flag');
                     netcdf.putAtt(fCdf, measParamQcVarId, 'conventions', 'Argo reference table 2');
                     netcdf.putAtt(fCdf, measParamQcVarId, '_FillValue', ' ');
                  end
               end

               % parameter adjusted variable and attributes
               if (measParam.adjAllowed == 1)

                  measParamAdjName = [measParamName '_ADJUSTED'];
                  if (~any(strcmp(measParamAdjName, paramNameInFileAll)))

                     paramNameInFileAll{end+1} = measParamAdjName;

                     if (paramWithSubLevels == 0)
                        measParamAdjVarId = netcdf.defVar(fCdf, measParamAdjName, measParamNcType, nMeasurementDimId);
                     else
                        measParamAdjVarId = netcdf.defVar(fCdf, measParamAdjName, measParamNcType, fliplr([nMeasurementDimId nValuesDimId]));
                     end

                     if (~isempty(measParam.longName))
                        netcdf.putAtt(fCdf, measParamAdjVarId, 'long_name', measParam.longName);
                     end
                     if (~isempty(measParam.standardName))
                        netcdf.putAtt(fCdf, measParamAdjVarId, 'standard_name', measParam.standardName);
                     end
                     if (~isempty(measParam.fillValue))
                        netcdf.putAtt(fCdf, measParamAdjVarId, '_FillValue', measParam.fillValue);
                     end
                     if (~isempty(measParam.units))
                        netcdf.putAtt(fCdf, measParamAdjVarId, 'units', measParam.units);
                     end
                     if (~isempty(measParam.validMin))
                        netcdf.putAtt(fCdf, measParamAdjVarId, 'valid_min', measParam.validMin);
                     end
                     if (~isempty(measParam.validMax))
                        netcdf.putAtt(fCdf, measParamAdjVarId, 'valid_max', measParam.validMax);
                     end

                     [cFormat, fortranFormat] = get_param_output_format(measParamAdjName, a_decoderId);
                     if (isempty(cFormat))
                        if (~isempty(measParam.cFormat))
                           netcdf.putAtt(fCdf, measParamAdjVarId, 'C_format', measParam.cFormat);
                        end
                     else
                        netcdf.putAtt(fCdf, measParamAdjVarId, 'C_format', cFormat);
                     end
                     if (isempty(fortranFormat))
                        if (~isempty(measParam.fortranFormat))
                           netcdf.putAtt(fCdf, measParamAdjVarId, 'FORTRAN_format', measParam.fortranFormat);
                        end
                     else
                        netcdf.putAtt(fCdf, measParamAdjVarId, 'FORTRAN_format', fortranFormat);
                     end

                     [resNominal, resComment] = get_param_comment_on_resolution(measParamAdjName, a_decoderId);
                     if (isempty(resNominal))
                        if (~isempty(measParam.resolution))
                           netcdf.putAtt(fCdf, measParamAdjVarId, 'resolution', measParam.resolution);
                        end
                     else
                        netcdf.putAtt(fCdf, measParamAdjVarId, 'resolution', resNominal);
                     end
                     if (~isempty(resComment))
                        netcdf.putAtt(fCdf, measParamAdjVarId, 'comment_on_resolution', resComment);
                     end

                     if (~isempty(measParam.axis))
                        netcdf.putAtt(fCdf, measParamAdjVarId, 'axis', measParam.axis);
                     end
                  end

                  % parameter adjusted QC variable and attributes
                  measParamAdjQcName = [measParamName '_ADJUSTED_QC'];
                  if (~any(strcmp(measParamAdjQcName, paramNameInFileAll)))

                     paramNameInFileAll{end+1} = measParamAdjQcName;

                     if (paramQcWithSubLevels == 0)
                        measParamAdjQcVarId = netcdf.defVar(fCdf, measParamAdjQcName, 'NC_CHAR', nMeasurementDimId);

                        netcdf.putAtt(fCdf, measParamAdjQcVarId, 'long_name', 'quality flag');
                        netcdf.putAtt(fCdf, measParamAdjQcVarId, 'conventions', 'Argo reference table 2');
                        netcdf.putAtt(fCdf, measParamAdjQcVarId, '_FillValue', ' ');
                     else
                        % measParamAdjQcVarId = netcdf.defVar(fCdf, measParamAdjQcName, 'NC_BYTE', fliplr([nMeasurementDimId nValuesDimId]));
                        % 
                        % netcdf.putAtt(fCdf, measParamAdjQcVarId, 'long_name', 'quality flag');
                        % netcdf.putAtt(fCdf, measParamAdjQcVarId, 'flag_values', '0, 1, 2, 3, 4, 5, 8, 9');
                        % netcdf.putAtt(fCdf, measParamAdjQcVarId, 'flag_meanings', 'no_qc_performed good_data probably_good_data bad_data_that_are_potentially_correctable bad_data value_changed interpolated_value missing_value');
                        % netcdf.putAtt(fCdf, measParamAdjQcVarId, '_FillValue', intmin('int8'));

                        measParamAdjQcVarId = netcdf.defVar(fCdf, measParamAdjQcName, 'NC_CHAR', fliplr([nMeasurementDimId nValuesDimId]));

                        netcdf.putAtt(fCdf, measParamAdjQcVarId, 'long_name', 'quality flag');
                        netcdf.putAtt(fCdf, measParamAdjQcVarId, 'conventions', 'Argo reference table 2');
                        netcdf.putAtt(fCdf, measParamAdjQcVarId, '_FillValue', ' ');
                     end
                  end

                  % parameter adjusted error variable and attributes
                  measParamAdjErrName = [measParamName '_ADJUSTED_ERROR'];
                  if (~any(strcmp(measParamAdjErrName, paramNameInFileAll)))

                     paramNameInFileAll{end+1} = measParamAdjErrName;

                     if (paramWithSubLevels == 0)
                        measParamAdjErrVarId = netcdf.defVar(fCdf, measParamAdjErrName, measParamNcType, nMeasurementDimId);
                     else
                        measParamAdjErrVarId = netcdf.defVar(fCdf, measParamAdjErrName, measParamNcType, fliplr([nMeasurementDimId nValuesDimId]));
                     end

                     netcdf.putAtt(fCdf, measParamAdjErrVarId, 'long_name', g_decArgo_longNameOfParamAdjErr);
                     if (~isempty(measParam.fillValue))
                        netcdf.putAtt(fCdf, measParamAdjErrVarId, '_FillValue', measParam.fillValue);
                     end
                     if (~isempty(measParam.units))
                        netcdf.putAtt(fCdf, measParamAdjErrVarId, 'units', measParam.units);
                     end

                     [cFormat, fortranFormat] = get_param_output_format(measParamAdjErrName, a_decoderId);
                     if (isempty(cFormat))
                        if (~isempty(measParam.cFormat))
                           netcdf.putAtt(fCdf, measParamAdjErrVarId, 'C_format', measParam.cFormat);
                        end
                     else
                        netcdf.putAtt(fCdf, measParamAdjErrVarId, 'C_format', cFormat);
                     end
                     if (isempty(fortranFormat))
                        if (~isempty(measParam.fortranFormat))
                           netcdf.putAtt(fCdf, measParamAdjErrVarId, 'FORTRAN_format', measParam.fortranFormat);
                        end
                     else
                        netcdf.putAtt(fCdf, measParamAdjErrVarId, 'FORTRAN_format', fortranFormat);
                     end

                     [resNominal, resComment] = get_param_comment_on_resolution(measParamAdjErrName, a_decoderId);
                     if (isempty(resNominal))
                        if (~isempty(measParam.resolution))
                           netcdf.putAtt(fCdf, measParamAdjErrVarId, 'resolution', measParam.resolution);
                        end
                     else
                        netcdf.putAtt(fCdf, measParamAdjErrVarId, 'resolution', resNominal);
                     end
                     if (~isempty(resComment))
                        netcdf.putAtt(fCdf, measParamAdjErrVarId, 'comment_on_resolution', resComment);
                     end
                  end
               end
            end
         end
      end
   end

   % add mandatory parameter variables
   for idParam = 1:length(measAddParamName)

      measParamName = measAddParamName{idParam};

      % create parameter variable and attributes
      if (~any(strcmp(measParamName, paramNameInFileAll)))

         measParam = get_netcdf_param_attributes(measParamName);
         measParamNcType = measParam.paramNcType;

         paramNameInFileAll{end+1} = measParamName;

         measParamVarId = netcdf.defVar(fCdf, measParamName, measParamNcType, nMeasurementDimId);

         if (~isempty(measParam.longName))
            netcdf.putAtt(fCdf, measParamVarId, 'long_name', measParam.longName);
         end
         if (~isempty(measParam.standardName))
            netcdf.putAtt(fCdf, measParamVarId, 'standard_name', measParam.standardName);
         end
         if (~isempty(measParam.fillValue))
            netcdf.putAtt(fCdf, measParamVarId, '_FillValue', measParam.fillValue);
         end
         if (~isempty(measParam.units))
            netcdf.putAtt(fCdf, measParamVarId, 'units', measParam.units);
         end
         if (~isempty(measParam.validMin))
            netcdf.putAtt(fCdf, measParamVarId, 'valid_min', measParam.validMin);
         end
         if (~isempty(measParam.validMax))
            netcdf.putAtt(fCdf, measParamVarId, 'valid_max', measParam.validMax);
         end

         [cFormat, fortranFormat] = get_param_output_format(measParamName, a_decoderId);
         if (isempty(cFormat))
            if (~isempty(measParam.cFormat))
               netcdf.putAtt(fCdf, measParamVarId, 'C_format', measParam.cFormat);
            end
         else
            netcdf.putAtt(fCdf, measParamVarId, 'C_format', cFormat);
         end
         if (isempty(fortranFormat))
            if (~isempty(measParam.fortranFormat))
               netcdf.putAtt(fCdf, measParamVarId, 'FORTRAN_format', measParam.fortranFormat);
            end
         else
            netcdf.putAtt(fCdf, measParamVarId, 'FORTRAN_format', fortranFormat);
         end

         [resNominal, resComment] = get_param_comment_on_resolution(measParamName, a_decoderId);
         if (isempty(resNominal))
            if (~isempty(measParam.resolution))
               netcdf.putAtt(fCdf, measParamVarId, 'resolution', measParam.resolution);
            end
         else
            netcdf.putAtt(fCdf, measParamVarId, 'resolution', resNominal);
         end
         if (~isempty(resComment))
            netcdf.putAtt(fCdf, measParamVarId, 'comment_on_resolution', resComment);
         end

         if (~isempty(measParam.axis))
            netcdf.putAtt(fCdf, measParamVarId, 'axis', measParam.axis);
         end
      end

      % parameter QC variable and attributes
      measParamQcName = [measParamName '_QC'];
      if (~any(strcmp(measParamQcName, paramNameInFileAll)))

         paramNameInFileAll{end+1} = measParamQcName;

         measParamQcVarId = netcdf.defVar(fCdf, measParamQcName, 'NC_CHAR', nMeasurementDimId);

         netcdf.putAtt(fCdf, measParamQcVarId, 'long_name', 'quality flag');
         netcdf.putAtt(fCdf, measParamQcVarId, 'conventions', 'Argo reference table 2');
         netcdf.putAtt(fCdf, measParamQcVarId, '_FillValue', ' ');
      end

      if (measParam.adjAllowed == 1)
         % parameter adjusted variable and attributes
         measParamAdjName = [measParamName '_ADJUSTED'];
         if (~any(strcmp(measParamAdjName, paramNameInFileAll)))

            paramNameInFileAll{end+1} = measParamAdjName;

            measParamAdjVarId = netcdf.defVar(fCdf, measParamAdjName, measParamNcType, nMeasurementDimId);

            if (~isempty(measParam.longName))
               netcdf.putAtt(fCdf, measParamAdjVarId, 'long_name', measParam.longName);
            end
            if (~isempty(measParam.standardName))
               netcdf.putAtt(fCdf, measParamAdjVarId, 'standard_name', measParam.standardName);
            end
            if (~isempty(measParam.fillValue))
               netcdf.putAtt(fCdf, measParamAdjVarId, '_FillValue', measParam.fillValue);
            end
            if (~isempty(measParam.units))
               netcdf.putAtt(fCdf, measParamAdjVarId, 'units', measParam.units);
            end
            if (~isempty(measParam.validMin))
               netcdf.putAtt(fCdf, measParamAdjVarId, 'valid_min', measParam.validMin);
            end
            if (~isempty(measParam.validMax))
               netcdf.putAtt(fCdf, measParamAdjVarId, 'valid_max', measParam.validMax);
            end

            [cFormat, fortranFormat] = get_param_output_format(measParamAdjName, a_decoderId);
            if (isempty(cFormat))
               if (~isempty(measParam.cFormat))
                  netcdf.putAtt(fCdf, measParamAdjVarId, 'C_format', measParam.cFormat);
               end
            else
               netcdf.putAtt(fCdf, measParamAdjVarId, 'C_format', cFormat);
            end
            if (isempty(fortranFormat))
               if (~isempty(measParam.fortranFormat))
                  netcdf.putAtt(fCdf, measParamAdjVarId, 'FORTRAN_format', measParam.fortranFormat);
               end
            else
               netcdf.putAtt(fCdf, measParamAdjVarId, 'FORTRAN_format', fortranFormat);
            end

            [resNominal, resComment] = get_param_comment_on_resolution(measParamAdjName, a_decoderId);
            if (isempty(resNominal))
               if (~isempty(measParam.resolution))
                  netcdf.putAtt(fCdf, measParamAdjVarId, 'resolution', measParam.resolution);
               end
            else
               netcdf.putAtt(fCdf, measParamAdjVarId, 'resolution', resNominal);
            end
            if (~isempty(resComment))
               netcdf.putAtt(fCdf, measParamAdjVarId, 'comment_on_resolution', resComment);
            end

            if (~isempty(measParam.axis))
               netcdf.putAtt(fCdf, measParamAdjVarId, 'axis', measParam.axis);
            end
         end

         % parameter adjusted QC variable and attributes
         measParamAdjQcName = [measParamName '_ADJUSTED_QC'];
         if (~any(strcmp(measParamAdjQcName, paramNameInFileAll)))

            paramNameInFileAll{end+1} = measParamAdjQcName;

            measParamAdjQcVarId = netcdf.defVar(fCdf, measParamAdjQcName, 'NC_CHAR', nMeasurementDimId);

            netcdf.putAtt(fCdf, measParamAdjQcVarId, 'long_name', 'quality flag');
            netcdf.putAtt(fCdf, measParamAdjQcVarId, 'conventions', 'Argo reference table 2');
            netcdf.putAtt(fCdf, measParamAdjQcVarId, '_FillValue', ' ');
         end

         % parameter adjusted error variable and attributes
         measParamAdjErrName = [measParamName '_ADJUSTED_ERROR'];
         if (~any(strcmp(measParamAdjErrName, paramNameInFileAll)))

            paramNameInFileAll{end+1} = measParamAdjErrName;

            measParamAdjErrVarId = netcdf.defVar(fCdf, measParamAdjErrName, measParamNcType, nMeasurementDimId);

            netcdf.putAtt(fCdf, measParamAdjErrVarId, 'long_name', g_decArgo_longNameOfParamAdjErr);
            if (~isempty(measParam.fillValue))
               netcdf.putAtt(fCdf, measParamAdjErrVarId, '_FillValue', measParam.fillValue);
            end
            if (~isempty(measParam.units))
               netcdf.putAtt(fCdf, measParamAdjErrVarId, 'units', measParam.units);
            end

            [cFormat, fortranFormat] = get_param_output_format(measParamAdjErrName, a_decoderId);
            if (isempty(cFormat))
               if (~isempty(measParam.cFormat))
                  netcdf.putAtt(fCdf, measParamAdjErrVarId, 'C_format', measParam.cFormat);
               end
            else
               netcdf.putAtt(fCdf, measParamAdjErrVarId, 'C_format', cFormat);
            end
            if (isempty(fortranFormat))
               if (~isempty(measParam.fortranFormat))
                  netcdf.putAtt(fCdf, measParamAdjErrVarId, 'FORTRAN_format', measParam.fortranFormat);
               end
            else
               netcdf.putAtt(fCdf, measParamAdjErrVarId, 'FORTRAN_format', fortranFormat);
            end

            [resNominal, resComment] = get_param_comment_on_resolution(measParamAdjErrName, a_decoderId);
            if (isempty(resNominal))
               if (~isempty(measParam.resolution))
                  netcdf.putAtt(fCdf, measParamAdjErrVarId, 'resolution', measParam.resolution);
               end
            else
               netcdf.putAtt(fCdf, measParamAdjErrVarId, 'resolution', resNominal);
            end
            if (~isempty(resComment))
               netcdf.putAtt(fCdf, measParamAdjErrVarId, 'comment_on_resolution', resComment);
            end
         end
      end
   end

   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   % cycle information from the float
   % N_CYCLE variables

   juldDescentStartVarId = netcdf.defVar(fCdf, 'JULD_DESCENT_START', 'NC_DOUBLE', nCycleDimId);
   netcdf.putAtt(fCdf, juldDescentStartVarId, 'long_name', 'Descent start date of the cycle');
   netcdf.putAtt(fCdf, juldDescentStartVarId, 'standard_name', 'time');
   netcdf.putAtt(fCdf, juldDescentStartVarId, 'units', 'days since 1950-01-01 00:00:00 UTC');
   netcdf.putAtt(fCdf, juldDescentStartVarId, 'conventions', 'Relative julian days with decimal part (as parts of day)');
   [resNominal, ~] = get_param_comment_on_resolution('JULD_DESCENT_START', a_decoderId);
   netcdf.putAtt(fCdf, juldDescentStartVarId, 'resolution', resNominal);
   netcdf.putAtt(fCdf, juldDescentStartVarId, '_FillValue', double(999999));

   juldDescentStartStatusVarId = netcdf.defVar(fCdf, 'JULD_DESCENT_START_STATUS', 'NC_CHAR', nCycleDimId);
   netcdf.putAtt(fCdf, juldDescentStartStatusVarId, 'long_name', 'Status of descent start date of the cycle');
   netcdf.putAtt(fCdf, juldDescentStartStatusVarId, 'conventions', 'Argo reference table 19');
   netcdf.putAtt(fCdf, juldDescentStartStatusVarId, '_FillValue', ' ');

   juldFirstStabilizationVarId = netcdf.defVar(fCdf, 'JULD_FIRST_STABILIZATION', 'NC_DOUBLE', nCycleDimId);
   netcdf.putAtt(fCdf, juldFirstStabilizationVarId, 'long_name', 'Time when a float first becomes water-neutral');
   netcdf.putAtt(fCdf, juldFirstStabilizationVarId, 'standard_name', 'time');
   netcdf.putAtt(fCdf, juldFirstStabilizationVarId, 'units', 'days since 1950-01-01 00:00:00 UTC');
   netcdf.putAtt(fCdf, juldFirstStabilizationVarId, 'conventions', 'Relative julian days with decimal part (as parts of day)');
   [resNominal, ~] = get_param_comment_on_resolution('JULD_FIRST_STABILIZATION', a_decoderId);
   netcdf.putAtt(fCdf, juldFirstStabilizationVarId, 'resolution', resNominal);
   netcdf.putAtt(fCdf, juldFirstStabilizationVarId, '_FillValue', double(999999));

   juldFirstStabilizationStatusVarId = netcdf.defVar(fCdf, 'JULD_FIRST_STABILIZATION_STATUS', 'NC_CHAR', nCycleDimId);
   netcdf.putAtt(fCdf, juldFirstStabilizationStatusVarId, 'long_name', 'Status of time when a float first becomes water-neutral');
   netcdf.putAtt(fCdf, juldFirstStabilizationStatusVarId, 'conventions', 'Argo reference table 19');
   netcdf.putAtt(fCdf, juldFirstStabilizationStatusVarId, '_FillValue', ' ');

   juldDescentEndVarId = netcdf.defVar(fCdf, 'JULD_DESCENT_END', 'NC_DOUBLE', nCycleDimId);
   netcdf.putAtt(fCdf, juldDescentEndVarId, 'long_name', 'Descent end date of the cycle');
   netcdf.putAtt(fCdf, juldDescentEndVarId, 'standard_name', 'time');
   netcdf.putAtt(fCdf, juldDescentEndVarId, 'units', 'days since 1950-01-01 00:00:00 UTC');
   netcdf.putAtt(fCdf, juldDescentEndVarId, 'conventions', 'Relative julian days with decimal part (as parts of day)');
   [resNominal, ~] = get_param_comment_on_resolution('JULD_DESCENT_END', a_decoderId);
   netcdf.putAtt(fCdf, juldDescentEndVarId, 'resolution', resNominal);
   netcdf.putAtt(fCdf, juldDescentEndVarId, '_FillValue', double(999999));

   juldDescentEndStatusVarId = netcdf.defVar(fCdf, 'JULD_DESCENT_END_STATUS', 'NC_CHAR', nCycleDimId);
   netcdf.putAtt(fCdf, juldDescentEndStatusVarId, 'long_name', 'Status of descent end date of the cycle');
   netcdf.putAtt(fCdf, juldDescentEndStatusVarId, 'conventions', 'Argo reference table 19');
   netcdf.putAtt(fCdf, juldDescentEndStatusVarId, '_FillValue', ' ');

   juldParkStartVarId = netcdf.defVar(fCdf, 'JULD_PARK_START', 'NC_DOUBLE', nCycleDimId);
   netcdf.putAtt(fCdf, juldParkStartVarId, 'long_name', 'Drift start date of the cycle');
   netcdf.putAtt(fCdf, juldParkStartVarId, 'standard_name', 'time');
   netcdf.putAtt(fCdf, juldParkStartVarId, 'units', 'days since 1950-01-01 00:00:00 UTC');
   netcdf.putAtt(fCdf, juldParkStartVarId, 'conventions', 'Relative julian days with decimal part (as parts of day)');
   [resNominal, ~] = get_param_comment_on_resolution('JULD_PARK_START', a_decoderId);
   netcdf.putAtt(fCdf, juldParkStartVarId, 'resolution', resNominal);
   netcdf.putAtt(fCdf, juldParkStartVarId, '_FillValue', double(999999));

   juldParkStartStatusVarId = netcdf.defVar(fCdf, 'JULD_PARK_START_STATUS', 'NC_CHAR', nCycleDimId);
   netcdf.putAtt(fCdf, juldParkStartStatusVarId, 'long_name', 'Status of drift start date of the cycle');
   netcdf.putAtt(fCdf, juldParkStartStatusVarId, 'conventions', 'Argo reference table 19');
   netcdf.putAtt(fCdf, juldParkStartStatusVarId, '_FillValue', ' ');

   juldParkEndVarId = netcdf.defVar(fCdf, 'JULD_PARK_END', 'NC_DOUBLE', nCycleDimId);
   netcdf.putAtt(fCdf, juldParkEndVarId, 'long_name', 'Drift end date of the cycle');
   netcdf.putAtt(fCdf, juldParkEndVarId, 'standard_name', 'time');
   netcdf.putAtt(fCdf, juldParkEndVarId, 'units', 'days since 1950-01-01 00:00:00 UTC');
   netcdf.putAtt(fCdf, juldParkEndVarId, 'conventions', 'Relative julian days with decimal part (as parts of day)');
   [resNominal, ~] = get_param_comment_on_resolution('JULD_PARK_END', a_decoderId);
   netcdf.putAtt(fCdf, juldParkEndVarId, 'resolution', resNominal);
   netcdf.putAtt(fCdf, juldParkEndVarId, '_FillValue', double(999999));

   juldParkEndStatusVarId = netcdf.defVar(fCdf, 'JULD_PARK_END_STATUS', 'NC_CHAR', nCycleDimId);
   netcdf.putAtt(fCdf, juldParkEndStatusVarId, 'long_name', 'Status of drift end date of the cycle');
   netcdf.putAtt(fCdf, juldParkEndStatusVarId, 'conventions', 'Argo reference table 19');
   netcdf.putAtt(fCdf, juldParkEndStatusVarId, '_FillValue', ' ');

   juldDeepDescentEndVarId = netcdf.defVar(fCdf, 'JULD_DEEP_DESCENT_END', 'NC_DOUBLE', nCycleDimId);
   netcdf.putAtt(fCdf, juldDeepDescentEndVarId, 'long_name', 'Deep descent end date of the cycle');
   netcdf.putAtt(fCdf, juldDeepDescentEndVarId, 'standard_name', 'time');
   netcdf.putAtt(fCdf, juldDeepDescentEndVarId, 'units', 'days since 1950-01-01 00:00:00 UTC');
   netcdf.putAtt(fCdf, juldDeepDescentEndVarId, 'conventions', 'Relative julian days with decimal part (as parts of day)');
   [resNominal, ~] = get_param_comment_on_resolution('JULD_DEEP_DESCENT_END', a_decoderId);
   netcdf.putAtt(fCdf, juldDeepDescentEndVarId, 'resolution', resNominal);
   netcdf.putAtt(fCdf, juldDeepDescentEndVarId, '_FillValue', double(999999));

   juldDeepDescentEndStatusVarId = netcdf.defVar(fCdf, 'JULD_DEEP_DESCENT_END_STATUS', 'NC_CHAR', nCycleDimId);
   netcdf.putAtt(fCdf, juldDeepDescentEndStatusVarId, 'long_name', 'Status of deep descent end date of the cycle');
   netcdf.putAtt(fCdf, juldDeepDescentEndStatusVarId, 'conventions', 'Argo reference table 19');
   netcdf.putAtt(fCdf, juldDeepDescentEndStatusVarId, '_FillValue', ' ');

   juldDeepParkStartVarId = netcdf.defVar(fCdf, 'JULD_DEEP_PARK_START', 'NC_DOUBLE', nCycleDimId);
   netcdf.putAtt(fCdf, juldDeepParkStartVarId, 'long_name', 'Deep park start date of the cycle');
   netcdf.putAtt(fCdf, juldDeepParkStartVarId, 'standard_name', 'time');
   netcdf.putAtt(fCdf, juldDeepParkStartVarId, 'units', 'days since 1950-01-01 00:00:00 UTC');
   netcdf.putAtt(fCdf, juldDeepParkStartVarId, 'conventions', 'Relative julian days with decimal part (as parts of day)');
   [resNominal, ~] = get_param_comment_on_resolution('JULD_DEEP_PARK_START', a_decoderId);
   netcdf.putAtt(fCdf, juldDeepParkStartVarId, 'resolution', resNominal);
   netcdf.putAtt(fCdf, juldDeepParkStartVarId, '_FillValue', double(999999));

   juldDeepParkStartStatusVarId = netcdf.defVar(fCdf, 'JULD_DEEP_PARK_START_STATUS', 'NC_CHAR', nCycleDimId);
   netcdf.putAtt(fCdf, juldDeepParkStartStatusVarId, 'long_name', 'Status of deep park start date of the cycle');
   netcdf.putAtt(fCdf, juldDeepParkStartStatusVarId, 'conventions', 'Argo reference table 19');
   netcdf.putAtt(fCdf, juldDeepParkStartStatusVarId, '_FillValue', ' ');

   juldAscentStartVarId = netcdf.defVar(fCdf, 'JULD_ASCENT_START', 'NC_DOUBLE', nCycleDimId);
   netcdf.putAtt(fCdf, juldAscentStartVarId, 'long_name', 'Start date of the ascent to the surface');
   netcdf.putAtt(fCdf, juldAscentStartVarId, 'standard_name', 'time');
   netcdf.putAtt(fCdf, juldAscentStartVarId, 'units', 'days since 1950-01-01 00:00:00 UTC');
   netcdf.putAtt(fCdf, juldAscentStartVarId, 'conventions', 'Relative julian days with decimal part (as parts of day)');
   [resNominal, ~] = get_param_comment_on_resolution('JULD_ASCENT_START', a_decoderId);
   netcdf.putAtt(fCdf, juldAscentStartVarId, 'resolution', resNominal);
   netcdf.putAtt(fCdf, juldAscentStartVarId, '_FillValue', double(999999));

   juldAscentStartStatusVarId = netcdf.defVar(fCdf, 'JULD_ASCENT_START_STATUS', 'NC_CHAR', nCycleDimId);
   netcdf.putAtt(fCdf, juldAscentStartStatusVarId, 'long_name', 'Status of start date of the ascent to the surface');
   netcdf.putAtt(fCdf, juldAscentStartStatusVarId, 'conventions', 'Argo reference table 19');
   netcdf.putAtt(fCdf, juldAscentStartStatusVarId, '_FillValue', ' ');

   juldDeepAscentStartVarId = netcdf.defVar(fCdf, 'JULD_DEEP_ASCENT_START', 'NC_DOUBLE', nCycleDimId);
   netcdf.putAtt(fCdf, juldDeepAscentStartVarId, 'long_name', 'Deep ascent start date of the cycle');
   netcdf.putAtt(fCdf, juldDeepAscentStartVarId, 'standard_name', 'time');
   netcdf.putAtt(fCdf, juldDeepAscentStartVarId, 'units', 'days since 1950-01-01 00:00:00 UTC');
   netcdf.putAtt(fCdf, juldDeepAscentStartVarId, 'conventions', 'Relative julian days with decimal part (as parts of day)');
   [resNominal, ~] = get_param_comment_on_resolution('JULD_DEEP_ASCENT_START', a_decoderId);
   netcdf.putAtt(fCdf, juldDeepAscentStartVarId, 'resolution', resNominal);
   netcdf.putAtt(fCdf, juldDeepAscentStartVarId, '_FillValue', double(999999));

   juldDeepAscentStartStatusVarId = netcdf.defVar(fCdf, 'JULD_DEEP_ASCENT_START_STATUS', 'NC_CHAR', nCycleDimId);
   netcdf.putAtt(fCdf, juldDeepAscentStartStatusVarId, 'long_name', 'Status of deep ascent start date of the cycle');
   netcdf.putAtt(fCdf, juldDeepAscentStartStatusVarId, 'conventions', 'Argo reference table 19');
   netcdf.putAtt(fCdf, juldDeepAscentStartStatusVarId, '_FillValue', ' ');

   juldAscentEndVarId = netcdf.defVar(fCdf, 'JULD_ASCENT_END', 'NC_DOUBLE', nCycleDimId);
   netcdf.putAtt(fCdf, juldAscentEndVarId, 'long_name', 'End date of ascent to the surface');
   netcdf.putAtt(fCdf, juldAscentEndVarId, 'standard_name', 'time');
   netcdf.putAtt(fCdf, juldAscentEndVarId, 'units', 'days since 1950-01-01 00:00:00 UTC');
   netcdf.putAtt(fCdf, juldAscentEndVarId, 'conventions', 'Relative julian days with decimal part (as parts of day)');
   [resNominal, ~] = get_param_comment_on_resolution('JULD_ASCENT_END', a_decoderId);
   netcdf.putAtt(fCdf, juldAscentEndVarId, 'resolution', resNominal);
   netcdf.putAtt(fCdf, juldAscentEndVarId, '_FillValue', double(999999));

   juldAscentEndStatusVarId = netcdf.defVar(fCdf, 'JULD_ASCENT_END_STATUS', 'NC_CHAR', nCycleDimId);
   netcdf.putAtt(fCdf, juldAscentEndStatusVarId, 'long_name', 'Status of end date of ascent to the surface');
   netcdf.putAtt(fCdf, juldAscentEndStatusVarId, 'conventions', 'Argo reference table 19');
   netcdf.putAtt(fCdf, juldAscentEndStatusVarId, '_FillValue', ' ');

   juldTransmissionStartVarId = netcdf.defVar(fCdf, 'JULD_TRANSMISSION_START', 'NC_DOUBLE', nCycleDimId);
   netcdf.putAtt(fCdf, juldTransmissionStartVarId, 'long_name', 'Start date of transmission');
   netcdf.putAtt(fCdf, juldTransmissionStartVarId, 'standard_name', 'time');
   netcdf.putAtt(fCdf, juldTransmissionStartVarId, 'units', 'days since 1950-01-01 00:00:00 UTC');
   netcdf.putAtt(fCdf, juldTransmissionStartVarId, 'conventions', 'Relative julian days with decimal part (as parts of day)');
   [resNominal, ~] = get_param_comment_on_resolution('JULD_TRANSMISSION_START', a_decoderId);
   netcdf.putAtt(fCdf, juldTransmissionStartVarId, 'resolution', resNominal);
   netcdf.putAtt(fCdf, juldTransmissionStartVarId, '_FillValue', double(999999));

   juldTransmissionStartStatusVarId = netcdf.defVar(fCdf, 'JULD_TRANSMISSION_START_STATUS', 'NC_CHAR', nCycleDimId);
   netcdf.putAtt(fCdf, juldTransmissionStartStatusVarId, 'long_name', 'Status of start date of transmission');
   netcdf.putAtt(fCdf, juldTransmissionStartStatusVarId, 'conventions', 'Argo reference table 19');
   netcdf.putAtt(fCdf, juldTransmissionStartStatusVarId, '_FillValue', ' ');

   juldFirstMessageVarId = netcdf.defVar(fCdf, 'JULD_FIRST_MESSAGE', 'NC_DOUBLE', nCycleDimId);
   netcdf.putAtt(fCdf, juldFirstMessageVarId, 'long_name', 'Date of earliest float message received');
   netcdf.putAtt(fCdf, juldFirstMessageVarId, 'standard_name', 'time');
   netcdf.putAtt(fCdf, juldFirstMessageVarId, 'units', 'days since 1950-01-01 00:00:00 UTC');
   netcdf.putAtt(fCdf, juldFirstMessageVarId, 'conventions', 'Relative julian days with decimal part (as parts of day)');
   [resNominal, ~] = get_param_comment_on_resolution('JULD_FIRST_MESSAGE', a_decoderId);
   netcdf.putAtt(fCdf, juldFirstMessageVarId, 'resolution', resNominal);
   netcdf.putAtt(fCdf, juldFirstMessageVarId, '_FillValue', double(999999));

   juldFirstMessageStatusVarId = netcdf.defVar(fCdf, 'JULD_FIRST_MESSAGE_STATUS', 'NC_CHAR', nCycleDimId);
   netcdf.putAtt(fCdf, juldFirstMessageStatusVarId, 'long_name', 'Status of date of earliest float message received');
   netcdf.putAtt(fCdf, juldFirstMessageStatusVarId, 'conventions', 'Argo reference table 19');
   netcdf.putAtt(fCdf, juldFirstMessageStatusVarId, '_FillValue', ' ');

   juldFirstLocationVarId = netcdf.defVar(fCdf, 'JULD_FIRST_LOCATION', 'NC_DOUBLE', nCycleDimId);
   netcdf.putAtt(fCdf, juldFirstLocationVarId, 'long_name', 'Date of earliest location');
   netcdf.putAtt(fCdf, juldFirstLocationVarId, 'standard_name', 'time');
   netcdf.putAtt(fCdf, juldFirstLocationVarId, 'units', 'days since 1950-01-01 00:00:00 UTC');
   netcdf.putAtt(fCdf, juldFirstLocationVarId, 'conventions', 'Relative julian days with decimal part (as parts of day)');
   [resNominal, ~] = get_param_comment_on_resolution('JULD_FIRST_LOCATION', a_decoderId);
   netcdf.putAtt(fCdf, juldFirstLocationVarId, 'resolution', resNominal);
   netcdf.putAtt(fCdf, juldFirstLocationVarId, '_FillValue', double(999999));

   juldFirstLocationStatusVarId = netcdf.defVar(fCdf, 'JULD_FIRST_LOCATION_STATUS', 'NC_CHAR', nCycleDimId);
   netcdf.putAtt(fCdf, juldFirstLocationStatusVarId, 'long_name', 'Status of date of earliest location');
   netcdf.putAtt(fCdf, juldFirstLocationStatusVarId, 'conventions', 'Argo reference table 19');
   netcdf.putAtt(fCdf, juldFirstLocationStatusVarId, '_FillValue', ' ');

   juldLastLocationVarId = netcdf.defVar(fCdf, 'JULD_LAST_LOCATION', 'NC_DOUBLE', nCycleDimId);
   netcdf.putAtt(fCdf, juldLastLocationVarId, 'long_name', 'Date of latest location');
   netcdf.putAtt(fCdf, juldLastLocationVarId, 'standard_name', 'time');
   netcdf.putAtt(fCdf, juldLastLocationVarId, 'units', 'days since 1950-01-01 00:00:00 UTC');
   netcdf.putAtt(fCdf, juldLastLocationVarId, 'conventions', 'Relative julian days with decimal part (as parts of day)');
   [resNominal, ~] = get_param_comment_on_resolution('JULD_LAST_LOCATION', a_decoderId);
   netcdf.putAtt(fCdf, juldLastLocationVarId, 'resolution', resNominal);
   netcdf.putAtt(fCdf, juldLastLocationVarId, '_FillValue', double(999999));

   juldLastLocationStatusVarId = netcdf.defVar(fCdf, 'JULD_LAST_LOCATION_STATUS', 'NC_CHAR', nCycleDimId);
   netcdf.putAtt(fCdf, juldLastLocationStatusVarId, 'long_name', 'Status of date of latest location');
   netcdf.putAtt(fCdf, juldLastLocationStatusVarId, 'conventions', 'Argo reference table 19');
   netcdf.putAtt(fCdf, juldLastLocationStatusVarId, '_FillValue', ' ');

   juldLastMessageVarId = netcdf.defVar(fCdf, 'JULD_LAST_MESSAGE', 'NC_DOUBLE', nCycleDimId);
   netcdf.putAtt(fCdf, juldLastMessageVarId, 'long_name', 'Date of latest float message received');
   netcdf.putAtt(fCdf, juldLastMessageVarId, 'standard_name', 'time');
   netcdf.putAtt(fCdf, juldLastMessageVarId, 'units', 'days since 1950-01-01 00:00:00 UTC');
   netcdf.putAtt(fCdf, juldLastMessageVarId, 'conventions', 'Relative julian days with decimal part (as parts of day)');
   [resNominal, ~] = get_param_comment_on_resolution('JULD_LAST_MESSAGE', a_decoderId);
   netcdf.putAtt(fCdf, juldLastMessageVarId, 'resolution', resNominal);
   netcdf.putAtt(fCdf, juldLastMessageVarId, '_FillValue', double(999999));

   juldLastMessageStatusVarId = netcdf.defVar(fCdf, 'JULD_LAST_MESSAGE_STATUS', 'NC_CHAR', nCycleDimId);
   netcdf.putAtt(fCdf, juldLastMessageStatusVarId, 'long_name', 'Status of date of latest float message received');
   netcdf.putAtt(fCdf, juldLastMessageStatusVarId, 'conventions', 'Argo reference table 19');
   netcdf.putAtt(fCdf, juldLastMessageStatusVarId, '_FillValue', ' ');

   juldTransmissionEndVarId = netcdf.defVar(fCdf, 'JULD_TRANSMISSION_END', 'NC_DOUBLE', nCycleDimId);
   netcdf.putAtt(fCdf, juldTransmissionEndVarId, 'long_name', 'Transmission end date');
   netcdf.putAtt(fCdf, juldTransmissionEndVarId, 'standard_name', 'time');
   netcdf.putAtt(fCdf, juldTransmissionEndVarId, 'units', 'days since 1950-01-01 00:00:00 UTC');
   netcdf.putAtt(fCdf, juldTransmissionEndVarId, 'conventions', 'Relative julian days with decimal part (as parts of day)');
   [resNominal, ~] = get_param_comment_on_resolution('JULD_TRANSMISSION_END', a_decoderId);
   netcdf.putAtt(fCdf, juldTransmissionEndVarId, 'resolution', resNominal);
   netcdf.putAtt(fCdf, juldTransmissionEndVarId, '_FillValue', double(999999));

   juldTransmissionEndStatusVarId = netcdf.defVar(fCdf, 'JULD_TRANSMISSION_END_STATUS', 'NC_CHAR', nCycleDimId);
   netcdf.putAtt(fCdf, juldTransmissionEndStatusVarId, 'long_name', 'Status of transmission end date');
   netcdf.putAtt(fCdf, juldTransmissionEndStatusVarId, 'conventions', 'Argo reference table 19');
   netcdf.putAtt(fCdf, juldTransmissionEndStatusVarId, '_FillValue', ' ');

   clockOffsetVarId = netcdf.defVar(fCdf, 'CLOCK_OFFSET', 'NC_DOUBLE', nCycleDimId);
   netcdf.putAtt(fCdf, clockOffsetVarId, 'long_name', 'Time of float clock drift');
   netcdf.putAtt(fCdf, clockOffsetVarId, 'units', 'days');
   netcdf.putAtt(fCdf, clockOffsetVarId, 'conventions', 'Days with decimal part (as parts of day)');
   netcdf.putAtt(fCdf, clockOffsetVarId, '_FillValue', double(999999));

   groundedVarId = netcdf.defVar(fCdf, 'GROUNDED', 'NC_CHAR', nCycleDimId);
   netcdf.putAtt(fCdf, groundedVarId, 'long_name', 'Did the profiler touch the ground for that cycle?');
   netcdf.putAtt(fCdf, groundedVarId, 'conventions', 'Argo reference table 20');
   netcdf.putAtt(fCdf, groundedVarId, '_FillValue', ' ');

   rPPVarId = netcdf.defVar(fCdf, 'REPRESENTATIVE_PARK_PRESSURE', 'NC_FLOAT', nCycleDimId);
   netcdf.putAtt(fCdf, rPPVarId, 'long_name', 'Best pressure value during park phase');
   netcdf.putAtt(fCdf, rPPVarId, 'units', 'decibar');
   netcdf.putAtt(fCdf, rPPVarId, '_FillValue', single(99999));

   rPPStatusVarId = netcdf.defVar(fCdf, 'REPRESENTATIVE_PARK_PRESSURE_STATUS', 'NC_CHAR', nCycleDimId);
   netcdf.putAtt(fCdf, rPPStatusVarId, 'long_name', 'Status of best pressure value during park phase');
   netcdf.putAtt(fCdf, rPPStatusVarId, 'conventions', 'Argo reference table 21');
   netcdf.putAtt(fCdf, rPPStatusVarId, '_FillValue', ' ');

   configMissionNumberVarId = netcdf.defVar(fCdf, 'CONFIG_MISSION_NUMBER', 'NC_INT', nCycleDimId);
   netcdf.putAtt(fCdf, configMissionNumberVarId, 'long_name', 'Unique number denoting the missions performed by the float');
   netcdf.putAtt(fCdf, configMissionNumberVarId, 'conventions', '1...N, 1 : first complete mission');
   netcdf.putAtt(fCdf, configMissionNumberVarId, '_FillValue', int32(99999));

   cycleNumberIndexVarId = netcdf.defVar(fCdf, 'CYCLE_NUMBER_INDEX', 'NC_INT', nCycleDimId);
   netcdf.putAtt(fCdf, cycleNumberIndexVarId, 'long_name', 'Cycle number that corresponds to the current index');
   netcdf.putAtt(fCdf, cycleNumberIndexVarId, 'conventions', '0...N, 0 : launch cycle, 1 : first complete cycle');
   netcdf.putAtt(fCdf, cycleNumberIndexVarId, '_FillValue', int32(99999));

   cycleNumberIndexAdjustedVarId = netcdf.defVar(fCdf, 'CYCLE_NUMBER_INDEX_ADJUSTED', 'NC_INT', nCycleDimId);
   netcdf.putAtt(fCdf, cycleNumberIndexAdjustedVarId, 'long_name', 'Adjusted cycle number that corresponds to the current index');
   netcdf.putAtt(fCdf, cycleNumberIndexAdjustedVarId, 'conventions', '0...N, 0 : launch cycle, 1 : first complete cycle');
   netcdf.putAtt(fCdf, cycleNumberIndexAdjustedVarId, '_FillValue', int32(99999));

   dataModeVarId = netcdf.defVar(fCdf, 'DATA_MODE', 'NC_CHAR', nCycleDimId);
   netcdf.putAtt(fCdf, dataModeVarId, 'long_name', 'Delayed mode or real time data');
   netcdf.putAtt(fCdf, dataModeVarId, 'conventions', 'R : real time; D : delayed mode; A : real time with adjustment');
   netcdf.putAtt(fCdf, dataModeVarId, '_FillValue', ' ');

   % scientific calibration information
   scientificCalibParameterVarId = netcdf.defVar(fCdf, 'SCIENTIFIC_CALIB_PARAMETER', 'NC_CHAR', fliplr([nCalibParamDimId nParamDimId string64DimId]));
   netcdf.putAtt(fCdf, scientificCalibParameterVarId, 'long_name', 'List of parameters with calibration information');
   netcdf.putAtt(fCdf, scientificCalibParameterVarId, 'conventions', 'Argo reference table 3');
   netcdf.putAtt(fCdf, scientificCalibParameterVarId, '_FillValue', ' ');

   scientificCalibEquationVarId = netcdf.defVar(fCdf, 'SCIENTIFIC_CALIB_EQUATION', 'NC_CHAR', fliplr([nCalibParamDimId nParamDimId string256DimId]));
   netcdf.putAtt(fCdf, scientificCalibEquationVarId, 'long_name', 'Calibration equation for this parameter');
   netcdf.putAtt(fCdf, scientificCalibEquationVarId, '_FillValue', ' ');

   scientificCalibCoefficientVarId = netcdf.defVar(fCdf, 'SCIENTIFIC_CALIB_COEFFICIENT', 'NC_CHAR', fliplr([nCalibParamDimId nParamDimId string256DimId]));
   netcdf.putAtt(fCdf, scientificCalibCoefficientVarId, 'long_name', 'Calibration coefficients for this equation');
   netcdf.putAtt(fCdf, scientificCalibCoefficientVarId, '_FillValue', ' ');

   scientificCalibCommentVarId = netcdf.defVar(fCdf, 'SCIENTIFIC_CALIB_COMMENT', 'NC_CHAR', fliplr([nCalibParamDimId nParamDimId string256DimId]));
   netcdf.putAtt(fCdf, scientificCalibCommentVarId, 'long_name', 'Comment applying to this parameter calibration');
   netcdf.putAtt(fCdf, scientificCalibCommentVarId, '_FillValue', ' ');

   scientificCalibDateVarId = netcdf.defVar(fCdf, 'SCIENTIFIC_CALIB_DATE', 'NC_CHAR', fliplr([nCalibParamDimId nParamDimId dateTimeDimId]));
   netcdf.putAtt(fCdf, scientificCalibDateVarId, 'long_name', 'Date of calibration');
   netcdf.putAtt(fCdf, scientificCalibDateVarId, 'conventions', 'YYYYMMDDHHMISS');
   netcdf.putAtt(fCdf, scientificCalibDateVarId, '_FillValue', ' ');

   % JULD calibration information
   juldCalibEquationVarId = netcdf.defVar(fCdf, 'JULD_CALIB_EQUATION', 'NC_CHAR', fliplr([nCalibJuldDimId string256DimId]));
   netcdf.putAtt(fCdf, juldCalibEquationVarId, 'long_name', 'Calibration equation for JULD');
   netcdf.putAtt(fCdf, juldCalibEquationVarId, '_FillValue', ' ');

   juldCalibCoefficientVarId = netcdf.defVar(fCdf, 'JULD_CALIB_COEFFICIENT', 'NC_CHAR', fliplr([nCalibJuldDimId string256DimId]));
   netcdf.putAtt(fCdf, juldCalibCoefficientVarId, 'long_name', 'Calibration coefficients for JULD equation');
   netcdf.putAtt(fCdf, juldCalibCoefficientVarId, '_FillValue', ' ');

   juldCalibCommentVarId = netcdf.defVar(fCdf, 'JULD_CALIB_COMMENT', 'NC_CHAR', fliplr([nCalibJuldDimId string256DimId]));
   netcdf.putAtt(fCdf, juldCalibCommentVarId, 'long_name', 'Comment applying to JULD calibration');
   netcdf.putAtt(fCdf, juldCalibCommentVarId, '_FillValue', ' ');

   juldCalibDateVarId = netcdf.defVar(fCdf, 'JULD_CALIB_DATE', 'NC_CHAR', fliplr([nCalibJuldDimId dateTimeDimId]));
   netcdf.putAtt(fCdf, juldCalibDateVarId, 'long_name', 'Date of JULD calibration');
   netcdf.putAtt(fCdf, juldCalibDateVarId, 'conventions', 'YYYYMMDDHHMISS');
   netcdf.putAtt(fCdf, juldCalibDateVarId, '_FillValue', ' ');

   % history information
   historyInstitutionVarId = netcdf.defVar(fCdf, 'HISTORY_INSTITUTION', 'NC_CHAR', fliplr([nHistoryDimId string4DimId]));
   netcdf.putAtt(fCdf, historyInstitutionVarId, 'long_name', 'Institution which performed action');
   netcdf.putAtt(fCdf, historyInstitutionVarId, 'conventions', 'Argo reference table 4');
   netcdf.putAtt(fCdf, historyInstitutionVarId, '_FillValue', ' ');

   historyStepVarId = netcdf.defVar(fCdf, 'HISTORY_STEP', 'NC_CHAR', fliplr([nHistoryDimId string4DimId]));
   netcdf.putAtt(fCdf, historyStepVarId, 'long_name', 'Step in data processing');
   netcdf.putAtt(fCdf, historyStepVarId, 'conventions', 'Argo reference table 12');
   netcdf.putAtt(fCdf, historyStepVarId, '_FillValue', ' ');

   historySoftwareVarId = netcdf.defVar(fCdf, 'HISTORY_SOFTWARE', 'NC_CHAR', fliplr([nHistoryDimId string4DimId]));
   netcdf.putAtt(fCdf, historySoftwareVarId, 'long_name', 'Name of software which performed action');
   netcdf.putAtt(fCdf, historySoftwareVarId, 'conventions', 'Institution dependent');
   netcdf.putAtt(fCdf, historySoftwareVarId, '_FillValue', ' ');

   historySoftwareReleaseVarId = netcdf.defVar(fCdf, 'HISTORY_SOFTWARE_RELEASE', 'NC_CHAR', fliplr([nHistoryDimId string4DimId]));
   netcdf.putAtt(fCdf, historySoftwareReleaseVarId, 'long_name', 'Version/release of software which performed action');
   netcdf.putAtt(fCdf, historySoftwareReleaseVarId, 'conventions', 'Institution dependent');
   netcdf.putAtt(fCdf, historySoftwareReleaseVarId, '_FillValue', ' ');

   historyReferenceVarId = netcdf.defVar(fCdf, 'HISTORY_REFERENCE', 'NC_CHAR', fliplr([nHistoryDimId string64DimId]));
   netcdf.putAtt(fCdf, historyReferenceVarId, 'long_name', 'Reference of database');
   netcdf.putAtt(fCdf, historyReferenceVarId, 'conventions', 'Institution dependent');
   netcdf.putAtt(fCdf, historyReferenceVarId, '_FillValue', ' ');

   historyDateVarId = netcdf.defVar(fCdf, 'HISTORY_DATE', 'NC_CHAR', fliplr([nHistoryDimId dateTimeDimId]));
   netcdf.putAtt(fCdf, historyDateVarId, 'long_name', 'Date the history record was created');
   netcdf.putAtt(fCdf, historyDateVarId, 'conventions', 'YYYYMMDDHHMISS');
   netcdf.putAtt(fCdf, historyDateVarId, '_FillValue', ' ');

   historyActionVarId = netcdf.defVar(fCdf, 'HISTORY_ACTION', 'NC_CHAR', fliplr([nHistoryDimId string4DimId]));
   netcdf.putAtt(fCdf, historyActionVarId, 'long_name', 'Action performed on data');
   netcdf.putAtt(fCdf, historyActionVarId, 'conventions', 'Argo reference table 7');
   netcdf.putAtt(fCdf, historyActionVarId, '_FillValue', ' ');

   historyParameterVarId = netcdf.defVar(fCdf, 'HISTORY_PARAMETER', 'NC_CHAR', fliplr([nHistoryDimId string64DimId]));
   netcdf.putAtt(fCdf, historyParameterVarId, 'long_name', 'Parameter action is performed on');
   netcdf.putAtt(fCdf, historyParameterVarId, 'conventions', 'Argo reference table 3');
   netcdf.putAtt(fCdf, historyParameterVarId, '_FillValue', ' ');

   if (doubleTypeInFile == 0)
      historyPreviousValueVarId = netcdf.defVar(fCdf, 'HISTORY_PREVIOUS_VALUE', 'NC_FLOAT', nHistoryDimId);
      netcdf.putAtt(fCdf, historyPreviousValueVarId, 'long_name', 'Parameter/Flag previous value before action');
      netcdf.putAtt(fCdf, historyPreviousValueVarId, '_FillValue', single(99999));
   else
      historyPreviousValueVarId = netcdf.defVar(fCdf, 'HISTORY_PREVIOUS_VALUE', 'NC_DOUBLE', nHistoryDimId);
      netcdf.putAtt(fCdf, historyPreviousValueVarId, 'long_name', 'Parameter/Flag previous value before action');
      netcdf.putAtt(fCdf, historyPreviousValueVarId, '_FillValue', double(99999));
   end

   historyIndexDimensionVarId = netcdf.defVar(fCdf, 'HISTORY_INDEX_DIMENSION', 'NC_CHAR', nHistoryDimId);
   netcdf.putAtt(fCdf, historyIndexDimensionVarId, 'long_name', 'Name of dimension to which HISTORY_START_INDEX and HISTORY_STOP_INDEX correspond');
   netcdf.putAtt(fCdf, historyIndexDimensionVarId, 'conventions', 'C: N_CYCLE, M: N_MEASUREMENT');
   netcdf.putAtt(fCdf, historyIndexDimensionVarId, '_FillValue', ' ');

   historyStartIndexVarId = netcdf.defVar(fCdf, 'HISTORY_START_INDEX', 'NC_INT', nHistoryDimId);
   netcdf.putAtt(fCdf, historyStartIndexVarId, 'long_name', 'Start index action applied on');
   netcdf.putAtt(fCdf, historyStartIndexVarId, '_FillValue', int32(99999));

   historyStopIndexVarId = netcdf.defVar(fCdf, 'HISTORY_STOP_INDEX', 'NC_INT', nHistoryDimId);
   netcdf.putAtt(fCdf, historyStopIndexVarId, 'long_name', 'Stop index action applied on');
   netcdf.putAtt(fCdf, historyStopIndexVarId, '_FillValue', int32(99999));

   historyQcTestVarId = netcdf.defVar(fCdf, 'HISTORY_QCTEST', 'NC_CHAR', fliplr([nHistoryDimId string16DimId]));
   netcdf.putAtt(fCdf, historyQcTestVarId, 'long_name', 'Documentation of tests performed, tests failed (in hex form)');
   netcdf.putAtt(fCdf, historyQcTestVarId, 'conventions', 'Write tests performed when ACTION=QCP$; tests failed when ACTION=QCF$');
   netcdf.putAtt(fCdf, historyQcTestVarId, '_FillValue', ' ');

   % set deflate mechanism to selected parameters
   if (g_decArgo_netCDF4FlagForTraj)

      % estimate default chunk size
      if (isnan(g_decArgo_defaultChunkSize))
         if (g_decArgo_realtimeFlag == 1)
            tmpDirPathName= g_decArgo_ncTempDir;
         else
            tmpDirPathName = outputDirName;
         end
         g_decArgo_defaultChunkSize = estimate_default_chunk_size(tmpDirPathName, 'tmp');
      end

      % list of dimensions to deflate
      deflateDimIdList = [nMeasurementDimId nCycleDimId nCalibParamDimId nHistoryDimId];

      % assign a deflate function to the variables indexed by dimensions of the
      % deflateDimList
      fCdf = set_deflate_to_vars(fCdf, deflateDimIdList, ...
         g_decArgo_netCDFDeflateLevel, g_decArgo_defaultChunkSize, tmpNcPathFileName);
   end
   
   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   % DEFINE MODE END
   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

   if (VERBOSE_MODE == 2)
      fprintf('STOP DEFINE MODE\n');
   end

   netcdf.endDef(fCdf);

   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   % general information on the trajectory file

   valueStr = 'Argo trajectory';
   netcdf.putVar(fCdf, dataTypeVarId, 0, length(valueStr), valueStr);

   valueStr = '3.2';
   netcdf.putVar(fCdf, formatVersionVarId, 0, length(valueStr), valueStr);

   valueStr = '1.2';
   netcdf.putVar(fCdf, handbookVersionVarId, 0, length(valueStr), valueStr);

   netcdf.putVar(fCdf, referenceDateTimeVarId, '19500101000000');

   if (isempty(ncCreationDate))
      netcdf.putVar(fCdf, dateCreationVarId, currentDate);
   else
      netcdf.putVar(fCdf, dateCreationVarId, ncCreationDate);
   end

   netcdf.putVar(fCdf, dateUpdateVarId, currentDate);

   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   % general information on the float

   valueStr = sprintf('%d', g_decArgo_floatNum);
   netcdf.putVar(fCdf, platformNumberVarId, 0, length(valueStr), valueStr);

   valueStr = ' ';
   idVal = find(strcmp('PROJECT_NAME', a_metaDataFromJson) == 1);
   if (~isempty(idVal))
      valueStr = char(a_metaDataFromJson{idVal+1});
   end
   netcdf.putVar(fCdf, projectNameVarId, 0, length(valueStr), valueStr);

   valueStr = ' ';
   idVal = find(strcmp('PI_NAME', a_metaDataFromJson) == 1);
   if (~isempty(idVal))
      valueStr = char(a_metaDataFromJson{idVal+1});
   end
   netcdf.putVar(fCdf, piNameVarId, 0, length(valueStr), valueStr);

   % add trajectory parameters
   for idParam = 1:length(measUniqueParamName)
      valueStr = measUniqueParamName{idParam};

      if (length(valueStr) > paramNameLength)
         fprintf('ERROR: Float #%d : NetCDF variable name %s too long (> %d) - name truncated\n', ...
            g_decArgo_floatNum, valueStr, paramNameLength);
         valueStr = valueStr(1:paramNameLength);
      end

      netcdf.putVar(fCdf, trajectoryParametersVarId, ...
         fliplr([idParam-1  0]), fliplr([1 length(valueStr)]), valueStr');
   end

   valueStr = ' ';
   idVal = find(strcmp('DATA_CENTRE', a_metaDataFromJson) == 1);
   if (~isempty(idVal))
      valueStr = char(a_metaDataFromJson{idVal+1});
   end
   netcdf.putVar(fCdf, dataCentreVarId, 0, length(valueStr), valueStr);

   valueStr = '1A';
   netcdf.putVar(fCdf, dataStateIndicatorVarId, 0, length(valueStr), valueStr);

   valueStr = get_platform_type(a_decoderId);
   valueStr = [valueStr blanks(32-length(valueStr))];
   netcdf.putVar(fCdf, platformTypeVarId, 0, length(valueStr), valueStr);

   valueStr = ' ';
   idVal = find(strcmp('FLOAT_SERIAL_NO', a_metaDataFromJson) == 1);
   if (~isempty(idVal))
      valueStr = char(a_metaDataFromJson{idVal+1});
   end
   netcdf.putVar(fCdf, floatSerialNoVarId, 0, length(valueStr), valueStr);

   valueStr = ' ';
   idVal = find(strcmp('FIRMWARE_VERSION', a_metaDataFromJson) == 1);
   if (~isempty(idVal))
      valueStr = char(a_metaDataFromJson{idVal+1});
   end
   netcdf.putVar(fCdf, firmwareVersionVarId, 0, length(valueStr), valueStr);

   valueStr = get_wmo_instrument_type(a_decoderId);
   netcdf.putVar(fCdf, wmoInstTypeVarId, 0, length(valueStr), valueStr);

   valueStr = get_positioning_system(a_decoderId);
   netcdf.putVar(fCdf, positioningSystemVarId, 0, length(valueStr), valueStr);

   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   % copy existing history information

   if (~isempty(histoToCopyListId))
      histoInstitution = histoInstitution(:, histoToCopyListId);
      histoStep = histoStep(:, histoToCopyListId);
      histoSoftware = histoSoftware(:, histoToCopyListId);
      histoSoftwareRelease = histoSoftwareRelease(:, histoToCopyListId);
      histoReference = histoReference(:, histoToCopyListId);
      histoDate = histoDate(:, histoToCopyListId);
      histoAction = histoAction(:, histoToCopyListId);
      histoParameter = histoParameter(:, histoToCopyListId);
      histoQcTest = histoQcTest(:, histoToCopyListId);

      histoPreviousValue = histoPreviousValue(histoToCopyListId);
      histoIndexDimension = histoIndexDimension(histoToCopyListId);
      histoStartIndex = histoStartIndex(histoToCopyListId);
      histoStopIndex = histoStopIndex(histoToCopyListId);

      netcdf.putVar(fCdf, historyInstitutionVarId, ...
         fliplr([0 0]), fliplr([size(histoInstitution, 2) size(histoInstitution, 1)]), histoInstitution);
      netcdf.putVar(fCdf, historyStepVarId, ...
         fliplr([0 0]), fliplr([size(histoStep, 2) size(histoStep, 1)]), histoStep);
      netcdf.putVar(fCdf, historySoftwareVarId, ...
         fliplr([0 0]), fliplr([size(histoSoftware, 2) size(histoSoftware, 1)]), histoSoftware);
      netcdf.putVar(fCdf, historySoftwareReleaseVarId, ...
         fliplr([0 0]), fliplr([size(histoSoftwareRelease, 2) size(histoSoftwareRelease, 1)]), histoSoftwareRelease);
      netcdf.putVar(fCdf, historyReferenceVarId, ...
         fliplr([0 0]), fliplr([size(histoReference, 2) size(histoReference, 1)]), histoReference);
      netcdf.putVar(fCdf, historyDateVarId, ...
         fliplr([0 0]), fliplr([size(histoDate, 2) size(histoDate, 1)]), histoDate);
      netcdf.putVar(fCdf, historyActionVarId, ...
         fliplr([0 0]), fliplr([size(histoAction, 2) size(histoAction, 1)]), histoAction);
      netcdf.putVar(fCdf, historyParameterVarId, ...
         fliplr([0 0]), fliplr([size(histoParameter, 2) size(histoParameter, 1)]), histoParameter);
      netcdf.putVar(fCdf, historyQcTestVarId, ...
         fliplr([0 0]), fliplr([size(histoQcTest, 2) size(histoQcTest, 1)]), histoQcTest);

      netcdf.putVar(fCdf, historyPreviousValueVarId, ...
         0, length(histoPreviousValue), histoPreviousValue);
      netcdf.putVar(fCdf, historyIndexDimensionVarId, ...
         0, length(histoIndexDimension), histoIndexDimension);
      netcdf.putVar(fCdf, historyStartIndexVarId, ...
         0, length(histoStartIndex), histoStartIndex);
      netcdf.putVar(fCdf, historyStopIndexVarId, ...
         0, length(histoStopIndex), histoStopIndex);
   else
      if (length(ncCycleNumberIndex) > length(cycles))
         fprintf('WARNING: Float #%d : N_CYCLE=%d in existing file, N_CYCLE=%d in updated file - history information not copied when updating file %s\n', ...
            g_decArgo_floatNum, length(ncCycleNumberIndex), length(cycles), ncPathFileName);
      end
   end

   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   % fill N_MEASUREMENT data

   % create the list of all possible N_MEASUREMENT variables
   % (except TRAJECTORY_PARAMETER_DATA_MODE which has two dimensions)

   varNameList = [ ...
      {'CYCLE_NUMBER'} ...
      {'CYCLE_NUMBER_ADJUSTED'} ... %%%%%%%%%%%%%%
      {'MEASUREMENT_CODE'} ...
      {'JULD'} ...
      {'JULD_STATUS'} ...
      {'JULD_QC'} ...
      {'JULD_ADJUSTED'} ...
      {'JULD_ADJUSTED_STATUS'} ...
      {'JULD_ADJUSTED_QC'} ...
      {'JULD_DATA_MODE'} ... %%%%%%%%%%%%%%
      {'LATITUDE'} ...
      {'LONGITUDE'} ...
      {'POSITION_ACCURACY'} ...
      {'POSITION_QC'} ...
      {'AXES_ERROR_ELLIPSE_MAJOR'} ...
      {'AXES_ERROR_ELLIPSE_MINOR'} ...
      {'AXES_ERROR_ELLIPSE_ANGLE'} ...
      {'SATELLITE_NAME'} ...
      {'PRES'} ...
      {'TEMP'} ...
      ];
   for idVar = 1:length(measUniqueParamName)
      varNameList = [ varNameList ...
         {measUniqueParamName{idVar}} ...
         {[measUniqueParamName{idVar} '_QC']} ...
         {[measUniqueParamName{idVar} '_ADJUSTED']} ...
         {[measUniqueParamName{idVar} '_ADJUSTED_QC']} ...
         {[measUniqueParamName{idVar} '_ADJUSTED_ERROR']} ...
         ];
   end
   varNameList = unique(varNameList, 'stable');

   % create the list of N_MEASUREMENT variable Ids of the file
   varIdList = [];
   for idVar = 1:length(varNameList)
      if (var_is_present_dec_argo(fCdf, varNameList{idVar}))
         varIdList = [varIdList netcdf.inqVarID(fCdf, varNameList{idVar})];
      end
   end

   % create the list of N_MEASUREMENT variable Ids with sub levels
   varSubLevelsNameList = [];
   for idVar = 1:length(paramSubLevels)
      varSubLevelsNameList = [varSubLevelsNameList ...
         {paramSubLevels{idVar}} ...
         {[paramSubLevels{idVar} '_ADJUSTED']} ...
         {[paramSubLevels{idVar} '_ADJUSTED_ERROR']} ...
         ];
   end
   varSubLevelsNameList = unique(varSubLevelsNameList, 'stable');

   varSubLevelsIdList = [];
   for idVar = 1:length(varSubLevelsNameList)
      if (var_is_present_dec_argo(fCdf, varSubLevelsNameList{idVar}))
         varSubLevelsIdList = [varSubLevelsIdList netcdf.inqVarID(fCdf, varSubLevelsNameList{idVar})];
         varIdList(find(varIdList == varSubLevelsIdList(end))) = [];
      end
   end

   % create the list of N_MEASUREMENT QC variable Ids with sub levels
   varQcSubLevelsNameList = [];
   for idVar = 1:length(paramQcSubLevels)
      varQcSubLevelsNameList = [varQcSubLevelsNameList ...
         {[paramQcSubLevels{idVar} '_QC']} ...
         {[paramQcSubLevels{idVar} '_ADJUSTED_QC']} ...
         ];
   end
   varQcSubLevelsNameList = unique(varQcSubLevelsNameList, 'stable');

   varQcSubLevelsIdList = [];
   for idVar = 1:length(varQcSubLevelsNameList)
      if (var_is_present_dec_argo(fCdf, varQcSubLevelsNameList{idVar}))
         varQcSubLevelsIdList = [varQcSubLevelsIdList netcdf.inqVarID(fCdf, varQcSubLevelsNameList{idVar})];
         varIdList(find(varIdList == varQcSubLevelsIdList(end))) = [];
      end
   end

   % TRAJECTORY_PARAMETER_DATA_MODE variable Id
   trajParamDataModeId = netcdf.inqVarID(fCdf, 'TRAJECTORY_PARAMETER_DATA_MODE');

   [nbDims, nbVars, nbGAtts, unlimId] = netcdf.inq(fCdf);

   measPos = 0;
   for idNM = 1:length(a_tabTrajNMeas)
      nMeas = a_tabTrajNMeas(idNM);

      if (isempty(nMeas.tabMeas))
         continue
      end

      % find the cycle data mode
      adjustedCycle = 0;
      if (~isempty(a_tabTrajNCycle))
         idF = find([a_tabTrajNCycle.cycleNumber] == nMeas.cycleNumber);
         if (~isempty(idF))
            if (any([a_tabTrajNCycle(idF).dataMode] == 'A'))
               adjustedCycle = 1;
            end
         end
      end

      % initialize data variables
      data = repmat({[]}, nbVars, 1);
      for idVar = 0:nbVars-1
         fillValue = netcdf.getAtt(fCdf, idVar, '_FillValue');
         if (ismember(idVar, varIdList))
            data{idVar+1} = repmat(fillValue, 1, length(nMeas.tabMeas));
         elseif (ismember(idVar, varSubLevelsIdList))
            [varName, ~, ~, ~] = netcdf.inqVar(fCdf, idVar);
            if ((length(varName) > 8) && strcmp(varName(end-8:end), '_ADJUSTED'))
               idF = find(strcmp(varName(1:end-9), paramSubLevels));
            elseif ((length(varName) > 14) && strcmp(varName(end-14:end), '_ADJUSTED_ERROR'))
               idF = find(strcmp(varName(1:end-15), paramSubLevels));
            else
               idF = find(strcmp(varName, paramSubLevels));
            end
            data{idVar+1} = repmat(fillValue, dimSubLevels(idF), length(nMeas.tabMeas));
         elseif (ismember(idVar, varQcSubLevelsIdList))
            [varName, ~, ~, ~] = netcdf.inqVar(fCdf, idVar);
            if ((length(varName) > 11) && strcmp(varName(end-11:end), '_ADJUSTED_QC'))
               idF = find(strcmp(varName(1:end-12), paramQcSubLevels));
            elseif ((length(varName) > 2) && strcmp(varName(end-2:end), '_QC'))
               idF = find(strcmp(varName(1:end-3), paramQcSubLevels));
            end
            data{idVar+1} = repmat(fillValue, dimQcSubLevels(idF), length(nMeas.tabMeas));
         elseif (idVar == trajParamDataModeId)
            data{idVar+1} = repmat(fillValue, nbMeasParam+nbMeasAddParam, length(nMeas.tabMeas));
         end
      end

      for idM = 1:length(nMeas.tabMeas)
         meas = nMeas.tabMeas(idM);

         data{cycleNumberVarId+1}(idM) = nMeas.outputCycleNumber;
         data{measurementCodeVarId+1}(idM) = meas.measCode;

         if (~isempty(meas.juld))
            data{juldVarId+1}(idM) = meas.juld;
         end
         if (~isempty(meas.juldStatus))
            data{juldStatusVarId+1}(idM) = meas.juldStatus;
         end
         if (~isempty(meas.juldQc))
            data{juldQcVarId+1}(idM) = meas.juldQc;
         else
            if (~isempty(meas.juld) && (meas.juld ~= netcdf.getAtt(fCdf, juldVarId, '_FillValue')))
               data{juldQcVarId+1}(idM) = g_decArgo_qcStrNoQc;
            end
         end
         if (~isempty(meas.juldAdj))
            data{juldAdjustedVarId+1}(idM) = meas.juldAdj;
         end
         if (~isempty(meas.juldAdjStatus))
            data{juldAdjustedStatusVarId+1}(idM) = meas.juldAdjStatus;
         end
         if (~isempty(meas.juldAdjQc))
            data{juldAdjustedQcVarId+1}(idM) = meas.juldAdjQc;
         else
            if (~isempty(meas.juldAdj) && (meas.juldAdj ~= netcdf.getAtt(fCdf, juldAdjustedVarId, '_FillValue')))
               data{juldAdjustedQcVarId+1}(idM) = g_decArgo_qcStrNoQc;
            end
         end

         % JULD_DATA_MODE
         if (~isempty(meas.juld))
            if (~isempty(meas.juldAdj))
               if (meas.juld ~= g_decArgo_ncDateDef)
                  if (meas.juldAdj ~= g_decArgo_ncDateDef)
                     data{juldDataModeVarId+1}(idM) = 'A';
                  else
                     data{juldDataModeVarId+1}(idM) = 'R';
                  end
               else
                  if (meas.juldAdj ~= g_decArgo_ncDateDef)
                     data{juldDataModeVarId+1}(idM) = 'R';
                  end
               end
            else
               if (meas.juld ~= g_decArgo_ncDateDef)
                  data{juldDataModeVarId+1}(idM) = 'R';
               end
            end
         else
            if (~isempty(meas.juldAdj))
               if (meas.juldAdj ~= g_decArgo_ncDateDef)
                  data{juldDataModeVarId+1}(idM) = 'R';
               end
            end
         end

         if (~isempty(meas.latitude))
            data{latitudeVarId+1}(idM) = meas.latitude;
         end
         if (~isempty(meas.longitude))
            data{longitudeVarId+1}(idM) = meas.longitude;
         end
         if (~isempty(meas.posAccuracy))
            data{positionAccuracyVarId+1}(idM) = meas.posAccuracy;
         end
         if (~isempty(meas.posQc))
            data{positionQcVarId+1}(idM) = meas.posQc;
         else
            if (~isempty(meas.latitude) && (meas.latitude ~= netcdf.getAtt(fCdf, latitudeVarId, '_FillValue')))
               data{positionQcVarId+1}(idM) = g_decArgo_qcStrNoQc;
            end
         end
         if (~isempty(meas.posAxErrEllMajor))
            data{axesErrorEllipseMajorVarId+1}(idM) = meas.posAxErrEllMajor;
         end
         if (~isempty(meas.posAxErrEllMinor))
            data{axesErrorEllipseMinorVarId+1}(idM) = meas.posAxErrEllMinor;
         end
         if (~isempty(meas.posAxErrEllAngle))
            data{axesErrorEllipseAngleVarId+1}(idM) = meas.posAxErrEllAngle;
         end
         if (~isempty(meas.satelliteName))
            data{satelliteNameVarId+1}(idM) = meas.satelliteName;
         end

         % parameters
         measParamList = meas.paramList;
         for idParam = 1:length(measParamList)

            measParam = measParamList(idParam);
            measParamName = measParam.name;
            measParamVarId = netcdf.inqVarID(fCdf, measParamName);

            measParamQcVarId = [];
            measParamQcName = [measParamName '_QC'];
            if (any(strcmp(measParamQcName, paramNameInFileAll)))
               measParamQcVarId = netcdf.inqVarID(fCdf, measParamQcName);
            end

            measParamAdjVarId = [];
            measParamAdjName = [measParamName '_ADJUSTED'];
            if (any(strcmp(measParamAdjName, paramNameInFileAll)))
               measParamAdjVarId = netcdf.inqVarID(fCdf, measParamAdjName);
            end

            measParamAdjQcVarId = [];
            measParamAdjQcName = [measParamName '_ADJUSTED_QC'];
            if (any(strcmp(measParamAdjQcName, paramNameInFileAll)))
               measParamAdjQcVarId = netcdf.inqVarID(fCdf, measParamAdjQcName);
            end

            measParamAdjErrorVarId = [];
            measParamAdjErrorName = [measParamName '_ADJUSTED_ERROR'];
            if (any(strcmp(measParamAdjErrorName, paramNameInFileAll)))
               measParamAdjErrorVarId = netcdf.inqVarID(fCdf, measParamAdjErrorName);
            end

            % determine in which cas we are concerning PARAM and
            % PARAM_QC sublevels
            if (isempty(meas.paramNumberWithSubLevels))
               dimCase = 1; % PARAM and PARAM_QC without sublevels
            else
               if (~any(meas.paramNumberWithSubLevels == idParam))
                  dimCase = 1; % PARAM and PARAM_QC without sublevels
               else
                  if (isempty(meas.paramQcNumberWithSubLevels))
                     dimCase = 2; % PARAM with and PARAM_QC without sublevels
                  else
                     if (~any(meas.paramQcNumberWithSubLevels == idParam))
                        dimCase = 2; % PARAM with and PARAM_QC without sublevels
                     else
                        dimCase = 3; % PARAM and PARAM_QC with sublevels
                     end
                  end
               end
            end

            % note that prof.dataQc can be empty in all cases, it
            % can have been removed by the remove_data_qc function
            % (when not RTQC is applied)
            % in such case we will initialize a new one

            switch (dimCase)
               case 1

                  %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
                  % PARAM and PARAM_QC without sublevels

                  % parameter and QC data
                  paramData = meas.paramData(:, idParam);
                  data{measParamVarId+1}(idM) = paramData;

                  if (~isempty(measParamQcVarId))
                     if (isempty(meas.paramDataQc))
                        paramDataQcStr = repmat(g_decArgo_qcStrDef, size(paramData, 1), 1);
                        paramDataQcStr(paramData ~= measParam.fillValue) = g_decArgo_qcStrNoQc;
                     else
                        paramDataQc = meas.paramDataQc(:, idParam);
                        if (any(paramDataQc ~= g_decArgo_qcDef))
                           paramDataQcStr = repmat(g_decArgo_qcStrDef, length(paramDataQc), 1);
                           idNoDef = find(paramDataQc ~= g_decArgo_qcDef);
                           paramDataQcStr(idNoDef) = num2str(paramDataQc(idNoDef));
                        else
                           paramDataQcStr = repmat(g_decArgo_qcStrDef, size(paramData, 1), 1);
                           paramDataQcStr(paramData ~= measParam.fillValue) = g_decArgo_qcStrNoQc;
                        end
                     end
                     data{measParamQcVarId+1}(idM) = paramDataQcStr;
                  end

                  if (~isempty(meas.paramDataAdj))
                     if (~isempty(measParamAdjVarId))

                        % parameter adjusted and QC data
                        paramAdjData = meas.paramDataAdj(:, idParam);
                        data{measParamAdjVarId+1}(idM) = paramAdjData;

                        if (~isempty(measParamAdjQcVarId))
                           if (isempty(meas.paramDataAdjQc))
                              paramDataAdjQcStr = repmat(g_decArgo_qcStrDef, size(paramAdjData, 1), 1);
                              paramDataAdjQcStr(paramAdjData ~= measParam.fillValue) = g_decArgo_qcStrNoQc;
                           else
                              paramDataAdjQc = meas.paramDataAdjQc(:, idParam);
                              if (any(paramDataAdjQc ~= g_decArgo_qcDef))
                                 paramDataAdjQcStr = repmat(g_decArgo_qcStrDef, length(paramDataAdjQc), 1);
                                 idNoDef = find(paramDataAdjQc ~= g_decArgo_qcDef);
                                 paramDataAdjQcStr(idNoDef) = num2str(paramDataAdjQc(idNoDef));
                              else
                                 paramDataAdjQcStr = repmat(g_decArgo_qcStrDef, size(paramAdjData, 1), 1);
                                 paramDataAdjQcStr(paramAdjData ~= measParam.fillValue) = g_decArgo_qcStrNoQc;
                              end
                           end
                           data{measParamAdjQcVarId+1}(idM) = paramDataAdjQcStr;
                        end
                     end

                     if (~isempty(meas.paramDataAdjError))
                        if (~isempty(measParamAdjErrorVarId))
                           paramAdjErrorData = meas.paramDataAdjError(:, idParam);
                           data{measParamAdjErrorVarId+1}(idM) = paramAdjErrorData;
                        end
                     end
                  end

                  %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

               case 2

                  %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
                  % PARAM with and PARAM_QC without sublevels

                  [~, firstCol, lastCol] = get_param_data_index(meas, measParamName);

                  % parameter and QC data
                  paramData = meas.paramData(:, firstCol:lastCol);
                  data{measParamVarId+1}(1:size(paramData, 2), idM) = paramData';

                  if (~isempty(measParamQcVarId))
                     if (isempty(meas.paramDataQc))
                        paramDataQcStr = repmat(g_decArgo_qcStrDef, size(paramData, 1), 1);
                        for idL = 1: size(paramData, 1)
                           if (~isempty(find(paramData(idL, :) ~= measParam.fillValue, 1)))
                              paramDataQcStr(idL) = g_decArgo_qcStrNoQc;
                           end
                        end
                     else
                        paramDataQc = meas.paramDataQc(:, idParam);
                        if (any(paramDataQc ~= g_decArgo_qcDef))
                           paramDataQcStr = repmat(g_decArgo_qcStrDef, length(paramDataQc), 1);
                           idNoDef = find(paramDataQc ~= g_decArgo_qcDef);
                           paramDataQcStr(idNoDef) = num2str(paramDataQc(idNoDef));
                        else
                           paramDataQcStr = repmat(g_decArgo_qcStrDef, size(paramData, 1), 1);
                           for idL = 1: size(paramData, 1)
                              if (~isempty(find(paramData(idL, :) ~= measParam.fillValue, 1)))
                                 paramDataQcStr(idL) = g_decArgo_qcStrNoQc;
                              end
                           end
                        end
                     end
                     data{measParamQcVarId+1}(idM) = paramDataQcStr;
                  end

                  if (~isempty(meas.paramDataAdj))
                     if (~isempty(measParamAdjVarId))

                        paramAdjData = meas.paramDataAdj(:, firstCol:lastCol);
                        data{measParamAdjVarId+1}(1:size(paramAdjData, 2), idM) = paramAdjData';

                        if (~isempty(measParamAdjQcVarId))
                           if (isempty(meas.paramDataAdjQc))
                              paramDataAdjQcStr = repmat(g_decArgo_qcStrDef, size(paramAdjData, 1), 1);
                              for idL = 1: size(paramAdjData, 1)
                                 if (~isempty(find(paramAdjData(idL, :) ~= measParam.fillValue, 1)))
                                    paramDataAdjQcStr(idL) = g_decArgo_qcStrNoQc;
                                 end
                              end
                           else
                              paramDataAdjQc = meas.paramDataAdjQc(:, idParam);
                              if (any(paramDataAdjQc ~= g_decArgo_qcDef))
                                 paramDataAdjQcStr = repmat(g_decArgo_qcStrDef, length(paramDataAdjQc), 1);
                                 idNoDef = find(paramDataAdjQc ~= g_decArgo_qcDef);
                                 paramDataAdjQcStr(idNoDef) = num2str(paramDataAdjQc(idNoDef));
                              else
                                 paramDataAdjQcStr = repmat(g_decArgo_qcStrDef, size(paramAdjData, 1), 1);
                                 for idL = 1: size(paramAdjData, 1)
                                    if (~isempty(find(paramAdjData(idL, :) ~= measParam.fillValue, 1)))
                                       paramDataAdjQcStr(idL) = g_decArgo_qcStrNoQc;
                                    end
                                 end
                              end
                           end
                           data{measParamAdjQcVarId+1}(idM) = paramDataAdjQcStr;
                        end
                     end

                     if (~isempty(meas.paramDataAdjError))
                        if (~isempty(measParamAdjErrorVarId))
                           paramAdjErrorData = meas.paramDataAdjError(:, firstCol:lastCol);
                           data{measParamAdjErrorVarId+1}(1:size(paramAdjErrorData, 2), idM) = paramAdjErrorData';
                        end
                     end
                  end

                  %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

               case 3

                  %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
                  % PARAM and PARAM_QC with sublevels

                  [~, firstCol, lastCol] = get_param_data_index(meas, measParamName);
                  [~, firstColQc, lastColQc] = get_param_data_qc_index(meas, measParamName);

                  % parameter and QC data
                  paramData = meas.paramData(:, firstCol:lastCol);
                  data{measParamVarId+1}(1:size(paramData, 2), idM) = paramData';

                  if (~isempty(measParamQcVarId))
                     if (isempty(meas.paramDataQc))
                        paramDataQcStr = repmat(g_decArgo_qcStrDef, size(paramData));
                        paramDataQcStr(paramData ~= measParam.fillValue) = g_decArgo_qcStrNoQc;
                     else
                        paramDataQc = meas.paramDataQc(:, firstColQc:lastColQc);

                        paramDataQcStr = repmat(g_decArgo_qcStrDef, size(paramData));
                        if (any(paramDataQc ~= g_decArgo_qcDef))
                           paramDataQcStr(paramDataQc ~= g_decArgo_qcDef) = num2str(paramDataQc(paramDataQc ~= g_decArgo_qcDef));
                        else
                           paramDataQcStr(paramData ~= measParam.fillValue) = g_decArgo_qcStrNoQc;
                        end
                     end
                     data{measParamQcVarId+1}(1:size(paramDataQcStr, 2), idM) = paramDataQcStr';
                  end

                  if (~isempty(meas.paramDataAdj))
                     if (~isempty(measParamAdjVarId))

                        paramAdjData = meas.paramDataAdj(:, firstCol:lastCol);
                        data{measParamAdjVarId+1}(1:size(paramAdjData, 2), idM) = paramAdjData';

                        if (~isempty(measParamAdjQcVarId))
                           if (isempty(meas.paramDataAdjQc))
                              paramDataAdjQcStr = repmat(g_decArgo_qcStrDef, size(paramAdjData));
                              paramDataAdjQcStr(paramAdjData ~= measParam.fillValue) = g_decArgo_qcStrNoQc;
                           else
                              paramDataAdjQc = meas.paramDataAdjQc(:, firstCol:lastCol);

                              paramDataAdjQcStr = repmat(g_decArgo_qcStrDef, size(paramAdjData));
                              if (any(paramDataAdjQc ~= g_decArgo_qcDef))
                                 paramDataAdjQcStr(paramDataAdjQc ~= g_decArgo_qcDef) = num2str(paramDataAdjQc(paramDataAdjQc ~= g_decArgo_qcDef));
                              else
                                 paramDataAdjQcStr(paramAdjData ~= measParam.fillValue) = g_decArgo_qcStrNoQc;
                              end
                           end
                           data{measParamAdjQcVarId+1}(1:size(paramDataAdjQcStr, 2), idM) = paramDataAdjQcStr';
                        end
                     end

                     if (~isempty(meas.paramDataAdjError))
                        if (~isempty(measParamAdjErrorVarId))
                           paramAdjErrorData = meas.paramDataAdjError(:, firstCol:lastCol);
                           data{measParamAdjErrorVarId+1}(1:size(paramAdjErrorData, 2), idM) = paramAdjErrorData';
                        end
                     end
                  end

                  %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

               otherwise
                  fprintf('ERROR: Anomaly in ''%s'' file generation: Case #%d not managed\n', ...
                     ncFileName, dimCase);
            end

            idParamInList = find(strcmp(paramNameInFile, measParamName), 1);
            if (isempty(meas.paramDataMode))
               if (paramData ~= measParam.fillValue)
                  data{trajParamDataModeId+1}(idParamInList, idM) = 'R';
               end
            else
               if (meas.paramDataMode(idParam) == 'A')
                  data{trajParamDataModeId+1}(idParamInList, idM) = 'A';
               else
                  if (paramData ~= measParam.fillValue)
                     data{trajParamDataModeId+1}(idParamInList, idM) = 'R';
                  end
               end
            end
         end
      end

      for idVar= 0:nbVars-1
         if (ismember(idVar, varIdList))
            netcdf.putVar(fCdf, idVar, measPos, length(nMeas.tabMeas), data{idVar+1});
         elseif (ismember(idVar, varSubLevelsIdList) || ismember(idVar, varQcSubLevelsIdList) || (idVar == trajParamDataModeId))
            netcdf.putVar(fCdf, idVar, [0 measPos], size(data{idVar+1}), data{idVar+1});
         end
      end
      measPos = measPos + length(nMeas.tabMeas);
   end

   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   % fill N_CYCLE data

   if (~isempty(cycles))
      for idNC = 1:length(a_tabTrajNCycle)
         nCycle = a_tabTrajNCycle(idNC);

         idC = find(cycles == nCycle.outputCycleNumber);

         if (~isempty(nCycle.juldDescentStart))
            netcdf.putVar(fCdf, juldDescentStartVarId, idC-1, 1, nCycle.juldDescentStart);
            netcdf.putVar(fCdf, juldDescentStartStatusVarId, idC-1, 1, nCycle.juldDescentStartStatus);
         end
         if (~isempty(nCycle.juldFirstStab))
            netcdf.putVar(fCdf, juldFirstStabilizationVarId, idC-1, 1, nCycle.juldFirstStab);
            netcdf.putVar(fCdf, juldFirstStabilizationStatusVarId, idC-1, 1, nCycle.juldFirstStabStatus);
         end
         if (~isempty(nCycle.juldDescentEnd))
            netcdf.putVar(fCdf, juldDescentEndVarId, idC-1, 1, nCycle.juldDescentEnd);
            netcdf.putVar(fCdf, juldDescentEndStatusVarId, idC-1, 1, nCycle.juldDescentEndStatus);
         end
         if (~isempty(nCycle.juldParkStart))
            netcdf.putVar(fCdf, juldParkStartVarId, idC-1, 1, nCycle.juldParkStart);
            netcdf.putVar(fCdf, juldParkStartStatusVarId, idC-1, 1, nCycle.juldParkStartStatus);
         end
         if (~isempty(nCycle.juldParkEnd))
            netcdf.putVar(fCdf, juldParkEndVarId, idC-1, 1, nCycle.juldParkEnd);
            netcdf.putVar(fCdf, juldParkEndStatusVarId, idC-1, 1, nCycle.juldParkEndStatus);
         end
         if (~isempty(nCycle.juldDeepDescentEnd))
            netcdf.putVar(fCdf, juldDeepDescentEndVarId, idC-1, 1, nCycle.juldDeepDescentEnd);
            netcdf.putVar(fCdf, juldDeepDescentEndStatusVarId, idC-1, 1, nCycle.juldDeepDescentEndStatus);
         end
         if (~isempty(nCycle.juldDeepParkStart))
            netcdf.putVar(fCdf, juldDeepParkStartVarId, idC-1, 1, nCycle.juldDeepParkStart);
            netcdf.putVar(fCdf, juldDeepParkStartStatusVarId, idC-1, 1, nCycle.juldDeepParkStartStatus);
         end
         if (~isempty(nCycle.juldAscentStart))
            netcdf.putVar(fCdf, juldAscentStartVarId, idC-1, 1, nCycle.juldAscentStart);
            netcdf.putVar(fCdf, juldAscentStartStatusVarId, idC-1, 1, nCycle.juldAscentStartStatus);
         end
         if (~isempty(nCycle.juldDeepAscentStart))
            netcdf.putVar(fCdf, juldDeepAscentStartVarId, idC-1, 1, nCycle.juldDeepAscentStart);
            netcdf.putVar(fCdf, juldDeepAscentStartStatusVarId, idC-1, 1, nCycle.juldDeepAscentStart);
         end
         if (~isempty(nCycle.juldAscentEnd))
            netcdf.putVar(fCdf, juldAscentEndVarId, idC-1, 1, nCycle.juldAscentEnd);
            netcdf.putVar(fCdf, juldAscentEndStatusVarId, idC-1, 1, nCycle.juldAscentEndStatus);
         end
         if (~isempty(nCycle.juldTransmissionStart))
            netcdf.putVar(fCdf, juldTransmissionStartVarId, idC-1, 1, nCycle.juldTransmissionStart);
            netcdf.putVar(fCdf, juldTransmissionStartStatusVarId, idC-1, 1, nCycle.juldTransmissionStartStatus);
         end
         if (~isempty(nCycle.juldFirstMessage))
            netcdf.putVar(fCdf, juldFirstMessageVarId, idC-1, 1, nCycle.juldFirstMessage);
            netcdf.putVar(fCdf, juldFirstMessageStatusVarId, idC-1, 1, nCycle.juldFirstMessageStatus);
         end
         if (~isempty(nCycle.juldFirstLocation))
            netcdf.putVar(fCdf, juldFirstLocationVarId, idC-1, 1, nCycle.juldFirstLocation);
            netcdf.putVar(fCdf, juldFirstLocationStatusVarId, idC-1, 1, nCycle.juldFirstLocationStatus);
         end
         if (~isempty(nCycle.juldLastLocation))
            netcdf.putVar(fCdf, juldLastLocationVarId, idC-1, 1, nCycle.juldLastLocation);
            netcdf.putVar(fCdf, juldLastLocationStatusVarId, idC-1, 1, nCycle.juldLastLocationStatus);
         end
         if (~isempty(nCycle.juldLastMessage))
            netcdf.putVar(fCdf, juldLastMessageVarId, idC-1, 1, nCycle.juldLastMessage);
            netcdf.putVar(fCdf, juldLastMessageStatusVarId, idC-1, 1, nCycle.juldLastMessageStatus);
         end
         if (~isempty(nCycle.juldTransmissionEnd))
            netcdf.putVar(fCdf, juldTransmissionEndVarId, idC-1, 1, nCycle.juldTransmissionEnd);
            netcdf.putVar(fCdf, juldTransmissionEndStatusVarId, idC-1, 1, nCycle.juldTransmissionEndStatus);
         end
         if (~isempty(nCycle.clockOffset))
            netcdf.putVar(fCdf, clockOffsetVarId, idC-1, 1, nCycle.clockOffset);
         end
         if (~isempty(nCycle.grounded))
            netcdf.putVar(fCdf, groundedVarId, idC-1, 1, nCycle.grounded);
         end
         if (~isempty(nCycle.repParkPres))
            netcdf.putVar(fCdf, rPPVarId, idC-1, 1, nCycle.repParkPres);
         end
         if (~isempty(nCycle.repParkPresStatus))
            netcdf.putVar(fCdf, rPPStatusVarId, idC-1, 1, nCycle.repParkPresStatus);
         end
         if (~isempty(nCycle.outputCycleNumber))
            netcdf.putVar(fCdf, cycleNumberIndexVarId, idC-1, 1, nCycle.outputCycleNumber);
         end
         if (~isempty(nCycle.dataMode))
            netcdf.putVar(fCdf, dataModeVarId, idC-1, 1, nCycle.dataMode);
         end
         if (~isempty(nCycle.configMissionNumber))
            netcdf.putVar(fCdf, configMissionNumberVarId, idC-1, 1, nCycle.configMissionNumber);
         end
      end
   else
      netcdf.putVar(fCdf, dataModeVarId, 0, 1, 'R');
   end

   % history information
   currentHistoId = length(histoToCopyListId);
   value = histoInstitutionMeta;
   netcdf.putVar(fCdf, historyInstitutionVarId, ...
      fliplr([currentHistoId 0]), fliplr([1 length(value)]), value');
   value = 'ARFM';
   netcdf.putVar(fCdf, historyStepVarId, ...
      fliplr([currentHistoId 0]), fliplr([1 length(value)]), value');
   value = 'CODA';
   netcdf.putVar(fCdf, historySoftwareVarId, ...
      fliplr([currentHistoId 0]), fliplr([1 length(value)]), value');
   value = g_decArgo_decoderVersion;
   netcdf.putVar(fCdf, historySoftwareReleaseVarId, ...
      fliplr([currentHistoId 0]), fliplr([1 length(value)]), value');
   value = currentDate;
   netcdf.putVar(fCdf, historyDateVarId, ...
      fliplr([currentHistoId 0]), fliplr([1 length(value)]), value');

   % calibration information

   % fill SCIENTIFIC_CALIB_PARAMETER variable (event if there is no RT adjustments)
   for idParam = 1:length(measUniqueParamName)
      valueStr = measUniqueParamName{idParam};

      if (length(valueStr) > paramNameLength)
         valueStr = valueStr(1:paramNameLength);
      end

      for idCalib = 1:nbCalibParam
         netcdf.putVar(fCdf, scientificCalibParameterVarId, ...
            fliplr([idCalib-1 idParam-1  0]), fliplr([1 1 length(valueStr)]), valueStr');
      end
   end

   % set SCIENTIFIC_CALIB_* variables
   if (~isempty(g_decArgo_paramTrajAdjInfo))
      for idCalib = 1:nbCalibParam

         adjType = g_decArgo_paramTrajAdjInfo{idCalib, 2};
         cyList = g_decArgo_paramTrajAdjInfo{idCalib, 3};
         param = g_decArgo_paramTrajAdjInfo{idCalib, 4};
         equation = g_decArgo_paramTrajAdjInfo{idCalib, 5};
         coefficient = g_decArgo_paramTrajAdjInfo{idCalib, 6};
         comment = g_decArgo_paramTrajAdjInfo{idCalib, 7};
         if (adjType == 1)
            comment = [comment sprintf(' performed on cycles %d to %d.', min(cyList), max(cyList))];
         end
         date = g_decArgo_paramTrajAdjInfo{idCalib, 8};

         idParam = find(strcmp(measUniqueParamName, param));
         if (~isempty(idParam))
            netcdf.putVar(fCdf, scientificCalibEquationVarId, ...
               fliplr([idCalib-1 idParam-1  0]), fliplr([1 1 length(equation)]), equation');
            netcdf.putVar(fCdf, scientificCalibCoefficientVarId, ...
               fliplr([idCalib-1 idParam-1  0]), fliplr([1 1 length(coefficient)]), coefficient');
            if (~isempty(comment))
               netcdf.putVar(fCdf, scientificCalibCommentVarId, ...
                  fliplr([idCalib-1 idParam-1  0]), fliplr([1 1 length(comment)]), comment');
            end
            if (~isempty(date))
               netcdf.putVar(fCdf, scientificCalibDateVarId, ...
                  fliplr([idCalib-1 idParam-1  0]), fliplr([1 1 length(date)]), date');
            end
         end
      end
   end

   % set JULD_CALIB_* variables
   if (~isempty(g_decArgo_juldTrajAdjInfo))
      for idCalib = 1:nbCalibJuld

         adjType = g_decArgo_juldTrajAdjInfo{idCalib, 2};
         cyList = g_decArgo_juldTrajAdjInfo{idCalib, 3};
         param = g_decArgo_juldTrajAdjInfo{idCalib, 4};
         equation = g_decArgo_juldTrajAdjInfo{idCalib, 5};
         coefficient = g_decArgo_juldTrajAdjInfo{idCalib, 6};
         comment = g_decArgo_juldTrajAdjInfo{idCalib, 7};
         if (adjType == 1)
            comment = [comment sprintf(' performed on cycles %d to %d.', min(cyList), max(cyList))];
         end
         date = g_decArgo_juldTrajAdjInfo{idCalib, 8};

         netcdf.putVar(fCdf, juldCalibEquationVarId, ...
            fliplr([idCalib-1 0]), fliplr([1 length(equation)]), equation');
         netcdf.putVar(fCdf, juldCalibCoefficientVarId, ...
            fliplr([idCalib-1 0]), fliplr([1 length(coefficient)]), coefficient');
         if (~isempty(comment))
            netcdf.putVar(fCdf, juldCalibCommentVarId, ...
               fliplr([idCalib-1 0]), fliplr([1 length(comment)]), comment');
         end
         if (~isempty(date))
            netcdf.putVar(fCdf, juldCalibDateVarId, ...
               fliplr([idCalib-1 0]), fliplr([1 length(date)]), date');
         end
      end
   end

   netcdf.close(fCdf);

catch MException
   netcdf.close(fCdf);
   rethrow(MException)
end

if ((g_decArgo_realtimeFlag == 1) || (g_decArgo_delayedModeFlag == 1) || (g_decArgo_applyRtqc == 1))
   g_decArgo_reportStruct.outputTrajFiles = [g_decArgo_reportStruct.outputTrajFiles ...
      {ncPathFileName}];
end
if (g_decArgo_realtimeFlag == 1)
   % store NetCDF files to move
   g_decArgo_filesToMove = [g_decArgo_filesToMove; ...
      [{ncFileName} {tmpNcPathFileName} {ncPathFileName}]];
end

fprintf('... NetCDF TRAJECTORY file created\n');


return
