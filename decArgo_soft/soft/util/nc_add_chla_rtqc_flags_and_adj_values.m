% ------------------------------------------------------------------------------
% Compute RTQC data for CHLA parameter and adjust CHLA data (with physioRatio
% specific coefficients).
%
% SYNTAX :
%   nc_add_chla_rtqc_flags_and_adj_values or nc_add_chla_rtqc_flags_and_adj_values(6900189, 7900118)
%
% INPUT PARAMETERS :
%   varargin : - WMO number of floats to process
%              - if no input parameters, the floats of FLOAT_LIST_FILE_NAME file
%                are processed
%              - if FLOAT_LIST_FILE_NAME = '' the floats of the
%                DIR_INPUT_NC_FILES directory are processed
%
% OUTPUT PARAMETERS :
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   06/02/2026 - RNU - V H1.0: creation
%   06/10/2026 - RNU - V H1.1: 'DATA_MODE' is set to 'A' only if it is not
%                             already set to 'D'.
%   06/11/2026 - RNU - V H1.2: consider the N_PROF dimension while updating the
%                             'DATA_MODE'.
%   06/22/2026 - RNU - V H1.3: retrieve HISTORY information with
%                             HISTORY_INSTITUTION = 'IF' or 'IN'.
%   06/23/2026 - RNU - V H1.4: ERROR msg if N_PROF or N_LEVELS of c-PROF and
%                             b-PROF files are not consistent.
%   06/30/2026 - RNU - V H1.5: bug corrected: to check if Test #63 succeeded, use
%                             qcPassed63, not qcPassed(63).
%   07/01/2026 - RNU - V H1.6: - bug corrected in storing CHLA_ADJUSTED_QC when
%                             Test #63 didn't succeed.
%                             - added Test #19 deepest pressure test to
%                             CHLA_ADJUSTED_QC when Test #63 didn't succeed.
%   07/02/2026 - RNU - V H1.7: if CHLA_FLUORESCENCE is missing, use Test #63
%                             however.
%   08/03/2026 - RNU - V H1.8: added TEST 15: "supplemental sensor exclusion list
%                             test" for CHLA and CHLA_FLUORESCENCE
%   08/10/2026 - RNU - V H1.9: TEST 19 QC values were set whatever the QC values
%                             are (i.e. without "set_qc" function).
% ------------------------------------------------------------------------------
function nc_add_chla_rtqc_flags_and_adj_values(varargin)

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% CONFIGURATION - START
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% only to check or to do the job
DO_IT = 1;

% top directory of the input NetCDF files
DIR_INPUT_NC_FILES = 'C:\Users\jprannou\_DATA\TEST_CHLA_ADJ\E_DAC_IN\';
DIR_INPUT_NC_FILES = 'C:\Users\jprannou\_DATA\TEST_CHLA_ADJ\G_DAC_IN\';
DIR_INPUT_NC_FILES = 'C:\Users\jprannou\_DATA\OUT\nc_output_decArgo\';

% default list of floats to process (should be set to '' if we want to process
% all the floats of the DIR_INPUT_NC_FILES directory)
FLOAT_LIST_FILE_NAME = ''; % process all the floats of the DIR_INPUT_NC_FILES directory
% FLOAT_LIST_FILE_NAME = 'C:\Users\jprannou\_RNU\DecArgo_soft\lists\_tmp.txt';
% FLOAT_LIST_FILE_NAME = 'C:\Users\jprannou\_RNU\DecArgo_soft\lists\__CHLA_floats_in_snapshot_20251008.txt';

% top directory of the output NetCDF files (should be set to '' if we want to
% update the existing files)
% DIR_OUTPUT_NC_FILES = ''; % update existing files
DIR_OUTPUT_NC_FILES = 'C:\Users\jprannou\_DATA\TEST_CHLA_ADJ\E_DAC_OUT\';
DIR_OUTPUT_NC_FILES = 'C:\Users\jprannou\_DATA\TEST_CHLA_ADJ\G_DAC_OUT\';
DIR_OUTPUT_NC_FILES = 'C:\Users\jprannou\_DATA\OUT\TEST_CHLA_ADJ\';

% Global Distribution of the Correction Factor used for CHLA RT adjustment
% CHLA_COR_FACT_FILE = 'C:\Users\jprannou\_RNU\_ressources\CHLA_COR_FACT\fluo_to_chl_physiological_ratio_LUT_20251124.nc';
% CHLA_COR_FACT_FILE = 'C:\Users\jprannou\_RNU\_ressources\CHLA_COR_FACT\fluo_to_chl_physiological_ratio_LUT_2025_newSOCALIGHT3.nc';
CHLA_COR_FACT_FILE = 'C:\Users\jprannou\_RNU\_ressources\CHLA_COR_FACT\fluo_to_chl_physiological_ratio_LUT_20260402.nc';

% exclusion list file
EXCLUSION_LIST_FILE_PATH_NAME = 'C:\Users\jprannou\_RNU\DecArgo_soft\work\ar_exclusionlist.txt';

% directory to store the log file
DIR_LOG_FILE = 'C:\Users\jprannou\_RNU\DecArgo_soft\work\log\';

% directory to store the XML file
DIR_XML_FILE = 'C:\Users\jprannou\_RNU\DecArgo_soft\work\xml\';

% temporary directory
DIR_TMP_FILES = 'C:\Users\jprannou\_RNU\DecArgo_soft\work\tmp_nc_add_chla_rtqc_flags_and_adj_values';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% CONFIGURATION - END
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% program version
global g_copq_addChlaRtqcAndAdjValuesVersion;
g_copq_addChlaRtqcAndAdjValuesVersion = 'H1.9';

% reference decoder version which includes the same operations (i.e. no need to
% update the files)
global g_copq_refDecoderVersion;
g_copq_refDecoderVersion = '084h';
% g_copq_refDecoderVersion = '099a';

% default values initialization
init_default_values;

% measurement codes initialization
init_measurement_codes;

% DOM node of XML report
global g_copq_xmlReportDOMNode;

% report information structure
global g_copq_floatNum;
global g_copq_reportData;
g_copq_reportData = [];
g_copq_reportData.float = [];
g_copq_reportData.monoProfFile = [];
g_copq_reportData.trajFile = [];

% update or not the files
global g_copq_doItFlag;
g_copq_doItFlag = DO_IT;

% CHLA correction factor file path name
global g_decArgo_chlaCorFactFile;
g_decArgo_chlaCorFactFile = CHLA_COR_FACT_FILE;

% profile data structure for TRAJ update
global g_decArgo_profDataStruct;
global g_decArgo_profDataStructTab;

% PHYSIO_RATIO value of the last profile with valid position
global g_copq_physioRatioLastProfValidPos;


% store the start time of the run
currentTime = datestr(now, 'yyyymmddTHHMMSSZ');
DIR_TMP_FILES = [DIR_TMP_FILES '/' currentTime];

% startTime
ticStartTime = tic;

try

   % init the XML report
   init_xml_report(currentTime);

   floatList = [];
   if (nargin == 0)
      if (~isempty(FLOAT_LIST_FILE_NAME))

         floatListFileName = FLOAT_LIST_FILE_NAME;

         % floats to process come from floatListFileName
         if ~(exist(floatListFileName, 'file') == 2)
            fprintf('ERROR: File not found: %s\n', floatListFileName);
            return
         end

         fprintf('Floats from list: %s\n', floatListFileName);
         floatList = load(floatListFileName);
      end
   else
      % floats to process come from input parameters
      floatList = cell2mat(varargin);
   end

   if (isempty(floatList))
      % process floats encountered in the DIR_INPUT_NC_FILES directory

      floatDirs = dir(DIR_INPUT_NC_FILES);
      for idDir = 1:length(floatDirs)

         floatDirName = floatDirs(idDir).name;
         floatDirPathName = [DIR_INPUT_NC_FILES '/' floatDirName];
         if ((exist(floatDirPathName, 'dir') == 7) && ~strcmp(floatDirName, '.') && ~strcmp(floatDirName, '..'))
            floatList = [floatList str2num(floatDirName)];
         end
      end
   end

   % create and start log file recording
   name = '';
   if (nargin == 0)
      if (~isempty(FLOAT_LIST_FILE_NAME))
         [pathstr, name, ext] = fileparts(floatListFileName);
         name = ['_' name];
      end
   else
      name = sprintf('_%d', floatList);
   end

   logFile = [DIR_LOG_FILE '/' 'nc_add_chla_rtqc_flags_and_adj_values' name '_' currentTime '.log'];
   diary(logFile);
   tic;

   fprintf('PARAMETERS:\n');
   if (g_copq_doItFlag == 0)
      fprintf('   This run is ONLY FOR CHECK (no file will be updated): DO_IT = %d\n', DO_IT);
   end
   fprintf('   Input files directory   : DIR_INPUT_NC_FILES  = ''%s''\n', DIR_INPUT_NC_FILES);
   if (isempty(DIR_OUTPUT_NC_FILES))
      fprintf('   Output files directory  : DIR_OUTPUT_NC_FILES = DIR_INPUT_NC_FILES i.e. THE INPUT FILES WILL BE UPDATED\n');
   else
      fprintf('   Output files directory  : DIR_OUTPUT_NC_FILES = ''%s''\n', DIR_OUTPUT_NC_FILES);
   end
   if (nargin == 0)
      if (~isempty(FLOAT_LIST_FILE_NAME))
         fprintf('   Floats to process       : %d floats of the list FLOAT_LIST_FILE_NAME = ''%s''\n', length(floatList), FLOAT_LIST_FILE_NAME);
      else
         fprintf('   Floats to process       : %d floats of the directory DIR_INPUT_NC_FILES = ''%s''\n', length(floatList), DIR_INPUT_NC_FILES);
      end
   else
      fprintf('   Floats to process       :');
      fprintf(' %d', floatList);
      fprintf('\n');
   end
   fprintf('   PhysioRatio coef file   : CHLA_COR_FACT_FILE  = ''%s''\n', CHLA_COR_FACT_FILE);
   fprintf('   Exclusion list file     : EXCLUSION_LIST_FILE_PATH_NAME  = ''%s''\n', EXCLUSION_LIST_FILE_PATH_NAME);
   fprintf('   Log file directory      : DIR_LOG_FILE        = ''%s''\n', DIR_LOG_FILE);
   fprintf('   Xml file directory      : DIR_XML_FILE        = ''%s''\n', DIR_XML_FILE);
   fprintf('   Temporary file directory: DIR_TMP_FILES       = ''%s''\n', DIR_TMP_FILES);
   fprintf('\n');

   % update existing files flag
   updateFiles = 0;
   if (isempty(DIR_OUTPUT_NC_FILES))
      updateFiles = 1;
   end

   % create output directory
   if (updateFiles == 0)
      if ~(exist(DIR_OUTPUT_NC_FILES, 'dir') == 7)
         if (g_copq_doItFlag == 1)
            mkdir(DIR_OUTPUT_NC_FILES);
         end
      end
   end

   % create temporary directory
   if (exist(DIR_TMP_FILES, 'dir') == 7)
      remove_directory(DIR_TMP_FILES);
   end
   mkdir(DIR_TMP_FILES);

   % process the floats
   nbFloats = length(floatList);
   for idFloat = 1:nbFloats

      g_decArgo_profDataStructTab = [];

      floatNum = floatList(idFloat);
      g_copq_floatNum = floatNum;
      floatNumStr = num2str(floatNum);
      fprintf('%03d/%03d %s\n', idFloat, nbFloats, floatNumStr);

      ncInputFloatDir = [DIR_INPUT_NC_FILES '/' num2str(floatNum) '/'];

      if ~(exist(ncInputFloatDir, 'dir') == 7)
         fprintf('WARNING: Float #%d: Float directory not found: %s\n', floatNum, ncInputFloatDir);
         continue
      end

      %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
      % retrieve SCALE_CHLA and DARK_CHLA from meta file

      ncMetaFilePathName = [ncInputFloatDir sprintf('%d_meta.nc', floatNum)];
      if ~(exist(ncMetaFilePathName, 'file') == 2)
         fprintf('WARNING: Float #%d: Meta file is missing: %s\n', floatNum, ncMetaFilePathName);
         continue
      end

      [scaleFactChla, darkCountChla, noChlaFlag] = get_chla_coef_at_launch(ncMetaFilePathName);

      if (noChlaFlag)
         fprintf('INFO: Float #%d: No ''CHLA'' parameter in meta file\n', floatNum);
         continue
      end
      if (isempty(scaleFactChla))
         fprintf('WARNING: Float #%d: Unable to retrieve SCALE_CHLA and DARK_CHLA coefficients from meta file\n', floatNum);
      end

      %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
      % process mono-profile files

      ncInputProfDir = [ncInputFloatDir '/profiles/'];

      if ~(exist(ncInputProfDir, 'dir') == 7)
         fprintf('INFO: Float #%d: Profile directory not found: %s\n', floatNum, ncInputProfDir);
         % continue
      end

      % create output directories
      if (updateFiles == 0)
         ncOutputFloatDir = [DIR_OUTPUT_NC_FILES '/' num2str(floatNum) '/'];
         if ~(exist(ncOutputFloatDir, 'dir') == 7)
            if (g_copq_doItFlag == 1)
               mkdir(ncOutputFloatDir);
            end
         end
      else
         ncOutputFloatDir = [DIR_INPUT_NC_FILES '/' num2str(floatNum) '/'];
      end

      ncOutputProfDir = [ncOutputFloatDir '/profiles/'];
      if ~(exist(ncOutputProfDir, 'dir') == 7)
         if (g_copq_doItFlag == 1)
            mkdir(ncOutputProfDir);
         end
      end

      ncInputRFiles = dir([ncInputProfDir sprintf('BR%d_*.nc', floatNum)]);
      ncInputDFiles = dir([ncInputProfDir sprintf('BD%d_*.nc', floatNum)]);
      ncInputFiles = [ncInputRFiles; ncInputDFiles];

      % sort input files according to their cycle number and direction
      cycleNum = nan(length(ncInputFiles), 1);
      for idFile = 1:length(ncInputFiles)
         monoBProfInputFileName = ncInputFiles(idFile).name;
         idUs = strfind(monoBProfInputFileName, '_');
         cyNum = str2num(monoBProfInputFileName(idUs+1:idUs+3));
         if (monoBProfInputFileName(idUs+4) == 'D')
            cycleNum(idFile) = cyNum*10;
         else
            cycleNum(idFile) = cyNum*10 + 1;
         end
      end
      [~, idSort] = sort(cycleNum);
      ncInputFiles = ncInputFiles(idSort);

      g_copq_physioRatioLastProfValidPos = nan;

      for idFile = 1:length(ncInputFiles)
         % for idFile = 1:min(5, length(ncInputFiles))

         monoBProfInputFileName = ncInputFiles(idFile).name;
         monoBProfInputFilePathName = [ncInputProfDir '/' monoBProfInputFileName];
         monoBProfOutputFilePathName = [ncOutputProfDir '/' monoBProfInputFileName];

         monoCProfInputFileName = ['R' monoBProfInputFileName(3:end)];
         monoCProfInputFilePathName = [ncInputProfDir '/' monoCProfInputFileName];
         if ~(exist(monoCProfInputFilePathName, 'file') == 2)
            monoCProfInputFileName = ['D' monoBProfInputFileName(3:end)];
            monoCProfInputFilePathName = [ncInputProfDir '/' monoCProfInputFileName];
            if ~(exist(monoCProfInputFilePathName, 'file') == 2)
               fprintf('ERROR: Float #%d: Associated core profile file not found: %s\n', floatNum, monoCProfInputFilePathName);
               break
            end
         end

         fprintf('   -%s\n', monoBProfInputFileName);

         % process current file
         [modifiedFileFlag, tmpOutputFileName] = process_profile_file( ...
            floatNum, ...
            scaleFactChla, darkCountChla, ...
            EXCLUSION_LIST_FILE_PATH_NAME, ...
            monoCProfInputFilePathName, ...
            monoBProfInputFilePathName, ...
            monoBProfOutputFilePathName, ...
            DIR_TMP_FILES);

         if (modifiedFileFlag == 1)

            if (g_copq_doItFlag == 1)
               move_file(tmpOutputFileName, monoBProfOutputFilePathName);
            end

            % store the information for the XML report
            g_copq_reportData.float = [g_copq_reportData.float g_copq_floatNum];
            g_copq_reportData.monoProfFile = [g_copq_reportData.monoProfFile {monoBProfOutputFilePathName}];

            g_decArgo_profDataStructTab = [g_decArgo_profDataStructTab g_decArgo_profDataStruct];
         end
      end

      %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
      % process trajectory file

      ncInputTraj = dir([ncInputFloatDir sprintf('%d_*traj.nc', floatNum)]);
      if (isempty(ncInputTraj))
         fprintf('WARNING: Float #%d: Traj file is missing\n', floatNum);
         continue
      end

      ncTrajFileName = ncInputTraj(1).name;
      ncTrajInputFilePathName = [ncInputFloatDir ncTrajFileName];
      ncTrajOutputFilePathName = [ncOutputFloatDir ncTrajFileName];

      fprintf('%s\n', ncTrajFileName);

      % process current file
      [modifiedFileFlag, tmpOutputFileName] = process_traj_file( ...
         floatNum, ...
         ncTrajInputFilePathName, ...
         EXCLUSION_LIST_FILE_PATH_NAME, ...
         DIR_TMP_FILES);

      if (modifiedFileFlag == 1)

         if (g_copq_doItFlag == 1)
            move_file(tmpOutputFileName, ncTrajOutputFilePathName);
         end

         % store the information for the XML report
         g_copq_reportData.float = [g_copq_reportData.float g_copq_floatNum];
         g_copq_reportData.trajFile = [g_copq_reportData.monoProfFile {ncTrajOutputFilePathName}];
      end
   end

   ellapsedTime = toc;
   fprintf('done (Elapsed time is %.1f seconds)\n', ellapsedTime);

   diary off;

   % finalize XML report
   [status] = finalize_xml_report(ticStartTime, logFile, []);

catch MException

   fprintf('ERROR:\n');
   fprintf('%s\n', regexprep(MException.message, newline, ': '));
   for idS = 1:size(MException.stack, 1)
      fprintf('Line: %3d File: %s (func: %s)\n', ...
         MException.stack(idS). line, ...
         MException.stack(idS). file, ...
         MException.stack(idS). name);
   end

   diary off;

   % finalize XML report
   [status] = finalize_xml_report(ticStartTime, logFile, lasterror);

end

% create the XML report path file name
xmlFileName = [DIR_XML_FILE '/' 'nc_add_chla_rtqc_flags_and_adj_values' name '_' currentTime '.xml'];

% save the XML report
writer = matlab.io.xml.dom.DOMWriter;
writer.Configuration.FormatPrettyPrint = true;
writeToFile(writer, g_copq_xmlReportDOMNode, xmlFileName);

% if (strcmp(status, 'nok') == 1)
%    edit(xmlFileName);
% end

% delete the temporary directory
if (exist(DIR_TMP_FILES, 'dir') == 7)
   remove_directory(DIR_TMP_FILES);
end

return

% ------------------------------------------------------------------------------
% Report CHLA QC and adjusted values in trajectory file and adjust CHLA specific
% measurements.
%
% SYNTAX :
%  [o_modifiedFileFlag, o_trajOutputFileName] = process_traj_file( ...
%   a_floatNum, a_trajInputFileName, a_exclusionListPathFileName, a_tmpDirName)
%
% INPUT PARAMETERS :
%   a_floatNum                  : float WMO number
%   a_trajInputFileName         : input NetCDF file name
%   a_exclusionListPathFileName : exclusion list for TEST 15
%   a_tmpDirName                : name of the temporary directory
%
% OUTPUT PARAMETERS :
%   o_modifiedFileFlag   : 1 if the file has been modified, 0 otherwise
%   o_trajOutputFileName : output NetCDF file name
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   11/27/2025 - RNU - creation
% ------------------------------------------------------------------------------
function [o_modifiedFileFlag, o_trajOutputFileName] = process_traj_file( ...
   a_floatNum, a_trajInputFileName, a_exclusionListPathFileName, a_tmpDirName)

% output parameters initialization
o_modifiedFileFlag = 0;
o_trajOutputFileName = '';

% global default values
global g_decArgo_janFirst1950InMatlab;

% QC flag values
global g_decArgo_qcStrGood;          % '1'
global g_decArgo_qcStrNoQc;          % '0'
global g_decArgo_qcStrProbablyGood;  % '2'
global g_decArgo_qcStrCorrectable;   % '3'
global g_decArgo_qcStrBad;           % '4'
global g_decArgo_qcStrInterpolated;  % '8'

% global measurement codes
global g_MC_DescProf;
global g_MC_DescProfDeepestBin;
global g_MC_AscProfDeepestBin;
global g_MC_AscProf;

% update or not the files
global g_cosq_doItFlag;

% profile data structure for TRAJ update
global g_decArgo_profDataStructTab;

% program version
global g_copq_addChlaRtqcAndAdjValuesVersion;

% reference decoder version which includes the same operations (i.e. no need to
% update the files)
global g_copq_refDecoderVersion;

% CHLA range min/max for RTQC test 6 (global range test)
global g_decArgo_rtqcTest6ChlaMin;
global g_decArgo_rtqcTest6ChlaMax;


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% get parameter attributes
paramMtime = get_netcdf_param_attributes('MTIME');
paramFluoChla = get_netcdf_param_attributes('FLUORESCENCE_CHLA');
paramChla = get_netcdf_param_attributes('CHLA');
paramChlaFluo = get_netcdf_param_attributes('CHLA_FLUORESCENCE');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% retrieve data from trajectory file
wantedVars = [ ...
   {'DATE_CREATION'} ...
   {'TRAJECTORY_PARAMETERS'} ...
   {'JULD'} ...
   {'JULD_QC'} ...
   {'CYCLE_NUMBER'} ...
   {'MEASUREMENT_CODE'} ...
   {'PRES'} ...
   {'FLUORESCENCE_CHLA'} ...
   {'CHLA'} ...
   {'CHLA_QC'} ...
   {'CHLA_ADJUSTED'} ...
   {'CHLA_ADJUSTED_QC'} ...
   {'CHLA_FLUORESCENCE'} ...
   {'CHLA_FLUORESCENCE_QC'} ...
   {'CHLA_FLUORESCENCE_ADJUSTED'} ...
   {'CHLA_FLUORESCENCE_ADJUSTED_QC'} ...
   {'TRAJECTORY_PARAMETER_DATA_MODE'} ...
   {'CYCLE_NUMBER_INDEX'} ...
   {'DATA_MODE'} ...
   {'HISTORY_INSTITUTION'} ...
   {'HISTORY_STEP'} ...
   {'HISTORY_SOFTWARE'} ...
   {'HISTORY_SOFTWARE_RELEASE'} ...
   {'HISTORY_DATE'} ...
   {'HISTORY_ACTION'} ...
   {'HISTORY_QCTEST'} ...
   ];
[ncTrajData] = get_data_from_nc_file(a_trajInputFileName, wantedVars);

dateCreation = get_data_from_name('DATE_CREATION', ncTrajData)';
trajParameters = get_data_from_name('TRAJECTORY_PARAMETERS', ncTrajData);
julD = get_data_from_name('JULD', ncTrajData);
juldQc = get_data_from_name('JULD_QC', ncTrajData);
cycleNumber = get_data_from_name('CYCLE_NUMBER', ncTrajData);
measCode = get_data_from_name('MEASUREMENT_CODE', ncTrajData);
presData = get_data_from_name('PRES', ncTrajData);
fluoChlaData = get_data_from_name('FLUORESCENCE_CHLA', ncTrajData);
chlaData = get_data_from_name('CHLA', ncTrajData);
chlaDataQc = get_data_from_name('CHLA_QC', ncTrajData);
chlaDataAdj = get_data_from_name('CHLA_ADJUSTED', ncTrajData);
chlaDataAdjQc = get_data_from_name('CHLA_ADJUSTED_QC', ncTrajData);
chlaFluoData = get_data_from_name('CHLA_FLUORESCENCE', ncTrajData);
chlaFluoDataQc = get_data_from_name('CHLA_FLUORESCENCE_QC', ncTrajData);
chlaFluoDataAdj = get_data_from_name('CHLA_FLUORESCENCE_ADJUSTED', ncTrajData);
chlaFluoDataAdjQc = get_data_from_name('CHLA_FLUORESCENCE_ADJUSTED_QC', ncTrajData);
trajParamDataMode = get_data_from_name('TRAJECTORY_PARAMETER_DATA_MODE', ncTrajData);
dataMode = get_data_from_name('DATA_MODE', ncTrajData);
cycleNumberIndex = get_data_from_name('CYCLE_NUMBER_INDEX', ncTrajData);
historyInstitution = get_data_from_name('HISTORY_INSTITUTION', ncTrajData);
historyStep = get_data_from_name('HISTORY_STEP', ncTrajData);
historySoftware = get_data_from_name('HISTORY_SOFTWARE', ncTrajData);
historySoftwareRelease = get_data_from_name('HISTORY_SOFTWARE_RELEASE', ncTrajData);
historyDate = get_data_from_name('HISTORY_DATE', ncTrajData);
historyAction = get_data_from_name('HISTORY_ACTION', ncTrajData);
historyQcTest = get_data_from_name('HISTORY_QCTEST', ncTrajData);

if (isempty(chlaData))
   fprintf('INFO: Float #%d: No CHLA data in TRAJ file\n', ...
      a_floatNum);
   return
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% retrieve used decoder version and RTQC test passed and failed
decoderVersionDateList = '';
decoderVersionList = '';
qcPassed = [];
qcFailed = [];
qcPassedList = [];
qcFailedList = [];
qcDatePassedList = [];
qcDateFailedList = [];
[~, nHistory] = size(historyInstitution);
for idHisto = 1:nHistory
   histoSoftware = deblank(historySoftware(:, idHisto)');
   if (strcmp(histoSoftware, 'CODA'))
      histoSoftwareRelease = historySoftwareRelease(:, idHisto)';
      histoDate = historyDate(:, idHisto)';
      decoderVersionDateList = [decoderVersionDateList; histoDate];
      decoderVersionList = [decoderVersionList; histoSoftwareRelease];
   end
   histoAct = deblank(historyAction(:, idHisto)');
   if (strcmp(histoAct, 'QCP$') || strcmp(histoAct, 'QCF$'))
      histoInst = deblank(historyInstitution(:, idHisto)');
      histoStep = deblank(historyStep(:, idHisto)');
      histoSoft = deblank(historySoftware(:, idHisto)');
      histoDate = historyDate(:, idHisto)';
      histoQctest = historyQcTest(:, idHisto)';
      if (strcmp(histoInst, 'IF'))
         if (strcmp(histoAct, 'QCP$'))
            qcDatePassedList = [qcDatePassedList; histoDate];
            qcPassedList = [qcPassedList; histoQctest];
         elseif (strcmp(histoAct, 'QCF$'))
            qcDateFailedList = [qcDateFailedList; histoDate];
            qcFailedList = [qcFailedList; histoQctest];
         end
      end
   end
end

% check file decoder version VS reference one
decoderVersion = '';
if (~isempty(decoderVersionDateList))
   if (size(decoderVersionDateList, 1) > 1)
      [~, idMax] = max(datenum(decoderVersionDateList, 'yyyymmddHHMMSS'));
      decoderVersion = decoderVersionList(idMax, :);
   else
      decoderVersion = decoderVersionList;
   end
else
   fprintf('WARNING: Float #%d: No decoder version in TRAJ file HISTORY - try to retrieve it from ''decoder_version'' global attribute\n', ...
      a_floatNum);

   % retrieve decoder version from 'decoder_version' global attribute
   wantedVarAtts = [ ...
      {'NC_GLOBAL'} {'decoder_version'} ...
      ];
   ncAtt = get_att_from_nc_file(a_trajInputFileName, wantedVarAtts);
   decoderVersionGlobalAtt = get_att_from_name('NC_GLOBAL', 'decoder_version', ncAtt);
   if (~isempty(decoderVersionGlobalAtt))
      if (strncmp(decoderVersionGlobalAtt, 'CODA_', length('CODA_')))
         decoderVersion = decoderVersionGlobalAtt(1+length('CODA_'):end);
      else
         fprintf('WARNING: Float #%d: Unexpected format for ''decoder_version'' global attribute in TRAJ file\n', ...
            a_floatNum);
      end
   else
      fprintf('WARNING: Float #%d: No decoder version in TRAJ file ''decoder_version'' global attribute\n', ...
         a_floatNum);
   end
end

if (~isempty(decoderVersion))
   stop = 0;
   if (str2double(decoderVersion(1:3)) > str2double(g_copq_refDecoderVersion(1:3)))
      stop = 1;
   elseif (str2double(decoderVersion(1:3)) == str2double(g_copq_refDecoderVersion(1:3)))
      if (decoderVersion(4) >= g_copq_refDecoderVersion(4))
         stop = 1;
      end
   end
   if (stop)
      fprintf('INFO: Float #%d: File decoder version ''%s'' >= ''%s'' - no need to update\n', ...
         a_floatNum, decoderVersion, g_copq_refDecoderVersion);
      return
   end
else
   fprintf('WARNING: Float #%d Cycle #%d: No decoder version information in TRAJ file - file will be updated however\n', ...
      a_floatNum);
end

% retrieve RTQC test passed and failed
if (~isempty(qcDatePassedList))
   if (size(qcDatePassedList, 1) > 1)
      [~, idMax] = max(datenum(qcDatePassedList, 'yyyymmddHHMMSS'));
      qcPassedHex = qcPassedList(idMax, :);
   else
      qcPassedHex = qcPassedList;
   end
   qcPassed = get_qctest_flag(qcPassedHex);
end
if (~isempty(qcDateFailedList))
   if (size(qcDateFailedList, 1) > 1)
      [~, idMax] = max(datenum(qcDateFailedList, 'yyyymmddHHMMSS'));
      qcFailedHex = qcFailedList(idMax, :);
   else
      qcFailedHex = qcFailedList;
   end
   qcFailed = get_qctest_flag(qcFailedHex);
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% retrieve CHLA and CHLA_FLUORESCENCE param Ids in TRAJECTORY_PARAMETERS
[~, nParam] = size(trajParameters);
idChla = '';
idChlaFluo = '';
for idParam = 1:nParam
   paramName = deblank(trajParameters(:, idParam)');
   if (~isempty(paramName))
      if (strcmp(paramName, 'CHLA'))
         idChla = idParam;
      elseif (strcmp(paramName, 'CHLA_FLUORESCENCE'))
         idChlaFluo = idParam;
      end
   end
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% store list of CHLA measurements in TRAJ
chlaMeasFlag = ones(size(chlaData));
chlaMeasFlag(chlaData == paramChla.fillValue) = 0;

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% report profile CHLA QC and adjusted values in trajectory file
% adjust other trajectory CHLA measurements

dataStructTab = g_decArgo_profDataStructTab;

% report profile CHLA QC and adjusted values in trajectory file
for idT = 1:length(dataStructTab)
   dataStruct = dataStructTab(idT);
   fprintf('Cycle #%d%c\n', dataStruct.cycleNumber, dataStruct.direction);

   for loopNumber = 1:2
      chlaMeasId = find(chlaMeasFlag == 1);
      if (any(cycleNumber(chlaMeasId) == dataStruct.cycleNumber))
         if (loopNumber == 1)
            if (dataStruct.direction == 'D')
               expectedMc = g_MC_DescProf;
            elseif (dataStruct.direction == 'A')
               expectedMc = g_MC_AscProf;
            end
         elseif (loopNumber == 2)
            if (dataStruct.direction == 'D')
               expectedMc = g_MC_DescProfDeepestBin;
            elseif (dataStruct.direction == 'A')
               expectedMc = g_MC_AscProfDeepestBin;
            end
         end

         if (loopNumber == 1)

            %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
            % report data of CHLA profile measurements

            if (any((cycleNumber(chlaMeasId) == dataStruct.cycleNumber) & (measCode(chlaMeasId) == expectedMc)))

               idMeas = find((cycleNumber(chlaMeasId) == dataStruct.cycleNumber) & (measCode(chlaMeasId) == expectedMc));
               idMeas = chlaMeasId(idMeas);
               trajJuld = julD(idMeas);
               trajPres = presData(idMeas);
               trajFluoChla = fluoChlaData(idMeas);
               trajChla = chlaData(idMeas);
               trajChlaFluo = chlaFluoData(idMeas);

               idMeasProf = find(dataStruct.MTIME ~= paramMtime.fillValue);
               profJuld = dataStruct.juld + dataStruct.MTIME(idMeasProf);
               profPres = dataStruct.PRES(idMeasProf);
               profFluoChla = dataStruct.FLUORESCENCE_CHLA(idMeasProf);
               profChla = dataStruct.CHLA(idMeasProf);
               profChlaQc = dataStruct.CHLA_QC(idMeasProf);
               profChlaAdj = dataStruct.CHLA_ADJUSTED(idMeasProf);
               profChlaAdjQc = dataStruct.CHLA_ADJUSTED_QC(idMeasProf);
               profChlaFluo = [];
               profChlaFluoQc = [];
               profChlaFluoAdj = [];
               profChlaFluoAdjQc = [];
               if (~isempty(dataStruct.CHLA_FLUORESCENCE))
                  profChlaFluo = dataStruct.CHLA_FLUORESCENCE(idMeasProf);
                  profChlaFluoQc = dataStruct.CHLA_FLUORESCENCE_QC(idMeasProf);
                  profChlaFluoAdj = dataStruct.CHLA_FLUORESCENCE_ADJUSTED(idMeasProf);
                  profChlaFluoAdjQc = dataStruct.CHLA_FLUORESCENCE_ADJUSTED_QC(idMeasProf);
               end

               % link profile data to traj ones
               mapTab = nan(size(profJuld));
               multiple = [];
               for id = 1:length(profJuld)
                  if (~isempty(profChlaFluo))
                     idF = find( ...
                        (profJuld(id) == trajJuld) & (profPres(id) == trajPres) & ...
                        (profFluoChla(id) == trajFluoChla) & ...
                        (profChla(id) == trajChla) & ...
                        (profChlaFluo(id) == trajChlaFluo));
                  else
                     idF = find( ...
                        (profJuld(id) == trajJuld) & (profPres(id) == trajPres) & ...
                        (profFluoChla(id) == trajFluoChla) & ...
                        (profChla(id) == trajChla));
                  end
                  if (length(idF) == 1)
                     mapTab(id) = idF;
                  elseif (length(idF) > 1)
                     mapTab(id) = idF(1);
                     mult = repmat([id nan], length(idF)-1, 1);
                     mult(:, 2) = idF(2:end);
                     multiple = [multiple; mult];
                  end
               end

               if (~isempty(multiple))
                  fprintf('WARNING: Float #%d Cycle #%d%c: %d PROF values are duplicated in TRAJ\n', ...
                     a_floatNum, dataStruct.cycleNumber, dataStruct.direction, size(multiple, 1));

                  profChlaQc = [profChlaQc profChlaQc(multiple(:, 1))];
                  profChlaAdj = [profChlaAdj profChlaAdj(multiple(:, 1))];
                  profChlaAdjQc = [profChlaAdjQc profChlaAdjQc(multiple(:, 1))];
                  if (~isempty(profChlaFluo))
                     profChlaFluoQc = [profChlaFluoQc profChlaFluoQc(multiple(:, 1))];
                     profChlaFluoAdj = [profChlaFluoAdj profChlaFluoAdj(multiple(:, 1))];
                     profChlaFluoAdjQc = [profChlaFluoAdjQc profChlaFluoAdjQc(multiple(:, 1))];
                  end

                  mapTabLength = length(mapTab);
                  mapTab = [mapTab nan(1, size(multiple, 1))];
                  mapTab(mapTabLength+1:end) = multiple(:, 2);
               end

               idNan = find(isnan(mapTab));
               if (~isempty(idNan))
                  fprintf('ERROR: Float #%d Cycle #%d%c: %d error(s) in PROF to TRAJ mapping\n', ...
                     a_floatNum, dataStruct.cycleNumber, dataStruct.direction, length(idNan));

                  if (length(idNan) < length(mapTab))
                     mapTab(idNan) = [];
                     profChlaQc(idNan) = [];
                     profChlaAdj(idNan) = [];
                     profChlaAdjQc(idNan) = [];
                     if (~isempty(profChlaFluo))
                        profChlaFluoQc(idNan) = [];
                        profChlaFluoAdj(idNan) = [];
                        profChlaFluoAdjQc(idNan) = [];
                     end
                  else
                     continue
                  end
               end

               % update data
               if (~isempty(mapTab))
                  idMeasBis = idMeas(mapTab);
                  chlaDataQc(idMeasBis) = profChlaQc;
                  chlaDataAdj(idMeasBis) = profChlaAdj;
                  chlaDataAdjQc(idMeasBis) = profChlaAdjQc;
                  if (~isempty(profChlaFluo))
                     chlaFluoDataQc(idMeasBis) = profChlaFluoQc;
                     chlaFluoDataAdj(idMeasBis) = profChlaFluoAdj;
                     chlaFluoDataAdjQc(idMeasBis) = profChlaFluoAdjQc;
                  end

                  % if (qcPassed(6) == 1)
                  % apply TEST 6: global range test (for CHLA_ADJUSTED)
                  idToFlag = find((chlaDataAdj(idMeasBis) < g_decArgo_rtqcTest6ChlaMin) | (chlaDataAdj(idMeasBis) > g_decArgo_rtqcTest6ChlaMax));
                  if (~isempty(idToFlag))
                     chlaDataAdjQc(idMeasBis(idToFlag)) = set_qc(chlaDataAdjQc(idMeasBis(idToFlag)), g_decArgo_qcStrBad);
                     qcFailed(6) = 1;
                  end
                  % end

                  qcPassed(63) = 1;
                  if (any((profChlaQc == g_decArgo_qcStrProbablyGood) | ...
                        (profChlaQc == g_decArgo_qcStrCorrectable)))
                     qcFailed(63) = 1;
                  end

                  % update DATA_MODE and TRAJECTORY_PARAMETER_DATA_MODE
                  if (any(profChlaAdj ~= paramChla.fillValue))
                     if (dataMode(cycleNumberIndex == dataStruct.cycleNumber) ~= 'D')
                        dataMode(cycleNumberIndex == dataStruct.cycleNumber) = 'A';
                     end
                     trajParamDataMode(idChla, idMeasBis) = 'A';
                  end
                  if (any(profChlaFluoAdj ~= paramChlaFluo.fillValue))
                     if (dataMode(cycleNumberIndex == dataStruct.cycleNumber) ~= 'D')
                        dataMode(cycleNumberIndex == dataStruct.cycleNumber) = 'A';
                     end
                     trajParamDataMode(idChlaFluo, idMeasBis) = 'A';
                  end

                  chlaMeasFlag(idMeasBis) = 0;
               end
            end

         elseif (loopNumber == 2)

            %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
            % report data of CHLA profile deepest bin measurment

            if (any((cycleNumber(chlaMeasId) == dataStruct.cycleNumber) & (measCode(chlaMeasId) == expectedMc)))

               idMeas = find((cycleNumber(chlaMeasId) == dataStruct.cycleNumber) & (measCode(chlaMeasId) == expectedMc));
               idMeas = chlaMeasId(idMeas);
               trajJuld = julD(idMeas);
               trajPres = presData(idMeas);
               trajFluoChla = fluoChlaData(idMeas);
               trajChla = chlaData(idMeas);
               trajChlaFluo = chlaFluoData(idMeas);

               profJuld = ones(size(dataStruct.PRES))*paramMtime.fillValue;
               idMeasProf = find(dataStruct.MTIME ~= paramMtime.fillValue);
               profJuld(idMeasProf) = dataStruct.juld + dataStruct.MTIME(idMeasProf);
               profPres = dataStruct.PRES;
               profFluoChla = dataStruct.FLUORESCENCE_CHLA;
               profChla = dataStruct.CHLA;
               profChlaQc = dataStruct.CHLA_QC;
               profChlaAdj = dataStruct.CHLA_ADJUSTED;
               profChlaAdjQc = dataStruct.CHLA_ADJUSTED_QC;
               profChlaFluo = [];
               profChlaFluoQc = [];
               profChlaFluoAdj = [];
               profChlaFluoAdjQc = [];
               if (~isempty(dataStruct.CHLA_FLUORESCENCE))
                  profChlaFluo = dataStruct.CHLA_FLUORESCENCE;
                  profChlaFluoQc = dataStruct.CHLA_FLUORESCENCE_QC;
                  profChlaFluoAdj = dataStruct.CHLA_FLUORESCENCE_ADJUSTED;
                  profChlaFluoAdjQc = dataStruct.CHLA_FLUORESCENCE_ADJUSTED_QC;
               end

               % link traj data to prof
               if (~isempty(profChlaFluo))
                  idF = find( ...
                     (trajJuld == profJuld) & (trajPres == profPres) & ...
                     (trajFluoChla == profFluoChla) & ...
                     (trajChla == profChla) & ...
                     (trajChlaFluo == profChlaFluo));
               else
                  idF = find( ...
                     (trajJuld == profJuld) & (trajPres == profPres) & ...
                     (trajFluoChla == profFluoChla) & ...
                     (trajChla == profChla));
               end
               if (isempty(idF))
                  fprintf('ERROR: Float #%d Cycle #%d%c: MC = %d TRAJ value not found\n', ...
                     a_floatNum, dataStruct.cycleNumber, dataStruct.direction, expectedMc);
                  continue
               elseif (length(idF) > 1)
                  fprintf('ERROR: Float #%d Cycle #%d%c: %d PROF values found for MC = %d TRAJ value\n', ...
                     a_floatNum, dataStruct.cycleNumber, dataStruct.direction, length(idF), expectedMc);
                  continue
               end

               % update data
               chlaDataQc(idMeas) = profChlaQc(idF);
               chlaDataAdj(idMeas) = profChlaAdj(idF);
               chlaDataAdjQc(idMeas) = profChlaAdjQc(idF);
               if (~isempty(profChlaFluo))
                  chlaFluoDataQc(idMeas) = profChlaFluoQc(idF);
                  chlaFluoDataAdj(idMeas) = profChlaFluoAdj(idF);
                  chlaFluoDataAdjQc(idMeas) = profChlaFluoAdjQc(idF);
               end

               % if (qcPassed(6) == 1)
               % apply TEST 6: global range test (for CHLA_ADJUSTED)
               idToFlag = find((chlaDataAdj(idMeas) < g_decArgo_rtqcTest6ChlaMin) | (chlaDataAdj(idMeas) > g_decArgo_rtqcTest6ChlaMax));
               if (~isempty(idToFlag))
                  chlaDataAdjQc(idMeas(idToFlag)) = set_qc(chlaDataAdjQc(idMeas(idToFlag)), g_decArgo_qcStrBad);
                  qcFailed(6) = 1;
               end
               % end

               qcPassed(63) = 1;
               if (any((profChlaQc(idF) == g_decArgo_qcStrProbablyGood) | ...
                     (profChlaQc(idF) == g_decArgo_qcStrCorrectable)))
                  qcFailed(63) = 1;
               end

               % update DATA_MODE and TRAJECTORY_PARAMETER_DATA_MODE
               if (profChlaAdj(idF) ~= paramChla.fillValue)
                  if (dataMode(cycleNumberIndex == dataStruct.cycleNumber) ~= 'D')
                     dataMode(cycleNumberIndex == dataStruct.cycleNumber) = 'A';
                  end
                  trajParamDataMode(idChla, idMeas) = 'A';
               end
               if (~isempty(profChlaFluo))
                  if (profChlaFluoAdj(idF) ~= paramChlaFluo.fillValue)
                     if (dataMode(cycleNumberIndex == dataStruct.cycleNumber) ~= 'D')
                        dataMode(cycleNumberIndex == dataStruct.cycleNumber) = 'A';
                     end
                     trajParamDataMode(idChlaFluo, idMeas) = 'A';
                  end
               end

               chlaMeasFlag(idMeas) = 0;
            end
         end
      end
   end
end

% TEST 15: supplemental sensor exclusion list test
%
% read exclusion list file
exclusionListData = [];
fId = fopen(a_exclusionListPathFileName, 'r');
if (fId == -1)
   fprintf('RTQC_WARNING: TEST015: Float #%d: Unable to open exclusion list file (%s) - test #15 not performed\n', ...
      a_floatNum, a_exclusionListPathFileName);
else
   fileContents = textscan(fId, '%s', 'delimiter', ',');
   fclose(fId);
   fileContents = fileContents{:};
   if (rem(size(fileContents, 1), 7) ~= 0)
      fprintf('RTQC_WARNING: TEST015: Float #%d: Unable to parse exclusion list file (%s) - test #15 not performed\n', ...
         a_floatNum, a_exclusionListPathFileName);
   else

      exclusionListInfo = reshape(fileContents, 7, size(fileContents, 1)/7)';

      % retrieve information for the current float
      idF = find(strcmp(num2str(a_floatNum), exclusionListInfo(:, 1)) == 1);

      % apply the exclusion list information
      for id = 1:length(idF)

         % retrieve exclusion listed parameter name
         paramName = exclusionListInfo{idF(id), 2};
         if (~strcmp(paramName, 'CHLA') && ~strcmp(paramName, 'CHLA_FLUORESCENCE'))
            continue
         end

         startDate = exclusionListInfo{idF(id), 3};
         endDate = exclusionListInfo{idF(id), 4};
         qcVal = exclusionListInfo{idF(id), 5};

         startDateJuld = datenum(startDate, 'yyyymmdd') - g_decArgo_janFirst1950InMatlab;
         endDateJuld = '';
         if (~isempty(endDate))
            endDateJuld = datenum(endDate, 'yyyymmdd') - g_decArgo_janFirst1950InMatlab;
         end

         cyclelist = [];
         idFirstMeas = find( ...
            ((juldQc == g_decArgo_qcStrGood) | ...
            (juldQc == g_decArgo_qcStrProbablyGood)) & ...
            (julD >= startDateJuld), 1, 'first');
         if (~isempty(idFirstMeas))
            firstCycle = cycleNumber(idFirstMeas);

            lastCycle = [];
            if (~isempty(endDateJuld))
               idLastMeas = find( ...
                  ((juldQc == g_decArgo_qcStrGood) | ...
                  (juldQc == g_decArgo_qcStrProbablyGood)) & ...
                  (julD <= endDateJuld), 1, 'last');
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
            exclusionListData = [exclusionListData;
               [{paramName}, {cyclelist}, {qcVal}]];
         end
      end
   end
end

% adjust other trajectory CHLA measurements
for idT = 1:length(dataStructTab)
   dataStruct = dataStructTab(idT);

   if (dataStruct.direction == 'D')
      continue % we use information of ascending profile to adjust the data
   end

   if (isnan(dataStruct.darkPChla))
      continue
   end

   scaleChla = dataStruct.scaleChla;
   darkPChla = dataStruct.darkPChla;
   physioRatio = dataStruct.physioRatio;
   chlaAdjQc = dataStruct.chlaAdjQc;
   chlaFluoAdjQC = dataStruct.chlaFluoAdjQC;

   chlaMeasId = find(chlaMeasFlag == 1);

   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   % adjust data of remaining MC CHLA measurements

   if (any((cycleNumber(chlaMeasId) == dataStruct.cycleNumber) & ...
         (fluoChlaData(chlaMeasId) ~= paramFluoChla.fillValue)))

      % update data
      idMeas = find((cycleNumber(chlaMeasId) == dataStruct.cycleNumber) & (fluoChlaData(chlaMeasId) ~= paramFluoChla.fillValue));
      idMeas = chlaMeasId(idMeas);
      chlaDataQc(idMeas) = set_qc(chlaDataQc(idMeas), g_decArgo_qcStrCorrectable);
      chlaDataAdj(idMeas) = ((fluoChlaData(idMeas) - darkPChla)*scaleChla)/physioRatio;
      chlaDataAdjQc(idMeas) = set_qc(chlaDataAdjQc(idMeas), chlaAdjQc);

      % TEST 15: supplemental sensor exclusion list test
      if (~isempty(exclusionListData))
         idF = find(strcmp([exclusionListData(:, 1)], 'CHLA'));
         for id = 1:length(idF)
            cycleList = exclusionListData{idF(id), 2};
            qcVal = exclusionListData{idF(id), 3};
            if (ismember(dataStruct.cycleNumber, cycleList))
               chlaDataQc(idMeas) = set_qc(chlaDataQc(idMeas), qcVal);
               chlaDataAdjQc(idMeas) = set_qc(chlaDataAdjQc(idMeas), qcVal);
               qcFailed(15) = 1;
            end
         end
      end

      idMeasBis = [];
      if (~isempty(chlaFluoData))
         idMeasBis = find((cycleNumber(chlaMeasId) == dataStruct.cycleNumber) & (chlaFluoData(chlaMeasId) ~= paramChlaFluo.fillValue));
         idMeasBis = chlaMeasId(idMeasBis);
         chlaFluoDataQc(idMeasBis) = set_qc(chlaFluoDataQc(idMeasBis), g_decArgo_qcStrGood);
         chlaFluoDataAdj(idMeasBis) = (fluoChlaData(idMeasBis) - darkPChla)*scaleChla;
         chlaFluoDataAdjQc(idMeasBis) = set_qc(chlaFluoDataAdjQc(idMeasBis), chlaFluoAdjQC);

         % TEST 15: supplemental sensor exclusion list test
         if (~isempty(exclusionListData))
            idF = find(strcmp([exclusionListData(:, 1)], 'CHLA_FLUORESCENCE'));
            for id = 1:length(idF)
               cycleList = exclusionListData{idF(id), 2};
               qcVal = exclusionListData{idF(id), 3};
               if (ismember(dataStruct.cycleNumber, cycleList))
                  chlaFluoDataQc(idMeasBis) = set_qc(chlaFluoDataQc(idMeasBis), qcVal);
                  chlaFluoDataAdjQc(idMeasBis) = set_qc(chlaFluoDataAdjQc(idMeasBis), qcVal);
                  qcFailed(15) = 1;
               end
            end
         end
      end

      % if (qcPassed(6) == 1)
      % apply TEST 6: global range test (for CHLA_ADJUSTED)
      idToFlag = find((chlaDataAdj(idMeas) < g_decArgo_rtqcTest6ChlaMin) | (chlaDataAdj(idMeas) > g_decArgo_rtqcTest6ChlaMax));
      if (~isempty(idToFlag))
         chlaDataAdjQc(idMeas(idToFlag)) = set_qc(chlaDataAdjQc(idMeas(idToFlag)), g_decArgo_qcStrBad);
         qcFailed(6) = 1;
      end
      % end

      qcPassed(63) = 1;
      if (any((chlaDataQc(idMeas) == g_decArgo_qcStrProbablyGood) | ...
            (chlaDataQc(idMeas) == g_decArgo_qcStrCorrectable)))
         qcFailed(63) = 1;
      end

      % update DATA_MODE and TRAJECTORY_PARAMETER_DATA_MODE
      if (~isempty(idMeas))
         if (dataMode(cycleNumberIndex == dataStruct.cycleNumber) ~= 'D')
            dataMode(cycleNumberIndex == dataStruct.cycleNumber) = 'A';
         end
         trajParamDataMode(idChla, idMeas) = 'A';
      end
      if (~isempty(idMeasBis))
         if (dataMode(cycleNumberIndex == dataStruct.cycleNumber) ~= 'D')
            dataMode(cycleNumberIndex == dataStruct.cycleNumber) = 'A';
         end
         trajParamDataMode(idChlaFluo, idMeasBis) = 'A';
      end

      chlaMeasFlag(idMeas) = 0;
   end
end

% uMeasCodeList = unique(measCode(chlaMeasFlag == 1));
% if (~isempty(uMeasCodeList))
%    uMeasCodeListStr = sprintf('%d, ', uMeasCodeList);
%    fprintf('ERROR: Float #%d: MC = %s not managed\n', ...
%       a_floatNum, uMeasCodeListStr(1:end-2));
% end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% update file

% make a copy of the input trajectory file to be updated
[~, fileName, fileExtension] = fileparts(a_trajInputFileName);
tmpTrajOutputFileName = [a_tmpDirName '/' fileName fileExtension];
copy_file(a_trajInputFileName, tmpTrajOutputFileName);

% update N_HISTORY (+3) and N_CALIB_PARAM (+1 except if already empty) dimensions
ok = update_dim_in_traj_file(a_floatNum, tmpTrajOutputFileName);
if (~ok)
   fprintf('ERROR: Float #%d: An error occured during update of N_HISTORY and N_CALIB_PARAM dimensions in updated file\n', ...
      a_floatNum);
   return
end

% date of the file update
dateUpdate = datestr(now_utc, 'yyyymmddHHMMSS');

% open the file to update
fCdf = netcdf.open(tmpTrajOutputFileName, 'NC_WRITE');
if (isempty(fCdf))
   fprintf('ERROR: Unable to open NetCDF file: %s\n', tmpTrajOutputFileName);
   return
end

try

   % update data

   netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'CHLA_QC'), chlaDataQc);
   netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'CHLA_ADJUSTED'), chlaDataAdj);
   netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'CHLA_ADJUSTED_QC'), chlaDataAdjQc);

   netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'CHLA_FLUORESCENCE_QC'), chlaFluoDataQc);
   netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'CHLA_FLUORESCENCE_ADJUSTED'), chlaFluoDataAdj);
   netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'CHLA_FLUORESCENCE_ADJUSTED_QC'), chlaFluoDataAdjQc);

   % update DATA_MODE
   netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'DATA_MODE'), dataMode);

   % update PARAMETER_DATA_MODE
   netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'TRAJECTORY_PARAMETER_DATA_MODE'), trajParamDataMode);

   % update SCIENTIFIC_CALIB_* information
   sciCalibParameter = netcdf.getVar(fCdf, netcdf.inqVarID(fCdf, 'SCIENTIFIC_CALIB_PARAMETER'));
   [stringN, nParam, nCalib] = size(sciCalibParameter);
   idCalib = nCalib - 1; % index 0 to nCalib-1 but with the last empty

   for idName = 1:2
      if (idName == 1)
         paramName = 'CHLA';
      else
         paramName = 'CHLA_FLUORESCENCE';
      end

      idParam = -1;
      for idP = 1:nParam
         if (strcmp(deblank(sciCalibParameter(:, idP, 1)'), paramName))
            idParam = idP;
            break
         end
      end
      if (idParam == -1)
         fprintf('ERROR: Float #%d: Parameter %s not found in SCIENTIFIC_CALIB_PARAMETER variable - calibration information not updated in TRAJ file\n', ...
            a_floatNum, paramName);
         continue
      end

      if (idName == 1)
         equation = sprintf(['CHLA_ADJUSTED reported from profile for MC in ', ...
            '[%d %d %d %d], CHLA_ADJUSTED = ((FLUORESCENCE_CHLA-MEDIAN(PRELIM_DARK_CHLA))*SCALE_CHLA)/PHYSIO_RATIO otherwise'], ...
            g_MC_DescProf, g_MC_DescProfDeepestBin, g_MC_AscProfDeepestBin, g_MC_AscProf);
         coefficient = repmat(' ', 1, stringN);
         comment = 'CHLA real time adjustment (specified in http://dx.doi.org/10.13155/35385, and following recommendations of Sauzede et al., 2025 (https://doi.org/10.17882/105732))';
      else
         equation = sprintf(['CHLA_FLUORESCENCE_ADJUSTED reported from profile for MC in ', ...
            '[%d %d %d %d], CHLA_FLUORESCENCE_ADJUSTED = (FLUORESCENCE_CHLA-MEDIAN(PRELIM_DARK_CHLA))*SCALE_CHLA otherwise'], ...
            g_MC_DescProf, g_MC_DescProfDeepestBin, g_MC_AscProfDeepestBin, g_MC_AscProf);
         coefficient = repmat(' ', 1, stringN);
         comment = 'CHLA_FLUORESCENCE real time adjustment (specified in http://dx.doi.org/10.13155/35385)';
      end

      netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'SCIENTIFIC_CALIB_PARAMETER'), ...
         fliplr([idCalib idParam-1 0]), fliplr([1 1 length(paramName)]), paramName');
      netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'SCIENTIFIC_CALIB_EQUATION'), ...
         fliplr([idCalib idParam-1 0]), fliplr([1 1 length(equation)]), equation');
      netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'SCIENTIFIC_CALIB_COEFFICIENT'), ...
         fliplr([idCalib idParam-1 0]), fliplr([1 1 length(coefficient)]), coefficient');
      netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'SCIENTIFIC_CALIB_COMMENT'), ...
         fliplr([idCalib idParam-1 0]), fliplr([1 1 length(comment)]), comment');
      netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'SCIENTIFIC_CALIB_DATE'), ...
         fliplr([idCalib idParam-1 0]), fliplr([1 1 length(dateUpdate)]), dateUpdate');
   end

   % update miscellaneous information

   % retrieve the creation date of the file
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

   % update date
   netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'DATE_UPDATE'), dateUpdate);

   % update HISTORY information

   [~, nHistory] = netcdf.inqDim(fCdf, netcdf.inqDimID(fCdf, 'N_HISTORY'));
   idHistory = nHistory - 3; % index 0 to nHistory-1 but with 3 last empty

   % update history information for QCP$ and QCF$

   if ((qcPassed(6) == 1) || (qcPassed(63) == 1))

      histoInstitution = 'IF';
      histoStep = 'ARGQ';
      histoSoftware = 'COPQ';
      histoSoftwareRelease = g_copq_addChlaRtqcAndAdjValuesVersion;
      historyDate = dateUpdate;

      for idHisto = 1:2
         if (idHisto == 1)
            histoAction = 'QCP$';
            histoQcTest = compute_qctest_hex(find(qcPassed == 1));
         else
            idHistory = idHistory + 1;
            histoAction = 'QCF$';
            histoQcTest = compute_qctest_hex(find(qcFailed == 1));
         end
         netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'HISTORY_INSTITUTION'), ...
            fliplr([idHistory 0]), fliplr([1 length(histoInstitution)]), histoInstitution');
         netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'HISTORY_STEP'), ...
            fliplr([idHistory 0]), fliplr([1 length(histoStep)]), histoStep');
         netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'HISTORY_SOFTWARE'), ...
            fliplr([idHistory 0]), fliplr([1 length(histoSoftware)]), histoSoftware');
         netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'HISTORY_SOFTWARE_RELEASE'), ...
            fliplr([idHistory 0]), fliplr([1 length(histoSoftwareRelease)]), histoSoftwareRelease');
         netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'HISTORY_DATE'), ...
            fliplr([idHistory 0]), fliplr([1 length(historyDate)]), historyDate');
         netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'HISTORY_ACTION'), ...
            fliplr([idHistory 0]), fliplr([1 length(histoAction)]), histoAction');
         netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'HISTORY_QCTEST'), ...
            fliplr([idHistory 0]), fliplr([1 length(histoQcTest)]), histoQcTest');
      end
      idHistory = idHistory + 1;
   end

   % add history information that concerns the current program
   historyInstitution = 'IF';
   histoSoftware = 'COPQ';
   histoSoftwareRelease = g_copq_addChlaRtqcAndAdjValuesVersion;
   historyDate = dateUpdate;

   netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'HISTORY_INSTITUTION'), ...
      fliplr([idHistory 0]), fliplr([1 length(historyInstitution)]), historyInstitution');
   netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'HISTORY_SOFTWARE'), ...
      fliplr([idHistory 0]), fliplr([1 length(histoSoftware)]), histoSoftware');
   netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'HISTORY_SOFTWARE_RELEASE'), ...
      fliplr([idHistory 0]), fliplr([1 length(histoSoftwareRelease)]), histoSoftwareRelease');
   netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'HISTORY_DATE'), ...
      fliplr([idHistory 0]), fliplr([1 length(historyDate)]), historyDate');

   netcdf.close(fCdf);

   % set output parameters
   o_modifiedFileFlag = 1;
   o_trajOutputFileName = tmpTrajOutputFileName;

catch MException
   netcdf.close(fCdf);
   rethrow(MException)
end

return

% ------------------------------------------------------------------------------
% Update the N_HISTORY and N_CALIB_PARAM dimensions in a trajectory file.
%
% SYNTAX :
% [o_ok] = update_dim_in_traj_file(a_floatNum, a_trajFileName)
%
% INPUT PARAMETERS :
%   a_floatNum     : float WMO number
%   a_trajFileName : input NetCDF file name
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
%   12/04/2025 - RNU - creation
% ------------------------------------------------------------------------------
function [o_ok] = update_dim_in_traj_file(a_floatNum, a_trajFileName)

% output parameters initialization
o_ok = 0;


% check the N_CALiB_PARAM dimension
wantedVars = [ ...
   {'SCIENTIFIC_CALIB_EQUATION'} ...
   {'SCIENTIFIC_CALIB_COEFFICIENT'} ...
   {'SCIENTIFIC_CALIB_COMMENT'} ...
   {'SCIENTIFIC_CALIB_DATE'} ...
   ];

ncTrajData = get_data_from_nc_file(a_trajFileName, wantedVars);

sciCalibEquation = get_data_from_name('SCIENTIFIC_CALIB_EQUATION', ncTrajData);
sciCalibCoefficient = get_data_from_name('SCIENTIFIC_CALIB_COEFFICIENT', ncTrajData);
sciCalibComment = get_data_from_name('SCIENTIFIC_CALIB_COMMENT', ncTrajData);
sciCalibDate = get_data_from_name('SCIENTIFIC_CALIB_DATE', ncTrajData);

% check if the last N_CALIB_PARAM is empty (it is created empty to be present)
lastEmptyFlag = 1;
[~, nParam, nCalibParam] = size(sciCalibEquation);
for idP = 1:nParam
   if ~(isempty(strtrim(sciCalibEquation(:, idP, nCalibParam)')) && ...
         isempty(strtrim(sciCalibCoefficient(:, idP, nCalibParam)')) && ...
         isempty(strtrim(sciCalibComment(:, idP, nCalibParam)')) && ...
         isempty(strtrim(sciCalibDate(:, idP, nCalibParam)')))
      lastEmptyFlag = 0;
      break
   end
end

% directory to store temporary files
[filePath, fileName, fileExtension] = fileparts(a_trajFileName);
DIR_TMP_FILE = [filePath '/tmp/'];

% delete the temp directory
remove_directory(DIR_TMP_FILE);

% create the temp directory
mkdir(DIR_TMP_FILE);

% make a copy of the file in the temp directory
trajFileName = [DIR_TMP_FILE '/' fileName fileExtension];

% retrieve the file schema
outputFileSchema = ncinfo(a_trajFileName);

% retrieve the N_HISTORY dimension length
idF = find(strcmp([{outputFileSchema.Dimensions.Name}], 'N_HISTORY') == 1, 1);
nHistory = outputFileSchema.Dimensions(idF).Length;

% update the file schema with the correct N_HISTORY dimension
[outputFileSchema] = update_dim_in_nc_schema(outputFileSchema, ...
   'N_HISTORY', nHistory+3);

% retrieve the N_CALIB_PARAM dimension length
idF = find(strcmp([{outputFileSchema.Dimensions.Name}], 'N_CALIB_PARAM') == 1, 1);
nCalibParam = outputFileSchema.Dimensions(idF).Length;

% update the file schema with the correct N_CALIB_PARAM dimension
if (lastEmptyFlag == 0)
   [outputFileSchema] = update_dim_in_nc_schema(outputFileSchema, ...
      'N_CALIB_PARAM', nCalibParam+1);
end

% create updated file
ncwriteschema(trajFileName, outputFileSchema);

% copy data in updated file
fCdfIn = netcdf.open(a_trajFileName, 'NC_NOWRITE');
if (isempty(fCdfIn))
   fprintf('RTQC_ERROR: Float #%d: Unable to open NetCDF input file: %s\n', a_floatNum, a_trajFileName);
   return
end

try

   fCdfOut = netcdf.open(trajFileName, 'NC_WRITE');
   if (isempty(fCdfOut))
      fprintf('RTQC_ERROR: Float #%d: Unable to open NetCDF input file: %s\n', a_floatNum, trajFileName);
      return
   end

   try

      for idVar = 1:length(outputFileSchema.Variables)
         varName = outputFileSchema.Variables(idVar).Name;
         varData = netcdf.getVar(fCdfIn, netcdf.inqVarID(fCdfIn, varName));
         if (~isempty(varData))
            dimList = {outputFileSchema.Variables(idVar).Dimensions.Name};
            if (length(dimList) == 1)
               netcdf.putVar(fCdfOut, netcdf.inqVarID(fCdfOut, varName), 0, length(varData), varData);
            else
               startList = zeros(1, length(dimList));
               countList = size(varData);
               if (length(countList) < length(dimList))
                  countList = [countList ones(1, length(dimList)-length(countList))];
               end
               netcdf.putVar(fCdfOut, netcdf.inqVarID(fCdfOut, varName), startList, countList, varData);
            end
         end
      end

      if (lastEmptyFlag == 0)

         % duplicate SCIENTIFIC_CALIB_PARAMETER information in the new (last) N_CALIB
         % index
         parameter = netcdf.getVar(fCdfOut, netcdf.inqVarID(fCdfOut, 'SCIENTIFIC_CALIB_PARAMETER'));
         [~, nParam, nCalib] = size(parameter);

         % sciCalibEquation = netcdf.getVar(fCdfOut, netcdf.inqVarID(fCdfOut, 'SCIENTIFIC_CALIB_EQUATION'));
         % sciCalibCoefficient = netcdf.getVar(fCdfOut, netcdf.inqVarID(fCdfOut, 'SCIENTIFIC_CALIB_COEFFICIENT'));
         % sciCalibComment = netcdf.getVar(fCdfOut, netcdf.inqVarID(fCdfOut, 'SCIENTIFIC_CALIB_COMMENT'));
         % sciCalibDate = netcdf.getVar(fCdfOut, netcdf.inqVarID(fCdfOut, 'SCIENTIFIC_CALIB_DATE'));

         for idParam = 1:nParam
            input = parameter(:, idParam, nCalib-1);
            netcdf.putVar(fCdfOut, netcdf.inqVarID(fCdfOut, 'SCIENTIFIC_CALIB_PARAMETER'), ...
               [0 idParam-1 nCalib-1], [length(input) 1 1], input);
            % input = sciCalibEquation(:, idParam, nCalib-1);
            % netcdf.putVar(fCdfOut, netcdf.inqVarID(fCdfOut, 'SCIENTIFIC_CALIB_EQUATION'), ...
            %    [0 idParam-1 nCalib-1], [length(input) 1 1], input);
            % input = sciCalibCoefficient(:, idParam, nCalib-1);
            % netcdf.putVar(fCdfOut, netcdf.inqVarID(fCdfOut, 'SCIENTIFIC_CALIB_COEFFICIENT'), ...
            %    [0 idParam-1 nCalib-1], [length(input) 1 1], input);
            % input = sciCalibComment(:, idParam, nCalib-1);
            % netcdf.putVar(fCdfOut, netcdf.inqVarID(fCdfOut, 'SCIENTIFIC_CALIB_COMMENT'), ...
            %    [0 idParam-1 nCalib-1], [length(input) 1 1], input);
            % input = sciCalibDate(:, idParam, nCalib-1);
            % netcdf.putVar(fCdfOut, netcdf.inqVarID(fCdfOut, 'SCIENTIFIC_CALIB_DATE'), ...
            %    [0 idParam-1 nCalib-1], [length(input) 1 1], input);
         end
      end

      netcdf.close(fCdfOut);

   catch MException
      netcdf.close(fCdfOut);
      rethrow(MException)
   end

   netcdf.close(fCdfIn);

catch MException
   netcdf.close(fCdfIn);
   rethrow(MException)
end

% update input file
move_file(trajFileName, a_trajFileName);

% delete the temp directory
remove_directory(DIR_TMP_FILE);

o_ok = 1;

return

% ------------------------------------------------------------------------------
% Update the N_CALIB_PARAM dimensions in a profile file.
%
% SYNTAX :
% [o_ok] = update_dim_in_prof_file(a_floatNum, a_profFileName)
%
% INPUT PARAMETERS :
%   a_floatNum     : float WMO number
%   a_profFileName : input NetCDF file name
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
%   12/17/2025 - RNU - creation
% ------------------------------------------------------------------------------
function [o_ok] = update_dim_in_prof_file(a_floatNum, a_profFileName)

% output parameters initialization
o_ok = 0;


% check the N_CALiB_PARAM dimension
wantedVars = [ ...
   {'SCIENTIFIC_CALIB_EQUATION'} ...
   {'SCIENTIFIC_CALIB_COEFFICIENT'} ...
   {'SCIENTIFIC_CALIB_COMMENT'} ...
   {'SCIENTIFIC_CALIB_DATE'} ...
   ];

ncProfData = get_data_from_nc_file(a_profFileName, wantedVars);

sciCalibEquation = get_data_from_name('SCIENTIFIC_CALIB_EQUATION', ncProfData);
sciCalibCoefficient = get_data_from_name('SCIENTIFIC_CALIB_COEFFICIENT', ncProfData);
sciCalibComment = get_data_from_name('SCIENTIFIC_CALIB_COMMENT', ncProfData);
sciCalibDate = get_data_from_name('SCIENTIFIC_CALIB_DATE', ncProfData);

% check if the last N_CALIB_PARAM is empty (it is created empty to be present)
lastEmptyFlag = 1;
[~, nParam, nCalib, nProf] = size(sciCalibEquation);
for idProf = 1:nProf
   for idParam = 1:nParam
      if ~(isempty(strtrim(sciCalibEquation(:, idParam, nCalib, idProf)')) && ...
            isempty(strtrim(sciCalibCoefficient(:, idParam, nCalib, idProf)')) && ...
            isempty(strtrim(sciCalibComment(:, idParam, nCalib, idProf)')) && ...
            isempty(strtrim(sciCalibDate(:, idParam, nCalib, idProf)')))
         lastEmptyFlag = 0;
         break
      end
   end
   if (lastEmptyFlag == 0)
      break
   end
end

% directory to store temporary files
[filePath, fileName, fileExtension] = fileparts(a_profFileName);
DIR_TMP_FILE = [filePath '/tmp/'];

% delete the temp directory
remove_directory(DIR_TMP_FILE);

% create the temp directory
mkdir(DIR_TMP_FILE);

% make a copy of the file in the temp directory
profFileName = [DIR_TMP_FILE '/' fileName fileExtension];

% retrieve the file schema
outputFileSchema = ncinfo(a_profFileName);

% retrieve the N_CALIB dimension length
idF = find(strcmp([{outputFileSchema.Dimensions.Name}], 'N_CALIB') == 1, 1);
nCalib = outputFileSchema.Dimensions(idF).Length;

% update the file schema with the correct N_CALIB dimension
if (lastEmptyFlag == 0)
   [outputFileSchema] = update_dim_in_nc_schema(outputFileSchema, ...
      'N_CALIB', nCalib+1);
end

% create updated file
ncwriteschema(profFileName, outputFileSchema);

% copy data in updated file
fCdfIn = netcdf.open(a_profFileName, 'NC_NOWRITE');
if (isempty(fCdfIn))
   fprintf('RTQC_ERROR: Float #%d: Unable to open NetCDF input file: %s\n', a_floatNum, a_profFileName);
   return
end

try

   fCdfOut = netcdf.open(profFileName, 'NC_WRITE');
   if (isempty(fCdfOut))
      fprintf('RTQC_ERROR: Float #%d: Unable to open NetCDF input file: %s\n', a_floatNum, profFileName);
      return
   end

   try

      for idVar = 1:length(outputFileSchema.Variables)
         varName = outputFileSchema.Variables(idVar).Name;
         varData = netcdf.getVar(fCdfIn, netcdf.inqVarID(fCdfIn, varName));
         if (~isempty(varData))
            dimList = {outputFileSchema.Variables(idVar).Dimensions.Name};
            if (length(dimList) == 1)
               netcdf.putVar(fCdfOut, netcdf.inqVarID(fCdfOut, varName), 0, length(varData), varData);
            else
               startList = zeros(1, length(dimList));
               countList = size(varData);
               if (length(countList) < length(dimList))
                  countList = [countList ones(1, length(dimList)-length(countList))];
               end
               netcdf.putVar(fCdfOut, netcdf.inqVarID(fCdfOut, varName), startList, countList, varData);
            end
         end
      end

      if (lastEmptyFlag == 0)

         % duplicate PARAMETER information in the new (last) N_CALIB
         % index
         parameter = netcdf.getVar(fCdfOut, netcdf.inqVarID(fCdfOut, 'PARAMETER'));
         [~, nParam, nCalib, nProf] = size(parameter);

         % sciCalibEquation = netcdf.getVar(fCdfOut, netcdf.inqVarID(fCdfOut, 'SCIENTIFIC_CALIB_EQUATION'));
         % sciCalibCoefficient = netcdf.getVar(fCdfOut, netcdf.inqVarID(fCdfOut, 'SCIENTIFIC_CALIB_COEFFICIENT'));
         % sciCalibComment = netcdf.getVar(fCdfOut, netcdf.inqVarID(fCdfOut, 'SCIENTIFIC_CALIB_COMMENT'));
         % sciCalibDate = netcdf.getVar(fCdfOut, netcdf.inqVarID(fCdfOut, 'SCIENTIFIC_CALIB_DATE'));

         for idProf = 1:nProf
            for idParam = 1:nParam
               input = parameter(:, idParam, nCalib-1, idProf);
               netcdf.putVar(fCdfOut, netcdf.inqVarID(fCdfOut, 'PARAMETER'), ...
                  [0 idParam-1 nCalib-1 idProf-1], [length(input) 1 1 1], input);
               % input = sciCalibEquation(:, idParam, nCalib-1, idProf);
               % netcdf.putVar(fCdfOut, netcdf.inqVarID(fCdfOut, 'SCIENTIFIC_CALIB_EQUATION'), ...
               %    [0 idParam-1 nCalib-1 idProf-1], [length(input) 1 1 1], input);
               % input = sciCalibCoefficient(:, idParam, nCalib-1, idProf);
               % netcdf.putVar(fCdfOut, netcdf.inqVarID(fCdfOut, 'SCIENTIFIC_CALIB_COEFFICIENT'), ...
               %    [0 idParam-1 nCalib-1 idProf-1], [length(input) 1 1 1], input);
               % input = sciCalibComment(:, idParam, nCalib-1, idProf);
               % netcdf.putVar(fCdfOut, netcdf.inqVarID(fCdfOut, 'SCIENTIFIC_CALIB_COMMENT'), ...
               %    [0 idParam-1 nCalib-1 idProf-1], [length(input) 1 1 1], input);
               % input = sciCalibDate(:, idParam, nCalib-1, idProf);
               % netcdf.putVar(fCdfOut, netcdf.inqVarID(fCdfOut, 'SCIENTIFIC_CALIB_DATE'), ...
               %    [0 idParam-1 nCalib-1 idProf-1], [length(input) 1 1 1], input);
            end
         end
      end

      netcdf.close(fCdfOut);

   catch MException
      netcdf.close(fCdfOut);
      rethrow(MException)
   end

   netcdf.close(fCdfIn);

catch MException
   netcdf.close(fCdfIn);
   rethrow(MException)
end

% update input file
move_file(profFileName, a_profFileName);

% delete the temp directory
remove_directory(DIR_TMP_FILE);

o_ok = 1;

return

% ------------------------------------------------------------------------------
% Apply RTQC tests to CHLA parameter (TEST 15: "supplemental sensor exclusion
% list test", TEST 6: "global range test" and TEST 63: "CHLA specific test") and
% adjust CHLA data (with physioRatio specific coefficients).
%
% SYNTAX :
% [o_modifiedFileFlag, o_profOutputFileName] = process_profile_file( ...
%   a_floatNum, a_scaleFactChla, a_darkCountChla, a_exclusionListPathFileName, ...
%   a_cProfInputFileName, a_bProfInputFileName, a_tmpDirName)
%
% INPUT PARAMETERS :
%   a_floatNum                 : float WMO number
%   a_scaleFact                : SCALE_CHLA coefficient value at launch
%   a_darkCount                : DARK_CHLA coefficient value at launch
%   a_exclusionListPathFileName: exclusion list for TEST 15
%   a_cProfInputFileName       : input core profile NetCDF file path name
%   a_bProfInputFileName       : input bgc profile NetCDF file path name
%   a_tmpDirName               : name of the temporary directory
%
% OUTPUT PARAMETERS :
%   o_modifiedFileFlag   : 1 if the file has been modified, 0 otherwise
%   o_profOutputFileName : output NetCDF file name
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   11/27/2025 - RNU - creation
% ------------------------------------------------------------------------------
function [o_modifiedFileFlag, o_profOutputFileName] = process_profile_file( ...
   a_floatNum, a_scaleFactChla, a_darkCountChla, a_exclusionListPathFileName, ...
   a_cProfInputFileName, a_bProfInputFileName, a_bProfOutputFileName, a_tmpDirName)

% output parameters initialization
o_modifiedFileFlag = 0;
o_profOutputFileName = '';

% global default values
global g_decArgo_janFirst1950InMatlab;

% QC flag values
global g_decArgo_qcStrDef;           % ' '
global g_decArgo_qcStrNoQc;          % '0'
global g_decArgo_qcStrGood;          % '1'
global g_decArgo_qcStrProbablyGood;  % '2'
global g_decArgo_qcStrCorrectable;   % '3'
global g_decArgo_qcStrBad;           % '4'
global g_decArgo_qcStrChanged;       % '5'
global g_decArgo_qcStrInterpolated;  % '8'
global g_decArgo_qcStrMissing;       % '9'

% program version
global g_copq_addChlaRtqcAndAdjValuesVersion;

% profile data structure for TRAJ update
global g_decArgo_profDataStruct;

% reference decoder version which includes the same operations (i.e. no need to
% update the files)
global g_copq_refDecoderVersion;

% PHYSIO_RATIO value of the last profile with valid position
global g_copq_physioRatioLastProfValidPos;

% CHLA range min/max for RTQC test 6 (global range test)
global g_decArgo_rtqcTest6ChlaMin;
global g_decArgo_rtqcTest6ChlaMax;


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% get parameter attributes
paramJuld = get_netcdf_param_attributes('JULD');
paramPres = get_netcdf_param_attributes('PRES');
paramTemp = get_netcdf_param_attributes('TEMP');
paramPsal = get_netcdf_param_attributes('PSAL');
paramFluoChla = get_netcdf_param_attributes('FLUORESCENCE_CHLA');
paramChla = get_netcdf_param_attributes('CHLA');
paramChlaFluo = get_netcdf_param_attributes('CHLA_FLUORESCENCE');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% retrieve data from profile file
wantedVars = [ ...
   {'DATE_CREATION'} ...
   {'STATION_PARAMETERS'} ...
   {'PARAMETER_DATA_MODE'} ...
   {'CYCLE_NUMBER'} ...
   {'DIRECTION'} ...
   {'JULD'} ...
   {'JULD_QC'} ...
   {'LATITUDE'} ...
   {'LONGITUDE'} ...
   {'POSITION_QC'} ...
   {'FLUORESCENCE_CHLA'} ...
   {'FLUORESCENCE_CHLA_QC'} ...
   {'CHLA'} ...
   {'CHLA_QC'} ...
   {'CHLA_ADJUSTED'} ...
   {'CHLA_ADJUSTED_QC'} ...
   {'CHLA_FLUORESCENCE'} ...
   {'CHLA_FLUORESCENCE_QC'} ...
   {'CHLA_FLUORESCENCE_ADJUSTED'} ...
   {'CHLA_FLUORESCENCE_ADJUSTED_QC'} ...
   {'HISTORY_INSTITUTION'} ...
   {'HISTORY_STEP'} ...
   {'HISTORY_SOFTWARE'} ...
   {'HISTORY_SOFTWARE_RELEASE'} ...
   {'HISTORY_DATE'} ...
   {'HISTORY_ACTION'} ...
   {'HISTORY_QCTEST'} ...
   ];
[ncProfData] = get_data_from_nc_file(a_bProfInputFileName, wantedVars);

dateCreation = get_data_from_name('DATE_CREATION', ncProfData)';
stationParameters = get_data_from_name('STATION_PARAMETERS', ncProfData);
parameterDataMode = get_data_from_name('PARAMETER_DATA_MODE', ncProfData);
cycleNumber = get_data_from_name('CYCLE_NUMBER', ncProfData);
direction = get_data_from_name('DIRECTION', ncProfData);
julD = get_data_from_name('JULD', ncProfData);
juldQc = get_data_from_name('JULD_QC', ncProfData);
latitude = get_data_from_name('LATITUDE', ncProfData);
longitude = get_data_from_name('LONGITUDE', ncProfData);
positionQc = get_data_from_name('POSITION_QC', ncProfData);
fluoChlaData = get_data_from_name('FLUORESCENCE_CHLA', ncProfData)';
fluoChlaDataQc = get_data_from_name('FLUORESCENCE_CHLA_QC', ncProfData)';
chlaData = get_data_from_name('CHLA', ncProfData)';
chlaDataQc = get_data_from_name('CHLA_QC', ncProfData)';
chlaDataAdj = get_data_from_name('CHLA_ADJUSTED', ncProfData)';
chlaDataAdjQc = get_data_from_name('CHLA_ADJUSTED_QC', ncProfData)';
chlaFluoData = get_data_from_name('CHLA_FLUORESCENCE', ncProfData)';
chlaFluoDataQc = get_data_from_name('CHLA_FLUORESCENCE_QC', ncProfData)';
chlaFluoDataAdj = get_data_from_name('CHLA_FLUORESCENCE_ADJUSTED', ncProfData)';
chlaFluoDataAdjQc = get_data_from_name('CHLA_FLUORESCENCE_ADJUSTED_QC', ncProfData)';
historyInstitution = get_data_from_name('HISTORY_INSTITUTION', ncProfData);
historyStep = get_data_from_name('HISTORY_STEP', ncProfData);
historySoftware = get_data_from_name('HISTORY_SOFTWARE', ncProfData);
historySoftwareRelease = get_data_from_name('HISTORY_SOFTWARE_RELEASE', ncProfData);
historyDate = get_data_from_name('HISTORY_DATE', ncProfData);
historyAction = get_data_from_name('HISTORY_ACTION', ncProfData);
historyQcTest = get_data_from_name('HISTORY_QCTEST', ncProfData);

if (isempty(chlaData))
   fprintf('INFO: Float #%d Cycle #%d%c: No CHLA data in PROF file\n', ...
      a_floatNum, cycleNumber(1), direction(1));
   return
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% retrieve CHLA N_PROF index
[~, nParam, nProf] = size(stationParameters);
idProfChla = '';
for idProf = 1:nProf
   for idParam = 1:nParam
      paramName = deblank(stationParameters(:, idParam, idProf)');
      if (~isempty(paramName))
         if (strcmp(paramName, 'CHLA'))
            idProfChla = idProf;
            break
         end
      end
   end
   if (~isempty(idProfChla))
      break
   end
end
if (isempty(idProfChla))
   fprintf('INFO: Float #%d Cycle #%d%c: No profile with CHLA parameter\n', ...
      a_floatNum, cycleNumber(1), direction(1));
   return
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% retrieve used decoder version and RTQC test passed and failed
decoderVersionDateList = '';
decoderVersionList = '';
qcPassed = [];
qcFailed = [];
qcPassedList = [];
qcFailedList = [];
qcDatePassedList = [];
qcDateFailedList = [];
[~, ~, nHistory] = size(historyInstitution);
for idHisto = 1:nHistory
   histoSoftware = deblank(historySoftware(:, idProfChla, idHisto)');
   if (strcmp(histoSoftware, 'CODA'))
      histoSoftwareRelease = historySoftwareRelease(:, idProfChla, idHisto)';
      histoDate = historyDate(:, idProfChla, idHisto)';
      decoderVersionDateList = [decoderVersionDateList; histoDate];
      decoderVersionList = [decoderVersionList; histoSoftwareRelease];
   end
   histoAct = deblank(historyAction(:, idProfChla, idHisto)');
   if (strcmp(histoAct, 'QCP$') || strcmp(histoAct, 'QCF$'))
      histoInst = deblank(historyInstitution(:, idProfChla, idHisto)');
      histoStep = deblank(historyStep(:, idProfChla, idHisto)');
      histoSoft = deblank(historySoftware(:, idProfChla, idHisto)');
      histoDate = historyDate(:, idProfChla, idHisto)';
      histoQctest = historyQcTest(:, idProfChla, idHisto)';
      if (strcmp(histoInst, 'IF') || strcmp(histoInst, 'IN'))
         if (strcmp(histoAct, 'QCP$'))
            qcDatePassedList = [qcDatePassedList; histoDate];
            qcPassedList = [qcPassedList; histoQctest];
         elseif (strcmp(histoAct, 'QCF$'))
            qcDateFailedList = [qcDateFailedList; histoDate];
            qcFailedList = [qcFailedList; histoQctest];
         end
      end
   end
end

% check file decoder version VS reference one
decoderVersion = '';
if (~isempty(decoderVersionDateList))
   if (size(decoderVersionDateList, 1) > 1)
      [~, idMax] = max(datenum(decoderVersionDateList, 'yyyymmddHHMMSS'));
      decoderVersion = decoderVersionList(idMax, :);
   else
      decoderVersion = decoderVersionList;
   end
else
   fprintf('WARNING: Float #%d Cycle #%d%c: No decoder version in PROF file HISTORY - try to retrieve it from ''decoder_version'' global attribute\n', ...
      a_floatNum, cycleNumber(idProfChla), direction(idProfChla));

   % retrieve decoder version from 'decoder_version' global attribute
   wantedVarAtts = [ ...
      {'NC_GLOBAL'} {'decoder_version'} ...
      ];
   ncAtt = get_att_from_nc_file(a_bProfInputFileName, wantedVarAtts);
   decoderVersionGlobalAtt = get_att_from_name('NC_GLOBAL', 'decoder_version', ncAtt);
   if (~isempty(decoderVersionGlobalAtt))
      if (strncmp(decoderVersionGlobalAtt, 'CODA_', length('CODA_')))
         decoderVersion = decoderVersionGlobalAtt(1+length('CODA_'):end);
      else
         fprintf('WARNING: Float #%d Cycle #%d%c: Unexpected format for ''decoder_version'' global attribute in PROF file\n', ...
            a_floatNum, cycleNumber(idProfChla), direction(idProfChla));
      end
   else
      fprintf('WARNING: Float #%d Cycle #%d%c: No decoder version in PROF file ''decoder_version'' global attribute\n', ...
         a_floatNum, cycleNumber(idProfChla), direction(idProfChla));
   end
end
if (~isempty(decoderVersion))
   stop = 0;
   if (str2double(decoderVersion(1:3)) > str2double(g_copq_refDecoderVersion(1:3)))
      stop = 1;
   elseif (str2double(decoderVersion(1:3)) == str2double(g_copq_refDecoderVersion(1:3)))
      if (decoderVersion(4) >= g_copq_refDecoderVersion(4))
         stop = 1;
      end
   end
   if (stop)
      fprintf('INFO: Float #%d Cycle #%d%c: File decoder version ''%s'' >= ''%s'' - no need to update\n', ...
         a_floatNum, cycleNumber(idProfChla), direction(idProfChla), decoderVersion, g_copq_refDecoderVersion);
      return
   end
else
   fprintf('WARNING: Float #%d Cycle #%d%c: No decoder version information in PROF file - file will be updated however\n', ...
      a_floatNum, cycleNumber(idProfChla), direction(idProfChla));
end

% retrieve RTQC test passed and failed
if (~isempty(qcDatePassedList))
   if (size(qcDatePassedList, 1) > 1)
      [~, idMax] = max(datenum(qcDatePassedList, 'yyyymmddHHMMSS'));
      qcPassedHex = qcPassedList(idMax, :);
   else
      qcPassedHex = qcPassedList;
   end
   qcPassed = get_qctest_flag(qcPassedHex);
end
if (~isempty(qcDateFailedList))
   if (size(qcDateFailedList, 1) > 1)
      [~, idMax] = max(datenum(qcDateFailedList, 'yyyymmddHHMMSS'));
      qcFailedHex = qcFailedList(idMax, :);
   else
      qcFailedHex = qcFailedList;
   end
   qcFailed = get_qctest_flag(qcFailedHex);
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% retrieve parameter indexes
idPresChla = '';
idFluoChla = '';
idChla = '';
idChlaFluo = '';
dataModeChla = '';
for idParam = 1:nParam
   paramName = deblank(stationParameters(:, idParam, idProfChla)');
   if (~isempty(paramName))
      if (strcmp(paramName, 'PRES'))
         idPresChla = idParam;
      elseif (strcmp(paramName, 'FLUORESCENCE_CHLA'))
         idFluoChla = idParam;
      elseif (strcmp(paramName, 'CHLA'))
         idChla = idParam;
         dataModeChla = parameterDataMode(idParam, idProfChla);
      elseif (strcmp(paramName, 'CHLA_FLUORESCENCE'))
         idChlaFluo = idParam;
      end
   end
end
if (dataModeChla == 'D')
   fprintf('INFO: Float #%d Cycle #%d%c: CHLA already in ''D'' mode\n', ...
      a_floatNum, cycleNumber(idProfChla), direction(idProfChla));
   return
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

chlaAdjInfoTab = [];

% retrieve data from core profile file
wantedVars = [ ...
   {'MTIME'} ...
   {'PRES'} ...
   {'PRES_QC'} ...
   ];
[ncCoreProfData] = get_data_from_nc_file(a_cProfInputFileName, wantedVars);

mtimeData = get_data_from_name('MTIME', ncCoreProfData)';
presData = get_data_from_name('PRES', ncCoreProfData)';
presDataQc = get_data_from_name('PRES_QC', ncCoreProfData)';

[nProfCore, nLevelsCore] = size(presData);
[nProfBgc, nLevelsBGC] = size(chlaData);
if (nProfCore ~= nProfBgc)
   fprintf('INFO: Float #%d Cycle #%d%c: N_PROF of core file (=%d) not consistent with N_PROF of bgc file (=%d)\n', ...
      a_floatNum, cycleNumber(idProfChla), direction(idProfChla), nProfCore, nProfBgc);
   return
end
if (nLevelsCore ~= nLevelsBGC)
   fprintf('INFO: Float #%d Cycle #%d%c: N_LEVELS of core file (=%d) not consistent with N_LEVELS of bgc file (=%d)\n', ...
      a_floatNum, cycleNumber(idProfChla), direction(idProfChla), v, nLevelsBGC);

end

% retrieve CHLA related data

% get not padded levels
idOk = find(chlaData(idProfChla, :) ~= g_decArgo_qcStrDef);

profMtimeChla = [];
if (~isempty(mtimeData))
   profMtimeChla = mtimeData(idProfChla, idOk);
end

profPresChla = presData(idProfChla, idOk);
profPresChlaQc = presDataQc(idProfChla, idOk);

profFluoChla = fluoChlaData(idProfChla, idOk);
profFluoChlaQc = fluoChlaDataQc(idProfChla, idOk);

% in this tool, as we are not in the entire RTQC process, we will set anew the
% CHLA_QC and CHLA_FLUORESCENCE_QC
% these QC values are set by 3 tests :
% TEST 15: supplemental sensor exclusion list test => QC defined in the
% exclusion list
% TEST 6: global range test => QC = 4 if failed
% TEST 19: deepest pressure test => QC = 3 if failed
% FLUORESCENCE_CHLA_QC = 3 levels are used to report QC = 3 values from TEST 19
% TEST 6 is performed on CHLA and CHLA_FLUORESCENCE data

profChla = chlaData(idProfChla, idOk);
profChlaQc = repmat(g_decArgo_qcStrDef, size(profChla));
profChlaQc(profChla ~= paramChla.fillValue) = g_decArgo_qcStrGood;

% apply TEST 15: supplemental sensor exclusion list test
% BUT ONLY FOR CHLA
% if (qcPassed(15) == 1) % because used after a partial RTQC
idNoDef = find(profChla ~= paramChla.fillValue);
if (~isempty(idNoDef))

   if (julD(idProfChla) ~= paramJuld.fillValue)

      % read exclusion list file
      fId = fopen(a_exclusionListPathFileName, 'r');
      if (fId == -1)
         fprintf('WARNING: TEST015: Float #%d Cycle #%d%c: Unable to open exclusion list file (%s) - test #15 not performed\n', ...
            a_floatNum, cycleNumber(idProfChla), direction(idProfChla), a_exclusionListPathFileName);
      else
         fileContents = textscan(fId, '%s', 'delimiter', ',');
         fclose(fId);
         fileContents = fileContents{:};
         if (rem(size(fileContents, 1), 7) ~= 0)
            fprintf('WARNING: TEST015: Float #%d Cycle #%d%c: Unable to parse exclusion list file (%s) - test #15 not performed\n', ...
               a_floatNum, cycleNumber(idProfChla), direction(idProfChla), a_exclusionListPathFileName);
         else

            exclusionListInfo = reshape(fileContents, 7, size(fileContents, 1)/7)';

            % retrieve information for the current float
            idF = find(strcmp(num2str(a_floatNum), exclusionListInfo(:, 1)) == 1);

            % apply the exclusion list information
            for id = 1:length(idF)

               % retrieve exclusion listed parameter name
               paramName = exclusionListInfo{idF(id), 2};
               if (~strcmp(paramName, 'CHLA'))
                  continue
               end

               startDate = exclusionListInfo{idF(id), 3};
               endDate = exclusionListInfo{idF(id), 4};
               qcVal = exclusionListInfo{idF(id), 5};

               startDateJuld = datenum(startDate, 'yyyymmdd') - g_decArgo_janFirst1950InMatlab;
               endDateJuld = '';
               if (~isempty(endDate))
                  endDateJuld = datenum(endDate, 'yyyymmdd') - g_decArgo_janFirst1950InMatlab;
               end

               if (((isempty(endDateJuld)) && (julD(idProfChla) >= startDateJuld)) || ...
                     ((julD(idProfChla) >= startDateJuld) && (julD(idProfChla) <= endDateJuld)))

                  % apply the test
                  profChlaQc(idNoDef) = set_qc(profChlaQc(idNoDef), qcVal);
                  qcFailed(15) = 1;
               end
            end
         end
      end
   end
end
% end

% report QC = 3 values from TEST 19
% if (qcPassed(19) == 1)
idToFlag = find(profFluoChlaQc == g_decArgo_qcStrCorrectable);
profChlaQc(idToFlag) = set_qc(profChlaQc(idToFlag), g_decArgo_qcStrCorrectable);
% end

% apply TEST 6: global range test
% if (qcPassed(6) == 1)
idNoDef = find(profChla ~= paramChla.fillValue);
if (~isempty(idNoDef))
   % initialize Qc flags
   profChlaQc(idNoDef) = set_qc(profChlaQc(idNoDef), g_decArgo_qcStrGood);
   % apply the test
   idToFlag = find((profChla(idNoDef) < g_decArgo_rtqcTest6ChlaMin) | (profChla(idNoDef) > g_decArgo_rtqcTest6ChlaMax));
   if (~isempty(idToFlag))
      profChlaQc(idNoDef(idToFlag)) = set_qc(profChlaQc(idNoDef(idToFlag)), g_decArgo_qcStrBad);
      qcFailed(6) = 1;
   end
end
% end

profChlaAdj = repmat(paramChla.fillValue, size(profChla));
profChlaAdjQc = repmat(g_decArgo_qcStrDef, size(profChla));
profChlaAdjQc(profChla ~= paramChla.fillValue) = profChlaQc(profChla ~= paramChla.fillValue);

if (all(profChla == paramChla.fillValue))
   if (all(profFluoChla == paramFluoChla.fillValue))
      fprintf('WARNING: Float #%d Cycle #%d%c: No available CHLA measurements\n', ...
         a_floatNum, cycleNumber(idProfChla), direction(idProfChla));
      return
   else
      fprintf('ERROR: Float #%d Cycle #%d%c: FLUORESCENCE_CHLA is available but no CHLA measurements - profile needs to be processed anew\n', ...
         a_floatNum, cycleNumber(idProfChla), direction(idProfChla));
      return
   end
end

profChlaFluo = [];
profChlaFluoQc = [];
profChlaFluoAdj = [];
profChlaFluoAdjQc = [];
if (~isempty(idChlaFluo))
   profChlaFluo = chlaFluoData(idProfChla, idOk);
   profChlaFluoQc = repmat(g_decArgo_qcStrDef, size(profChlaFluo));
   profChlaFluoQc(profChlaFluo ~= paramChlaFluo.fillValue) = g_decArgo_qcStrGood;

   % apply TEST 15: supplemental sensor exclusion list test
   % BUT ONLY FOR CHLA_FLUORESCENCE
   % if (qcPassed(15) == 1)
   idNoDef = find(profChlaFluo ~= paramChlaFluo.fillValue);
   if (~isempty(idNoDef))

      if (julD(idProfChla) ~= paramJuld.fillValue)

         % read exclusion list file
         fId = fopen(a_exclusionListPathFileName, 'r');
         if (fId == -1)
            fprintf('WARNING: TEST015: Float #%d Cycle #%d%c: Unable to open exclusion list file (%s) - test #15 not performed\n', ...
               a_floatNum, cycleNumber(idProfChla), direction(idProfChla), a_exclusionListPathFileName);
         else
            fileContents = textscan(fId, '%s', 'delimiter', ',');
            fclose(fId);
            fileContents = fileContents{:};
            if (rem(size(fileContents, 1), 7) ~= 0)
               fprintf('WARNING: TEST015: Float #%d Cycle #%d%c: Unable to parse exclusion list file (%s) - test #15 not performed\n', ...
                  a_floatNum, cycleNumber(idProfChla), direction(idProfChla), a_exclusionListPathFileName);
            else

               exclusionListInfo = reshape(fileContents, 7, size(fileContents, 1)/7)';

               % retrieve information for the current float
               idF = find(strcmp(num2str(a_floatNum), exclusionListInfo(:, 1)) == 1);

               % apply the exclusion list information
               for id = 1:length(idF)

                  % retrieve exclusion listed parameter name
                  paramName = exclusionListInfo{idF(id), 2};
                  if (~strcmp(paramName, 'CHLA_FLUORESCENCE'))
                     continue
                  end

                  startDate = exclusionListInfo{idF(id), 3};
                  endDate = exclusionListInfo{idF(id), 4};
                  qcVal = exclusionListInfo{idF(id), 5};

                  startDateJuld = datenum(startDate, 'yyyymmdd') - g_decArgo_janFirst1950InMatlab;
                  endDateJuld = '';
                  if (~isempty(endDate))
                     endDateJuld = datenum(endDate, 'yyyymmdd') - g_decArgo_janFirst1950InMatlab;
                  end

                  if (((isempty(endDateJuld)) && (julD(idProfChla) >= startDateJuld)) || ...
                        ((julD(idProfChla) >= startDateJuld) && (julD(idProfChla) <= endDateJuld)))

                     % apply the test
                     profChlaFluoQc(idNoDef) = set_qc(profChlaFluoQc(idNoDef), qcVal);
                     qcFailed(15) = 1;
                  end
               end
            end
         end
      end
   end
   % end

   % report QC = 3 values from TEST 19
   % if (qcPassed(19) == 1)
   idToFlag = find(profFluoChlaQc == g_decArgo_qcStrCorrectable);
   profChlaFluoQc(idToFlag) = set_qc(profChlaFluoQc(idToFlag), g_decArgo_qcStrCorrectable);
   % end

   % apply TEST 6: global range test
   % if (qcPassed(6) == 1)
   idNoDef = find(profChlaFluo ~= paramChlaFluo.fillValue);
   if (~isempty(idNoDef))
      % initialize Qc flags
      profChlaFluoQc(idNoDef) = set_qc(profChlaFluoQc(idNoDef), g_decArgo_qcStrGood);
      % apply the test
      idToFlag = find((profChlaFluo(idNoDef) < g_decArgo_rtqcTest6ChlaMin) | (profChlaFluo(idNoDef) > g_decArgo_rtqcTest6ChlaMax));
      if (~isempty(idToFlag))
         profChlaFluoQc(idNoDef(idToFlag)) = set_qc(profChlaFluoQc(idNoDef(idToFlag)), g_decArgo_qcStrBad);
         qcFailed(6) = 1;
      end
   end
   % end

   profChlaFluoAdj = repmat(paramChlaFluo.fillValue, size(profChlaFluo));
   profChlaFluoAdjQc = repmat(g_decArgo_qcStrDef, size(profChlaFluo));
   profChlaFluoAdjQc(profChlaFluo ~= paramChla.fillValue) = profChlaFluoQc(profChlaFluo ~= paramChla.fillValue);
else
   fprintf('INFO: Float #%d Cycle #%d%c: CHLA_FLUORESCENCE is missing\n', ...
      a_floatNum, cycleNumber(idProfChla), direction(idProfChla));
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% retrieve PHYSIO_RATIO to adjust CHLA

if ((positionQc(idProfChla) == g_decArgo_qcStrGood) || (positionQc(idProfChla) == g_decArgo_qcStrInterpolated))
   physioRatio = get_chla_cor_fact_data(longitude(idProfChla), latitude(idProfChla));
   chlaAdjQc = g_decArgo_qcStrGood;
   commentType = 'extracted';
   if (isnan(physioRatio))
      if (~isnan(g_copq_physioRatioLastProfValidPos))
         physioRatio = g_copq_physioRatioLastProfValidPos;
         chlaAdjQc = g_decArgo_qcStrProbablyGood;
         commentType = 'last good FV';
         fprintf('WARNING: Float #%d Cycle #%d%c: No PHYSIO_RATIO available, using the one of the last profile with valid position (PHYSIO_RATIO = %g)\n', ...
            a_floatNum, cycleNumber(idProfChla), direction(idProfChla), g_copq_physioRatioLastProfValidPos);
      else
         physioRatio = 2;
         chlaAdjQc = g_decArgo_qcStrProbablyGood;
         commentType = 'default';
         fprintf('WARNING: Float #%d Cycle #%d%c: No PHYSIO_RATIO available, using (PHYSIO_RATIO = 2)\n', ...
            a_floatNum, cycleNumber(idProfChla), direction(idProfChla));
      end
   else
      g_copq_physioRatioLastProfValidPos = physioRatio;
   end
else
   if (~isnan(g_copq_physioRatioLastProfValidPos))
      physioRatio = g_copq_physioRatioLastProfValidPos;
      chlaAdjQc = g_decArgo_qcStrProbablyGood;
      commentType = 'last good BP';
      fprintf('WARNING: Float #%d Cycle #%d%c: Profile with a missing or bad position, using PHYSIO_RATIO of the last profile with valid position (PHYSIO_RATIO = %g)\n', ...
         a_floatNum, cycleNumber(idProfChla), direction(idProfChla), g_copq_physioRatioLastProfValidPos);
   else
      physioRatio = 2;
      chlaAdjQc = g_decArgo_qcStrProbablyGood;
      commentType = 'default';
      fprintf('WARNING: Float #%d Cycle #%d%c: Profile with a missing or bad position, using (PHYSIO_RATIO = 2)\n', ...
         a_floatNum, cycleNumber(idProfChla), direction(idProfChla));
   end
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% apply TEST 63: CHLA specific test

qcPassed63 = 0;
if (~isnan(a_scaleFactChla))

   if (~isempty(idPresChla) && ...
         ~isempty(idFluoChla) && ~isempty(idChla))

      profPresFluoChla = profPresChla;
      profPresFluoChlaQc = profPresChlaQc;

      if (length(profPresFluoChla) == length(profFluoChla))

         if (any(profFluoChla ~= paramFluoChla.fillValue))

            prelimDarkChla = '';
            if (cycleNumber(idProfChla) > 1)

               % retrieve PRELIM_DARK_CHLA from NetCDF scientific calibration
               % information
               prelimDarkChlaStr = '';
               findInCyNum = cycleNumber(idProfChla) - 1;
               [~, fileName, fileExt] = fileparts(a_bProfInputFileName);
               [outputProfPath, ~, ~] = fileparts(a_bProfOutputFileName);
               while (isempty(prelimDarkChlaStr) && (findInCyNum > 0))

                  bfileName = ['BR' fileName(3:end-3) sprintf('%03d', findInCyNum) fileExt];
                  bFileToFind = [outputProfPath '/' bfileName];
                  if ~(exist(bFileToFind, 'file') == 2)
                     bfileName = ['BD' fileName(3:end-3) sprintf('%03d', findInCyNum) fileExt];
                     bFileToFind = [outputProfPath '/' bfileName];
                  end

                  if (exist(bFileToFind, 'file') == 2)

                     % retrieve information on CHLA adjustments
                     wantedVars = [ ...
                        {'PARAMETER'} ...
                        {'SCIENTIFIC_CALIB_COEFFICIENT'} ...
                        {'SCIENTIFIC_CALIB_DATE'} ...
                        ];

                     [ncBFileData] = get_data_from_nc_file(bFileToFind, wantedVars);

                     chlaCalibDate = [];
                     chlaCalibCoef = [];

                     scientificCalibParameter = get_data_from_name('PARAMETER', ncBFileData);
                     scientificCalibCoefficient = get_data_from_name('SCIENTIFIC_CALIB_COEFFICIENT', ncBFileData);
                     scientificCalibDate = get_data_from_name('SCIENTIFIC_CALIB_DATE', ncBFileData);
                     [~, nParam, nCalib, nProf] = size(scientificCalibParameter);
                     for idP = 1:nProf
                        for idCalib = 1:nCalib
                           for idParam = 1:nParam
                              paramName = deblank(scientificCalibParameter(:, idParam, idCalib, idP)');
                              if (~isempty(paramName))
                                 if (strcmp(paramName, 'CHLA'))
                                    calibDate = deblank(scientificCalibDate(:, idParam, idCalib, idP)');
                                    if (~isempty(calibDate))
                                       chlaCalibDate(end+1) = datenum(calibDate, 'yyyymmddHHMMSS') - g_decArgo_janFirst1950InMatlab;
                                       chlaCalibCoef{end+1} = deblank(scientificCalibCoefficient(:, idParam, idCalib, idP)');
                                    end
                                 end
                              end
                           end
                        end
                     end
                     if (~isempty(chlaCalibDate))
                        [~, idCalib] = max(chlaCalibDate);
                        calibCoef = chlaCalibCoef{idCalib};
                        prelimDarkChlaStr = parse_calib_coef(calibCoef, 'PRELIM_DARK_CHLA');

                        if (~isempty(prelimDarkChlaStr))
                           [prelimDarkChla, count, errmsg, nextIndex] = sscanf(prelimDarkChlaStr(2:end-1),'%g,');
                           if (isempty(errmsg))
                              prelimDarkChla = prelimDarkChla';
                           else
                              fprintf('RTQC_ERROR: TEST063: Float #%d Cycle #%d%c: error while parsing PRELIM_DARK_CHLA in file %s\n', ...
                                 a_floatNum, cycleNumber(idProfChla), direction(idProfChla), bFileToFind);
                              prelimDarkChlaStr = '';
                           end
                           % else
                           %    fprintf('RTQC_ERROR: TEST063: Float #%d Cycle #%d: PRELIM_DARK_CHLA not found in file %s\n', ...
                           %       a_floatNum, cycleNumber(idProfChla), bFileToFind);
                        end
                     end
                  end
                  if (isempty(prelimDarkChlaStr))
                     findInCyNum = findInCyNum - 1;
                  end
               end
            end

            % retrieve the CTD data ('R' version)
            [profPresCtd, profPresCtdQc, ...
               profTempCtd, profTempCtdQc, ...
               profPsalCtd, profPsalCtdQc] = ...
               get_ctd_data(a_floatNum, a_cProfInputFileName, ...
               paramPres.fillValue, paramTemp.fillValue, paramPsal.fillValue);

            % apply CHLA specific test
            qcPassed = [qcPassed, ones(size(qcPassed))*idProfChla];
            qcFailed = [qcFailed, ones(size(qcFailed))*idProfChla];
            [profChlaQc, profChlaAdj, profChlaAdjQc, ...
               profChlaFluoQc, profChlaFluoAdj, profChlaFluoAdjQc, ...
               chlaAdjInfo, ...
               qcPassed, qcFailed, ...
               ~, ~] = ...
               add_chla_rtqc_to_profile_file_specific( ...
               a_floatNum, cycleNumber(idProfChla), ...
               profPresFluoChla, profPresFluoChlaQc, paramPres.fillValue, ...
               profFluoChla, profFluoChlaQc, paramFluoChla.fillValue, ...
               profChla, profChlaQc, paramChla.fillValue, ...
               profChlaAdj, profChlaAdjQc, paramChla.fillValue, ...
               profChlaFluo, profChlaFluoQc, paramChla.fillValue, ...
               a_darkCountChla, a_scaleFactChla, prelimDarkChla, ...
               physioRatio, chlaAdjQc, ...
               profPresCtd, profPresCtdQc, paramPres.fillValue, ...
               profTempCtd, profTempCtdQc, paramTemp.fillValue, ...
               profPsalCtd, profPsalCtdQc, paramPsal.fillValue, ...
               julD(idProfChla), juldQc(idProfChla), ...
               longitude(idProfChla), latitude(idProfChla), positionQc(idProfChla), ...
               qcPassed(6), idProfChla, ...
               qcPassed, qcFailed, ...
               [], []);
            qcPassed = qcPassed(:, 1);
            qcFailed = qcFailed(:, 1);

            if (~isempty(profChlaQc))

               chlaAdjInfoTab{2} = chlaAdjInfo;

               qcPassed(63) = 1;
               qcPassed63 = 1;
               if (any((profChlaQc == g_decArgo_qcStrProbablyGood) | ...
                     (profChlaQc == g_decArgo_qcStrCorrectable)))
                  qcFailed(63) = 1;
               end
            end
         end
      else
         fprintf('ERROR: Float #%d Cycle #%d%c: profPresFluoChla and profChla sizes incompatible\n', ...
            a_floatNum, cycleNumber(idProfChla), direction(idProfChla));
      end
   end
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

if (qcPassed63 == 0)

   % set CHLA_QC = '3' when something is missing for TEST 63
   idNoDef = find(profChla ~= paramChla.fillValue);
   if (~isempty(idNoDef))
      profChlaQc(idNoDef) = set_qc(profChlaQc(idNoDef), g_decArgo_qcStrCorrectable);

      qcPassed(63) = 1;
      qcFailed(63) = 1;
   end

   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   % apply basic CHLA RT adjustment

   idNoDef = find(profChla ~= paramChla.fillValue);
   if (~isempty(idNoDef))
      profChlaAdj(idNoDef) = profChla(idNoDef)/physioRatio;

      % use existing CHLA_ADJUSTED_QC if any
      if (any(profChlaAdjQc ~= g_decArgo_qcStrDef))
         profChlaAdjQc = chlaDataAdjQc(idProfChla, idOk);
      end

      % set CHLA_ADJUSTED_QC = '2' for a profile with a missing or bad position
      profChlaAdjQc(idNoDef) = set_qc(profChlaAdjQc(idNoDef), chlaAdjQc);

      % adjustment information for NetCDF files
      chlaAdjInfo = [];
      chlaAdjInfo.equation = 'CHLA_ADJUSTED = CHLA/PHYSIO_RATIO';
      chlaAdjInfo.coefficient = sprintf('PHYSIO_RATIO = %g', physioRatio);
      chlaAdjInfo.comment = 'CHLA real time adjustment (following recommendations of Sauzede et al., 2025 (https://doi.org/10.17882/105732)). ';
      switch (commentType)
         case 'extracted'
            % chlaAdjInfo.comment = [chlaAdjInfo.comment 'The present PHYSIO_RATIO is extracted from the LUT at the float position.'];
            chlaAdjInfo.comment = [chlaAdjInfo.comment 'PHYSIO_RATIO extracted from the LUT.'];
            % chlaAdjInfo.comment = [chlaAdjInfo.comment 'CASE = EXTRACTED.'];
         case 'last good FV'
            % chlaAdjInfo.comment = [chlaAdjInfo.comment 'At the float position, the value in the LUT is at Fill Value, so the PHYSIO_RATIO is set to the last good extracted value.'];
            chlaAdjInfo.comment = [chlaAdjInfo.comment 'PHYSIO_RATIO set to the last good extracted value.'];
            % chlaAdjInfo.comment = [chlaAdjInfo.comment 'CASE = LAST_GOOD_FV.'];
         case 'last good BP'
            % chlaAdjInfo.comment = [chlaAdjInfo.comment 'The float position is bad, so the PHYSIO_RATIO is set to the last good extracted value.'];
            chlaAdjInfo.comment = [chlaAdjInfo.comment 'PHYSIO_RATIO set to the last good extracted value.'];
            % chlaAdjInfo.comment = [chlaAdjInfo.comment 'CASE = LAST_GOOD_BP.'];
         case 'default'
            % chlaAdjInfo.comment = [chlaAdjInfo.comment 'The PHYSIO_RATIO is set to the Roesler’s default value of 2, as no extraction has been released since the float deployment.'];
            chlaAdjInfo.comment = [chlaAdjInfo.comment 'PHYSIO_RATIO set to the Roesler’s default value of 2.'];
            % chlaAdjInfo.comment = [chlaAdjInfo.comment 'CASE = DEFAULT.'];
      end
      chlaAdjInfoTab{1} = chlaAdjInfo;
   end

   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   % report QC = 3 values from TEST 19
   % if (qcPassed(19) == 1)
   idToFlag = find(profFluoChlaQc == g_decArgo_qcStrCorrectable);
   profChlaAdjQc(idToFlag) = g_decArgo_qcStrCorrectable;
   % end

   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   % apply TEST 6: global range test (for CHLA_ADJUSTED)

   % if (qcPassed(6) == 1)

   idNoDef = find(profChlaAdj ~= paramChla.fillValue);
   if (~isempty(idNoDef))
      qcPassed(6) = 1;

      % initialize Qc flags
      profChlaAdjQc(idNoDef) = set_qc(profChlaAdjQc(idNoDef), g_decArgo_qcStrGood);

      % apply the test
      idToFlag = find((profChlaAdj(idNoDef) < g_decArgo_rtqcTest6ChlaMin) | (profChlaAdj(idNoDef) > g_decArgo_rtqcTest6ChlaMax));
      if (~isempty(idToFlag))
         profChlaAdjQc(idNoDef(idToFlag)) = set_qc(profChlaAdjQc(idNoDef(idToFlag)), g_decArgo_qcStrBad);
         qcFailed(6) = 1;
      end
   end
   % end
end

% update data array
chlaDataQc(idProfChla, idOk) = profChlaQc;

chlaDataAdj(idProfChla, idOk) = profChlaAdj;
chlaDataAdjQc(idProfChla, idOk) = profChlaAdjQc;

if (~isempty(idChlaFluo))
   if (length(chlaAdjInfoTab) == 2)
      chlaFluoDataQc(idProfChla, idOk) = profChlaFluoQc;
      chlaFluoDataAdj(idProfChla, idOk) = profChlaFluoAdj;
      chlaFluoDataAdjQc(idProfChla, idOk) = profChlaFluoAdjQc;
   end
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% update file

% make a copy of the input mono profile file to be updated
[~, fileName, fileExtension] = fileparts(a_bProfInputFileName);
tmpProfOutputFileName = [a_tmpDirName '/' fileName fileExtension];
copy_file(a_bProfInputFileName, tmpProfOutputFileName);

% update N_CALIB_PARAM (+1 except if already empty) dimension
ok = update_dim_in_prof_file(a_floatNum, tmpProfOutputFileName);
if (~ok)
   fprintf('ERROR: Float #%d Cycle #%d%c: An error occured during update of N_CALIB dimension in updated file\n', ...
      a_floatNum, cycleNumber(idProfChla), direction(idProfChla));
   return
end

% date of the file update
dateUpdate = datestr(now_utc, 'yyyymmddHHMMSS');

% open the file to update
fCdf = netcdf.open(tmpProfOutputFileName, 'NC_WRITE');
if (isempty(fCdf))
   fprintf('ERROR: Unable to open NetCDF file: %s\n', tmpProfOutputFileName);
   return
end

try

   % retrieve idCalib to update SCIENTIFIC_CALIB_* information
   parameter = netcdf.getVar(fCdf, netcdf.inqVarID(fCdf, 'PARAMETER'));
   [~, nParam, nCalib, ~] = size(parameter);
   idCalib = nCalib - 1; % index 0 to nCalib-1 but with the last empty

   if (length(chlaAdjInfoTab) == 2) % nominal case TEST 63 passed

      % update data

      netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'CHLA_QC'), chlaDataQc');

      netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'CHLA_ADJUSTED'), chlaDataAdj');
      netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'CHLA_ADJUSTED_QC'), chlaDataAdjQc');

      profParamQcName = 'PROFILE_CHLA_QC';
      profParamQc = netcdf.getVar(fCdf, netcdf.inqVarID(fCdf, profParamQcName));
      if (any(profChlaAdj ~= paramChla.fillValue))
         profParamQc(idProfChla) = compute_profile_quality_flag(profChlaAdjQc);
      else
         profParamQc(idProfChla) = compute_profile_quality_flag(profChlaQc);
      end
      netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, profParamQcName), profParamQc);

      if (~isempty(idChlaFluo))

         netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'CHLA_FLUORESCENCE_QC'), chlaFluoDataQc');

         netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'CHLA_FLUORESCENCE_ADJUSTED'), chlaFluoDataAdj');
         netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'CHLA_FLUORESCENCE_ADJUSTED_QC'), chlaFluoDataAdjQc');

         profParamQcName = 'PROFILE_CHLA_FLUORESCENCE_QC';
         profParamQc = netcdf.getVar(fCdf, netcdf.inqVarID(fCdf, profParamQcName));
         if (any(profChlaFluoAdj ~= paramChlaFluo.fillValue))
            profParamQc(idProfChla) = compute_profile_quality_flag(profChlaFluoAdjQc);
         else
            profParamQc(idProfChla) = compute_profile_quality_flag(profChlaFluoQc);
         end
         netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, profParamQcName), profParamQc);

      end

      % update DATA_MODE
      dataModeNew = 'A';
      if (any(parameterDataMode(:, idProfChla) == 'D'))
         dataModeNew = 'D';
      end
      netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'DATA_MODE'), idProfChla-1, 1, dataModeNew);

      % update PARAMETER_DATA_MODE and SCIENTIFIC_CALIB_* information

      for idName = 1:2
         if (idName == 1)
            paramName = 'CHLA';
            stationParametersId = idChla;
         else
            paramName = 'CHLA_FLUORESCENCE';
            stationParametersId = idChlaFluo;
            if (isempty(stationParametersId))
               continue
            end
         end

         % update PARAMETER_DATA_MODE
         netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'PARAMETER_DATA_MODE'), ...
            fliplr([idProfChla-1 stationParametersId-1]), fliplr([1 1]), 'A');

         % update SCIENTIFIC_CALIB_* information
         idParam = -1;
         for idP = 1:nParam
            if (strcmp(deblank(parameter(:, idP, 1, idProfChla)'), paramName))
               idParam = idP;
               break
            end
         end
         if (idParam == -1)
            fprintf('ERROR: Float #%d Cycle #%d%c: Parameter %s not found in PARAMETER variable - calibration information not updated in updated file\n', ...
               a_floatNum, cycleNumber(idProfChla), direction(idProfChla), paramName);
            continue
         end

         if (idName == 1)
            if (isempty(chlaAdjInfoTab{2}.depthNPQ))
               equation = 'CHLA_ADJUSTED = ((FLUORESCENCE_CHLA-MEDIAN(PRELIM_DARK_CHLA))*SCALE_CHLA)/PHYSIO_RATIO';
            else
               equation = 'CHLA_ADJUSTED = CHLA_NPQ for PRES in [0,ZMaxFluo], CHLA_ADJUSTED = ((FLUORESCENCE_CHLA-MEDIAN(PRELIM_DARK_CHLA))*SCALE_CHLA)/PHYSIO_RATIO otherwise';
            end

            if (isempty(chlaAdjInfoTab{2}.depthNPQ))
               coefficient = sprintf('PRELIM_DARK_CHLA = [%s], SCALE_CHLA = %g, PHYSIO_RATIO = %g', ...
                  chlaAdjInfoTab{2}.prelimDarkChla, chlaAdjInfoTab{2}.scaleChla, chlaAdjInfoTab{2}.physioRatio);
            else
               coefficient = sprintf('CHLA_NPQ = %g, ZMaxFluo = %g, PRELIM_DARK_CHLA = [%s], SCALE_CHLA = %g, PHYSIO_RATIO = %g', ...
                  chlaAdjInfoTab{2}.chlaNPQ/2, chlaAdjInfoTab{2}.depthNPQ, ...
                  chlaAdjInfoTab{2}.prelimDarkChla, chlaAdjInfoTab{2}.scaleChla, chlaAdjInfoTab{2}.physioRatio);
            end

            comment = sprintf('CHLA real time adjustment (specified in http://dx.doi.org/10.13155/35385 and computed with MLD_LIMIT = %g, and following recommendations of Sauzede et al., 2025 (https://doi.org/10.17882/105732)). ', ...
               chlaAdjInfoTab{2}.mldLimit);

            switch (commentType)
               case 'extracted'
                  % comment = [comment 'The present PHYSIO_RATIO is extracted from the LUT at the float position.'];
                  comment = [comment 'PHYSIO_RATIO extracted from the LUT.'];
                  % comment = [comment 'CASE = EXTRACTED.'];
               case 'last good FV'
                  % comment = [comment 'At the float position, the value in the LUT is at Fill Value, so the PHYSIO_RATIO is set to the last good extracted value.'];
                  comment = [comment 'PHYSIO_RATIO set to the last good extracted value.'];
                  % comment = [comment 'CASE = LAST_GOOD_FV.'];
               case 'last good BP'
                  % comment = [comment 'The float position is bad, so the PHYSIO_RATIO is set to the last good extracted value.'];
                  comment = [comment 'PHYSIO_RATIO set to the last good extracted value.'];
                  % comment = [comment 'CASE = LAST_GOOD_BP.'];
               case 'default'
                  % comment = [comment 'The PHYSIO_RATIO is set to the Roesler’s default value of 2, as no extraction has been released since the float deployment.'];
                  comment = [comment 'PHYSIO_RATIO set to the Roesler’s default value of 2.'];
                  % comment = [comment 'CASE = DEFAULT.'];
            end
         else
            equation = 'CHLA_FLUORESCENCE_ADJUSTED = ((FLUORESCENCE_CHLA-MEDIAN(PRELIM_DARK_CHLA))*SCALE_CHLA)';

            coefficient = sprintf('PRELIM_DARK_CHLA = [%s], SCALE_CHLA = %g', ...
               chlaAdjInfoTab{2}.prelimDarkChla, chlaAdjInfoTab{2}.scaleChla);

            comment = sprintf('CHLA_FLUORESCENCE real time adjustment (specified in http://dx.doi.org/10.13155/35385 and computed with MLD_LIMIT = %g)', ...
               chlaAdjInfoTab{2}.mldLimit);
         end

         netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'SCIENTIFIC_CALIB_EQUATION'), ...
            fliplr([idProfChla-1 idCalib idParam-1 0]), fliplr([1 1 1 length(equation)]), equation');

         netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'SCIENTIFIC_CALIB_COEFFICIENT'), ...
            fliplr([idProfChla-1 idCalib idParam-1 0]), fliplr([1 1 1 length(coefficient)]), coefficient');

         netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'SCIENTIFIC_CALIB_COMMENT'), ...
            fliplr([idProfChla-1 idCalib idParam-1 0]), fliplr([1 1 1 length(comment)]), comment');

         netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'SCIENTIFIC_CALIB_DATE'), ...
            fliplr([idProfChla-1 idCalib idParam-1 0]), fliplr([1 1 1 length(dateUpdate)]), dateUpdate');
      end

   elseif (length(chlaAdjInfoTab) == 1) % TEST 63 not passed

      % update data

      netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'CHLA_QC'), chlaDataQc');

      netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'CHLA_ADJUSTED'), chlaDataAdj');
      netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'CHLA_ADJUSTED_QC'), chlaDataAdjQc');

      profParamQcName = 'PROFILE_CHLA_QC';
      profParamQc = netcdf.getVar(fCdf, netcdf.inqVarID(fCdf, profParamQcName));
      if (any(profChlaAdj ~= paramChla.fillValue))
         profParamQc(idProfChla) = compute_profile_quality_flag(profChlaAdjQc);
      else
         profParamQc(idProfChla) = compute_profile_quality_flag(profChlaQc);
      end
      netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, profParamQcName), profParamQc);

      % update DATA_MODE
      dataModeNew = 'A';
      if (any(parameterDataMode(:, idProfChla) == 'D'))
         dataModeNew = 'D';
      end
      netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'DATA_MODE'), idProfChla-1, 1, dataModeNew);

      paramName = 'CHLA';
      stationParametersId = idChla;

      % update PARAMETER_DATA_MODE
      netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'PARAMETER_DATA_MODE'), ...
         fliplr([idProfChla-1 stationParametersId-1]), fliplr([1 1]), 'A');

      % update SCIENTIFIC_CALIB_* information

      idParam = -1;
      for idP = 1:nParam
         if (strcmp(deblank(parameter(:, idP, 1, idProfChla)'), paramName))
            idParam = idP;
            break
         end
      end
      if (idParam == -1)
         fprintf('ERROR: Float #%d Cycle #%d: Parameter %s not found in PARAMETER variable - calibration information not updated in updated file\n', ...
            a_floatNum, cycleNumber(idProfChla), paramName);
      else

         equation = chlaAdjInfoTab{1}.equation;
         coefficient = chlaAdjInfoTab{1}.coefficient;
         comment = chlaAdjInfoTab{1}.comment;

         netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'SCIENTIFIC_CALIB_EQUATION'), ...
            fliplr([idProfChla-1 idCalib idParam-1 0]), fliplr([1 1 1 length(equation)]), equation');

         netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'SCIENTIFIC_CALIB_COEFFICIENT'), ...
            fliplr([idProfChla-1 idCalib idParam-1 0]), fliplr([1 1 1 length(coefficient)]), coefficient');

         netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'SCIENTIFIC_CALIB_COMMENT'), ...
            fliplr([idProfChla-1 idCalib idParam-1 0]), fliplr([1 1 1 length(comment)]), comment');

         netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'SCIENTIFIC_CALIB_DATE'), ...
            fliplr([idProfChla-1 idCalib idParam-1 0]), fliplr([1 1 1 length(dateUpdate)]), dateUpdate');
      end
   end

   % update miscellaneous information

   % retrieve the creation date of the file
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

   % update date
   netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'DATE_UPDATE'), dateUpdate);

   [~, ~, nHistory] = size(historyInstitution);
   idHistory = nHistory; % because it is the UNLIMITED dimension

   if ((qcPassed(6) == 1) || (qcPassed(63) == 1))

      % update history information for QCP$ and QCF$
      histoInstitution = 'IF';
      histoStep = 'ARGQ';
      histoSoftware = 'COPQ';
      histoSoftwareRelease = g_copq_addChlaRtqcAndAdjValuesVersion;

      for idHisto = 1:2
         if (idHisto == 1)
            histoAction = 'QCP$';
            histoQcTest = compute_qctest_hex(find(qcPassed == 1));
         else
            idHistory = idHistory + 1;
            histoAction = 'QCF$';
            histoQcTest = compute_qctest_hex(find(qcFailed == 1));
         end
         netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'HISTORY_INSTITUTION'), ...
            fliplr([idHistory idProfChla-1 0]), ...
            fliplr([1 1 length(histoInstitution)]), histoInstitution');
         netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'HISTORY_STEP'), ...
            fliplr([idHistory idProfChla-1 0]), ...
            fliplr([1 1 length(histoStep)]), histoStep');
         netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'HISTORY_SOFTWARE'), ...
            fliplr([idHistory idProfChla-1 0]), ...
            fliplr([1 1 length(histoSoftware)]), histoSoftware');
         netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'HISTORY_SOFTWARE_RELEASE'), ...
            fliplr([idHistory idProfChla-1 0]), ...
            fliplr([1 1 length(histoSoftwareRelease)]), histoSoftwareRelease');
         netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'HISTORY_DATE'), ...
            fliplr([idHistory idProfChla-1 0]), ...
            fliplr([1 1 length(dateUpdate)]), dateUpdate');
         netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'HISTORY_ACTION'), ...
            fliplr([idHistory idProfChla-1 0]), ...
            fliplr([1 1 length(histoAction)]), histoAction');
         netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'HISTORY_QCTEST'), ...
            fliplr([idHistory idProfChla-1 0]), ...
            fliplr([1 1 length(histoQcTest)]), histoQcTest');
      end
      idHistory = idHistory + 1;
   end

   % add history information that concerns the current program
   histoInstitution = 'IF';
   histoSoftware = 'COPQ';
   histoSoftwareRelease = g_copq_addChlaRtqcAndAdjValuesVersion;
   historyDate = dateUpdate;

   netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'HISTORY_INSTITUTION'), ...
      fliplr([idHistory idProfChla-1 0]), ...
      fliplr([1 1 length(histoInstitution)]), histoInstitution');
   netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'HISTORY_SOFTWARE'), ...
      fliplr([idHistory idProfChla-1 0]), ...
      fliplr([1 1 length(histoSoftware)]), histoSoftware');
   netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'HISTORY_SOFTWARE_RELEASE'), ...
      fliplr([idHistory idProfChla-1 0]), ...
      fliplr([1 1 length(histoSoftwareRelease)]), histoSoftwareRelease');
   netcdf.putVar(fCdf, netcdf.inqVarID(fCdf, 'HISTORY_DATE'), ...
      fliplr([idHistory idProfChla-1 0]), ...
      fliplr([1 1 length(dateUpdate)]), historyDate');

   netcdf.close(fCdf);

   % set output parameters
   o_modifiedFileFlag = 1;
   o_profOutputFileName = tmpProfOutputFileName;

catch MException
   netcdf.close(fCdf);
   rethrow(MException)
end

g_decArgo_profDataStruct = [];
g_decArgo_profDataStruct.cycleNumber = cycleNumber(idProfChla);
g_decArgo_profDataStruct.direction = direction(idProfChla);
g_decArgo_profDataStruct.juld = julD(idProfChla);
g_decArgo_profDataStruct.scaleChla = a_scaleFactChla;
g_decArgo_profDataStruct.darkPChla = nan;
if (length(chlaAdjInfoTab) == 2) % nominal case TEST 63 passed
   g_decArgo_profDataStruct.darkPChla = chlaAdjInfoTab{2}.darkPChla;
end
g_decArgo_profDataStruct.physioRatio = physioRatio;
g_decArgo_profDataStruct.chlaAdjQc = chlaAdjQc;
if (length(chlaAdjInfoTab) == 2) % nominal case TEST 63 passed
   g_decArgo_profDataStruct.chlaAdjQc = num2str(max(str2double(g_decArgo_profDataStruct.chlaAdjQc), str2double(chlaAdjInfoTab{2}.chlaAdjQc)));
end
g_decArgo_profDataStruct.chlaFluoAdjQC = nan;
if (length(chlaAdjInfoTab) == 2) % nominal case TEST 63 passed
   g_decArgo_profDataStruct.chlaFluoAdjQC = chlaAdjInfoTab{2}.chlaFluoAdjQc;
end
g_decArgo_profDataStruct.MTIME = profMtimeChla;
g_decArgo_profDataStruct.PRES = profPresChla;
g_decArgo_profDataStruct.PRES_QC = profPresChlaQc;
g_decArgo_profDataStruct.FLUORESCENCE_CHLA = profFluoChla;
g_decArgo_profDataStruct.CHLA = profChla;
g_decArgo_profDataStruct.CHLA_QC = profChlaQc;
g_decArgo_profDataStruct.CHLA_ADJUSTED = profChlaAdj;
g_decArgo_profDataStruct.CHLA_ADJUSTED_QC = profChlaAdjQc;
g_decArgo_profDataStruct.CHLA_FLUORESCENCE = profChlaFluo;
g_decArgo_profDataStruct.CHLA_FLUORESCENCE_QC = profChlaFluoQc;
g_decArgo_profDataStruct.CHLA_FLUORESCENCE_ADJUSTED = profChlaFluoAdj;
g_decArgo_profDataStruct.CHLA_FLUORESCENCE_ADJUSTED_QC = profChlaFluoAdjQc;

return

% ------------------------------------------------------------------------------
% Parse a string and look for the value of a given coefficient.
%
% SYNTAX :
%  [o_coefValue] = parse_calib_coef(a_calibCoefString, a_coefName)
%
% INPUT PARAMETERS :
%   a_calibCoefString : string to parse
%   a_coefName       : coefficient name
%
% OUTPUT PARAMETERS :
%   o_coefValue : coefficient value (empty if not found)
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   01/21/2015 - RNU - creation
% ------------------------------------------------------------------------------
function [o_coefValue] = parse_calib_coef(a_calibCoefString, a_coefName)

% output parameters initialization
o_coefValue = '';

remain = a_calibCoefString;
idF = strfind(remain, a_coefName);
if (~isempty(idF))
   remain = remain(idF+length(a_coefName)+1:end);
   idF1 = strfind(remain, '[');
   idF2 = strfind(remain, ']');
   if (~isempty(idF1) && ~isempty(idF2) && (idF1(1) < idF2(1)))
      o_coefValue = remain(idF1(1):idF2(1));
   end
end

return

% ------------------------------------------------------------------------------
% Decode RTQC results HEX code to get individual test results.
%
% SYNTAX :
%  [o_qcTestFlag] = get_qctest_flag(a_qcTestHex)
%
% INPUT PARAMETERS :
%   a_qcTestHex : HEX code
%
% OUTPUT PARAMETERS :
%   o_qcTestFlag : list of individual test results
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   03/04/2019 - RNU - creation
% ------------------------------------------------------------------------------
function [o_qcTestFlag] = get_qctest_flag(a_qcTestHex)

% output parameters initialization
o_qcTestFlag = '';


for id = 1:length(a_qcTestHex)
   o_qcTestFlag = [o_qcTestFlag dec2bin(hex2dec(a_qcTestHex(id)), 4)];
end

o_qcTestFlag = fliplr(o_qcTestFlag);
o_qcTestFlag(1) = [];
o_qcTestFlag = str2num(o_qcTestFlag')';

return

% ------------------------------------------------------------------------------
% retrieve CTD data and PRES data associated to CHLA profile.
%
% SYNTAX :
%  [o_profPresCtd, o_profPresCtdQc, ...
%    o_profTempCtd, o_profTempCtdQc, ...
%    o_profPsalCtd, o_profPsalCtdQc] = ...
%    get_ctd_data(a_floatNum, a_ncProfFileName, ...
%    a_presFillValue, a_tempFillValue, a_psalFillValue)
%
% INPUT PARAMETERS :
%   a_floatNum       : float WMO number
%   a_ncProfFileName : core profile NetCDF file path name
%   a_presFillValue  : fill value of the PRES parameter
%   a_tempFillValue  : fill value of the TEMP parameter
%   a_psalFillValue  : fill value of the PSAL parameter
%
% OUTPUT PARAMETERS :
%   o_profPresCtd          : CTD PRES data
%   o_profPresCtdQc        : CTD PRES QC data
%   o_profTempCtd          : CTD TEMP data
%   o_profTempCtdQc        : CTD TEMP QC data
%   o_profPsalCtd          : CTD PSAL data
%   o_profPsalCtdQc        : CTD PSAL QC data
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   11/27/2025 - RNU - creation
% ------------------------------------------------------------------------------
function [o_profPresCtd, o_profPresCtdQc, ...
   o_profTempCtd, o_profTempCtdQc, ...
   o_profPsalCtd, o_profPsalCtdQc] = ...
   get_ctd_data(a_floatNum, a_ncProfFileName, ...
   a_presFillValue, a_tempFillValue, a_psalFillValue)

% output parameters initialization
o_profPresCtd = [];
o_profPresCtdQc = [];
o_profTempCtd = [];
o_profTempCtdQc = [];
o_profPsalCtd = [];
o_profPsalCtdQc = [];


% retrieve data from profile file
wantedVars = [ ...
   {'VERTICAL_SAMPLING_SCHEME'} ...
   {'STATION_PARAMETERS'} ...
   {'MTIME'} ...
   {'PRES'} ...
   {'TEMP'} ...
   {'PSAL'} ...
   {'PRES_QC'} ...
   {'TEMP_QC'} ...
   {'PSAL_QC'} ...
   ];
ncProfData = get_data_from_nc_file(a_ncProfFileName, wantedVars);

verticalSamplingScheme = get_data_from_name('VERTICAL_SAMPLING_SCHEME', ncProfData)';
stationParameters = get_data_from_name('STATION_PARAMETERS', ncProfData);
mtimeData = get_data_from_name('MTIME', ncProfData)';
presData = get_data_from_name('PRES', ncProfData)';
tempData = get_data_from_name('TEMP', ncProfData)';
psalData = get_data_from_name('PSAL', ncProfData)';
presDataQc = get_data_from_name('PRES_QC', ncProfData)';
tempDataQc = get_data_from_name('TEMP_QC', ncProfData)';
psalDataQc = get_data_from_name('PSAL_QC', ncProfData)';

[~, nParam, ~] = size(stationParameters);
cpt = 0;
for idParam = 1:nParam
   paramName = deblank(stationParameters(:, idParam, 1)');
   if (~isempty(paramName))
      if (ismember(paramName, [{'PRES'} {'TEMP'} {'PSAL'}]))
         cpt = cpt + 1;
      end
   end
end
if (cpt ~= 3)
   fprintf('ERROR: Float #%d: PTS not present in file: %s\n', ...
      a_floatNum, a_ncProfFileName);
   return
end

% retrieve parameter FillValue from profile file
% wantedVarAtts = [ ...
%    {'PRES'} {'_FillValue'} ...
%    {'TEMP'} {'_FillValue'} ...
%    {'PSAL'} {'_FillValue'} ...
%    ];
% ncProfDataAtt = get_att_from_nc_file(a_ncProfFileName, wantedVarAtts);
%
% o_presCtdDataFillValue = get_att_from_name('PRES', '_FillValue', ncProfDataAtt);
% o_tempCtdDataFillValue = get_att_from_name('TEMP', '_FillValue', ncProfDataAtt);
% o_psalCtdDataFillValue = get_att_from_name('PSAL', '_FillValue', ncProfDataAtt);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% retrieve PRES CTD data

o_profPresCtd = presData(1, :);
o_profPresCtdQc = presDataQc(1, :);
o_profTempCtd = tempData(1, :);
o_profTempCtdQc = tempDataQc(1, :);
o_profPsalCtd = psalData(1, :);
o_profPsalCtdQc = psalDataQc(1, :);

% retrieve the near-surface profile Id
idNSProf = find(strncmp(cellstr(verticalSamplingScheme), 'Near-surface sampling:', length('Near-surface sampling:')));
if (~isempty(idNSProf))
   profPresCtd = presData(idNSProf, :);
   profPresCtdQc = presDataQc(idNSProf, :);
   profTempCtd = tempData(idNSProf, :);
   profTempCtdQc = tempDataQc(idNSProf, :);
   profPsalCtd = psalData(idNSProf, :);
   profPsalCtdQc = psalDataQc(idNSProf, :);

   o_profPresCtd = [profPresCtd, o_profPresCtd];
   o_profPresCtdQc = [profPresCtdQc, o_profPresCtdQc];
   o_profTempCtd = [profTempCtd, o_profTempCtd];
   o_profTempCtdQc = [profTempCtdQc, o_profTempCtdQc];
   o_profPsalCtd = [profPsalCtd, o_profPsalCtd];
   o_profPsalCtdQc = [profPsalCtdQc, o_profPsalCtdQc];
end

idToDel = find((o_profPresCtd == a_presFillValue) & ...
   (o_profTempCtd == a_tempFillValue) & ...
   (o_profPsalCtd == a_psalFillValue));
o_profPresCtd(idToDel) = [];
o_profPresCtdQc(idToDel) = [];
o_profTempCtd(idToDel) = [];
o_profTempCtdQc(idToDel) = [];
o_profPsalCtd(idToDel) = [];
o_profPsalCtdQc(idToDel) = [];

return

% ------------------------------------------------------------------------------
% Retrieve SCALE_CHLA and DARK_CHLA coefficients from NetCDF meta file.

% Compute pressure surface offset to use to adjust pressure measurements
% (according to Argo QC manual).
%
% SYNTAX :
%  [o_scaleFact, o_darkCount, o_noChlaFlag] = get_chla_coef_at_launch(a_ncMetaFilePathName)
%
% INPUT PARAMETERS :
%   a_ncMetaFilePathName : NetCDF meta file path name
%
% OUTPUT PARAMETERS :
%   o_scaleFact  : SCALE_CHLA coefficient value
%   o_darkCount  : DARK_CHLA coefficient value
%   o_noChlaFlag : 1: if no CHLA parameter in META file, 0 otherwise
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   11/26/2025 - RNU - creation
% ------------------------------------------------------------------------------
function [o_scaleFact, o_darkCount, o_noChlaFlag] = get_chla_coef_at_launch(a_ncMetaFilePathName)

% output parameters initialization
o_scaleFact = '';
o_darkCount = '';
o_noChlaFlag = 1;


% retrieve information from NetCDF file
wantedVars = [ ...
   {'PARAMETER'} ...
   {'PARAMETER_SENSOR'} ...
   {'PREDEPLOYMENT_CALIB_EQUATION'} ...
   {'PREDEPLOYMENT_CALIB_COEFFICIENT'}];
[ncData] = get_data_from_nc_file(a_ncMetaFilePathName, wantedVars);

param = get_data_from_name('PARAMETER', ncData);
paramSensor = get_data_from_name('PARAMETER_SENSOR', ncData);
preCalibEquation = get_data_from_name('PREDEPLOYMENT_CALIB_EQUATION', ncData);
preCalibCoefficient = get_data_from_name('PREDEPLOYMENT_CALIB_COEFFICIENT', ncData);

chlaId = nan;
[~, nParam] = size(param);
for idParam = 1:nParam
   paramName = deblank(param(:, idParam)');
   if (~isempty(paramName))
      if (strcmp(paramName, 'CHLA'))
         chlaId = idParam;
         break
      end
   end
end
if (isnan(chlaId))
   return
end
o_noChlaFlag = 0;

parameterSensor = deblank(paramSensor(:, chlaId)');
calibEquation = deblank(preCalibEquation(:, chlaId)');
calibCoefficient = deblank(preCalibCoefficient(:, chlaId)');

% parse PREDEPLOYMENT_CALIB_COEFFICIENT
scaleFact = '';
darkCount = '';
eqData = textscan(calibCoefficient, '%s', 'delimiter', ',');
eqData = eqData{:};
for id = 1:length(eqData)
   dataStr = eqData{id};
   if (any(strfind(dataStr, 'SCALE_CHLA')))
      idEq = strfind(dataStr, '=');
      if (length(idEq) == 1)
         label = strtrim(dataStr(1:idEq(1)-1));
         if (any(strfind(label, 'SCALE_CHLA')))
            valueStr = strtrim(dataStr(idEq(1)+1:end));
            [value, status] = str2num(valueStr);
            if (status == 1)
               scaleFact = value;
            end
         end
      end
   elseif (any(strfind(dataStr, 'DARK_CHLA')))
      idEq = strfind(dataStr, '=');
      if (length(idEq) == 1)
         label = strtrim(dataStr(1:idEq(1)-1));
         if (any(strfind(label, 'DARK_CHLA')))
            valueStr = strtrim(dataStr(idEq(1)+1:end));
            [value, status] = str2num(valueStr);
            if (status == 1)
               darkCount = value;
            end
         end
      end
   end
end

if (~isempty(scaleFact) && ~isempty(darkCount))
   o_scaleFact = scaleFact;
   o_darkCount = darkCount;
end

return

% ------------------------------------------------------------------------------
% Compute RTQC data for CHLA parameter and adjust CHLA data.
%
% SYNTAX :
% [o_profChlaQc, o_profChlaAdj, o_profChlaAdjQc, ...
%   o_profChlaFluoQc, o_profChlaFluoAdj, o_profChlaFluoAdjQc, ...
%   o_chlaAdjInfo, ...
%   o_testDoneList, o_testFailedList, ...
%   o_testDoneListForTraj, o_testFailedListForTraj] = ...
%   add_chla_rtqc_to_profile_file_specific( ...
%   a_floatNum, a_cyNum, ...
%   a_profPresFluoChla, a_profPresFluoChlaQc, a_presFluoChlaDataFillValue, ...
%   a_profFluoChla, a_profFluoChlaQc, a_fluoChlaDataFillValue, ...
%   a_profChla, a_profChlaQc, a_chlaDataFillValue, ...
%   a_profChlaAdj, a_profChlaAdjQc, a_chlaDataAdjFillValue, ...
%   a_profChlaFluo, a_profChlaFluoQc, a_chlaFluoDataFillValue, ...
%   a_darkChla, a_scaleChla, a_prelimDarkChla, ...
%   a_physioRatio, a_chlaAdjQcValueToSet, ...
%   a_profPres, a_profPresQc, a_presDataFillValue, ...
%   a_profTemp, a_profTempQc, a_tempDataFillValue, ...
%   a_profPsal, a_profPsalQc, a_psalDataFillValue, ...
%   a_julD, a_juldQc, ...
%   a_lon, a_lat, a_positionQc)
%
% INPUT PARAMETERS :
%   a_floatNum                  : float WMO number
%   a_cyNum                     : cycle number
%   a_profPresFluoChla          : pressures of the FLUORESCENCE_CHLA parameter
%                                 profile
%   a_profPresFluoChlaQc        : pressure Qcs of the FLUORESCENCE_CHLA
%                                 parameter profile
%   a_presFluoChlaDataFillValue : fill value of the PRES parameter
%   a_profFluoChla              : FLUORESCENCE_CHLA parameter profile
%   a_profFluoChlaQc            : Qcs of the FLUORESCENCE_CHLA parameter profile
%   a_fluoChlaDataFillValue     : fill value of the FLUORESCENCE_CHLA parameter
%   a_profChla                  : CHLA parameter profile
%   a_profChlaQc                : Qcs of the CHLA parameter profile
%   a_chlaDataFillValue         : fill value of the CHLA parameter
%   a_profChlaAdj               : CHLA_ADJUSTED parameter profile
%   a_profChlaAdjQc             : Qcs of the CHLA_ADJUSTED parameter profile
%   a_chlaDataAdjFillValue      : fill value of the CHLA_ADJUSTED parameter
%   a_profChlaFluo              : CHLA_FLUORESCENCE parameter profile
%   a_profChlaFluoQc            : Qcs of the CHLA_FLUORESCENCE parameter profile
%   a_chlaDataFluoFillValue     : fill value of the CHLA_FLUORESCENCE parameter
%   a_darkChla                  : launch DARK_CHLA calibration coefficient
%   a_scaleChla                 : launch SCALE_CHLA calibration coefficient
%   a_prelimDarkChla            : list of 5 first FLUORESCENCE_CHLA profile min
%                                 values
%   a_physioRatio               : PHYSIO_RATIO coefficient
%   a_chlaAdjQcValueToSet       : QC to set to CHLA_ADJUSTED_QC
%   a_profPres                  : pressures of the CTD profile
%   a_profPresQc                : pressure Qcs of the CTD profile
%   a_presDataFillValue         : fill value of the PRES parameter
%   a_profTemp                  : temperatures of the CTD profile
%   a_profTempQc                : temperature Qcs of the CTD profile
%   a_tempDataFillValue         : fill value of the TEMP parameter
%   a_profPsal                  : salinities of the CTD profile
%   a_profPsalQc                : salinity Qcs of the CTD profile
%   a_psalDataFillValue         : fill value of the PSAL parameter
%   a_julD                      : JULD of the profile
%   a_juldQc                    : JULD_QC of the profile
%   a_lon                       : LONGITUDE of the profile
%   a_lat                       : LATITUDE of the profile
%   a_positionQc                : POSITION_QC of the profile
%   a_test6Flag                 : RTQC Test 6 flag
%   a_profId                    : profile Id in RTQC reported variables
%   a_testDoneList              : input test done list
%   a_testFailedList            : input test failed list
%   a_testDoneListForTraj       : input test done list for traj
%   a_testFailedListForTraj     : input test failed list for traj
%
% OUTPUT PARAMETERS :
%   o_profChlaQc            : QCs of the CHLA parameter profile
%   o_profChlaAdj           : CHLA_ADJUSTED parameter profile
%   o_profChlaAdjQc         : QCs of the CHLA_ADJUSTED parameter profile
%   o_profChlaFluoQc        : QCs of the CHLA_FLUORESCENCE parameter profile
%   o_profChlaFluoAdj       : CHLA_FLUORESCENCE_ADJUSTED parameter profile
%   o_profChlaFluoAdjQc     : QCs of the CHLA_FLUORESCENCE_ADJUSTED parameter profile
%   o_chlaAdjInfo           : output information on CHLA adjustment
%   o_testDoneList          : output test done list
%   o_testFailedList        : output test failed list
%   o_testDoneListForTraj   : output test done list for traj
%   o_testFailedListForTraj : output test failed list for traj
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   04/27/2023 - RNU - creation
%   04/11/2025 - RNU - update to use physioRatio specific coefficients
% ------------------------------------------------------------------------------
function [ ...
   o_profChlaQc, o_profChlaAdj, o_profChlaAdjQc, ...
   o_profChlaFluoQc, o_profChlaFluoAdj, o_profChlaFluoAdjQc, ...
   o_chlaAdjInfo, ...
   o_testDoneList, o_testFailedList, ...
   o_testDoneListForTraj, o_testFailedListForTraj] = ...
   add_chla_rtqc_to_profile_file_specific( ...
   a_floatNum, a_cyNum, ...
   a_profPresFluoChla, a_profPresFluoChlaQc, a_presFluoChlaDataFillValue, ...
   a_profFluoChla, a_profFluoChlaQc, a_fluoChlaDataFillValue, ...
   a_profChla, a_profChlaQc, a_chlaDataFillValue, ...
   a_profChlaAdj, a_profChlaAdjQc, a_chlaDataAdjFillValue, ...
   a_profChlaFluo, a_profChlaFluoQc, a_chlaFluoDataFillValue, ...
   a_darkChla, a_scaleChla, a_prelimDarkChla, ...
   a_physioRatio, a_chlaAdjQcValueToSet, ...
   a_profPres, a_profPresQc, a_presDataFillValue, ...
   a_profTemp, a_profTempQc, a_tempDataFillValue, ...
   a_profPsal, a_profPsalQc, a_psalDataFillValue, ...
   a_julD, a_juldQc, ...
   a_lon, a_lat, a_positionQc, ...
   a_test6Flag, a_profId, ...
   a_testDoneList, a_testFailedList, ...
   a_testDoneListForTraj, a_testFailedListForTraj)

% output parameters initialization
o_profChlaQc = [];
o_profChlaAdj = [];
o_profChlaAdjQc = [];
o_profChlaFluoQc = [];
o_profChlaFluoAdj = [];
o_profChlaFluoAdjQc = [];
o_chlaAdjInfo = [];
o_testDoneList = a_testDoneList;
o_testFailedList = a_testFailedList;
o_testDoneListForTraj = a_testDoneListForTraj;
o_testFailedListForTraj = a_testFailedListForTraj;

% global default values
global g_decArgo_janFirst1950InMatlab;

% QC flag values
global g_decArgo_qcStrGood;          % '1'
global g_decArgo_qcStrProbablyGood;  % '2'
global g_decArgo_qcStrCorrectable;   % '3'
global g_decArgo_qcStrBad;           % '4'
global g_decArgo_qcStrChanged;       % '5'
global g_decArgo_qcStrInterpolated;  % '8'

% CHLA range min/max for RTQC test 6 (global range test)
global g_decArgo_rtqcTest6ChlaMin;
global g_decArgo_rtqcTest6ChlaMax;


MIN_PROF_DEPTH_FOR_DARK_ESTIMATION_1 = 950;
MIN_PROF_DEPTH_FOR_DARK_ESTIMATION_2 = 5;

MLD_LIMIT = 0.03;

zMaxFluo = '';
chlaNPQ = '';

if (isempty(a_darkChla) || isempty(a_scaleChla))
   fprintf('RTQC_WARNING: Float #%d Cycle #%d: Empty DARK_CHLA/SCALE_CHLA: unable to process RTQC CHLA\n', ...
      a_floatNum, a_cyNum);
   return
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% update CHLA_QC
o_profChlaQc = a_profChlaQc;
idNoDef = find(a_profChla ~= a_chlaDataFillValue);
o_profChlaQc(idNoDef) = set_qc(o_profChlaQc(idNoDef), g_decArgo_qcStrCorrectable);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% update CHLA_FLUORESCENCE_QC
if (~isempty(a_profChlaFluo))
   o_profChlaFluoQc = a_profChlaFluoQc;
   idNoDef = find(a_profChlaFluo ~= a_chlaFluoDataFillValue);
   o_profChlaFluoQc(idNoDef) = set_qc(o_profChlaFluoQc(idNoDef), g_decArgo_qcStrGood);
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% DARK ESTIMATION

% fprintf('RTQC_VERB: TEST063: Float #%d Cycle #%d: DARK ESTIMATION\n', ...
%    a_floatNum, a_cyNum);

% process current cycle
idNoDef = find((a_profPresFluoChla ~= a_presFluoChlaDataFillValue) & ...
   (a_profFluoChla ~= a_fluoChlaDataFillValue));
if (~isempty(idNoDef))
   iDarkChla = '';
   floatDarkChla = '';

   % first version
   % MIN_PROF_DEPTH_FOR_DARK_ESTIMATION = 950;
   % if (any(a_profPresFluoChla(idNoDef) > MIN_PROF_DEPTH_FOR_DARK_ESTIMATION))
   %    iDarkChla = min(a_profFluoChla(idNoDef));
   % end

   % second version
   if (any(a_profPresFluoChla(idNoDef) > MIN_PROF_DEPTH_FOR_DARK_ESTIMATION_1))
      if (any(a_profPresFluoChla(idNoDef) > MIN_PROF_DEPTH_FOR_DARK_ESTIMATION_2))
         idMeas = find(a_profPresFluoChla(idNoDef) > MIN_PROF_DEPTH_FOR_DARK_ESTIMATION_2);
         iDarkChla = min(median_filter(a_profFluoChla(idNoDef(idMeas)), 5));
      end
   end

   % if (~isempty(iDarkChla))
   %    fprintf('RTQC_VERB: TEST063: Float #%d Cycle #%d: iDARK = %g\n', ...
   %       a_floatNum, a_cyNum, iDarkChla);
   % else
   %    fprintf('RTQC_VERB: TEST063: Float #%d Cycle #%d: no iDARK available\n', ...
   %       a_floatNum, a_cyNum);
   % end

   if (~isempty(a_prelimDarkChla))
      if (~isempty(iDarkChla))
         if (length(a_prelimDarkChla) < 5)
            a_prelimDarkChla = [a_prelimDarkChla iDarkChla];
         end
         darkPChla = median(a_prelimDarkChla);
         if (length(a_prelimDarkChla) == 5)
            floatDarkChla = darkPChla;
         else
            chlaAdjQCValue = g_decArgo_qcStrProbablyGood;
            chlaFluoAdjQCValue = g_decArgo_qcStrProbablyGood;
         end
      else
         darkPChla = median(a_prelimDarkChla);
         chlaAdjQCValue = g_decArgo_qcStrProbablyGood;
         chlaFluoAdjQCValue = g_decArgo_qcStrProbablyGood;
      end
   else
      if (~isempty(iDarkChla))
         darkPChla = iDarkChla;
         a_prelimDarkChla = [a_prelimDarkChla iDarkChla];
         chlaAdjQCValue = g_decArgo_qcStrProbablyGood;
         chlaFluoAdjQCValue = g_decArgo_qcStrProbablyGood;
      else
         darkPChla = a_darkChla;
         chlaAdjQCValue = g_decArgo_qcStrProbablyGood;
         chlaFluoAdjQCValue = g_decArgo_qcStrProbablyGood;
      end
   end

   % fprintf('RTQC_VERB: TEST063: Float #%d Cycle #%d: DARK’_CHLA  = %g\n', ...
   %    a_floatNum, a_cyNum, darkPChla);
   %
   % if (~isempty(floatDarkChla))
   %    fprintf('RTQC_VERB: TEST063: Float #%d Cycle #%d: FLOAT_DARK_CHLA = %g\n', ...
   %       a_floatNum, a_cyNum, floatDarkChla);
   % else
   %    fprintf('RTQC_VERB: TEST063: Float #%d Cycle #%d: no FLOAT_DARK_CHLA available\n', ...
   %       a_floatNum, a_cyNum);
   % end

   % quality of FLOAT_DARK_CHLA
   if (~isempty(floatDarkChla))
      if (abs(floatDarkChla - a_darkChla) < 0.25*a_darkChla)
         chlaAdjQCValue = g_decArgo_qcStrGood;
         chlaFluoAdjQCValue = g_decArgo_qcStrGood;

         % fprintf('RTQC_VERB: TEST063: Float #%d Cycle #%d: |FLOAT_DARK_CHLA - DARK_CHLA| < 0.25 * DARK_CHLA (|%g - %g| = %g < 0.25 * %g = %g)\n', ...
         %    a_floatNum, a_cyNum, ...
         %    floatDarkChla, a_darkChla, abs(floatDarkChla - a_darkChla), ...
         %    a_darkChla, 0.25*a_darkChla);
      else
         chlaAdjQCValue = g_decArgo_qcStrCorrectable;
         chlaFluoAdjQCValue = g_decArgo_qcStrCorrectable;
      end
   end

   % compute CHLA_ADJUSTED
   o_profChlaAdj = ones(size(a_profChla))*a_chlaDataFillValue;
   o_profChlaAdjQc = a_profChlaQc; % to report QC = 4 from global test range or QC = 3 from deepest pressure test

   idNoDef = find(a_profFluoChla ~= a_fluoChlaDataFillValue);
   o_profChlaAdj(idNoDef) = (a_profFluoChla(idNoDef) - darkPChla)*a_scaleChla;
   o_profChlaAdjQc(idNoDef) = set_qc(o_profChlaAdjQc(idNoDef), chlaAdjQCValue);

   % compute CHLA_FLUORESCENCE_ADJUSTED
   if (~isempty(a_profChlaFluo))
      o_profChlaFluoAdj = ones(size(a_profChlaFluo))*a_chlaFluoDataFillValue;
      o_profChlaFluoAdjQc = a_profChlaFluoQc; % to report QC = 4 from global test range or QC = 3 from deepest pressure test

      idNoDef = find(a_profFluoChla ~= a_fluoChlaDataFillValue);
      o_profChlaFluoAdj(idNoDef) = (a_profFluoChla(idNoDef) - darkPChla)*a_scaleChla;
      o_profChlaFluoAdjQc(idNoDef) = set_qc(o_profChlaFluoAdjQc(idNoDef), chlaFluoAdjQCValue);

      % apply range test to CHLA_FLUORESCENCE_ADJUSTED
      if (a_test6Flag == 1)

         o_testDoneList(6, a_profId) = 1;
         if (~isempty(o_testDoneListForTraj))
            o_testDoneListForTraj{6, a_profId} = [o_testDoneListForTraj{6, a_profId} idNoDef];
         end

         idToFlag = find((o_profChlaFluoAdj(idNoDef) < g_decArgo_rtqcTest6ChlaMin) | (o_profChlaFluoAdj(idNoDef) > g_decArgo_rtqcTest6ChlaMax));
         if (~isempty(idToFlag))
            o_profChlaFluoAdjQc(idNoDef(idToFlag)) = set_qc(o_profChlaFluoAdjQc(idNoDef(idToFlag)), g_decArgo_qcStrBad);

            o_testFailedList(6, a_profId) = 1;
            if (~isempty(o_testDoneListForTraj))
               o_testFailedListForTraj{6, a_profId} = [o_testFailedListForTraj{6, a_profId} idNoDef(idToFlag)];
            end
         end
      end
   end
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% NPQ CORRECTION

% fprintf('RTQC_VERB: TEST063: Float #%d Cycle #%d: NPQ CORRECTION\n', ...
%    a_floatNum, a_cyNum);

% determine solar elevation
if ((a_juldQc == g_decArgo_qcStrGood) && ((a_positionQc == g_decArgo_qcStrGood) || (a_positionQc == g_decArgo_qcStrInterpolated)))

   [~, sunAngle] = SolarAzEl(datestr(a_julD + g_decArgo_janFirst1950InMatlab, 'yyyy/mm/dd HH:MM:SS'), a_lat, a_lon, 0);

   % fprintf('RTQC_VERB: TEST063: Float #%d Cycle #%d: SUN_ANGLE  = %g\n', ...
   %    a_floatNum, a_cyNum, sunAngle);

   if (sunAngle > 0)

      % Mixed Layer Depth estimation

      % valid levels of the CTD profile
      idNoDefAndGoodPts = [];
      if (~isempty(a_profPres))
         idNoDefAndGoodPts = find((a_profPres ~= a_presDataFillValue) & ...
            (a_profPresQc ~= g_decArgo_qcStrCorrectable) & ...
            (a_profPresQc ~= g_decArgo_qcStrBad) & ...
            (a_profTemp ~= a_tempDataFillValue) & ...
            (a_profTempQc ~= g_decArgo_qcStrCorrectable) & ...
            (a_profTempQc ~= g_decArgo_qcStrBad) & ...
            (a_profPsal ~= a_psalDataFillValue) & ...
            (a_profPsalQc ~= g_decArgo_qcStrCorrectable) & ...
            (a_profPsalQc ~= g_decArgo_qcStrBad) ...
            );
      end

      mld = '';
      if (~isempty(idNoDefAndGoodPts))

         % Mixed Layer Depth estimation
         profPres = a_profPres(idNoDefAndGoodPts);
         profTemp = a_profTemp(idNoDefAndGoodPts);
         profPsal = a_profPsal(idNoDefAndGoodPts);

         % compute potential density around 10 m
         [~, idMin] = min(abs(profPres-10));
         sigma10 = potential_density_gsw(profPres(idMin), profTemp(idMin), profPsal(idMin), 0, a_lon, a_lat);

         % compute potential temperature and potential density
         sigma = potential_density_gsw(profPres, profTemp, profPsal, 0, a_lon, a_lat)';

         idF = find((sigma - sigma10) > MLD_LIMIT);
         if (~isempty(idF))
            mld = profPres(idF(1));
         end
      end

      % if (~isempty(mld))
      %    fprintf('RTQC_VERB: TEST063: Float #%d Cycle #%d: MLD = %g\n', ...
      %       a_floatNum, a_cyNum, mld);
      % else
      %    fprintf('RTQC_VERB: TEST063: Float #%d Cycle #%d: no MLD available\n', ...
      %       a_floatNum, a_cyNum);
      % end

      % valid levels of the PRES and CHLA_ADJUSTED profile
      idNoDefAndGood = find((a_profPresFluoChla ~= a_presFluoChlaDataFillValue) & ...
         (a_profPresFluoChlaQc ~= g_decArgo_qcStrCorrectable) & ...
         (a_profPresFluoChlaQc ~= g_decArgo_qcStrBad) & ...
         (o_profChlaAdj ~= a_chlaDataAdjFillValue) & ...
         (o_profChlaAdjQc ~= g_decArgo_qcStrCorrectable) & ...
         (o_profChlaAdjQc ~= g_decArgo_qcStrBad) ...
         );

      if (~isempty(idNoDefAndGood))
         if (~isempty(mld))

            profPresFluoChla = a_profPresFluoChla(idNoDefAndGood);
            profChlaAdj = o_profChlaAdj(idNoDefAndGood);

            profRes = median(diff(profPresFluoChla));
            if (profRes <= 1)
               filterSize = 11;
            elseif (profRes < 3)
               filterSize = 7;
            else
               filterSize = 5;
            end

            chlaSmooth = median_filter(profChlaAdj, filterSize);
            idPresOk = find((profPresFluoChla >= 0) & (profPresFluoChla <= 0.9*mld));

            if (~isempty(idPresOk))
               [chlaNPQ, idMax] = max(chlaSmooth(idPresOk));
               zMaxFluo = profPresFluoChla(idPresOk(idMax));

               % fprintf('RTQC_VERB: TEST063: Float #%d Cycle #%d: ZMaxFluo = %g, CHLA_SMOOTH(ZMaxFluo) = %g\n', ...
               %    a_floatNum, a_cyNum, zMaxFluo, chlaNPQ);

               idPresOk = find((a_profPresFluoChla ~= a_presFluoChlaDataFillValue) & ...
                  (a_profPresFluoChla <= zMaxFluo));

               o_profChlaAdj(idPresOk) = chlaNPQ;
               o_profChlaAdjQc(idPresOk) = set_qc(o_profChlaAdjQc(idPresOk), g_decArgo_qcStrChanged);
            end
         else
            idToFlag = find((a_profPresFluoChla ~= a_presFluoChlaDataFillValue) & ...
               (o_profChlaAdj ~= a_chlaDataAdjFillValue));
            o_profChlaAdjQc(idToFlag) = set_qc(a_profChlaAdjQc(idToFlag), g_decArgo_qcStrCorrectable);
         end
      end
   end
else
   fprintf('RTQC_WARNING: Float #%d Cycle #%d: Profile is not (or badly) dated and/or located: unable to compute sun angle for NPQ correction\n', ...
      a_floatNum, a_cyNum);
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Calibration slope adjustment

idNoDef = find(o_profChlaAdj ~= a_chlaDataAdjFillValue);
if (~isempty(idNoDef))

   o_profChlaAdj(idNoDef) = o_profChlaAdj(idNoDef)/a_physioRatio;

   % set CHLA_ADJUSTED_QC = '2' for a profile with a missing or bad position
   % or for a PHYSIO_RATIO set to 2 because not available in the LUT
   o_profChlaAdjQc(idNoDef) = set_qc(o_profChlaAdjQc(idNoDef), a_chlaAdjQcValueToSet);

   % apply range test to CHLA_ADJUSTED
   if (a_test6Flag == 1)

      o_testDoneList(6, a_profId) = 1;
      if (~isempty(o_testDoneListForTraj))
         o_testDoneListForTraj{6, a_profId} = [o_testDoneListForTraj{6, a_profId} idNoDef];
      end

      idToFlag = find((o_profChlaAdj(idNoDef) < g_decArgo_rtqcTest6ChlaMin) | (o_profChlaAdj(idNoDef) > g_decArgo_rtqcTest6ChlaMax));
      if (~isempty(idToFlag))
         o_profChlaAdjQc(idNoDef(idToFlag)) = set_qc(o_profChlaAdjQc(idNoDef(idToFlag)), g_decArgo_qcStrBad);

         o_testFailedList(6, a_profId) = 1;
         if (~isempty(o_testDoneListForTraj))
            o_testFailedListForTraj{6, a_profId} = [o_testFailedListForTraj{6, a_profId} idNoDef(idToFlag)];
         end
      end
   end
end

% update output parameters
o_chlaAdjInfo.mldLimit = MLD_LIMIT;
o_chlaAdjInfo.chlaNPQ = chlaNPQ;
o_chlaAdjInfo.depthNPQ = zMaxFluo;
prelimDarkChlaStr = sprintf('%g,', a_prelimDarkChla);
o_chlaAdjInfo.prelimDarkChla = prelimDarkChlaStr(1:end-1);
o_chlaAdjInfo.scaleChla = a_scaleChla;
o_chlaAdjInfo.darkPChla = darkPChla;
o_chlaAdjInfo.physioRatio = a_physioRatio;
o_chlaAdjInfo.chlaAdjQc = chlaAdjQCValue;
o_chlaAdjInfo.chlaFluoAdjQc = chlaFluoAdjQCValue;

return

% ------------------------------------------------------------------------------
% Compute median values of a set of data.
%
% SYNTAX :
%  [o_outputFiltVal] = median_filter(a_inputVal, a_size)
%
% INPUT PARAMETERS :
%   a_inputVal : input set of values
%   a_size     : size of the median filter
%
% OUTPUT PARAMETERS :
%   o_outputFiltVal : median values
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   11/15/2022 - RNU - creation
% ------------------------------------------------------------------------------
function [o_outputFiltVal] = median_filter(a_inputVal, a_size)

% output parameters initialization
o_outputFiltVal = nan(size(a_inputVal));


halfSize = fix(a_size/2);
for id = 1:length(a_inputVal)
   id1 = max(1, id-halfSize);
   id2 = min(length(a_inputVal), id+halfSize);
   o_outputFiltVal(id) = median(a_inputVal(id1:id2));
end

return

% ------------------------------------------------------------------------------
% Modify the value of a dimension in a NetCDF schema.
%
% SYNTAX :
%  [o_outputSchema] = update_dim_in_nc_schema(a_inputSchema, ...
%    a_dimName, a_dimVal)
%
% INPUT PARAMETERS :
%   a_inputSchema  : input NetCDF schema
%   a_dimName      : dimension name
%   a_dimVal       : dimension value
%
% OUTPUT PARAMETERS :
%   o_outputSchema  : output NetCDF schema
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   04/09/2014 - RNU - creation
% ------------------------------------------------------------------------------
function [o_outputSchema] = update_dim_in_nc_schema(a_inputSchema, ...
   a_dimName, a_dimVal)

% output parameters initialization
o_outputSchema = [];

% update the dimension
idDim = find(strcmp(a_dimName, {a_inputSchema.Dimensions.Name}) == 1, 1);

if (~isempty(idDim))
   a_inputSchema.Dimensions(idDim).Length = a_dimVal;

   % update the dimensions of the variables
   for idVar = 1:length(a_inputSchema.Variables)
      var = a_inputSchema.Variables(idVar);
      idDims = find(strcmp(a_dimName, {var.Dimensions.Name}) == 1);
      a_inputSchema.Variables(idVar).Size(idDims) = a_dimVal;
      for idDim = 1:length(idDims)
         a_inputSchema.Variables(idVar).Dimensions(idDims(idDim)).Length = a_dimVal;
      end
   end
else
   fprintf('ERROR: %s is not a dimension of the input schema\n', a_dimName);
end

o_outputSchema = a_inputSchema;

return

% ------------------------------------------------------------------------------
% Initialize XML report.
%
% SYNTAX :
%  init_xml_report(a_time)
%
% INPUT PARAMETERS :
%   a_time : start date of the run ('yyyymmddTHHMMSS' format)
%
% OUTPUT PARAMETERS :
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   12/12/2024 - RNU - creation
% ------------------------------------------------------------------------------
function init_xml_report(a_time)

import matlab.io.xml.dom.*

% DOM node of XML report
global g_copq_xmlReportDOMNode;

% decoder version
global g_copq_addChlaRtqcAndAdjValuesVersion;


% initialize XML report
docNode = Document('coriolis_function_report');
docRootNode = getDocumentElement(docNode);

newChild = createElement(docNode, 'comment');
textNode = 'Argo Coriolis ''nc_add_chla_rtqc_flags_and_adj_values'' tool)';
appendChild(newChild, createTextNode(docNode, textNode));
appendChild(docRootNode, newChild);

newChild = createElement(docNode, 'tool_version');
textNode = g_copq_addChlaRtqcAndAdjValuesVersion;
appendChild(newChild, createTextNode(docNode, textNode));
appendChild(docRootNode, newChild);

newChild = createElement(docNode, 'date');
textNode = datestr(datenum(a_time, 'yyyymmddTHHMMSSZ'), 'dd/mm/yyyy HH:MM:SS');
appendChild(newChild, createTextNode(docNode, textNode));
appendChild(docRootNode, newChild);

g_copq_xmlReportDOMNode = docNode;

return

% ------------------------------------------------------------------------------
% Finalize the XML report.
%
% SYNTAX :
%  [o_status] = finalize_xml_report(a_ticStartTime, a_logFileName, a_error)
%
% INPUT PARAMETERS :
%   a_ticStartTime : identifier for the "tic" command
%   a_logFileName  : log file path name of the run
%   a_error        : Matlab error
%
% OUTPUT PARAMETERS :
%   o_status : final status of the run
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   06/22/2020 - RNU - creation
% ------------------------------------------------------------------------------
function [o_status] = finalize_xml_report(a_ticStartTime, a_logFileName, a_error)

% DOM node of XML report
global g_copq_xmlReportDOMNode;

% report information structure
global g_copq_reportData;

% update or not the files
global g_copq_doItFlag;


% initalize final status
o_status = 'ok';

% finalize the report
docNode = g_copq_xmlReportDOMNode;
docRootNode = getDocumentElement(docNode);

if (g_copq_doItFlag == 1)
   newChild = createElement(docNode, 'updates');
else
   newChild = createElement(docNode, 'needed_updates');
end

if (g_copq_doItFlag == 1)
   newChildBis = createElement(docNode, 'updated_float_WMO_list');
else
   newChildBis = createElement(docNode, 'to_be_updated_float_WMO_list');
end
if (isfield(g_copq_reportData, 'float'))
   wmoList = sort(unique(g_copq_reportData.float));
   textNode = sprintf('%d ', wmoList);
   appendChild(newChildBis, createTextNode(docNode, textNode));
else
   textNode = '';
   appendChild(newChildBis, createTextNode(docNode, textNode));
end
appendChild(newChild, newChildBis);

% list of updated files
if (isfield(g_copq_reportData, 'monoProfFile'))
   for idFile = 1:length(g_copq_reportData.monoProfFile)
      if (g_copq_doItFlag == 1)
         newChildBis = createElement(docNode, 'updated_mono_profile_file');
      else
         newChildBis = createElement(docNode, 'to_be_updated_mono_profile_file');
      end
      textNode = g_copq_reportData.monoProfFile{idFile};
      appendChild(newChildBis, createTextNode(docNode, textNode));
      appendChild(newChild, newChildBis);
   end
end
if (isfield(g_copq_reportData, 'multiProfFile'))
   multiProfFileList = unique(g_copq_reportData.multiProfFile);
   for idFile = 1:length(multiProfFileList)
      if (g_copq_doItFlag == 1)
         newChildBis = createElement(docNode, 'updated_multi_profile_file');
      else
         newChildBis = createElement(docNode, 'to_be_updated_multi_profile_file');
      end
      textNode = multiProfFileList{idFile};
      appendChild(newChildBis, createTextNode(docNode, textNode));
      appendChild(newChild, newChildBis);
   end
end
if (isfield(g_copq_reportData, 'trajFile'))
   for idFile = 1:length(g_copq_reportData.trajFile)
      if (g_copq_doItFlag == 1)
         newChildBis = createElement(docNode, 'updated_trajectory_file');
      else
         newChildBis = createElement(docNode, 'to_be_updated_trajectory_file');
      end
      textNode = g_copq_reportData.trajFile{idFile};
      appendChild(newChildBis, createTextNode(docNode, textNode));
      appendChild(newChild, newChildBis);
   end
end

appendChild(docRootNode, newChild);

% retrieve information from the log file
[infoMsg, warningMsg, errorMsg] = parse_log_file(a_logFileName);

if (~isempty(infoMsg))
   for idMsg = 1:length(infoMsg)
      newChild = createElement(docNode, 'info');
      textNode = infoMsg{idMsg};
      appendChild(newChild, createTextNode(docNode, textNode));
      appendChild(docRootNode, newChild);
   end
end

if (~isempty(warningMsg))
   for idMsg = 1:length(warningMsg)
      newChild = createElement(docNode, 'warning');
      textNode = warningMsg{idMsg};
      appendChild(newChild, createTextNode(docNode, textNode));
      appendChild(docRootNode, newChild);
   end
end

if (~isempty(errorMsg))
   for idMsg = 1:length(errorMsg)
      newChild = createElement(docNode, 'error');
      textNode = errorMsg{idMsg};
      appendChild(newChild, createTextNode(docNode, textNode));
      appendChild(docRootNode, newChild);
   end
   o_status = 'nok';
end

% add matlab error
if (~isempty(a_error))
   o_status = 'nok';
   
   newChild = createElement(docNode, 'matlab_error');

   for idE = 1:length(a_error)
      errStruct = a_error(idE);

      newChildBis = createElement(docNode, 'error_message');
      textNode = regexprep(errStruct.message, newline, ': ');
      appendChild(newChildBis, createTextNode(docNode, textNode));
      appendChild(newChild, newChildBis);

      for idS = 1:size(errStruct.stack, 1)
         newChildBis = createElement(docNode, 'stack_line');
         textNode = sprintf('Line: %3d File: %s (func: %s)', ...
            errStruct.stack(idS). line, ...
            errStruct.stack(idS). file, ...
            errStruct.stack(idS). name);
         appendChild(newChildBis, createTextNode(docNode, textNode));
         appendChild(newChild, newChildBis);
      end
   end
   appendChild(docRootNode, newChild);
end

newChild = createElement(docNode, 'duration');
textNode = format_time(toc(a_ticStartTime)/3600);
appendChild(newChild, createTextNode(docNode, textNode));
appendChild(docRootNode, newChild);

newChild = createElement(docNode, 'status');
textNode = o_status;
appendChild(newChild, createTextNode(docNode, textNode));
appendChild(docRootNode, newChild);

return

% ------------------------------------------------------------------------------
% Retrieve INFO, WARNING and ERROR messages from the log file.
%
% SYNTAX :
%  [o_decInfoMsg, o_decWarningMsg, o_decErrorMsg] = parse_log_file(a_logFileName)
%
% INPUT PARAMETERS :
%   a_logFileName  : log file path name of the run
%
% OUTPUT PARAMETERS :
%   o_decInfoMsg     : DECODER INFO messages
%   o_decWarningMsg  : DECODER WARNING messages
%   o_decErrorMsg    : DECODER ERROR messages
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   05/11/2016 - RNU - creation
% ------------------------------------------------------------------------------
function [o_decInfoMsg, o_decWarningMsg, o_decErrorMsg] = parse_log_file(a_logFileName)

% output parameters initialization
o_decInfoMsg = [];
o_decWarningMsg = [];
o_decErrorMsg = [];

if (~isempty(a_logFileName))
   % read log file
   fId = fopen(a_logFileName, 'r');
   if (fId == -1)
      errorLine = sprintf('ERROR: Unable to open file: %s\n', a_logFileName);
      o_errorMsg = [o_errorMsg {errorLine}];
      return
   end
   fileContents = textscan(fId, '%s', 'delimiter', '\n');
   fclose(fId);

   if (~isempty(fileContents))
      % retrieve wanted messages
      fileContents = fileContents{:};
      if (~isempty(fileContents))
         idLine = 1;
         while (1)
            line = fileContents{idLine};
            if (strncmpi(line, 'INFO:', length('INFO:')))
               o_decInfoMsg = [o_decInfoMsg {strtrim(line(length('INFO:')+1:end))}];
            elseif (strncmpi(line, 'WARNING:', length('WARNING:')))
               o_decWarningMsg = [o_decWarningMsg {strtrim(line(length('WARNING:')+1:end))}];
            elseif (strncmpi(line, 'ERROR:', length('ERROR:')))
               o_decErrorMsg = [o_decErrorMsg {strtrim(line(length('ERROR:')+1:end))}];
            end
            idLine = idLine + 1;
            if (idLine > length(fileContents))
               break
            end
         end
      end
   end
end

return

% ------------------------------------------------------------------------------
% Duration format.
%
% SYNTAX :
%   [o_time] = format_time(a_time)
%
% INPUT PARAMETERS :
%   a_time : hour (in float)
%
% OUTPUT PARAMETERS :
%   o_time : formated duration
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   05/11/2016 - RNU - creation
% ------------------------------------------------------------------------------
function [o_time] = format_time(a_time)

% output parameters initialization
o_time = [];

if (a_time >= 0)
   sign = '';
else
   sign = '-';
end
a_time = abs(a_time);
h = fix(a_time);
m = fix((a_time-h)*60);
s = round(((a_time-h)*60-m)*60);
if (s == 60)
   s = 0;
   m = m + 1;
   if (m == 60)
      m = 0;
      h = h + 1;
   end
end
if (isempty(sign))
   o_time = sprintf('%02d:%02d:%02d', h, m, s);
else
   o_time = sprintf('%c %02d:%02d:%02d', sign, h, m, s);
end

return
