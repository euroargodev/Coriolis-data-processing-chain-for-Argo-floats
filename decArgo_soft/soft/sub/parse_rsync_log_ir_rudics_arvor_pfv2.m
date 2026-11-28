% ------------------------------------------------------------------------------
% Parse one rsync log file and retrieve useful information.
%
% SYNTAX :
%  [o_floatFiles] = parse_rsync_log_ir_rudics_arvor_pfv2(a_rsyncLogName, a_floatLoginName)
%
% INPUT PARAMETERS :
%   a_rsyncLogName   : rsync log name to parse
%   a_floatLoginName : float login name
%
% OUTPUT PARAMETERS :
%   o_floatFiles : RUDICS file name list
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   01/22/2026 - RNU - creation
% ------------------------------------------------------------------------------
function [o_floatFiles] = parse_rsync_log_ir_rudics_arvor_pfv2(a_rsyncLogName, a_floatLoginName)

% output parameters initialization
o_floatFiles = [];

% lists of Arvor PFV2 RUDICS files
global g_decArgo_arvorPfv2ExtensionListRsync;


% read the log file and store the useful information
fId = fopen(a_rsyncLogName, 'r');
if (fId == -1)
   fprintf('ERROR: Unable to open file: %s\n', a_rsyncLogName);
   return
end
logData = textscan(fId, '%s %s');
fclose(fId);
infoData = logData{1};
logData = logData{2};

ptn1 = 'f+++++++++';
ptn2 = sprintf('%s/', a_floatLoginName);
extList = g_decArgo_arvorPfv2ExtensionListRsync;
for idL = 1:length(logData)
   % we are looking for lines with the pattern:
   % f+++++++++ xxxxxx
   % with 'x_' at begining, where x is a number
   % with one of the extension of the extList list
   if (~isempty(strfind(infoData{idL}, ptn1)))
      fileName = logData{idL};
      [filePath, ~, fileExt] = fileparts(fileName);
      if (isempty(filePath)) % to not consider things like "test/83_test.txt"
         if (strcmp(fileExt, '.gz'))
            idF = strfind(fileName, '_');
            if (~isempty(idF))
               [~, status] = str2num(fileName(1:idF(1)-1));
               if (status == 1)
                  for idExt = 1:length(extList)
                     fileExt = extList{idExt};
                     if ((length(fileName) > length(fileExt)) && ...
                           strcmp(fileName(end-length(fileExt)+1:end), fileExt))
                        o_floatFiles{end+1} = [ptn2 fileName];
                        break
                     end
                  end
               end
            end
         end
      end
   end
end

return
