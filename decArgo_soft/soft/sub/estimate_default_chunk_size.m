% ------------------------------------------------------------------------------
% Estimate the default chunk size used by NetCDF on this platform type.
%
% SYNTAX :
%  [o_defaultChunkSize] = estimate_default_chunk_size(a_tmpDirPath, a_tmpDirName)
%
% INPUT PARAMETERS :
%   a_tmpDirPath : temporary directory path name
%   a_tmpDirName : temporary directory name
%
% OUTPUT PARAMETERS :
%   o_defaultChunkSize : estimated default chunk size (in Mb)
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   10/26/2026 - RNU - creation
% ------------------------------------------------------------------------------
function [o_defaultChunkSize] = estimate_default_chunk_size(a_tmpDirPath, a_tmpDirName)

o_defaultChunkSize = nan;


% create a temporary directory
tmpDir = [a_tmpDirPath '/' a_tmpDirName '/'];
if ~(exist(tmpDir, 'dir') == 7)
   mkdir(tmpDir);
   tmpDirCreated = 1;
else
   tmpDirCreated = 0;
end

% create a temporary file
tmpFilePathName = [tmpDir '/estimate_default_chunk_size.nc'];
mode = netcdf.getConstant('NC_CLOBBER');
mode = bitor(mode, netcdf.getConstant('NETCDF4'));
mode = bitor(mode, netcdf.getConstant('CLASSIC_MODEL'));
fCdf = netcdf.create(tmpFilePathName, mode);
if (isempty(fCdf))
   fprintf('ERROR: Unable to open NetCDF output file: %s\n', tmpFilePathName);
   return
end

try

   [chunkCacheSize, ~, ~] = netcdf.getChunkCache();
   dimId = netcdf.defDim(fCdf, 'DIM', chunkCacheSize/8);
   varId = netcdf.defVar(fCdf, 'VAR', 'NC_DOUBLE', [dimId dimId]);
   netcdf.defVarDeflate(fCdf, varId, true, true, 1);
   [~, chunkSizes] = netcdf.inqVarChunking(fCdf, varId);

   netcdf.close(fCdf);

catch MException
   netcdf.close(fCdfOut);

   fprintf('ERROR:\n');
   fprintf('%s\n', regexprep(MException.message, newline, ': '));
   for idS = 1:size(MException.stack, 1)
      fprintf('Line: %3d File: %s (func: %s)\n', ...
         MException.stack(idS). line, ...
         MException.stack(idS). file, ...
         MException.stack(idS). name);
   end

   % remove the temporary directory
   if (tmpDirCreated)
      [status, ~, ~] = rmdir(tmpDir, 's');
      if (status ~= 1)
         fprintf('ERROR: cannot remove temporary directory (%s)\n', tmpDir);
      end
   else
      if (exist(g_decArgo_inputArgosFile, 'file') == 2)
         delete(g_decArgo_inputArgosFile);
      end
   end

   rethrow(MException)
end

% remove the temporary directory
if (tmpDirCreated)
   [status, ~, ~] = rmdir(tmpDir, 's');
   if (status ~= 1)
      fprintf('ERROR: cannot remove temporary directory (%s)\n', tmpDir);
   end
else
   if (exist(g_decArgo_inputArgosFile, 'file') == 2)
      delete(g_decArgo_inputArgosFile);
   end
end

o_defaultChunkSize = ceil(prod(chunkSizes)/(1024*1024));

return
