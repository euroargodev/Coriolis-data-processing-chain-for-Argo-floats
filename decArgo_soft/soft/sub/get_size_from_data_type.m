% ------------------------------------------------------------------------------
% Retrieve size in bytes for a given data type.
%
% SYNTAX :
%  [o_size] = get_size_from_data_type(a_dataTypeName)
%
% INPUT PARAMETERS :
%   a_dataTypeName : name of the data type
%
% OUTPUT PARAMETERS :
%   o_size : size of the data type
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   10/28/2026 - RNU - creation
% ------------------------------------------------------------------------------
function [o_size] = get_size_from_data_type(a_dataTypeName)

o_size = nan;

switch (a_dataTypeName)
   case {'NC_BYTE', 'NC_UBYTE', 'NC_CHAR', 'int8', 'uint8', 'char'}
      o_size = 1;
   case {'NC_SHORT', 'NC_USHORT', 'int16', 'uint16'}
      o_size = 2;
   case {'NC_INT', 'NC_UINT', 'NC_FLOAT', 'int32', 'uint32', 'single'}
      o_size = 4;
   case {'NC_INT64', 'NC_UINT64', 'NC_DOUBLE', 'int64', 'uint64', 'double'}
      o_size = 8;

   otherwise
      fprintf('ERROR: No size assigned to data type ''%s''\n', ...
         a_dataTypeName);
end

return
