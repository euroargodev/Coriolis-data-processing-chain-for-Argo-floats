% ------------------------------------------------------------------------------
% Duplicate a list of files from a directory to another one.
%
% SYNTAX :
%  [o_nbFiles] = duplicate_files_ir_arvor_pfv2(a_listFileNames, a_inputDir, a_outputDir, a_floatNum)
%
% INPUT PARAMETERS :
%   a_listFileNames : names of the files to duplicate
%   a_inputDir      : input directory
%   a_outputDir     : output directory
%   a_floatNum      : concerned float WMO number
%
% OUTPUT PARAMETERS :
%   o_nbFiles : number of files duplicated
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   01/22/2026 - RNU - creation
% ------------------------------------------------------------------------------
function [o_nbFiles] = duplicate_files_ir_arvor_pfv2(a_listFileNames, a_inputDir, a_outputDir, a_floatNum)

% output parameters initialization
o_nbFiles = 0;

% SBD sub-directories
global g_decArgo_updatedDirectory;


% copy the files of the list
for idFile = 1:length(a_listFileNames)
   fileName = a_listFileNames{idFile};
   fileNameIn = [a_inputDir '/' fileName];
   fileInfo = dir(fileNameIn);
   if (~isempty(fileInfo))
      idFP = strfind(fileName, '.');
      fileNameOut = [ ...
         fileName(1:idFP(1)-1) '_' ...
         datestr(datenum(fileInfo.date, 'dd-mmmm-yyyy HH:MM:SS'), 'yyyymmddHHMMSS') ...
         fileName(idFP(1):end)];

      filePathNameOut = [a_outputDir '/' fileNameOut];
      if (exist(filePathNameOut, 'file') == 2)
         % file exists
         %          fprintf('%s - unchanged\n', fileNameOut);
      else
         % check if the file has been updated
         fileExist = dir([a_outputDir '/' fileName(1:idFP(1)-1) '*' fileName(idFP(1):end)]);
         if (isempty(fileExist))
            % copy new file
            copy_file(fileNameIn, filePathNameOut);
            o_nbFiles = o_nbFiles + 1;
            %             fprintf('%s - copy\n', fileNameOut);
         else
            % update existing file
            move_file([a_outputDir '/' fileExist.name], g_decArgo_updatedDirectory);
            copy_file(fileNameIn, filePathNameOut);
            o_nbFiles = o_nbFiles + 1;
            %             fprintf('%s - copy (update of %s)\n', fileNameOut,fileExist.name);
         end
      end
   else
      fprintf('ERROR: File is expected from rsync list but not in the data: %s\n', ...
         fileNameIn);
   end
end

return
