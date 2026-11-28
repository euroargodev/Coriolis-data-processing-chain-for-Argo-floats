% ------------------------------------------------------------------------------
% Convert a QC test (QCP$/QCF$) in hex format into the corresponding test number
% list.
%
% SYNTAX :
%  convert_qctest_hex_in_test_list('000000000008B27E')
%
% INPUT PARAMETERS :
%   a_qcTestHex : CQ test in hex format
%
% OUTPUT PARAMETERS :
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   04/14/2026 - RNU - creation
% ------------------------------------------------------------------------------
function convert_qctest_hex_in_test_list(a_qcTestHex)

a_qcTestHex = [repmat('0', 1, 16-length(a_qcTestHex)) a_qcTestHex];

bitStr = repmat('0', 1, 64);
for id = 1:2:length(a_qcTestHex)
   bitStr(1+(id-1)*4:8+(id-1)*4) = dec2bin(hex2dec(a_qcTestHex(id:id+1)), 8);
end
fprintf('QC test (hexa): ''%s''\n', a_qcTestHex);
testList = [];
for id = length(bitStr)-1:-1:1
   if (bitStr(id) == '1')
      testList = [testList length(bitStr)-id];
   end
end
testListStr = sprintf('%d ', testList);
fprintf('QC test (num): %s\n', testListStr);

return
