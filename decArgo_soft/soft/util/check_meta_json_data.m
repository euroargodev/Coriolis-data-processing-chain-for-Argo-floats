% ------------------------------------------------------------------------------
% Read META.json file information and look for anomalies.
%
% SYNTAX :
%   check_meta_json_data or check_meta_json_data(6900189, 7900118)
%
% INPUT PARAMETERS :
%   varargin : WMO number of floats to process
%
% OUTPUT PARAMETERS :
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   12/04/2025 - RNU - creation
% ------------------------------------------------------------------------------
function check_meta_json_data(varargin)

% directory of input META.json files
DIR_INPUT_META_JSON_FILES = 'C:\Users\jprannou\_DATA\IN\decArgo_config_floats\json_float_meta\';

% directory to store the log file
DIR_LOG_FILE = 'C:\Users\jprannou\_RNU\DecArgo_soft\work\log\';

% directory to store the csv file
DIR_CSV_FILE = 'C:\Users\jprannou\_RNU\DecArgo_soft\work\csv\';

% default list of floats to process
% FLOAT_LIST_FILE_NAME = 'C:\Users\jprannou\_RNU\DecArgo_soft\lists\_meta_json_list.txt';
FLOAT_LIST_FILE_NAME = '';

floatList = [];
if (nargin == 0)
   if (~isempty(FLOAT_LIST_FILE_NAME))
      % floats to process come from FLOAT_LIST_FILE_NAME
      floatListFileName = FLOAT_LIST_FILE_NAME;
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
   % process floats encountered in the DIR_INPUT_META_JSON_FILES directory

   floatFiles = dir([DIR_INPUT_META_JSON_FILES '/*.json']);
   for idFile = 1:length(floatFiles)

      floatFileName = floatFiles(idFile).name;
      idF = strfind(floatFileName, '_meta.json');
      if (~isempty(idF))
         [~, status] = str2num(floatFileName(1:idF-1));
         if (status)
            floatList = [floatList str2num(floatFileName(1:idF-1))];
         else
            fprintf('INFO: Ignored file: %s\n', floatFiles(idFile).name);
         end
      else
         fprintf('INFO: Ignored file: %s\n', floatFiles(idFile).name);
      end
   end
end

% create and start log file recording
if (nargin == 0)
   if (~isempty(FLOAT_LIST_FILE_NAME))
      [~, name, ~] = fileparts(floatListFileName);
      name = ['_' name];
   else
      name = '';
   end
else
   name = sprintf('_%d', floatList);
end

currentTime = datestr(now, 'yyyymmddTHHMMSS');

logFile = [DIR_LOG_FILE '/' 'check_meta_json_data' name '_' currentTime '.log'];
diary(logFile);
tic;

% create the CSV output file
outputFileName = [DIR_CSV_FILE '/' 'check_meta_json_data' name '_' currentTime '.csv'];
fidOut = fopen(outputFileName, 'wt');
if (fidOut == -1)
   return
end
header = ['WMO'];
fprintf(fidOut, '%s\n', header);

% process the floats
nbFloats = length(floatList);
for idFloat = 1:nbFloats
   
   floatNum = floatList(idFloat);
   fprintf('%03d/%03d %d\n', idFloat, nbFloats, floatNum);
   
   % json meta-data file for this float
   fileName = sprintf('%d_meta.json', floatNum);
   jsonInputFileName = [DIR_INPUT_META_JSON_FILES '/' fileName];
   
   if ~(exist(jsonInputFileName, 'file') == 2)
      fprintf('ERROR: Json meta-data file not found: %s\n', jsonInputFileName);
      continue
   end
   
   % read meta-data file
   metaData = loadjson(jsonInputFileName);

   % check unicity of SENSOR list elements
   if (~isempty(metaData.SENSOR))
      sensorList = struct2cell(metaData.SENSOR);
      if (length(sensorList) ~= length(unique(sensorList)))
         errStr = sprintf('%d;Duplicated sensors;', floatNum);
         fprintf('ERROR: File: %s\n', fileName);
         uSensorList = unique(sensorList);
         for id = 1:length(uSensorList)
            idF = find(strcmp(uSensorList{id}, sensorList));
            if (length(idF) > 1)
               fprintf('ERROR:    - %s : %d\n', uSensorList{id}, length(idF));
               errStr = [errStr sprintf('%s (%d);', uSensorList{id}, length(idF))];
            end
         end
         fprintf(fidOut, '%s\n', errStr(1:end-1));
      end
   else
      fprintf('ERROR: No SENSOR in file: %s\n', fileName);
      fprintf(fidOut, '%d;SENSOR empty\n', floatNum);
   end

   % check unicity of PARAMETER list elements
   if (~isempty(metaData.PARAMETER))
      paramList = struct2cell(metaData.PARAMETER);
      if (length(paramList) ~= length(unique(paramList)))
         errStr = sprintf('%d;Duplicated parameters;', floatNum);
         fprintf('ERROR: File: %s\n', fileName);
         uParamList = unique(paramList);
         for id = 1:length(uParamList)
            idF = find(strcmp(uParamList{id}, paramList));
            if (length(idF) > 1)
               fprintf('ERROR:    - %s : %d\n', uParamList{id}, length(idF));
               errStr = [errStr sprintf('%s (%d);', uParamList{id}, length(idF))];
            end
         end
         fprintf(fidOut, '%s\n', errStr(1:end-1));
      end
   else
      fprintf('ERROR: No PARAMETER in file: %s\n', fileName);
      fprintf(fidOut, '%d;PARAMETER empty\n', floatNum);
   end

end

fclose(fidOut);

ellapsedTime = toc;
fprintf('done (Elapsed time is %.1f seconds)\n', ellapsedTime);

diary off;

return
