% ------------------------------------------------------------------------------
% Add the profile date and location of a profile.
%
% SYNTAX :
%  [o_profStruct] = add_profile_date_and_location_ir_rudics_pfv2( ...
%    a_profStruct, a_gpsData, ...
%    a_descentToParkStartDate, a_ascentEndDate, a_transStartDate)
%
% INPUT PARAMETERS :
%   a_profStruct             : input profile
%   a_gpsData                : GPS data
%   a_descentToParkStartDate : descent to park start date
%   a_ascentEndDate          : ascent end date
%   a_transStartDate         : transmission start date
%
% OUTPUT PARAMETERS :
%   o_profStruct : output dated and located profile
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   01/27/2026 - RNU - creation
% ------------------------------------------------------------------------------
function [o_profStruct] = add_profile_date_and_location_ir_rudics_pfv2( ...
   a_profStruct, a_gpsData, ...
   a_descentToParkStartDate, a_ascentEndDate, a_transStartDate)

% output parameters initialization
o_profStruct = [];

% default values
global g_decArgo_dateDef;

% number of the first deep cycle
global g_decArgo_firstDeepCycleNumber;

% QC flag values (char)
global g_decArgo_qcStrNoQc;


% add profile date dans location
if (a_profStruct.direction == 'D')
   
   % descending profile
   
   % add profile date
   if (~isempty(a_descentToParkStartDate) && ~isnan(a_descentToParkStartDate))
      a_profStruct.date = a_descentToParkStartDate;
   end
   
   % add profile location
   if (~isempty(a_gpsData))
            
      % use the GPS locations
      gpsData = a_gpsData;
      gpsLocCycleNum = gpsData{1};
      gpsLocDate = gpsData{4};
      gpsLocLon = gpsData{5};
      gpsLocLat = gpsData{6};
      gpsLocQc = gpsData{7};
      
      % retrieve the good locations of the previous cycle
      idLocCy = find((gpsLocCycleNum == a_profStruct.cycleNumber - 1) & (gpsLocQc == 1));
      if (~isempty(idLocCy))
         
         % good GPS locations exist for the previous cycle, use the last one
         [~, idMax] = max(gpsLocDate(idLocCy));
         a_profStruct.locationDate = gpsLocDate(idLocCy(idMax));
         a_profStruct.locationLon = gpsLocLon(idLocCy(idMax));
         a_profStruct.locationLat = gpsLocLat(idLocCy(idMax));
         a_profStruct.locationQc = num2str(gpsLocQc(idLocCy(idMax))); % it is '1'
         
      elseif (a_profStruct.cycleNumber == g_decArgo_firstDeepCycleNumber)
         
         % it is the first deep cycle and there is no good GPS fix collected during
         % the prelude phase, use the launch date and location
         idLocLaunch = find(gpsLocCycleNum == -1);
         a_profStruct.locationDate = gpsLocDate(idLocLaunch);
         a_profStruct.locationLon = gpsLocLon(idLocLaunch);
         a_profStruct.locationLat = gpsLocLat(idLocLaunch);
         a_profStruct.locationQc = g_decArgo_qcStrNoQc;
      end
   end

else
   
   % ascending profile
   
   % add profile date
   if (~isempty(a_ascentEndDate) && ~isnan(a_ascentEndDate))
      a_profStruct.date = a_ascentEndDate;
   elseif (~isempty(a_transStartDate) && ~isnan(a_transStartDate))
      a_profStruct.date = a_transStartDate;
   end
   
   % add profile location
   if (~isempty(a_gpsData))
            
      % use the GPS locations
      gpsData = a_gpsData;
      gpsLocCycleNum = gpsData{1};
      gpsLocDate = gpsData{4};
      gpsLocLon = gpsData{5};
      gpsLocLat = gpsData{6};
      gpsLocQc = gpsData{7};
      
      % retrieve the good locations of the current cycle
      idLocCy = find((gpsLocCycleNum == a_profStruct.cycleNumber) & (gpsLocQc == 1));
      if (~isempty(idLocCy))
         
         % good GPS locations exist for the current cycle, use the first one
         [~, idMin] = min(gpsLocDate(idLocCy));
         a_profStruct.locationDate = gpsLocDate(idLocCy(idMin));
         a_profStruct.locationLon = gpsLocLon(idLocCy(idMin));
         a_profStruct.locationLat = gpsLocLat(idLocCy(idMin));
         a_profStruct.locationQc = num2str(gpsLocQc(idLocCy(idMin))); % it is '1'
      end
   end  
end

% if profile date is not available assign it profile location date if available
if ((a_profStruct.date == g_decArgo_dateDef) && (a_profStruct.locationDate ~= g_decArgo_dateDef))
   a_profStruct.date = a_profStruct.locationDate;
end

% output data
o_profStruct = a_profStruct;

return
