% ------------------------------------------------------------------------------
% Get the basic structure to store profile data.
%
% SYNTAX :
%  [o_profileDataStruct] = get_apx_profile_data_init_struct()
%
% INPUT PARAMETERS :
%
% OUTPUT PARAMETERS :
%   o_profileDataStruct : profile data initialized structure
%
% EXAMPLES :
%
% SEE ALSO : 
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   09/22/2015 - RNU - creation
% ------------------------------------------------------------------------------
function [o_profileDataStruct] = get_apx_profile_data_init_struct()

% output parameters initialization
o_profileDataStruct = struct( ...
   'expectedProfileLength', [], ...
   'paramList', [], ...
   'paramDataMode', [], ...
   'paramNumberWithSubLevels', [], ... % position, in the paramList of the parameters with a sublevel
   'paramNumberOfSubLevels', [], ... % number of sublevels for the concerned parameter
   'paramQcNumberWithSubLevels', [], ... % position, in the paramList of the QC parameters with a sublevel
   'paramQcNumberOfSubLevels', [], ... % number of sublevels for the concerned QC parameter
   'data', [], ...
   'dataAdj', [], ...
   'dataRed', [], ...
   'ptsForDoxy', [], ... % to store PTS data used to compute DOXY
   'dateList', [], ...
   'dates', [], ...
   'datesAdj', [], ...
   'datesStatus', [], ...
   'temporaryDates', 0 ...
   );

return
