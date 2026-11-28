% ------------------------------------------------------------------------------
% Store GPS data in a cell array.
%
% SYNTAX :
% store_gps_data_ir_sbd(a_tabTech, a_cycleNum, a_decoderId)
%
% INPUT PARAMETERS :
%   a_tabTech   : float technical data
%   a_cycleNum  : decoder cycle number
%   a_decoderId : float decoder Id
%
% OUTPUT PARAMETERS :
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   10/14/2014 - RNU - creation
% ------------------------------------------------------------------------------
function store_gps_data_ir_sbd(a_tabTech, a_cycleNum, a_decoderId)

% current float WMO number
global g_decArgo_floatNum;

% default values
global g_decArgo_dateDef;
global g_decArgo_argosLonDef;
global g_decArgo_argosLatDef;

% array to store GPS data
global g_decArgo_gpsData;


if (~isempty(a_tabTech))
   
   idPos = find(a_tabTech(:, 1) == 0);
   if (~isempty(idPos))
      
      % unpack the GPS data
      if (~isempty(g_decArgo_gpsData))
         gpsLocCycleNum = g_decArgo_gpsData{1};
         gpsLocProfNum = g_decArgo_gpsData{2};
         gpsLocPhase = g_decArgo_gpsData{3};
         gpsLocDate = g_decArgo_gpsData{4};
         gpsLocLon = g_decArgo_gpsData{5};
         gpsLocLat = g_decArgo_gpsData{6};
         gpsLocQc = g_decArgo_gpsData{7};
         gpsLocAccuracy = g_decArgo_gpsData{8};
         gpsLocSbdFileDate = g_decArgo_gpsData{9};
         gpsLocInTrajFlag = g_decArgo_gpsData{13};
      else
         gpsLocCycleNum = [];
         gpsLocProfNum = [];
         gpsLocPhase = [];
         gpsLocDate = [];
         gpsLocLon = [];
         gpsLocLat = [];
         gpsLocQc = [];
         gpsLocAccuracy = [];
         gpsLocSbdFileDate = [];
         gpsLocInTrajFlag = [];
      end

      eolFlag = 2;
      for idP = 1:length(idPos)
         switch (a_decoderId)
            
            case {201, 202, 203, 215, 216, 218, 221, 228, 229, 230}
               gpsValidFlagFromTech = a_tabTech(idPos(idP), 59);
               eolFlag = min(eolFlag, a_tabTech(idPos(idP), 64));

            case {205, 204, 206, 207, 208, 209}
               gpsValidFlagFromTech = a_tabTech(idPos(idP), 74);
               % no EOL FLAG for these firmware versions

            case {210, 211, 212, 222, 224, 223, 213, 214, 217, 225, 226, 227, 231, 232}
               gpsValidFlagFromTech = a_tabTech(idPos(idP), 62);
               eolFlag = min(eolFlag, a_tabTech(idPos(idP), 67));

               % specific
               if (ismember(g_decArgo_floatNum, [5907141, 2903955]))
                  switch g_decArgo_floatNum
                     case 5907141
                        % erroneous GPS location that cannot be detected by
                        % JAMSTEC QC
                        if (strcmp(julian_2_gregorian_dec_argo(a_tabTech(idPos(idP), end-3)), '2026/05/22 13:38:56'))
                           gpsValidFlagFromTech = 0;
                        end
                     case 2903955
                        % erroneous GPS location that cannot be detected by
                        % JAMSTEC QC
                        if (strcmp(julian_2_gregorian_dec_argo(a_tabTech(idPos(idP), end-3)), '2026/06/02 08:49:39'))
                           gpsValidFlagFromTech = 0;
                        end
                  end
               end

            case {219, 220}
               gpsValidFlagFromTech = a_tabTech(idPos(idP), end-5);
               % no EOL FLAG for these firmware versions

               % specific
               if (ismember(g_decArgo_floatNum, [6902679 6902932]))
                  switch g_decArgo_floatNum
                     case 6902679
                        % erroneous GPS location that cannot be detected by
                        % JAMSTEC QC
                        if (strcmp(julian_2_gregorian_dec_argo(a_tabTech(idPos(idP), end-3)), '2015/10/06 12:29:30') || ...
                              strcmp(julian_2_gregorian_dec_argo(a_tabTech(idPos(idP), end-3)), '2015/10/07 12:12:00') || ...
                              strcmp(julian_2_gregorian_dec_argo(a_tabTech(idPos(idP), end-3)), '2015/10/24 12:13:10'))
                           gpsValidFlagFromTech = 0;
                        end
                     case 6902932
                        % erroneous GPS location that cannot be detected by
                        % JAMSTEC QC
                        if (strcmp(julian_2_gregorian_dec_argo(a_tabTech(idPos(idP), end-3)), '2018/11/25 12:15:57'))
                           gpsValidFlagFromTech = 0;
                        end
                  end
               end
               
            otherwise
               fprintf('ERROR: Float #%d: Nothing implemented yet to retrieve tech info for decoderId #%d\n', ...
                  g_decArgo_floatNum, ...
                  a_decoderId);
               return
         end
         
         % GPS data (consider only 'valid' GPS locations)
         if (gpsValidFlagFromTech == 1)
            gpsLocCycleNum = [gpsLocCycleNum; a_cycleNum];
            gpsLocProfNum = [gpsLocProfNum; -1];
            gpsLocPhase = [gpsLocPhase; -1];
            gpsLocDate = [gpsLocDate; a_tabTech(idPos(idP), end-3)];
            gpsLocLon = [gpsLocLon; a_tabTech(idPos(idP), end-2)];
            gpsLocLat = [gpsLocLat; a_tabTech(idPos(idP), end-1)];
            gpsLocQc = [gpsLocQc; 0];
            gpsLocAccuracy = [gpsLocAccuracy; 'G'];
            gpsLocSbdFileDate = [gpsLocSbdFileDate; a_tabTech(idPos(idP), end)];
            gpsLocInTrajFlag = [gpsLocInTrajFlag; 0];
         end
      end
          
      if (eolFlag == 0)

         % compute the JAMSTEC QC for the GPS locations of the current cycle

         lastLocDateOfPrevCycle = g_decArgo_dateDef;
         lastLocLonOfPrevCycle = g_decArgo_argosLonDef;
         lastLocLatOfPrevCycle = g_decArgo_argosLatDef;

         % retrieve the last good GPS location of the previous cycle
         % (a_cycleNum-1)
         if (a_cycleNum > 0)
            idF = find((gpsLocCycleNum == a_cycleNum-1) & (gpsLocQc == 1), 1, 'last');
            if (~isempty(idF))
               lastLocDateOfPrevCycle = gpsLocDate(idF);
               lastLocLonOfPrevCycle = gpsLocLon(idF);
               lastLocLatOfPrevCycle = gpsLocLat(idF);
            end
         end

         idF = find(gpsLocCycleNum == a_cycleNum);
         locDate = gpsLocDate(idF);
         locLon = gpsLocLon(idF);
         locLat = gpsLocLat(idF);
         locAcc = gpsLocAccuracy(idF);

         [locQc] = compute_jamstec_qc( ...
            locDate, locLon, locLat, locAcc, ...
            lastLocDateOfPrevCycle, lastLocLonOfPrevCycle, lastLocLatOfPrevCycle, []);

         gpsLocQc(idF) = str2num(locQc')';

      end
      
      % sort GPS data according to location dates
      [~, idSort] = sort(gpsLocDate);
      gpsLocCycleNum = gpsLocCycleNum(idSort);
      gpsLocProfNum = gpsLocProfNum(idSort);
      gpsLocPhase = gpsLocPhase(idSort);
      gpsLocDate = gpsLocDate(idSort);
      gpsLocLon = gpsLocLon(idSort);
      gpsLocLat = gpsLocLat(idSort);
      gpsLocQc = gpsLocQc(idSort);
      gpsLocAccuracy = gpsLocAccuracy(idSort);
      gpsLocSbdFileDate = gpsLocSbdFileDate(idSort);
      gpsLocInTrajFlag = gpsLocInTrajFlag(idSort);

      % update GPS data global variable
      g_decArgo_gpsData{1} = gpsLocCycleNum;
      g_decArgo_gpsData{2} = gpsLocProfNum;
      g_decArgo_gpsData{3} = gpsLocPhase;
      g_decArgo_gpsData{4} = gpsLocDate;
      g_decArgo_gpsData{5} = gpsLocLon;
      g_decArgo_gpsData{6} = gpsLocLat;
      g_decArgo_gpsData{7} = gpsLocQc;
      g_decArgo_gpsData{8} = gpsLocAccuracy;
      g_decArgo_gpsData{9} = gpsLocSbdFileDate;
      g_decArgo_gpsData{13} = gpsLocInTrajFlag;
   end
end

return
