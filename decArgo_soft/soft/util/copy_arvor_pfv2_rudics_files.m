% ------------------------------------------------------------------------------
% Make a copy of the Arvor PFV2 RUDICS files from DIR_INPUT_RSYNC_DATA to
% IRIDIUM_DATA_DIRECTORY.
%
% SYNTAX :
%   copy_arvor_pfv2_rudics_files or copy_arvor_pfv2_rudics_files(6900189, 7900118)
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
%   01/12/2026 - RNU - creation
% ------------------------------------------------------------------------------
function copy_arvor_pfv2_rudics_files(varargin)

% mode processing flags
global g_decArgo_realtimeFlag;
global g_decArgo_delayedModeFlag;

% default values initialization
init_default_values;

% list of PFV2 files
global g_decArgo_arvorPfv2FileTypeListCopy;


% type of files to copy
fileTypeList = g_decArgo_arvorPfv2FileTypeListCopy;

% configuration parameters
configVar = [];
configVar{end+1} = 'FLOAT_LIST_FILE_NAME';
configVar{end+1} = 'FLOAT_INFORMATION_FILE_NAME';
configVar{end+1} = 'DIR_INPUT_RSYNC_DATA';
configVar{end+1} = 'IRIDIUM_DATA_DIRECTORY';

% get configuration parameters
g_decArgo_realtimeFlag = 0;
g_decArgo_delayedModeFlag = 0;
[configVal, unusedVarargin, inputError] = get_config_dec_argo(configVar, []);
floatListFileName = configVal{1};
floatInformationFileName = configVal{2};
inputDirName = configVal{3};
outputDirName = configVal{4};

if (nargin == 0)
   % floats to process come from floatListFileName
   if ~(exist(floatListFileName, 'file') == 2)
      fprintf('File not found: %s\n', floatListFileName);
      return
   end

   fprintf('Floats from list: %s\n', floatListFileName);
   floatList = load(floatListFileName);
else
   % floats to process come from input parameters
   floatList = cell2mat(varargin);
end

% read the list to associate a WMO number to a login name
[numWmoList, listDecId, loginNameList, listFrameLen, ...
   listCycleTime, listDriftSamplingPeriod, listDelay, ...
   listLaunchDate, listLaunchLon, listLaunchLat, ...
   listRefDay, listEndDate, listDmFlag] = get_floats_info(floatInformationFileName);
if (isempty(numWmoList))
   return
end

% copy RUDICS files
nbFloats = length(floatList);
for idFloat = 1:nbFloats

   floatNum = floatList(idFloat);
   floatNumStr = num2str(floatNum);
   fprintf('%03d/%03d %s\n', idFloat, nbFloats, floatNumStr);

   % find the login name of the float
   [loginName] = find_login_name(floatNum, numWmoList, loginNameList);
   if (isempty(loginName))
      return
   end

   % create the output directory of this float
   floatOutputDirName = [outputDirName '/' loginName '_' floatNumStr];
   if ~(exist(floatOutputDirName, 'dir') == 7)
      mkdir(floatOutputDirName);
   end
   floatOutputDirName = [floatOutputDirName '/archive/'];
   if ~(exist(floatOutputDirName, 'dir') == 7)
      mkdir(floatOutputDirName);
   end
   updatedDirName = [floatOutputDirName '/updated_files/']; % to store old versions of files that have been updated in the rudics server
   if ~(exist(updatedDirName, 'dir') == 7)
      mkdir(updatedDirName);
   end
   unusedDirName = [floatOutputDirName '/unused_files/']; % to store files that shold not be used (they need to be deleted from the rudics server)
   if ~(exist(unusedDirName, 'dir') == 7)
      mkdir(unusedDirName);
   end

   fileNameList = [];
   for idType = 1:length(fileTypeList)
      files = dir([inputDirName '/' loginName '/' fileTypeList{idType}]);
      for idFile = 1:length(files)
         fileNameList{end+1} = files(idFile).name;
      end
   end
   fileNameList = unique(fileNameList);

   for idFile = 1:length(fileNameList)
      fileName = fileNameList{idFile};
      filePathName = [inputDirName '/' loginName '/' fileName];
      fileInfo = dir(filePathName);
      idFP = strfind(fileName, '.');
      fileNameOut = [ ...
         fileName(1:idFP(1)-1) '_' ...
         datestr(datenum(fileInfo.date, 'dd-mmmm-yyyy HH:MM:SS'), 'yyyymmddHHMMSS') ...
         fileName(idFP(1):end)];

      filePathNameOut = [floatOutputDirName '/' fileNameOut];
      if (exist(filePathNameOut, 'file') == 2)
         % file exists
         fprintf('%s => unchanged\n', fileNameOut);
      else
         fileExist = dir([floatOutputDirName '/' fileName(1:end-4) '_*' fileName(end-3:end)]);
         if (~isempty(fileExist))
            % update existing file
            move_file([floatOutputDirName '/' fileExist.name], updatedDirName);
            copy_file(filePathName, filePathNameOut);
            fprintf('%s => copy (update of %s)\n', fileNameOut,fileExist.name);
         else
            % copy new file
            copy_file(filePathName, filePathNameOut);
            fprintf('%s => copy\n', fileNameOut);
         end
      end
   end

   fprintf('\n');

   % clean files to be processed
   switch(floatNum)

      case {9999995, 9999997}
         % file "001533_22IFR001_001_selftest.hex"
         delFile = dir([floatOutputDirName '/001533_22IFR001_001_selftest*.hex']);
         for idF = 1:length(delFile)
            move_file([floatOutputDirName '/' delFile(idF).name], unusedDirName);
            fprintf('MISC: %s - not used\n', delFile(idF).name);
         end
         
      case {9999996, 9999998}
         % files "*D6K-V1-GIFR*" and "*Maquette*" should not be kept
         delFile = [dir([floatOutputDirName '/*D6K-V1-GIFR*']); ...
            dir([floatOutputDirName '/*Maquette*'])];
         for idF = 1:length(delFile)
            move_file([floatOutputDirName '/' delFile(idF).name], unusedDirName);
            fprintf('MISC: %s - not used\n', delFile(idF).name);
         end
   end

end

return
