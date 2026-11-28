% ------------------------------------------------------------------------------
% Get the basic structure to store dated measurements.
%
% SYNTAX :
%  [o_datedMeasStruct] = get_dated_meas_init_struct(a_cycleNum, a_profNum, a_phaseNum)
%
% INPUT PARAMETERS :
%   a_cycleNum : cycle number
%   a_profNum  : profile number
%   a_phaseNum : phase number
%
% OUTPUT PARAMETERS :
%   o_datedMeasStruct : initialized structure
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   03/06/2013 - RNU - creation
% ------------------------------------------------------------------------------
function [o_datedMeasStruct] = get_dated_meas_init_struct(a_cycleNum, a_profNum, a_phaseNum)

% output parameters initialization
o_datedMeasStruct = struct( ...
   'cycleNumber', a_cycleNum, ...
   'profileNumber', a_profNum, ...
   'phaseNumber', a_phaseNum, ...
   'paramList', [], ...
   'paramDataMode', [], ...
   'paramNumberWithSubLevels', [], ... % position, in the paramList of the parameters with a sublevel
   'paramNumberOfSubLevels', [], ... % number of sublevels for the concerned parameter
   'data', [], ...
   'dataAdj', [], ...
   'ptsForDoxy', [], ... % to store PTS data used to compute DOXY
   'dateList', [], ...
   'dates', [], ...
   'datesAdj', [], ...
   'sensorNumber', -1, ...
   'profNumForReport', -1 ... % for report_rt_adjusted_profile_data_in_trajectory
   );

return
