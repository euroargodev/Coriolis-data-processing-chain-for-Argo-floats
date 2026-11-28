% ------------------------------------------------------------------------------
% Assign a deflate function to the variables indexed by dimensions of the
% provided list.
%
% SYNTAX :
% [o_ncFileId] = set_deflate_to_vars(a_ncFileId, a_deflateDimIdList, ...
%   a_deflateLevel, a_defaultChunkSize, a_ncFilePathName)
%
% INPUT PARAMETERS :
%   a_ncFileId         : input NetCDF file Id
%   a_deflateDimIdList : list of dimension Ids to deflate
%   a_deflateLevel     : deflate level to use
%   a_defaultChunkSize : default chunk size
%   a_ncFilePathName   : concerned NetCDF file path name
%
% OUTPUT PARAMETERS :
%   o_ncFileId : input NetCDF file Id
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   10/26/2026 - RNU - creation
% ------------------------------------------------------------------------------
function [o_ncFileId] = set_deflate_to_vars(a_ncFileId, a_deflateDimIdList, ...
   a_deflateLevel, a_defaultChunkSize, a_ncFilePathName)

o_ncFileId = a_ncFileId;

% shuffle flag
SHUFFLE_FLAG = true;

[~, nbVars, ~, ~] = netcdf.inq(o_ncFileId);
for idVar = 0:nbVars-1
   [~, varType, dimIds, ~] = netcdf.inqVar(o_ncFileId, idVar);
   if (~isempty(intersect(a_deflateDimIdList, dimIds)))
      [~, deflate, ~] = netcdf.inqVarDeflate(o_ncFileId, idVar);
      if (~deflate)
         netcdf.defVarDeflate(o_ncFileId, idVar, SHUFFLE_FLAG, true, a_deflateLevel);

         if (~isnan(a_defaultChunkSize))
            % when multiple dimension with an UNLIMITED one
            % we will define the chunk size to use for the UNLIMITED
            % dimension (the default chunking strategy set it to 1
            % which is not efficient while writing the data).
            unlimDimIds = netcdf.inqUnlimDims(o_ncFileId);
            if (~isempty(intersect(unlimDimIds, dimIds)))
               if (length(dimIds) > 1)
                  if (isscalar(unlimDimIds))

                     % create list of limited dimensions size
                     varDimAll = nan(size(dimIds));
                     for idDim = 1:length(dimIds)
                        [~, dimlen] = netcdf.inqDim(o_ncFileId, dimIds(idDim));
                        varDimAll(idDim) = dimlen;
                     end
                     idF = find(dimIds == unlimDimIds);
                     varDimLimited = varDimAll;
                     varDimLimited(idF) = [];

                     % data size without unlimited dimension
                     varTypeSize = get_size_from_data_type(get_data_type_from_id(varType));
                     varSizeLimited = prod(varDimLimited)*varTypeSize;

                     % compute the chunk size to set to the UNLIMITED dimension
                     expo = floor(log2(a_defaultChunkSize*1024*1024/varSizeLimited));
                     chunkSize = 2^expo;
                     varDimChunkSize = varDimAll;
                     varDimChunkSize(idF) = chunkSize;
                     netcdf.defVarChunking(o_ncFileId, idVar, "CHUNKED", varDimChunkSize);

                  else
                     fprintf('ERROR: More than one UNLIMITED dimension in output file: %s\n', a_ncFilePathName);
                  end
               end
            end
         end
      end
   end
end

return
