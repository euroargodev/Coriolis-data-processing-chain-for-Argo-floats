% ------------------------------------------------------------------------------
% Get the float WMO instrument type
%
% SYNTAX :
%  [o_wmoInstType] = get_wmo_instrument_type(a_decoderId)
%
% INPUT PARAMETERS :
%   a_decoderId : float decoder Id
%
% OUTPUT PARAMETERS :
%   o_wmoInstType : WMO instrument type
%
% EXAMPLES :
%
% SEE ALSO : 
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   07/16/2013 - RNU - creation
% ------------------------------------------------------------------------------
function [o_wmoInstType] = get_wmo_instrument_type(a_decoderId)

% output parameters initialization
o_wmoInstType = [];

% current float WMO number
global g_decArgo_floatNum;

% sensor list
global g_decArgo_sensorMountedOnFloat;


switch (a_decoderId)
   
   case {1, 4, 11, 12, 19, 24, 25, 27, 28, 29, 206, 207, 208, 213, 214, 225}
      % PROVOR SBE
      o_wmoInstType = '841';
      
   case {3, 17, 30, 31, 32, 205, 204, 209, 210, 211, 212, 222, 217, 223, 231, 232}
      % ARVOR SBE
      o_wmoInstType = '844';
      
   case {224, 226, 227}
      % ARVOR RBR
      o_wmoInstType = '878';

   case {401, 402, 404}
      if (~ismember('CTD_RBR', g_decArgo_sensorMountedOnFloat))
         % ARVOR SBE
         o_wmoInstType = '844';
      else
         % ARVOR RBR
         o_wmoInstType = '878';
      end

   case {105, 106, 107, 108, 109, 110, 111, 112, 113, 114, 115, 116, 301}
      % PROVOR_III SBE
      o_wmoInstType = '836';
      
   case {121, 122, 123, 124, 125}
      % PROVOR_IV SBE
      o_wmoInstType = '835';
      
   case {126, 127, 128, 129, 130, 131, 132, 133, 134, 135, 136, 137, 138, 139, 140, 141, 142, 143, 144}
      % PROVOR_V SBE
      o_wmoInstType = '834';
      
   case {201, 202, 203, 215, 216, 218, 221, 228, 229, 230, 403}
      % ARVOR_D
      o_wmoInstType = '838';
      
   case {219, 220}
      % ARVOR_C SBE
      o_wmoInstType = '837';
      
   case {302, 303}
      % ARVOR_C SBE
      o_wmoInstType = '837';
      
   case {1001, 1002, 1003, 1004, 1005, 1006, 1007, 1008, 1009, 1010, 1011, ...
         1012, 1013, 1014, 1015, 1016, 1021, 1022, ...
         1101, 1102, 1103, 1104, 1105, 1106, 1107, 1108, 1109, 1110, 1111, ...
         1112, 1113, 1114, 1115, ...
         1314, ...
         1121, 1122, 1123, 1124, 1125, 1126, 1127, 1128, 1129, 1130, 1131, 1132, ...
         1321, 1322, 1323}
      % APEX SBE
      o_wmoInstType = '846';
      
   case {1201}
      % NAVIS_A SBE
      o_wmoInstType = '863';
      
   case {2001, 2002, 2003}
      % NOVA/DOVA SBE
      o_wmoInstType = '865';
      
   case {3001}
      % NEMO SBE
      o_wmoInstType = '860';
      
   otherwise
      o_wmoInstType = '';
      fprintf('WARNING: Float #%d: No instrument reference assigned to decoderId #%d\n', ...
         g_decArgo_floatNum, ...
         a_decoderId);
      
end

return
