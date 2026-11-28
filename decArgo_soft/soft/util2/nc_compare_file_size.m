% ------------------------------------------------------------------------------
% Compare the file size of 2 sets of NetCDF files.
%
% SYNTAX :
%   nc_compare_file_size or nc_compare_file_size(6900189, 7900118)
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
%   05/13/2015 - RNU - creation
% ------------------------------------------------------------------------------
function nc_compare_file_size(varargin)

% top directory of the first set of NetCDF files
DIR_INPUT_NC_FILES1 = 'C:\Users\jprannou\_DATA\OUT\nc3_2_nc4\nc_input_decArgo_test\coriolis\';
DIR_INPUT_NC_FILES1 = 'C:\Users\jprannou\_DATA\B-PROF\dac\coriolis_102_go\';

% top directory of the second set of NetCDF files
DIR_INPUT_NC_FILES2 = 'C:\Users\jprannou\_DATA\OUT\nc3_2_nc4\nc_output_decArgo_test\coriolis\';
DIR_INPUT_NC_FILES2 = 'C:\Users\jprannou\_DATA\B-PROF_OUT\dac\coriolis_102_go\';


% default list of floats to convert
FLOAT_LIST_FILE_NAME = 'C:\Users\jprannou\_RNU\DecArgo_soft\lists\_tmp_argos.txt';
% FLOAT_LIST_FILE_NAME = 'C:\Users\jprannou\_RNU\DecArgo_soft\lists\_tmp_cts5_usea_2RAMSES.txt';
FLOAT_LIST_FILE_NAME = '';

% directory to store the log and the csv files
DIR_LOG_FILE = 'C:\Users\jprannou\_RNU\DecArgo_soft\work\log\';

% directory to store the CSV file
DIR_CSV_FILE = 'C:\Users\jprannou\_RNU\DecArgo_soft\work\csv\';

% default values initialization
init_default_values;


% input parameters management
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
   else
      dirNames = dir(DIR_INPUT_NC_FILES1);
      for idDir = 1:length(dirNames)
         dirName = dirNames(idDir).name;
         if (~strcmp(dirName, '.') && ~strcmp(dirName, '..'))
            if (dirNames(idDir).isdir == 1)
               floatList = [floatList str2double(dirName)];
            end
         end
      end
   end
else
   % floats to process come from input parameters
   floatList = cell2mat(varargin);
end

% create and start log file recording
name = '';
if (nargin == 0)
   if (~isempty(FLOAT_LIST_FILE_NAME))
      [pathstr, name, ext] = fileparts(FLOAT_LIST_FILE_NAME);
      name = ['_' name];
   end
else
   name = sprintf('_%d', floatList);
end

logFile = [DIR_LOG_FILE '/' 'nc_compare_file_size' name '_' datestr(now, 'yyyymmddTHHMMSS') '.log'];
diary(logFile);
tic;

% create the CSV output file
outputFileName = [DIR_CSV_FILE '/' 'nc_compare_file_size' name '_' datestr(now, 'yyyymmddTHHMMSS') '.csv'];
fidOut = fopen(outputFileName, 'wt');
if (fidOut == -1)
   return
end
header = ['File; Type; Size1 (Mb); Size2 (Mb); Size diff (%)'];
fprintf(fidOut, '%s\n', header);

% process the floats
sizeTot1 = 0;
sizeTot2 = 0;
nbFloats = length(floatList);
for idFloat = 1:nbFloats

   floatNum = floatList(idFloat);
   floatNumStr = num2str(floatNum);
   fprintf('%03d/%03d %s\n', idFloat, nbFloats, floatNumStr);
   
   for idDir = 1:2
      
      if (idDir == 1)
         ncFileDir1 = [DIR_INPUT_NC_FILES1 '/' num2str(floatNum) '/'];
         ncFileDir2 = [DIR_INPUT_NC_FILES2 '/' num2str(floatNum) '/'];
      else
         ncFileDir1 = [DIR_INPUT_NC_FILES1 '/' num2str(floatNum) '/profiles/'];
         ncFileDir2 = [DIR_INPUT_NC_FILES2 '/' num2str(floatNum) '/profiles/'];
      end
      
      if ((exist(ncFileDir1, 'dir') == 7) && (exist(ncFileDir2, 'dir') == 7))
         
         ncFiles1 = dir([ncFileDir1 '*.nc']);
         ncFiles1Name = {ncFiles1.name};
         ncFiles1Bytes = [ncFiles1.bytes];

         ncFiles2 = dir([ncFileDir2 '*.nc']);
         ncFiles2Name = {ncFiles2.name};
         ncFiles2Bytes = [ncFiles2.bytes];

         for idFile = 1:length(ncFiles1)
            fileName = ncFiles1Name{idFile};
            if (fileName(1) == 'B')
               type = 'b';
            else
               type = 'c';
            end
            idF = find(strcmp(ncFiles2Name, fileName));
            if (~isempty(idF))
               sizeDiff = 100*(ncFiles2Bytes(idF)-ncFiles1Bytes(idFile))/ncFiles1Bytes(idFile);
               fprintf(fidOut, '%s; %c; %.2f; %.2f; %.2f\n', ...
                  fileName, type, ncFiles1Bytes(idFile)/1048576, ncFiles2Bytes(idF)/1048576, sizeDiff);
               sizeTot1 = sizeTot1 + ncFiles1Bytes(idFile);
               sizeTot2 = sizeTot2 + ncFiles2Bytes(idF);
            else
               fprintf(fidOut, '%s; %c; %.2f; %.2f; %.2f\n', ...
                  fileName, type, ncFiles1Bytes(idFile)/1048576, nan, nan);
            end
         end

         ncFiles3Name = setdiff(ncFiles2Name, ncFiles1Name);
         for idFile = 1:length(ncFiles3Name)
            fileName = ncFiles3Name{idFile};
            ncFile = dir([ncFileDir2 fileName]);
            if (fileName(1) == 'B')
               type = 'b';
            else
               type = 'c';
            end
            fprintf(fidOut, '%s; %c; %.2f; %.2f; %.2f\n', ...
               fileName, type, nan, ncFile.bytes/1048576, nan);
         end

      elseif (exist(ncFileDir1, 'dir') == 7)

         ncFiles1 = dir([ncFileDir1 '*.nc']);
         ncFiles1Name = {ncFiles1.name};
         ncFiles1Bytes = [ncFiles1.bytes];

         for idFile = 1:length(ncFiles1)
            fileName = ncFiles1Name{idFile};
            if (fileName(1) == 'B')
               type = 'b';
            else
               type = 'c';
            end
            fprintf(fidOut, '%s; %c; %.2f; %.2f; %.2f\n', ...
               fileName, type, ncFiles1Bytes(idFile)/1048576, nan, nan);
         end

      elseif (exist(ncFileDir2, 'dir') == 7)

         ncFiles2 = dir([ncFileDir2 '*.nc']);
         ncFiles2Name = {ncFiles2.name};
         ncFiles2Bytes = [ncFiles2.bytes];

         for idFile = 2:length(ncFiles2)
            fileName = ncFiles2Name{idFile};
            if (fileName(2) == 'B')
               type = 'b';
            else
               type = 'c';
            end
            fprintf(fidOut, '%s; %c; %.2f; %.2f; %.2f\n', ...
               fileName, type, nan, ncFiles2Bytes(idFile), nan);
         end

      end
   end
end

sizeDiff = 100*(sizeTot2-sizeTot1)/sizeTot1;
fprintf(fidOut, '%s; %c; %.2f; %.2f; %.2f\n', ...
   'TOTAL', '', sizeTot1/1048576, sizeTot2/1048576, sizeDiff);

fclose(fidOut);

ellapsedTime = toc;
fprintf('done (Elapsed time is %.1f seconds)\n', ellapsedTime);

diary off;

return
