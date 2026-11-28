% ------------------------------------------------------------------------------
% Decode measurement file.
%
% SYNTAX :
% [o_measData] = decode_pfv2_data_file(a_fileName, a_decoderId)
%
% INPUT PARAMETERS :
%   a_fileName  : measurement file name
%   a_decoderId : float decoder Id
%
% OUTPUT PARAMETERS :
%   o_measData : decoded measurement data
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHORS  : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   01/14/2026 - RNU - creation
% ------------------------------------------------------------------------------
function [o_measData] = decode_pfv2_data_file(a_fileName, a_decoderId)

% output parameters initialization
o_measData = [];

% current float WMO number
global g_decArgo_floatNum;


switch (a_decoderId)

   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   case {401, 402, 404}
      % Arvor PFV2 8.01.S
      % Arvor PFV2 8.02.S
      % Arvor PFV2 8.03.S

      o_measData = decode_pfv2_data_file_401_402_404(a_fileName);

      %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   case {403}
      % Arvor Deep PFV2 8.51.R

      o_measData = decode_pfv2_data_file_403(a_fileName);

   otherwise
      fprintf('WARNING: Float #%d: Nothing implemented yet in decode_pfv2_data_file for decoderId #%d\n', ...
         g_decArgo_floatNum, ...
         a_decoderId);
end

return