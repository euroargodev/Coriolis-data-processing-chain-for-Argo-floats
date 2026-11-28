% ------------------------------------------------------------------------------
% Get the float type.
%
% SYNTAX :
%  [o_platformType] = get_platform_type(a_decoderId)
%
% INPUT PARAMETERS :
%   a_decoderId : float decoder Id
%
% OUTPUT PARAMETERS :
%   o_platformType : float type
%
% EXAMPLES :
%
% SEE ALSO : 
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   07/16/2013 - RNU - creation
% ------------------------------------------------------------------------------
function [o_platformType] = get_platform_type(a_decoderId)

% output parameters initialization
o_platformType = [];

% current float WMO number
global g_decArgo_floatNum;


switch (a_decoderId)
   
   case {1, 4, 11, 12, 19, 24, 25, 27, 28, 29}
      % PROVOR Argos
      o_platformType = 'PROVOR';
      
   case {3, 17, 30, 31, 32}
      % ARVOR Argos
      o_platformType = 'ARVOR';
      
   case {105, 106, 107, 108, 109, 110, 111, 112, 113, 114, 115, 116, 301}
      % PROVOR CTS4
      o_platformType = 'PROVOR_III';
      
   case {121, 122, 123, 124, 125}
      % PROVOR APM-OSEAN (CTS5)
      o_platformType = 'PROVOR_IV';
      
   case {126, 127, 128, 134, 136}
      % PROVOR APM-USEA (CTS5)
      o_platformType = 'PROVOR_V';

   case {129, 130, 131, 132, 133, 135, 137, 138, 139, 140, 141, 142, 143, 144}
      % PROVOR APMT-USEA JUMBO (CTS5)
      o_platformType = 'PROVOR_V_JUMBO';
      
   case {201, 202, 203, 215, 216, 218, 221, 228, 229, 230}
      % DEEP ARVOR
      o_platformType = 'ARVOR_D';
      
   case {205, 204, 209, 210, 211, 212, 222, 224, 226, 227, 231, 232}
      % ARVOR Iridium
      o_platformType = 'ARVOR';

   case {401, 402, 404}
      % ARVOR PFV2
      o_platformType = 'ARVOR2';
      
   case {403}
      % DEEP ARVOR PFV2
      o_platformType = 'ARVOR2';
      
   case {206, 207, 208, 213, 214, 225}
      % Provor-DO Iridium
      o_platformType = 'PROVOR';
            
   case {217, 223}
      % ARVOR-DO Iridium
      o_platformType = 'ARVOR';
      
   case {219, 220}
      % ARVOR-C Iridium
      o_platformType = 'ARVOR_C';
      
   case {302, 303}
      % Arvor CM
      o_platformType = 'ARVOR_C';
      
   case {1001, 1002, 1003, 1004, 1005, 1006, 1007, 1008, 1009, 1010, 1011, ...
         1012, 1013, 1014, 1015, 1016, 1021, 1022}
      % Apex Argos
      o_platformType = 'APEX';
      
   case {1101, 1102, 1103, 1104, 1105, 1106, 1107, 1108, 1109, 1110, 1111, 1112, 1113, 1114, 1115, ...
         1314, ...
         1121, 1122, 1123, 1124, 1125, 1126, 1127, 1128, 1129, 1130, 1131, 1132, ...
         1321, 1322, 1323}
      % Apex Iridium
      o_platformType = 'APEX';
      
   case {1201}
      % Navis
      o_platformType = 'NAVIS_A';
      
   case {2001, 2002, 2003}
      % Nova & Dova
      o_platformType = 'NOVA';
      
      %    case {2002}
      %       % Dova
      %       o_platformType = 'DOVA';
      
   case {3001}
      % NEMO
      o_platformType = 'NEMO';

   otherwise
      o_platformType = '';
      fprintf('WARNING: Float #%d: No platform type assigned to decoderId #%d\n', ...
         g_decArgo_floatNum, ...
         a_decoderId);
      
end

return
