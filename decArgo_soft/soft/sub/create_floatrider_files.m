% ------------------------------------------------------------------------------
% Unzip and untar the floatrider data archive to create the 6 incuded .eng
% files.
%
% SYNTAX :
%  create_floatrider_files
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
%   02/17/2026 - RNU - creation
% ------------------------------------------------------------------------------
function create_floatrider_files

% current float WMO number
global g_decArgo_floatNum;

% configuration values
global g_decArgo_dirOutputNetcdfFile;

% mode processing flags
global g_decArgo_realtimeFlag;

% temporary directory used to store generated NetCDF files
global g_decArgo_ncTempDir;

% list of NetCDF files to move at the end of the run
global g_decArgo_filesToMove;

% report information structure
global g_decArgo_reportStruct;

% to store FLOATRIDER data
global g_decArgo_floatriderData;

% output CSV file Id
global g_decArgo_outputCsvFileId;


% create output file directory
floatNumStr = num2str(g_decArgo_floatNum);
outputDirName = [g_decArgo_dirOutputNetcdfFile '/' floatNumStr '/'];
if ~(exist(outputDirName, 'dir') == 7)
   mkdir(outputDirName);
end
outputDirName = [outputDirName 'auxiliary/'];
if ~(exist(outputDirName, 'dir') == 7)
   mkdir(outputDirName);
end
outputDirName = [outputDirName 'floatrider/'];
if ~(exist(outputDirName, 'dir') == 7)
   mkdir(outputDirName);
end

% create a temp directory
if (g_decArgo_realtimeFlag == 1)
   DIR_TMP_FILE = [g_decArgo_ncTempDir 'tmp/'];
else
   DIR_TMP_FILE = [outputDirName 'tmp/'];
end
remove_directory(DIR_TMP_FILE);
mkdir(DIR_TMP_FILE);

% create output files
for idFile = 1:size(g_decArgo_floatriderData, 1)
   cycleNum = g_decArgo_floatriderData{idFile, 1};
   data = g_decArgo_floatriderData{idFile, 2};

   % create a .tar.gz archive with the data
   fileName = sprintf('fltrider_%03d.tar.gz', cycleNum);
   filePathName = [DIR_TMP_FILE fileName];

   fId = fopen(filePathName, 'w');
   if (fId == -1)
      fprintf('ERROR: Error while creating file : %s\n', ...
         filePathName);
      continue
   end
   fwrite(fId, data);
   fclose(fId);

   % uncompress the archive
   fileName = sprintf('fltrider_%03d.tar.gz', cycleNum);
   filePathName = [DIR_TMP_FILE fileName];
   try
      gunzip(filePathName, DIR_TMP_FILE);
   catch infos
      fprintf('ERROR: Float #%d: Failed while uncompressing file: %s (%s) - ignored\n', ...
         g_decArgo_floatNum, ...
         filePathName, ...
         infos.message);
      continue
   end

   % untar the archive
   fileName = sprintf('fltrider_%03d.tar', cycleNum);
   filePathName = [DIR_TMP_FILE fileName];
   try
      filePathNameList = untar(filePathName, DIR_TMP_FILE);
   catch infos
      fprintf('ERROR: Float #%d: Failed while uncompressing file: %s (%s) - ignored\n', ...
         g_decArgo_floatNum, ...
         filePathName, ...
         infos.message);
      continue
   end

   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   % create FLOATRIDER .eng files

   engFileNameList = [];
   engFilePathNameList = [];
   for idF = 1:length(filePathNameList)
      filePathName = filePathNameList{idF};
      [~, fileName, fileExt] = fileparts(filePathName);
      fileNameOut = [sprintf('%d_%03d_', g_decArgo_floatNum, cycleNum) fileName fileExt];
      
      if (g_decArgo_realtimeFlag == 1)

         % in RT decoder we don't generate existing FLOATRIDER files
         if (exist([outputDirName fileNameOut], 'file') == 2)
            continue
         end

         filePathNameOut = [g_decArgo_ncTempDir fileNameOut];

         % store information for the XML report
         g_decArgo_reportStruct.outputFloatriderAuxFiles = [g_decArgo_reportStruct.outputFloatriderAuxFiles ...
            {[outputDirName fileNameOut]}];

         % store NetCDF files to move
         g_decArgo_filesToMove = [g_decArgo_filesToMove; ...
            [{fileNameOut} {filePathNameOut} {[outputDirName fileNameOut]}]];
      else
         filePathNameOut = [outputDirName fileNameOut];
      end
      movefile(filePathName,  filePathNameOut);

      fprintf('Creating FLOATRIDER file (%s) ...\n', fileNameOut);

      engFileNameList{end+1} = fileNameOut;
      engFilePathNameList{end+1} = filePathNameOut;
   end
   if (isempty(engFileNameList))
      continue
   end

   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   % decode FLOATRIDER .eng files into CSV or NetCDF files (depending of decoder
   % used)

   for idLoop = 1:2
      if (idLoop == 1)
         pattern = '_tm_p1';
      else
         pattern = '_tm_p2';
      end
      idF = strfind(engFileNameList, pattern);
      idF = find(~cellfun(@isempty, idF));
      if (~isempty(idF))

         [outputFileList] = decode_floatrider_eng_file(engFilePathNameList(idF), cycleNum, DIR_TMP_FILE);
         
         for idF = 1:length(outputFileList)
            filePathName = outputFileList{idF};
            [~, fileName, fileExtension] = fileparts(filePathName);
            fileNameOut = [fileName, fileExtension];

            if (g_decArgo_realtimeFlag == 1)
               filePathNameOut = [g_decArgo_ncTempDir fileNameOut];

               % store information for the XML report
               g_decArgo_reportStruct.outputFloatriderAuxFiles = [g_decArgo_reportStruct.outputFloatriderAuxFiles ...
                  {[outputDirName fileNameOut]}];

               % store NetCDF files to move
               g_decArgo_filesToMove = [g_decArgo_filesToMove; ...
                  [{fileNameOut} {filePathNameOut} {[outputDirName fileNameOut]}]];
            else
               filePathNameOut = [outputDirName fileNameOut];
            end
            movefile(filePathName,  filePathNameOut);
         end
      end
   end
end

% delete the temp directory
remove_directory(DIR_TMP_FILE);

return
