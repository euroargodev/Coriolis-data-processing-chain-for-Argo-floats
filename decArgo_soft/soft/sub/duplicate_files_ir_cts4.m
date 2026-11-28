% ------------------------------------------------------------------------------
% Duplicate a list of files from a directory to another one.
%
% SYNTAX :
%  [o_ok] = duplicate_files_ir_cts4(a_listFileNames, a_inputDir, a_outputDir)
%
% INPUT PARAMETERS :
%   a_listFileNames : names of the files to duplicate
%   a_inputDir      : input directory
%   a_outputDir     : output directory
%
% OUTPUT PARAMETERS :
%   o_ok : copy operation report flag (1 if ok, 0 otherwise)
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   09/18/2013 - RNU - creation
% ------------------------------------------------------------------------------
function [o_ok] = duplicate_files_ir_cts4(a_listFileNames, a_inputDir, a_outputDir)

global g_decArgo_floatNum;

% SBD sub-directories
global g_decArgo_unusedDirectory;


% output parameters initialization
o_ok = 1;

% copy the files of the list
for idFile = 1:length(a_listFileNames)
   fileName = a_listFileNames{idFile};
   fileNameIn = [a_inputDir '/' fileName];
   fileNamOut = [a_outputDir '/' fileName];
   if (copy_file(fileNameIn, fileNamOut) == 0)
      o_ok = 0;
      return
   end
end

% specific
switch(g_decArgo_floatNum)
   case 6902902
      % files transmitted in 2023 should be ignored (bad cycle number and
      % dates due to emergency ascent)
      delFile = dir([a_outputDir '/230113_*.b64']);
      for idF = 1:length(delFile)
         move_file([a_outputDir '/' delFile(idF).name], g_decArgo_unusedDirectory);
      end
   case 6904112
      % an erroneous file has been transmitted
      delFile = dir([a_outputDir '/450802_120839_bshbio005b_00240.bin']);
      if (~isempty(delFile))
         move_file([a_outputDir '/' delFile.name], g_decArgo_unusedDirectory);
      end
      case 1902698
         % ECO3 data of cycles 33D, 33A, 34D and 34A has been transmitted twice
         delFileList = [ ...
            {'241122_131720_imrbio017c_00035.bin'} ...
            {'241122_131735_imrbio017c_00035.bin'} ...
            {'241122_131752_imrbio017c_00035.bin'} ...
            {'241122_131810_imrbio017c_00035.bin'} ...
            {'241122_131904_imrbio017c_00035.bin'} ...
            {'241122_131923_imrbio017c_00035.bin'} ...
            {'241122_131946_imrbio017c_00035.bin'} ...
            {'241122_132008_imrbio017c_00035.bin'} ...
            {'241122_132032_imrbio017c_00035.bin'} ...
            {'241122_132100_imrbio017c_00035.bin'} ...
            {'241122_132120_imrbio017c_00035.bin'} ...
            {'241122_132138_imrbio017c_00035.bin'} ...
            {'241122_132154_imrbio017c_00035.bin'} ...
            {'241122_132216_imrbio017c_00035.bin'} ...
            {'241122_132238_imrbio017c_00035.bin'} ...
            {'241122_132258_imrbio017c_00035.bin'} ...
            {'241122_132321_imrbio017c_00035.bin'} ...
            ];
         for idFile = 1:length(delFileList)
            fileName = delFileList{idFile};
            delFile = dir([a_outputDir '/' fileName]);
            if (~isempty(delFile))
               move_file([a_outputDir '/' delFile.name], g_decArgo_unusedDirectory);
            end
         end
      case 6990528
         % ECO3 data of cycles 143A and 144A has been transmitted twice
         delFileList = [ ...
            {'250504_020303_lovbio123c_00091.bin'} ...
            {'250504_020318_lovbio123c_00091.bin'} ...
            {'250504_020335_lovbio123c_00091.bin'} ...
            {'250504_020350_lovbio123c_00091.bin'} ...
            {'250504_020407_lovbio123c_00091.bin'} ...
            {'250504_020422_lovbio123c_00091.bin'} ...
            ];
         for idFile = 1:length(delFileList)
            fileName = delFileList{idFile};
            delFile = dir([a_outputDir '/' fileName]);
            if (~isempty(delFile))
               move_file([a_outputDir '/' delFile.name], g_decArgo_unusedDirectory);
            end
         end
end

return
