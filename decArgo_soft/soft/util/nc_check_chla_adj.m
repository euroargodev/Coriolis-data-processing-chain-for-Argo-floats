% ------------------------------------------------------------------------------
% Compare PHYSIO_RATIO coefficient used in CHLA adjustment with expected value.
%
% SYNTAX :
%   nc_check_chla_adj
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
%   07/07/2026 - RNU - creation
% ------------------------------------------------------------------------------
function nc_check_chla_adj(varargin)

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% CONFIGURATION - START
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% top directory of the input NetCDF files
DIR_INPUT_NC_FILES = 'C:\Users\jprannou\_DATA\B-PROF\meds\';

% default list of floats to process (should be set to '' if we want to process
% all the floats of the DIR_INPUT_NC_FILES directory)
FLOAT_LIST_FILE_NAME = ''; % process all the floats of the DIR_INPUT_NC_FILES directory
% FLOAT_LIST_FILE_NAME = 'C:\Users\jprannou\_RNU\DecArgo_soft\lists\_tmp.txt';
% FLOAT_LIST_FILE_NAME = 'C:\Users\jprannou\_RNU\DecArgo_soft\lists\___CHLA_floats.txt';

% Global Distribution of the Correction Factor used for CHLA RT adjustment
CHLA_COR_FACT_FILE = 'C:\Users\jprannou\_RNU\_ressources\CHLA_COR_FACT\fluo_to_chl_physiological_ratio_LUT_20260402.nc';

% directory to store the log file
DIR_LOG_FILE = 'C:\Users\jprannou\_RNU\DecArgo_soft\work\log\';

% directory to store the csv file
DIR_CSVFILE = 'C:\Users\jprannou\_RNU\DecArgo_soft\work\csv\';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% CONFIGURATION - END
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% default values initialization
init_default_values;

% CHLA correction factor file path name
global g_decArgo_chlaCorFactFile;
g_decArgo_chlaCorFactFile = CHLA_COR_FACT_FILE;

% PHYSIO_RATIO value of the last profile with valid position
global g_copq_physioRatioLastProfValidPos;

% CSV file Id
global g_decArgo_csvsvFileId;


% store the start time of the run
currentTime = datestr(now, 'yyyymmddTHHMMSSZ');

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

logFile = [DIR_LOG_FILE '/nc_check_chla_adj' name '_' currentTime '.log'];

% create CSV file
csvFile = [DIR_CSVFILE '/nc_check_chla_adj' name '_' currentTime '.csv'];
g_decArgo_csvsvFileId = fopen(csvFile, 'wt');
if (g_decArgo_csvsvFileId == -1)
   fprintf('ERROR: Unable to create CSV output file: %s\n', ...
      csvFile);
   return
end
         
header = 'WMO;Cycle #;Expected PHYSIO_RATIO;Computed PHYSIO_RATIO;Diff PHYSIO_RATIO;DATE_UPDATE;Nb CHLA_ADJUSTED meas available;PRES1;CHLA1;CHLA_ADJUSTED1;PRES2;CHLA2;CHLA_ADJUSTED2';
fprintf(g_decArgo_csvsvFileId, '%s\n', header);

diary(logFile);
tic;

% process the floats
nbFloats = length(floatList);
for idFloat = 1:nbFloats

   floatNum = floatList(idFloat);
   floatNumStr = num2str(floatNum);
   fprintf('%03d/%03d %s\n', idFloat, nbFloats, floatNumStr);

   ncInputFloatDir = [DIR_INPUT_NC_FILES '/' num2str(floatNum) '/'];

   if ~(exist(ncInputFloatDir, 'dir') == 7)
      fprintf('WARNING: Float #%d: Float directory not found: %s\n', floatNum, ncInputFloatDir);
      continue
   end

   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   % process mono-profile files

   ncInputProfDir = [ncInputFloatDir '/profiles/'];

   if ~(exist(ncInputProfDir, 'dir') == 7)
      fprintf('INFO: Float #%d: Profile directory not found: %s\n', floatNum, ncInputProfDir);
      continue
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

      monoBProfInputFileName = ncInputFiles(idFile).name;
      monoBProfInputFilePathName = [ncInputProfDir '/' monoBProfInputFileName];

      % fprintf('   -%s\n', monoBProfInputFileName);

      % process current file
      process_profile_file( ...
         floatNum, ...
         monoBProfInputFilePathName);

   end
end

fclose(g_decArgo_csvsvFileId);

ellapsedTime = toc;
fprintf('done (Elapsed time is %.1f seconds)\n', ellapsedTime);

diary off;

return

% ------------------------------------------------------------------------------
% Compare PHYSIO_RATIO coefficient used in CHLA adjustment with expected value.
%
% SYNTAX :
%    process_profile_file(a_floatNum, a_bProfInputFileName)
%
% INPUT PARAMETERS :
%   a_floatNum           : float WMO number
%   a_bProfInputFileName : input bgc profile NetCDF file path name
%
% OUTPUT PARAMETERS :
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   07/07/2026 - RNU - creation
% ------------------------------------------------------------------------------
function process_profile_file(a_floatNum, a_bProfInputFileName)

% PHYSIO_RATIO value of the last profile with valid position
global g_copq_physioRatioLastProfValidPos;

% CSV file Id
global g_decArgo_csvsvFileId;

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

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% retrieve data from profile file
wantedVars = [ ...
   {'DATE_UPDATE'} ...
   {'STATION_PARAMETERS'} ...
   {'PARAMETER_DATA_MODE'} ...
   {'CYCLE_NUMBER'} ...
   {'DIRECTION'} ...
   {'LATITUDE'} ...
   {'LONGITUDE'} ...
   {'POSITION_QC'} ...
   {'PRES'} ...
   {'CHLA'} ...
   {'CHLA_QC'} ...
   {'CHLA_ADJUSTED'} ...
   {'CHLA_ADJUSTED_QC'} ...
   ];
[ncProfData] = get_data_from_nc_file(a_bProfInputFileName, wantedVars);

dateUpdate = get_data_from_name('DATE_UPDATE', ncProfData)';
stationParameters = get_data_from_name('STATION_PARAMETERS', ncProfData);
parameterDataMode = get_data_from_name('PARAMETER_DATA_MODE', ncProfData);
cycleNumber = get_data_from_name('CYCLE_NUMBER', ncProfData);
direction = get_data_from_name('DIRECTION', ncProfData);
latitude = get_data_from_name('LATITUDE', ncProfData);
longitude = get_data_from_name('LONGITUDE', ncProfData);
positionQc = get_data_from_name('POSITION_QC', ncProfData);
presData = get_data_from_name('PRES', ncProfData)';
chlaData = get_data_from_name('CHLA', ncProfData)';
chlaDataQc = get_data_from_name('CHLA_QC', ncProfData)';
chlaDataAdj = get_data_from_name('CHLA_ADJUSTED', ncProfData)';
chlaDataAdjQc = get_data_from_name('CHLA_ADJUSTED_QC', ncProfData)';

if (isempty(chlaData))
   return
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% retrieve CHLA N_PROF index
[~, nParam, nProf] = size(stationParameters);
idProfChla = '';
dataModeChla = '';
for idProf = 1:nProf
   for idParam = 1:nParam
      paramName = deblank(stationParameters(:, idParam, idProf)');
      if (~isempty(paramName))
         if (strcmp(paramName, 'CHLA'))
            if (~isempty(idProfChla))
               fprintf('ERROR: Float #%d Cycle #%d%c: CHLA parameter encountered in more than one N_PROF\n', ...
                  a_floatNum, cycleNumber(1), direction(1));
            end
            idProfChla = idProf;
            dataModeChla = parameterDataMode(idParam, idProfChla);
         end
      end
   end
   if (~isempty(idProfChla))
      break
   end
end
if (isempty(idProfChla))
   % fprintf('INFO: Float #%d Cycle #%d%c: No profile with CHLA parameter\n', ...
   %    a_floatNum, cycleNumber(1), direction(1));
   return
end
if (dataModeChla == 'D')
   % fprintf('INFO: Float #%d Cycle #%d%c: CHLA already in ''D'' mode\n', ...
   %    a_floatNum, cycleNumber(idProfChla), direction(idProfChla));
   return
end

% fprintf('@CHLA float@%d\n', a_floatNum);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% retrieve PHYSIO_RATIO to adjust CHLA

if ((positionQc(idProfChla) == g_decArgo_qcStrGood) || (positionQc(idProfChla) == g_decArgo_qcStrInterpolated))
   physioRatio = get_chla_cor_fact_data(longitude(idProfChla), latitude(idProfChla));
   if (isnan(physioRatio))
      if (~isnan(g_copq_physioRatioLastProfValidPos))
         physioRatio = g_copq_physioRatioLastProfValidPos;
      else
         physioRatio = 2;
      end
   else
      g_copq_physioRatioLastProfValidPos = physioRatio;
   end
else
   if (~isnan(g_copq_physioRatioLastProfValidPos))
      physioRatio = g_copq_physioRatioLastProfValidPos;
   else
      physioRatio = 2;
   end
end
expPhysioRatio = physioRatio;

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% retrieve CHLA related data

idOk = find((chlaDataAdjQc(idProfChla, :) ~= g_decArgo_qcStrDef) & ...
   (chlaDataAdjQc(idProfChla, :) ~= g_decArgo_qcStrMissing) & ...
   (chlaDataAdjQc(idProfChla, :) ~= g_decArgo_qcStrBad) & ...
   (chlaDataAdjQc(idProfChla, :) ~= g_decArgo_qcStrChanged) & ...
   (chlaDataAdj(idProfChla, :) ~= 0));

profPresChla = presData(idProfChla, idOk);

profChla = chlaData(idProfChla, idOk);
profChlaQc = chlaDataQc(idProfChla, idOk);

profChlaAdj = chlaDataAdj(idProfChla, idOk);
profChlaAdjQc = chlaDataAdjQc(idProfChla, idOk);

[psort, idsort] = sort(profPresChla);
if (length(idsort) < 2)
   fprintf('WARNING: Float #%d Cycle #%d%c: Cannot compute PHYSIO_RATIO from CHLA data (%d available CHLA_ADJUSTED measurements)\n', ...
      a_floatNum, cycleNumber(idProfChla), direction(idProfChla), length(idsort));
   return
end

profChlaAdj1 = profChlaAdj(idsort(1));
profChla1 = profChla(idsort(1));
id = 2;
while (id <= length(idsort))
   if (profChlaAdj(idsort(id)) ~= profChlaAdj(idsort(1)))
   % if ((profChlaAdj(idsort(id)) ~= profChlaAdj(idsort(1))) && ...
   %       (profPresChla(idsort(id)) ~= profPresChla(idsort(1))))
      break
   else
      id = id + 1;
   end
end
if (id <= length(idsort))
   profChlaAdj2 = profChlaAdj(idsort(id));
   profChla2 = profChla(idsort(id));

   physioRatio = (profChla2 - profChla1)/(profChlaAdj2 - profChlaAdj1);

   if (abs(physioRatio - expPhysioRatio) > 1e-4)
      fprintf('ERROR: Float #%d Cycle #%d%c: PHYSIO_RATIO expected (%.5f) and computed (%.5f differ) - (%d available CHLA_ADJUSTED measurements)\n', ...
         a_floatNum, cycleNumber(idProfChla), direction(idProfChla), ...
         expPhysioRatio, physioRatio, length(idsort));
      fprintf(g_decArgo_csvsvFileId, '%d;#%d%c;%.5f;%.5f;%.5f;%s;%d;%.2f;%.5f;%.5f;%.2f;%.5f;%.5f\n', ...
         a_floatNum, cycleNumber(idProfChla), direction(idProfChla), ...
         expPhysioRatio, physioRatio, abs(physioRatio - expPhysioRatio), dateUpdate, ...
         length(idsort), ...
         profPresChla(idsort(1)), profChla(idsort(1)), profChlaAdj(idsort(1)), ...
         profPresChla(idsort(id)), profChla(idsort(id)), profChlaAdj(idsort(id)));

      % fprintf('@%d@#%d%c@%.5f@%.5f@%.5f@%d\n', ...
      %    a_floatNum, cycleNumber(idProfChla), direction(idProfChla), ...
      %    expPhysioRatio, physioRatio, abs(physioRatio - expPhysioRatio), length(idsort));
   end
else
   fprintf('WARNING: Float #%d Cycle #%d%c: Cannot compute PHYSIO_RATIO from CHLA data (%d available CHLA_ADJUSTED measurements)\n', ...
      a_floatNum, cycleNumber(idProfChla), direction(idProfChla), length(idsort));
end

return
