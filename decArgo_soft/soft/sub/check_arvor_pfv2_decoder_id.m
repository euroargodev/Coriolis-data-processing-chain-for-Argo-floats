% ------------------------------------------------------------------------------
% Check if the right decoder is used for a given float using the checksum of
% its firmware version.
%
% SYNTAX :
%  check_arvor_pfv2_decoder_id(a_firmware, a_checksum, a_decoderId, a_floatNum)
%
% INPUT PARAMETERS :
%   a_firmware  : firmware version of the float
%   a_checksum  : checksum of the firmware version of the float
%   a_decoderId : decoder id used
%   a_floatNum  : float number
%
% OUTPUT PARAMETERS :
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   06/17/2026 - RNU - creation
% ------------------------------------------------------------------------------
function check_arvor_pfv2_decoder_id(a_firmware, a_checksum, a_decoderId, a_floatNum)

% decoder Id check flag
global g_decArgo_decIdCheckFlag;


% Arvor PFV2 SBD
%
% Firmware version	 nke01 v2024.17.4
% Firmware checksum	 0x1879D637
% 
% Firmware version	 nke01 v2024.28.4
% Firmware checksum	 0x1889B163
% 
% Firmware version	 nke01 v2025.13.2
% Firmware checksum	 0x1731A943
% 
% Firmware version	 nke01 v2025.24.6
% Firmware checksum	 0x172C833C
% 
% Firmware version	 nke01 v2025.44.44
% Firmware checksum	 0x16DC823C
% 
% Firmware version	 nke01 v2025.44.49
% Firmware checksum	 0x16D766DF
% 
% Firmware version	 nke01 v2025.44.50
% Firmware checksum	 16D70A2B
% 
% Firmware version	 nke01 v2025.44.51
% Firmware checksum	 0x16D706EA

% Arvor PFV2 RUDICS
% 
% Firmware version	 nke01 v2025.18.3
% Firmware checksum	 0x1744AFC4
% 
% Firmware version	 D6kPr v2025.24.6
% Firmware checksum	 0x172B1143

switch (a_decoderId)

   case 401
      % decId = 401 => firmware is 'nke01 v2024.17.4' or 'nke01 v2024.28.4'
      % expected checksum:
      % for 'nke01 v2024.17.4': hex2dec('1879D637') = 410637879
      % for 'nke01 v2024.28.4': hex2dec('1889B163') = 411677027
      if ((a_checksum ~= 410637879) && (a_checksum ~= 411677027))
         fprintf('ERROR: Float #%d: A wrong decoder (#%d) seems to be used for this float\n', ...
            a_floatNum, a_decoderId);
         which_decoder_id(a_firmware, a_checksum, a_floatNum);
      else
         g_decArgo_decIdCheckFlag = 1;
      end

   case 402
      % decId = 402 => firmware is 'nke01 v2025.13.2' or 'nke01 v2025.24.6'
      % expected checksum:
      % for 'nke01 v2025.13.2': hex2dec('1731A943') = 389130563
      % for 'nke01 v2025.24.6': hex2dec('172C833C') = 388793148
      if ((a_checksum ~= 389130563) && (a_checksum ~= 388793148))
         fprintf('ERROR: Float #%d: A wrong decoder (#%d) seems to be used for this float\n', ...
            a_floatNum, a_decoderId);
         which_decoder_id(a_firmware, a_checksum, a_floatNum);
      else
         g_decArgo_decIdCheckFlag = 1;
      end

   case 403
      % decId = 403 => firmware is 'nke01 v2025.18.3' or 'D6kPr v2025.24.6'
      % expected checksum:
      % for 'nke01 v2025.18.3': hex2dec('1744AFC4') = 390377412
      % for 'D6kPr v2025.24.6': hex2dec('172B1143') = 388698435
      if ((a_checksum ~= 390377412) && (a_checksum ~= 388698435))
         fprintf('ERROR: Float #%d: A wrong decoder (#%d) seems to be used for this float\n', ...
            a_floatNum, a_decoderId);
         which_decoder_id(a_firmware, a_checksum, a_floatNum);
      else
         g_decArgo_decIdCheckFlag = 1;
      end

   case 404
      % decId = 404 => firmware is 'nke01 v2025.44.44' or 'nke01 v2025.44.49' or
      % 'nke01 v2025.44.50' or 'nke01 v2025.44.51'
      % expected checksum:
      % for 'nke01 v2025.44.44': hex2dec('16DC823C') = 383550012
      % for 'nke01 v2025.44.49': hex2dec('16D766DF') = 383215327
      % for 'nke01 v2025.44.50': hex2dec('16D70A2B') = 383191595
      % for 'nke01 v2025.44.51': hex2dec('16D706EA') = 383190762
      if ((a_checksum ~= 383550012) && (a_checksum ~= 383215327) && ...
            (a_checksum ~= 383191595) && (a_checksum ~= 383190762))
         fprintf('ERROR: Float #%d: A wrong decoder (#%d) seems to be used for this float\n', ...
            a_floatNum, a_decoderId);
         which_decoder_id(a_firmware, a_checksum, a_floatNum);
      else
         g_decArgo_decIdCheckFlag = 1;
      end

   otherwise
      fprintf('ERROR: Float #%d: Decoder #%d is not managed yet in ''check_arvor_pfv2_decoder_id'' - function need to be updated\n', ...
         a_floatNum, a_decoderId);
end

return

% ------------------------------------------------------------------------------
% Retrieve the expected decoder Id for a given checksum.
%
% SYNTAX :
%  which_decoder_id(a_firmware, a_checksum, a_floatNum)
%
% INPUT PARAMETERS :
%   a_firmware : firmware version of the float
%   a_checksum : checksum of the firmware version of the float
%   a_floatNum : float number
%
% OUTPUT PARAMETERS :
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   06/17/2026 - RNU - creation
% ------------------------------------------------------------------------------
function which_decoder_id(a_firmware, a_checksum, a_floatNum)

decId = nan;
switch (a_checksum)
   case 410637879
      decId = 401;
   case 411677027
      decId = 401;
   case 389130563
      decId = 402;
   case 388793148
      decId = 402;
   case 390377412
      decId = 403;
   case 388698435
      decId = 403;
   case 383550012
      decId = 404;
   case 383191595
      decId = 404;
   case 383190762
      decId = 404;
   case 383215327
      decId = 405;
end

if (~isnan(decId))
   fprintf('ERROR: Float #%d: For firmware version ''%s'' and checksum ''%s'' use decId = %d\n', ...
      a_floatNum, a_firmware, ['0x' dec2hex(a_checksum)], decId);
end

return