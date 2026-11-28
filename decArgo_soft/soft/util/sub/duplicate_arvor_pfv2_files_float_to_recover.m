% ------------------------------------------------------------------------------
% Duplicate newly received files from ARVOR PFV2 float.
%
% SYNTAX :
%  duplicate_arvor_pfv2_files_float_to_recover( ...
%    a_floatWmo, a_floatLoginName, a_rsyncDir, a_spoolDir, a_outputDirName, a_maxFileAge)
%
% INPUT PARAMETERS :
%   a_floatWmo       : float WMO number
%   a_floatLoginName : float login name
%   a_rsyncDir       : RSYNC #1 directory
%   a_spoolDir       : SPOOL directory
%   a_outputDir      : output directory
%   a_maxFileAge     : max age (in hours) of the files to consider
%
% OUTPUT PARAMETERS :
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   09/16/2026 - RNU - creation
% ------------------------------------------------------------------------------
function duplicate_arvor_pfv2_files_float_to_recover( ...
   a_floatWmo, a_floatLoginName, a_rsyncDir, a_spoolDir, a_outputDirName, a_maxFileAge)

% list of PFV2 files
global g_decArgo_arvorPfv2FileTypeListCopy;


% type of files to copy
fileTypeList = g_decArgo_arvorPfv2FileTypeListCopy;

if ~(exist(a_outputDirName, 'dir') == 7)
   fprintf('Creating directory: %s\n', a_outputDirName);
   mkdir(a_outputDirName);
end

% current date
curUtcDate = now_utc;

% create the output directory of this float
floatOutputDirName = [a_outputDirName '/' a_floatLoginName '_' num2str(a_floatWmo)];
if ~(exist(floatOutputDirName, 'dir') == 7)
   mkdir(floatOutputDirName);
end
floatOutputDirName = [floatOutputDirName '/archive/'];
if ~(exist(floatOutputDirName, 'dir') == 7)
   mkdir(floatOutputDirName);
end

% copy files from DIR_INPUT_RSYNC_DATA
fprintf('DIR_INPUT_RSYNC_DATA files (%s):\n', a_rsyncDir);

fileNameList = [];
for idType = 1:length(fileTypeList)
   if (any(strfind(fileTypeList{idType}, 'TEC')) || any(strfind(fileTypeList{idType}, 'EOL')))
      files = dir([a_rsyncDir '/' a_floatLoginName '/' fileTypeList{idType}]);
      for idFile = 1:length(files)
         if ((curUtcDate - files(idFile).datenum) <= a_maxFileAge/24)
            fileNameList{end+1} = files(idFile).name;
         end
      end
   end
end
fileNameList = unique(fileNameList);

for idFile = 1:length(fileNameList)
   fileName = fileNameList{idFile};
   filePathName = [a_rsyncDir '/' a_floatLoginName '/' fileName];
   fileInfo = dir(filePathName);
   fileNameOut = [ ...
      fileName(1:end-7) '_' ...
      datestr(datenum(fileInfo.date, 'dd-mmmm-yyyy HH:MM:SS'), 'yyyymmddHHMMSS') ...
      fileName(end-6:end)];

   filePathNameOut = [floatOutputDirName '/' fileNameOut];
   if (exist(filePathNameOut, 'file') == 2)
      % file exists
      fprintf('%s => unchanged\n', fileNameOut);
   else
      % copy new file
      copy_file(filePathName, filePathNameOut);
      fprintf('%s => copy\n', fileNameOut);
   end
end

fprintf('\n');

% copy files from SPOOL_DIR
if (~isempty(a_spoolDir))
   fprintf('SPOOL_DIR files (%s):\n', a_spoolDir);

   fileNameList = [];
   for idType = 1:length(fileTypeList)
      if (any(strfind(fileTypeList{idType}, 'TEC')) || any(strfind(fileTypeList{idType}, 'EOL')))
         files = dir([a_spoolDir '/' a_floatLoginName '/' fileTypeList{idType}]);
         for idFile = 1:length(files)
            if ((curUtcDate - files(idFile).datenum) <= a_maxFileAge/24)
               fileNameList{end+1} = files(idFile).name;
            end
         end
      end
   end
   fileNameList = unique(fileNameList);

   for idFile = 1:length(fileNameList)
      fileName = fileNameList{idFile};
      filePathName = [a_spoolDir '/' a_floatLoginName '/' fileName];
      fileInfo = dir(filePathName);
      fileNameOut = [ ...
         fileName(1:end-7) '_' ...
         datestr(datenum(fileInfo.date, 'dd-mmmm-yyyy HH:MM:SS'), 'yyyymmddHHMMSS') ...
         fileName(end-6:end)];

      filePathNameOut = [floatOutputDirName '/' fileNameOut];
      if (exist(filePathNameOut, 'file') == 2)
         % file exists
         fprintf('%s => unchanged\n', fileNameOut);
      else
         % copy new file
         copy_file(filePathName, filePathNameOut);
         fprintf('%s => copy\n', fileNameOut);
      end
   end

   fprintf('\n');
end

return
