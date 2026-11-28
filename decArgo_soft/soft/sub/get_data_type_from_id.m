% ------------------------------------------------------------------------------
% Retrieve data type for a given data type Id.
%
% SYNTAX :
%  [o_dataTypeName] = get_data_type_from_id(a_dataTypeId)
%
% INPUT PARAMETERS :
%   a_dataTypeId : data type Id
%
% OUTPUT PARAMETERS :
%   o_dataTypeName : data type name
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   10/28/2026 - RNU - creation
% ------------------------------------------------------------------------------
function [o_dataTypeName] = get_data_type_from_id(a_dataTypeId)

o_dataTypeName = '';

switch (a_dataTypeId)
   case netcdf.getConstant('NC_BYTE')
      o_dataTypeName = 'NC_BYTE';
   case netcdf.getConstant('NC_CHAR')
      o_dataTypeName = 'NC_CHAR';
   case netcdf.getConstant('NC_DOUBLE')
      o_dataTypeName = 'NC_DOUBLE';
   case netcdf.getConstant('NC_FLOAT')
      o_dataTypeName = 'NC_FLOAT';
   case netcdf.getConstant('NC_INT')
      o_dataTypeName = 'NC_INT';
   case netcdf.getConstant('NC_INT64')
      o_dataTypeName = 'NC_INT64';
   case netcdf.getConstant('NC_SHORT')
      o_dataTypeName = 'NC_SHORT';
   case netcdf.getConstant('NC_UBYTE')
      o_dataTypeName = 'NC_UBYTE';
   case netcdf.getConstant('NC_UINT')
      o_dataTypeName = 'NC_UINT';
   case netcdf.getConstant('NC_UINT64')
      o_dataTypeName = 'NC_UINT64';
   case netcdf.getConstant('NC_USHORT')
      o_dataTypeName = 'NC_USHORT';

   otherwise
      if (a_printWarningFlag)
         fprintf('ERROR: No data type assigned to data type Id %d\n', ...
            a_dataTypeId);
      end
end

return
