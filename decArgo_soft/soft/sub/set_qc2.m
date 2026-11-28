% ------------------------------------------------------------------------------
% Set one QC value to a set of existing ones.
%
% SYNTAX :
%  [o_qcValues] = set_qc2(a_qcValues, a_newQcValue)
%
% INPUT PARAMETERS :
%   a_qcValues   : existing set on QC values
%   a_qcLogical  : index to apply a_newQcValue
%   a_newQcValue : QC value
%
% OUTPUT PARAMETERS :
%   o_qcValues : resulting set on QC values
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   09/27/2026 - RNU - creation
% ------------------------------------------------------------------------------
function [o_qcData] = set_qc2(a_qcData, a_qcLogical, a_newQcValue)

o_qcData = a_qcData;

if (~isempty(a_qcLogical))
   o_qcData(a_qcLogical) = char(max(a_qcData(a_qcLogical), ones(size(find(a_qcLogical == 1)))*a_newQcValue));
end

return
