% ------------------------------------------------------------------------------
% Store FLOATRIDER data transmitted by a CTS5-USEA float.
%
% SYNTAX :
%  [o_floatriderSize] = decode_apmt_floatrider(a_fileNameInfo)
%
% INPUT PARAMETERS :
%   a_fileNameInfo : information on APMT FLOATRIDER file to decode
%
% OUTPUT PARAMETERS :
%   o_floatriderSize : size of the zip archive
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   02/13/2026 - RNU - creation
% ------------------------------------------------------------------------------
function [o_floatriderSize] = decode_apmt_floatrider(a_fileNameInfo)

% output parameters initialization
o_floatriderSize = [];

% current cycle number
global g_decArgo_cycleNum;

% to store FLOATRIDER data
global g_decArgo_floatriderData;


% input data file
inputFilePathName = [a_fileNameInfo{4} a_fileNameInfo{1}];

if ~(exist(inputFilePathName, 'file') == 2)
   fprintf('ERROR: decode_apmt_floatrider: File not found: %s\n', inputFilePathName);
   return
end

% open the file and read the data
fId = fopen(inputFilePathName, 'r');
if (fId == -1)
   fprintf('ERROR: Unable to open file: %s\n', inputFilePathName);
   return
end
data = fread(fId);
fclose(fId);

% find the position of the last useful byte
lastByteNum = get_last_byte_number(data, hex2dec('1a'));

g_decArgo_floatriderData = [g_decArgo_floatriderData; ...
   [g_decArgo_cycleNum {data(1:lastByteNum)} {[]} {[]}]];

o_floatriderSize = lastByteNum;

return
