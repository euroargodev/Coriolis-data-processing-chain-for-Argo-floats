% ------------------------------------------------------------------------------
% Create decoding buffers.
%
% SYNTAX :
%  [o_decodedData] = create_decoding_buffers_cts4(a_decodedData, a_decoderId)
%
% INPUT PARAMETERS :
%   a_decodedData : decoded data
%   a_decoderId   : float decoder Id
%
% OUTPUT PARAMETERS :
%   o_decodedData : decoded data (decoding buffers are in 'rankByCycle'
%                   field)
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   01/10/2019 - RNU - creation
% ------------------------------------------------------------------------------
function [o_decodedData] = create_decoding_buffers_cts4(a_decodedData, a_decoderId)

% output parameters initialization
o_decodedData = [];

% current float WMO number
global g_decArgo_floatNum;

% output CSV file Id
global g_decArgo_outputCsvFileId;

% configuration values
global g_decArgo_dirOutputCsvFile;
global g_decArgo_processRemainingBuffers;

% cycle phases
global g_decArgo_phasePreMission;
global g_decArgo_phaseSurfWait;
global g_decArgo_phaseSatTrans;
global g_decArgo_phaseEndOfProf;
global g_decArgo_phaseEndOfLife;

% ICE float firmware
global g_decArgo_floatFirmware;

% global default values
global g_decArgo_dateDef;

% lists of managed decoders
global g_decArgo_decoderIdListNkeCts4Ice;


% maximum number of transmission sessions (after deep cycle) to look for
% expected data
NB_SESSION_MAX = 3;

% specific
if (ismember(g_decArgo_floatNum, ...
      [6903247, 6904182, 7901001, 6903091, 6904114, 7901007]))
   switch g_decArgo_floatNum
      case 6903247

         % the float has been reset at sea and cycle numbers started from 1
         tabDate = [a_decodedData.fileDate];
         tabCyNumFile = [a_decodedData.cyNumFile];
         tabCyNumRaw = [a_decodedData.cyNumRaw];

         afterResetDate1 = gregorian_2_julian_dec_argo('2022/07/16 00:00:00');
         % be sure that cycle numbers are always less than 294 after reset
         if (any((tabDate > afterResetDate1) & ((tabCyNumFile >= 294) | (tabCyNumRaw >= 294))))
            fprintf('ERROR: Float #%d: float data cannot be processed => add for an update of the create_decoding_buffers_cts4 code\n', ...
               g_decArgo_floatNum);
         else
            afterResetDate2 = gregorian_2_julian_dec_argo('2022/07/15 12:00:00');
            idSet = find(tabDate > afterResetDate2);
            a_decodedData(idSet) = update_cycle_number(a_decodedData(idSet), 294);
         end

         tabCyNumRaw = [a_decodedData.cyNumRaw];
         tabProfNumRaw = [a_decodedData.profNumRaw];
         tabPhaseNumRaw = [a_decodedData.phaseNumRaw];
         tabPackType = [a_decodedData.packType];

         % set pre-mission phase of cycle (294, 0) to EOL (for final TRAJ
         % consistency)
         idF = find((tabCyNumRaw == 294) & (tabProfNumRaw == 0) & (tabPhaseNumRaw == g_decArgo_phasePreMission) & (tabPackType == 253));
         a_decodedData(idF).decData(8) = g_decArgo_phaseEndOfLife;
         a_decodedData(idF).phaseNumRaw = g_decArgo_phaseEndOfLife;
         a_decodedData(idF).cyProfPhaseList(5) = g_decArgo_phaseEndOfLife;
         idFList = find((tabCyNumRaw == 294) & (tabProfNumRaw == 0) & (tabPhaseNumRaw == g_decArgo_phasePreMission) & (tabPackType == 249));
         for id = idFList
            a_decodedData(id).decData(6) = g_decArgo_phaseEndOfLife;
            a_decodedData(id).phaseNumRaw = g_decArgo_phaseEndOfLife;
            a_decodedData(id).cyProfPhaseList(5) = g_decArgo_phaseEndOfLife;
         end

         % set surf wait phase of cycle (294, 0) to EOL (for final TRAJ
         % consistency)
         idF = find((tabCyNumRaw == 295) & (tabProfNumRaw == 0) & (tabPhaseNumRaw == g_decArgo_phaseSurfWait) & (tabPackType == 253));
         a_decodedData(idF).decData(8) = g_decArgo_phaseEndOfLife;
         a_decodedData(idF).phaseNumRaw = g_decArgo_phaseEndOfLife;
         a_decodedData(idF).cyProfPhaseList(5) = g_decArgo_phaseEndOfLife;
      case 6904182
         % this float is decoded by BODC (Coriolis version 6.13, decId 114)
         % it is programmed in multi-profile mode and we discovered an issue on
         % profile number reported in 248, 254 and 255 packets
         % the specific code is not reliable in case of delayed transmission of
         % these packets
         o_decodedData = create_decoding_buffers_cts4_for_bodc(a_decodedData, a_decoderId);
         return
      case 7901001
         % the float has been reset at sea after cycle (72, 0) and cycle numbers
         % started from 1
         tabCyNumRaw = [a_decodedData.cyNumRaw];
         tabPhaseNumRaw = [a_decodedData.phaseNumRaw];
         idStart = find((tabCyNumRaw == 1) & (tabPhaseNumRaw == g_decArgo_phaseSurfWait), 1, 'last');
         a_decodedData(idStart:end) = update_cycle_number(a_decodedData(idStart:end), 71);
      case 6903091
         % the float has been reset at sea after cycle (127, 0) and cycle numbers
         % started from 1
         % the float has been reset at sea after cycle (165, 0) and cycle numbers
         % started from 1
         tabCyNumRaw = [a_decodedData.cyNumRaw];
         tabPhaseNumRaw = [a_decodedData.phaseNumRaw];
         idReset = find((tabCyNumRaw == 1) & (tabPhaseNumRaw == g_decArgo_phaseSurfWait));
         idReset1 = idReset(2);
         idReset2 = idReset(3);
         idStart = find((tabCyNumRaw == 1) & (tabPhaseNumRaw == g_decArgo_phaseSatTrans));
         idStart1 = idStart(2);
         idStart2 = idStart(3);
         a_decodedData(idReset1) = update_cycle_number(a_decodedData(idReset1), 127);
         a_decodedData(idStart1:idReset2-1) = update_cycle_number(a_decodedData(idStart1:idReset2-1), 127);
         a_decodedData(idReset2) = update_cycle_number(a_decodedData(idReset2), 165);
         a_decodedData(idStart2:end) = update_cycle_number(a_decodedData(idStart2:end), 165);
      case 6904114
         % the float has been reset at sea after cycle (196, 0) and cycle numbers
         % started from 1
         tabCyNumRaw = [a_decodedData.cyNumRaw];
         tabPhaseNumRaw = [a_decodedData.phaseNumRaw];
         idStart = find((tabCyNumRaw == 1) & (tabPhaseNumRaw == g_decArgo_phaseSurfWait), 1, 'last');
         a_decodedData(idStart:end) = update_cycle_number(a_decodedData(idStart:end), 196);
      % case 7901007
      %    tabCyNumRaw = [a_decodedData.cyNumRaw];
      %    idStart = find(tabCyNumRaw == 2128, 1, 'first');
      %    a_decodedData(idStart:end) = update_cycle_number2(a_decodedData(idStart:end), -1620);
   end
end

tabDate = [a_decodedData.fileDate];
tabDiffDate = [-1 diff(tabDate)];
tabCyNumOut = [a_decodedData.cyNumOut];
tabCyNumFile = [a_decodedData.cyNumFile];
tabCyNumRaw = [a_decodedData.cyNumRaw];
tabProfNumRaw = [a_decodedData.profNumRaw];
tabPhaseNumRaw = [a_decodedData.phaseNumRaw];
tabCyNum = tabCyNumRaw*100 + tabProfNumRaw;
tabPackType = [a_decodedData.packType];
tabSensorType = [a_decodedData.sensorType];
tabSensorDataType = [a_decodedData.sensorDataType];
tabExpNbDesc = [a_decodedData.expNbDesc];
tabExpNbDrift = [a_decodedData.expNbDrift];
tabExpNbAsc = [a_decodedData.expNbAsc];

tabRankByCycle = ones(size(tabPackType))*-1;
tabSession = ones(size(tabPackType))*-1;
tabSessionDeep = ones(size(tabPackType))*-1;
tabBase = zeros(size(tabPackType));
tabRank = ones(size(tabPackType))*-1;
tabDeep = ones(size(tabPackType))*-1;
tabDone = zeros(size(tabPackType));
tabDelayed = ones(size(tabPackType))*-1;
tabCompleted = zeros(size(tabPackType));
tabGo = zeros(size(tabPackType));

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% SET SESSION NUMBERS
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% set a session number for each SBD
startId = find(tabPackType == 253, 1);
sesNum = 1;
stop = 0;
while (~stop)
   stopId = find( ...
      (tabPackType == 253) & ...
      (tabCyNum >= tabCyNum(startId)) & ...
      (tabDate > (tabDate(startId))) & ...
      (tabDiffDate > 0) ...
      , 1);
   
   if (~isempty(stopId))
      tabSession(startId:stopId-1) = sesNum;
      tabBase(startId) = 1;
      if (tabPhaseNumRaw(startId) == g_decArgo_phaseSatTrans)
         tabDeep(startId:stopId-1) = 1;
      else
         tabDeep(startId:stopId-1) = 0;
      end
      sesNum = sesNum + 1;
      startId = stopId;
   else
      tabSession(startId:end) = sesNum;
      tabBase(startId) = 1;
      if (tabPhaseNumRaw(startId) == g_decArgo_phaseSatTrans)
         tabDeep(startId:end) = 1;
      else
         tabDeep(startId:end) = 0;
      end
      stop = 1;
   end
end

% specific
if (ismember(a_decoderId, g_decArgo_decoderIdListNkeCts4Ice))
   % sensor parameter packets of surface cycle have a bad cycle number
   % (cycle number + 1 would be expected)
   idSurfSensorParam = find((tabPackType == 249) & (tabPhaseNumRaw == g_decArgo_phaseSurfWait));
   tabCyNum(idSurfSensorParam) = (tabCyNumRaw(idSurfSensorParam)+1)*100 + tabProfNumRaw(idSurfSensorParam);
end

if (ismember(g_decArgo_floatNum, ...
      [2902263, 6903240, 2902241]))
   switch g_decArgo_floatNum         
      case 2902263
         idF = find((tabCyNumRaw == 48) & (tabProfNumRaw == 0) & ismember(tabPackType, [248 254 255]));
         tabCyNum(idF) = tabCyNumRaw(idF)*100 + tabProfNumRaw(idF) + 1;
         
      case 6903240
         idF = find((tabCyNumRaw == 2) & (tabProfNumRaw == 0) & (tabPackType == 250) & (tabSensorType == 6));
         tabExpNbDesc(idF) = 338 - 256;
         idF = find((tabCyNumRaw == 3) & (tabProfNumRaw == 0) & (tabPackType == 250) & (tabSensorType == 6));
         tabExpNbDesc(idF) = 316 - 256;
         idF = find((tabCyNumRaw == 4) & (tabProfNumRaw == 0) & (tabPackType == 250) & (tabSensorType == 6));
         tabExpNbDesc(idF) = 346 - 256;
         idF = find((tabCyNumRaw == 5) & (tabProfNumRaw == 0) & (tabPackType == 250) & (tabSensorType == 6));
         tabExpNbDesc(idF) = 336 - 256;
         idF = find((tabCyNumRaw == 6) & (tabProfNumRaw == 0) & (tabPackType == 250) & (tabSensorType == 6));
         tabExpNbDesc(idF) = 358 - 256;
         idF = find((tabCyNumRaw == 7) & (tabProfNumRaw == 0) & (tabPackType == 250) & (tabSensorType == 6));
         tabExpNbDesc(idF) = 258 - 256;
         idF = find((tabCyNumRaw == 8) & (tabProfNumRaw == 0) & (tabPackType == 250) & (tabSensorType == 6));
         tabExpNbDesc(idF) = 278 - 256;
                           
      case 2902241
         % error in transmitted data
         idDel = find((tabSession == 373) & (tabCyNum ~= 18600));
         tabDone(idDel) = 1;
         
         idDel = find((tabSession == 374) & (tabCyNum ~= 18600) & (tabBase == 0));
         tabDone(idDel) = 1;
         idDel = find((tabSession == 374) & (tabCyNum == 18600) & (tabPackType == 0));
         tabDone(idDel) = 1;
         
   end
end

% modify cycle number of the second Iridum session expected files
idSurf = find((tabDeep == 0) & ismember(tabPackType, [248 249 253 254 255]));
tabCyNum(idSurf) = max(((tabCyNum(idSurf)/100)-1), 0)*100 + tabProfNumRaw(idSurf);

% consider only session after a deep cycle (to use NB_SESSION_MAX)
tabSessionDeep = tabSession;
sessionList = unique(tabSession);
for sesNum = sessionList
   idForSession = find(tabSession == sesNum);
   if (~any(ismember(tabPackType(idForSession), [0 252]))) % transmission after a deep cycle
      tabSessionDeep(idForSession(1):end) = tabSessionDeep(idForSession(1):end) - 1;
   end
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% CREATE BUFFERS
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% process the main transmission of each session number
rank = 1;
sessionList = unique(tabSession);
for sesNum = sessionList

   idForSession = find(tabSession == sesNum);
   idFVectorTechSatTrans = find((tabPhaseNumRaw(idForSession) == g_decArgo_phaseSatTrans) & ...
      (tabPackType(idForSession) == 253));
   idFVectorTechSurfWait = find((tabPhaseNumRaw(idForSession) == g_decArgo_phaseSurfWait) & ...
      (tabPackType(idForSession) == 253));
   if ((length(idFVectorTechSatTrans) > 1) || ...
         ((length(idFVectorTechSatTrans) >= 1) && (length(idFVectorTechSurfWait) >= 1)))
      
      % delayed data transmitted during the session
      
      baseList = idForSession( ...
         ((tabPhaseNumRaw(idForSession) == g_decArgo_phaseSatTrans) | ...
         (tabPhaseNumRaw(idForSession) == g_decArgo_phaseSurfWait)) & ...
         (tabPackType(idForSession) == 253) ...
         );
      
      % process delayed data
      for idB = 1:length(baseList)-1
         idBaseForSession = baseList(idB);
         idForCheck = idBaseForSession:baseList(idB+1)-1;
         if (tabPhaseNumRaw(idBaseForSession) == g_decArgo_phaseSatTrans)
            % deep session
            deepExpected = 1;
         else
            % surface session
            deepExpected = 0;
         end
         
         % check current session contents
         [completed, deep, ~] = check_buffer(idForCheck, tabPackType, tabPhaseNumRaw, tabSensorType, tabSensorDataType, tabExpNbDesc, tabExpNbDrift, tabExpNbAsc, 0, 0);
         delayed = 1;
         
         if ((completed == 1) && (deep ~= deepExpected))
            fprintf('\nINFO: Float #%d : session number %d : no measurement during deep cycle\n', ...
               g_decArgo_floatNum, sesNum);
         end
         
         if (completed == 1)
            
            idF = idForCheck((tabDeep(idForCheck) == 0) & ismember(tabPackType(idForCheck), [248 249 253 254 255]));
            tabCyNum(idF) = ((tabCyNum(idF)/100)+1)*100 + tabProfNumRaw(idF);
            
            tabRank(idForCheck) = rank;
            rank = rank + 1;
            tabDeep(idForCheck) = deep;
            tabDone(idForCheck) = 1;
            tabDelayed(idForCheck) = delayed;
            tabCompleted(idForCheck) = 1;
            tabGo(idForCheck) = 1;
            
            % modify cycle number of the second Iridum session expected files
            if (deep == 0)
               idSurf = idForCheck(ismember(tabPackType(idForCheck), [248 249 252 253 254 255]));
               tabCyNum(idSurf) = max(tabCyNumRaw(idSurf)-1, 0)*100 + tabProfNumRaw(idSurf);
            end
            
            % update sbd file dates for FMT and LMT
            for id = idForCheck
               a_decodedData(id).cyProfPhaseList(6) = g_decArgo_dateDef;
            end
         else
            % waiting for an example
         end
      end
      
      % process RT data
      idBaseForSession = baseList(end);
      idForCheck = idBaseForSession:idForSession(end);
      if (tabPhaseNumRaw(idBaseForSession) == g_decArgo_phaseSatTrans)
         % deep session
         deepExpected = 1;
      else
         % surface session
         deepExpected = 0;
      end
      
      % check current session contents
      [completed, deep, ~] = check_buffer(idForCheck, tabPackType, tabPhaseNumRaw, tabSensorType, tabSensorDataType, tabExpNbDesc, tabExpNbDrift, tabExpNbAsc, 0, 0);
      
      if (completed == 1)
         idF = idForCheck((tabDeep(idForCheck) == 0) & ismember(tabPackType(idForCheck), [248 249 253 254 255]));
         tabCyNum(idF) = ((tabCyNum(idF)/100)+1)*100 + tabProfNumRaw(idF);
         
         tabDeep(idForCheck) = deep;
      end
   else
      
      idBaseForSession = find((tabSession == sesNum) & (tabBase == 1) & (tabDone == 0), 1);
      if (tabPhaseNumRaw(idBaseForSession) == g_decArgo_phaseSatTrans)
         % deep session
         idForCheck = find((tabSession == sesNum) & (tabCyNum == tabCyNum(idBaseForSession)) & (tabDone == 0));
         deepExpected = 1;
      else
         % surface session
         idForCheck = find((tabSession == sesNum) & (tabDone == 0) & ...
            (ismember(tabCyNum, [tabCyNum(idBaseForSession)-100 tabCyNum(idBaseForSession)]) | (tabPackType == 252)));
         deepExpected = 0;
      end
   end
   
   % check current session contents
   [completed, deep, ~] = check_buffer(idForCheck, tabPackType, tabPhaseNumRaw, tabSensorType, tabSensorDataType, tabExpNbDesc, tabExpNbDrift, tabExpNbAsc, 0, 0);
   delayed = 0;
   
   if ((completed == 1) && (deep ~= deepExpected))
      fprintf('\nINFO: Float #%d : session number %d : no measurement during deep cycle\n', ...
         g_decArgo_floatNum, sesNum);
   end
   
   if (completed == 1)
      tabRank(idForCheck) = rank;
      rank = rank + 1;
      %       tabDeep(idForCheck) = deep;
      tabDone(idForCheck) = 1;
      tabDelayed(idForCheck) = delayed;
      tabCompleted(idForCheck) = 1;
      tabGo(idForCheck) = 1;
   else
      sesNumDeep = min(tabSessionDeep(idForCheck));
      if ((max(tabSessionDeep) - sesNumDeep) >= NB_SESSION_MAX-1)
         tabRank(idForCheck) = rank;
         rank = rank + 1;
         %          tabDeep(idForCheck) = deep;
         tabDone(idForCheck) = 1;
         tabDelayed(idForCheck) = delayed;
         tabCompleted(idForCheck) = 0;
         tabGo(idForCheck) = 1;
      else
         %          tabDeep(idForCheck) = deep;
         tabDone(idForCheck) = 1;
         if (g_decArgo_processRemainingBuffers)
            tabRank(idForCheck) = rank;
            rank = rank + 1;
            tabDelayed(idForCheck) = delayed;
            tabCompleted(idForCheck) = 0;
            tabGo(idForCheck) = 2;
         end
      end
   end
end

% specific
if (ismember(a_decoderId, g_decArgo_decoderIdListNkeCts4Ice))
   % sensor tech packets are transmitted again during surface cycle (remove
   % it from decoding buffers)
   idSurfSensorTech = find((tabPackType == 250) & (tabDeep == 0) & (tabCyNum > 0));
   tabRank(idSurfSensorTech) = -1;
end

% ignore vector pressure data transmitted during second Iridium session
idSurfVectorPres = find((tabPackType == 252) & (tabPhaseNumRaw == g_decArgo_phaseSurfWait));
tabRank(idSurfVectorPres) = -1;

% improved algorithm solved the delayed transmissions of floats:
% 2902239 (partially, see below)
% 2902264
% 6904134
% 6903240
% 6903549
% 6903550
% 6903575
% 6903026
% 6903875
% 6903876
% 6903878
% 6903551 (partially, see below)
if (ismember(g_decArgo_floatNum, ...
      [6903249, 6902906, 6903551, 3902122, 2902239, 3902121, 2902242, 3902124, ...
      6903130, 6903549, 6903129, 7901001, 4903643, 2902238, 2902241, 2902244, ...
      6903247, 6903592, 5907088, 6903091, 6904235, 6990639, 6904114, 6903876, ...
      4903711, 5906990, 7901007]))
   switch g_decArgo_floatNum

      case 6903249
         % cycle #184 is ok for vector timings but without any measurements +
         % TECH packets of the OCR don't have the expected length => ignore TECH
         % packets of OCR sensor
         idSession = find((tabCyNum == 18400) & (tabPhaseNumRaw == 12));
         idDel = find((tabSession == tabSession(idSession)) & (tabSensorType == 2));
         tabRank(idDel) = -1;
         
      case 6902906
         % during first and second Iridium session of cycle #115, 0, the float
         % transmitted old memorized data
         idSession = find((tabCyNumRaw == 115) & (tabProfNumRaw == 0) & (tabPhaseNumRaw == 12));
         idDel = find((tabSession == tabSession(idSession)) & (tabCyNumRaw ~= 115));
         tabRank(idDel) = -1;
         tabDone(idDel) = 1;

         idSession = find((tabCyNumRaw == 116) & (tabProfNumRaw == 0) & (tabPhaseNumRaw == 1));
         idDel = find((tabSession == tabSession(idSession)) & ...
            ~((tabCyNumRaw == 116) | ((tabCyNumRaw == 115) & (tabPackType == 250))));
         tabRank(idDel) = -1;
         tabDone(idDel) = 1;
         
      case 6903551
         % delayed session not identified
         idBase = find((tabCyNumRaw == 64) & (tabProfNumRaw == 0) & (tabPhaseNumRaw == 12) & (tabPackType == 253));
         idSession = find(tabSession == tabSession(idBase));
         tabDelayed(idSession) = 1;
         for id = idSession
            a_decodedData(id).cyProfPhaseList(6) = g_decArgo_dateDef;
         end
         
      case 3902122
         idFirst1 = find((tabCyNumRaw == 193) & (tabProfNumRaw == 0) & (tabPhaseNumRaw == 1) & (tabPackType == 253));
         idFirst2 = find((tabCyNumRaw == 193) & (tabProfNumRaw == 0) & (tabPhaseNumRaw == 12) & (tabPackType == 253));
         idLast1 = idFirst2 - 1;
         idLast2 = find((tabCyNumRaw == 193) & (tabProfNumRaw == 0) & (tabPackType == 248));
         
         tabDelayed(idFirst1:idLast1) = 1;
         tabCompleted(idFirst1:idLast1) = 1;
         for id = idFirst1:idLast1
            a_decodedData(id).cyProfPhaseList(6) = g_decArgo_dateDef;
         end
         
         tabRank(idFirst2:idLast2) = tabRank(idFirst2) + 1;
         tabCyNum(idFirst2:idLast2) = 19300;
         tabDeep(idFirst2:idLast2) = 1;
         tabDone(idFirst2:idLast2) = 1;
         tabDelayed(idFirst2:idLast2) = 0;
         tabCompleted(idFirst2:idLast2) = 1;
         tabGo(idFirst2:idLast2) = 0;
         
         idF = find(tabRank(idLast2+1:end) ~= -1);
         tabRank(idLast2+1+idF-1) = tabRank(idLast2+1+idF-1) + 1;

      case 2902239
         % sensor TECH transmitted twice (probably the second Iridium session
         % for wich we didn't receive the vector TECH
         idBase = find((tabCyNumRaw == 91) & (tabProfNumRaw == 0) & (tabPhaseNumRaw == 12) & (tabPackType == 253));
         idDel = find(tabSession == tabSession(idBase));
         idDel = idDel(end-2:end);
         tabRank(idDel) = -1;
         tabDone(idDel) = 1;
         tabCompleted(tabSession == tabSession(idBase)) = 1;

         % old data transmitted again during sessions 472 and 473
         idBase = find((tabCyNumRaw == 237) & (tabProfNumRaw == 0) & (tabPhaseNumRaw == 12) & (tabPackType == 253));
         idDel = find((tabSession == tabSession(idBase)) & (tabCyNumRaw ~= 237));
         tabDone(idDel) = 1;
         
         idBase = find((tabCyNumRaw == 238) & (tabProfNumRaw == 0) & (tabPhaseNumRaw == 1) & (tabPackType == 253));
         idDel = find(tabSession == tabSession(idBase));
         idDel = setdiff(idDel, idBase);
         tabRank(idDel) = -1;
         tabDone(idDel) = 1;
         
      case 3902121
         % during cycle (330, 0) the float transmitted again OCR raw data of
         % cycles (311, 0) to (329, 0)
         idF330 = find((tabCyNumRaw == 330) & (tabProfNumRaw == 0) & (tabPhaseNumRaw == 12) & (tabPackType == 253));
         idDel = find((tabCyNumRaw ~= 330) & (tabSession == tabSession(idF330)));
         tabRank(idDel) = -1;
         tabDone(idDel) = 1;

         idF330 = find((tabCyNumRaw == 331) & (tabProfNumRaw == 0) & (tabPhaseNumRaw == 1) & (tabPackType == 253));
         idDel = find((tabSession == tabSession(idF330)) & ...
            ~(((tabCyNumRaw == 331) & (tabProfNumRaw == 0) & (tabPhaseNumRaw == 1) & (tabPackType == 253)) | ...
            ((tabCyNumRaw == 330) & (tabProfNumRaw == 0) & (tabPackType == 250))));
         tabRank(idDel) = -1;
         tabDone(idDel) = 1;

         % during cycle (331, 0) the float transmitted cycle (288, 0) messages
         idF331 = find((tabCyNumRaw == 331) & (tabProfNumRaw == 0) & (tabPhaseNumRaw == 12) & (tabPackType == 253));
         idDel = find((tabCyNumRaw == 288) & (tabSession == tabSession(idF331)));
         tabDone(idDel) = 1;

         idF331 = find((tabCyNumRaw == 332) & (tabProfNumRaw == 0) & (tabPhaseNumRaw == 1) & (tabPackType == 253));
         idDel = find((tabCyNumRaw == 288) & (tabSession == tabSession(idF331)));
         tabDone(idDel) = 1;

      case 2902242
         % emergency ascent during cycle (254, 0)
         idPrev = find((tabCyNumRaw == 254) & (tabProfNumRaw == 0) & (tabPhaseNumRaw == 1));
         idFirst = find((tabCyNumRaw == 1) & (tabProfNumRaw == 0) & (tabPhaseNumRaw == 12));
         idFirst = idFirst(2);

         idLast = find((tabCyNumRaw == 2) & (tabProfNumRaw == 0) & (tabPhaseNumRaw == 1));
         idLast = idLast(2) - 1;

         tabRank(idFirst:idLast) = tabRank(idPrev) + 1;
         tabDone(idFirst:idLast) = 1;
         tabCompleted(idFirst:idLast) = 1;
         tabCyNumRaw(idFirst:idLast) = 254;
         tabCyNumOut(idFirst:idLast) = 254;
         tabCyNum(idFirst:idLast) = 25400;

         tabDeep(idFirst:idLast) = 1;
         tabDone(idFirst:idLast) = 1;
         tabDelayed(idFirst:idLast) = 0;
         tabCompleted(idFirst:idLast) = 1;

         for id = idFirst:idLast
            a_decodedData(id) = modify_cycle_num(a_decodedData(id), 254);
         end

         idNext = idLast + 1;
         idF2 = find(tabRank(idNext:end) ~= -1);
         idF2 = idF2 + idNext - 1;
         tabRank(idF2) = tabRank(idF2) + 1;

         idF = find((tabCyNumRaw == 2) & (tabProfNumRaw == 0) & (tabPhaseNumRaw == 1));
         idF = idF(2);
         tabCompleted(idF) = 1;
         tabCyNumRaw(idF) = 255;
         tabCyNumOut(idF) = 254;
         tabCyNum(idF) = 25400;

         a_decodedData(idF) = modify_cycle_num(a_decodedData(idF), 255);

      case 3902124
         % during cycle (333, 0) the float transmitted multiple data with bad
         % cycle number
         idDone = find((tabRank == -1));
         tabDone(idDone) = 1;

         % during cycle (333, 0) second Iridium session useless data are also
         % transmitted
         idF = find((tabCyNumRaw == 334) & (tabProfNumRaw == 0) & (tabPhaseNumRaw == 1) & (tabPackType == 253));
         idDel = find(tabRank == tabRank(idF));
         idDel(1) = [];
         tabRank(idDel) = -1;
         tabDone(idDel) = 1;

      case 6903130
         % the EOL surface of cycle #19 are assigned to the cycle #18
         idF = find((tabCyNumRaw == 19) & (tabProfNumRaw == 0) & (tabPackType == 253));
         tabCyNumOut(idF(2:end)) = 19;
         tabCyNum(idF(2:end)) = 1900;

      case 6903549
         % the EOL surface of cycle #230 are assigned to the cycle #229
         idF = find((tabCyNumRaw == 230) & (tabProfNumRaw == 0) & (tabPackType == 253));
         tabCyNumOut(idF(2:end)) = 230;
         tabCyNum(idF(2:end)) = 23000;

      case 6903129
         % during cycle (51, 0) transmission, the float
         % transmitted old memorized data
         idLastForCycle51 = find((tabCyNumRaw == 51) & (tabProfNumRaw == 0) & (tabPackType == 250), 1, 'last');
         idDel = find((tabCyNumRaw == 51) & (tabProfNumRaw == 0));
         idDel(find(idDel <= idLastForCycle51)) = [];
         tabRank(idDel) = -1;
         tabDone(idDel) = 1;
         % during cycle (52, 0) transmission, the float
         % transmitted old memorized data
         idLastForCycle52 = find((tabCyNumRaw == 53) & (tabProfNumRaw == 0) & (tabPackType == 253), 1, 'first');
         idDel = find((tabCyNumRaw == 52) & (tabProfNumRaw == 0));
         idDel(find(idDel <= idLastForCycle52)) = [];
         tabRank(idDel) = -1;
         tabDone(idDel) = 1;     
         % set ExpNbDesc for CTD to 255 instead of 250 (it is 255 in a following
         % transmission for unknown reason!)
         idF = find((tabCyNumRaw == 52) & (tabProfNumRaw == 0) & (tabPackType == 250) & (tabSensorType == 0), 1, 'first');
         tabExpNbDesc(idF) = 255;

         tabDone(tabRank == -1) = 1;     

      case 7901001
         % the float has been reset at sea after cycle (72, 0) and cycle numbers
         %started from 1
         idToDel = find((tabCyNumRaw == 72) & (tabPhaseNumRaw == g_decArgo_phaseSurfWait) & (tabPackType == 253));
         idDel = idToDel(1)+1:idToDel(2)-1;
         idToSave = find((tabCyNumRaw(idDel) == 72) & (tabPhaseNumRaw(idDel) == g_decArgo_phaseEndOfLife) & (tabPackType(idDel) == 253));
         idDel = setdiff(idToDel(1)+1:idToDel(2)-1, idDel(idToSave));
         tabRank(idDel) = -1;
         tabDone(idDel) = 1;

         idToDel = find((tabCyNumRaw == 72) & (tabPackType == 250));
         idToDel = idToDel(1:4);
         tabRank(idToDel) = -1;
         tabDone(idToDel) = 1;

         idF = find((tabCyNumRaw == 76), 1);
         idToDel = find(tabRank == tabRank(idF));
         idToDel(1) = [];
         tabRank(idToDel) = -1;
         tabDone(idToDel) = 1;

         idToDel = find((tabCyNumRaw == 76) & (tabPhaseNumRaw ~= g_decArgo_phaseEndOfLife));
         idToDel(1) = [];
         tabRank(idToDel) = -1;
         tabDone(idToDel) = 1;
      
      case 4903643
         % multi profile is used but profile number information is not correctly
         % reported in 248, 254 and 255 packets
         idF1 = find((tabCyNumRaw == 1) & (tabProfNumRaw == 0) & (tabPackType == 255), 1, 'last');
         idF2 = find((tabCyNumRaw == 1) & (tabProfNumRaw == 0) & (tabPackType == 254), 1, 'last');
         idF3 = find((tabCyNumRaw == 1) & (tabProfNumRaw == 0) & (tabPackType == 248), 1, 'last');
         a_decodedData(idF1) = modify_cycle_and_prof_num(a_decodedData(idF1), 1, 4);
         a_decodedData(idF2) = modify_cycle_and_prof_num(a_decodedData(idF2), 1, 4);
         a_decodedData(idF3) = modify_cycle_and_prof_num(a_decodedData(idF3), 1, 4);

         idF = find((tabCyNumRaw == 1) & (tabProfNumRaw == 4), 1, 'last');
         tabRank([idF1 idF2 idF3]) = tabRank(idF);
         tabDone([idF1 idF2 idF3]) = 1;
         tabCompleted([idF1 idF2 idF3]) = 1;
         tabProfNumRaw([idF1 idF2 idF3]) = 4;
         tabCyNumOut([idF1 idF2 idF3]) = 5;
         tabDelayed([idF1 idF2 idF3]) = 0;
         tabGo([idF1 idF2 idF3]) = 1;

         idToDel = find((tabCyNumRaw == 1) & (tabProfNumRaw == 5) & (tabPackType == 250));
         tabRank(idToDel(end-4:end)) = -1;
         tabDone(idToDel(end-4:end)) = 1;

      case 2902238
         % emergency ascent during cycle (294, 0) but assigned to cycle (1, 0)
         idF1 = find(tabRank == 589);
         tabRank(idF1) = 590;
         tabCyNumRaw(idF1) = 295;
         tabCyNum(idF1) = 29500;
         tabSession(idF1) = 588;
         tabSessionDeep(idF1) = 295;
         tabGo(idF1) = 1;
         a_decodedData(idF1) = modify_cycle_num(a_decodedData(idF1), 295);

         idF2 = find((tabCyNumRaw == 294) & (tabProfNumRaw == 0));
         idList = idF2:idF1-1;
         idF = find((tabCyNumRaw(idList) == 1) & (tabProfNumRaw(idList) == 0));
         tabCyNumRaw(idList(idF)) = 294;
         tabCyNum(idList(idF)) = 29400;
         tabSession(idList(idF)) = 587;
         tabSessionDeep(idList(idF)) = 294;
         tabRank(idList(idF)) = 589;
         tabDone(idList(idF)) = 1;
         tabGo(idList(idF)) = 1;
         for id = idList(idF)
            a_decodedData(id) = modify_cycle_num(a_decodedData(id), 294);
         end

      case 2902241
         % emergency ascent during cycle (260, 0) but assigned to cycle (1, 0)
         idF1 = find(tabRank == 521);
         tabRank(idF1) = 522;
         tabCyNumRaw(idF1) = 261;
         tabCyNum(idF1) = 26100;
         tabSession(idF1) = 522;
         tabSessionDeep(idF1) = 263;
         tabGo(idF1) = 1;
         a_decodedData(idF1) = modify_cycle_num(a_decodedData(idF1), 261);

         idF2 = find((tabCyNumRaw == 260) & (tabProfNumRaw == 0));
         idList = idF2:idF1-1;
         idF = find((tabCyNumRaw(idList) == 1) & (tabProfNumRaw(idList) == 0));
         tabCyNumRaw(idList(idF)) = 260;
         tabCyNum(idList(idF)) = 26000;
         tabSession(idList(idF)) = 521;
         tabSessionDeep(idList(idF)) = 262;
         tabRank(idList(idF)) = 521;
         tabDone(idList(idF)) = 1;
         tabGo(idList(idF)) = 1;
         for id = idList(idF)
            a_decodedData(id) = modify_cycle_num(a_decodedData(id), 260);
         end

      case 2902244
         % emergency ascent during cycle (268, 0) but assigned to cycle (1, 0)
         idF1 = find(tabRank == 536);
         tabRank(idF1) = 537;
         tabCyNumRaw(idF1) = 269;
         tabCyNum(idF1) = 26900;
         tabSession(idF1) = 537;
         tabSessionDeep(idF1) = 270;
         tabGo(idF1) = 1;
         a_decodedData(idF1) = modify_cycle_num(a_decodedData(idF1), 269);

         idF2 = find((tabCyNumRaw == 268) & (tabProfNumRaw == 0));
         idList = idF2:idF1-1;
         idF = find((tabCyNumRaw(idList) == 1) & (tabProfNumRaw(idList) == 0));
         tabCyNumRaw(idList(idF)) = 268;
         tabCyNum(idList(idF)) = 26800;
         tabSession(idList(idF)) = 536;
         tabSessionDeep(idList(idF)) = 269;
         tabRank(idList(idF)) = 536;
         tabDone(idList(idF)) = 1;
         tabGo(idList(idF)) = 1;
         for id = idList(idF)
            a_decodedData(id) = modify_cycle_num(a_decodedData(id), 268);
         end

      case 6903247
         % transmission of cycle(295, 0) emergency ascent data during cycle
         % (3900, 0) second Iridium session
         idF1 = find((tabCyNumRaw == 295) & (tabProfNumRaw == 0));
         idF2 = find((tabCyNumRaw == 400) & (tabProfNumRaw == 0), 1, 'first');
         idF3 = find(idF1 > idF2);
         idDel = idF1(idF3);
         tabRank(idDel) = -1;
         tabDone(idDel) = 1;

      case 6903592
         % from emergency ascend that occurs during cycle (109, 0) the
         % transmissions are inconsistent

         tabCyNumOut(42237) = 108;
         tabCyNum(42237) = 10800;
         
         tabCyNumOut(42416:42419) = 118;
         tabCyNum(42416:42419) = 11800;
         tabRank(42420:42426) = tabRank(42419);

         tabRank(42439:42445) = tabRank(42438);

         tabRank(42465:42468) = -1;

         tabCyNumOut(42484:42487) = 121;
         tabCyNum(42484:42487) = 12100;

         tabRank(42507:42513) = tabRank(42506);

         tabRank(42526:42532) = tabRank(42525);

         tabCyNumOut(42484:42487) = 121;
         tabCyNum(42484:42487) = 12100;
         tabRank(42488:42494) = tabRank(42487);

 		  tabRank(42507:42513) = tabRank(42506);

        tabRank(42526:42532) = tabRank(42525);

        tabCyNumOut(42541:42544) = 124;
        tabCyNum(42541:42544) = 12400;
        tabRank(42545:42551) = tabRank(42544);

        tabRank(42564:42570) = tabRank(42563);

        tabCyNumOut(42598:42601) = 127;
        tabCyNum(42598:42601) = 12700;
        tabRank(42602:42608) = tabRank(42601);

        tabRank(42621:42627) = tabRank(42620);

        tabCyNumOut(42655:42658) = 130;
        tabCyNum(42655:42658) = 13000;
        tabRank(42659:42665) = tabRank(42658);

        tabCyNumOut(42674:42677) = 131;
        tabCyNum(42674:42677) = 13100;
        tabRank(42678:42684) = tabRank(42677);
		 
        tabRank(42697:42703) = tabRank(42696);
		 
        tabCyNumOut(42712:42715) = 133;
        tabCyNum(42712:42715) = 13300;
        tabRank(42716:42722) = tabRank(42715);
        tabCyNumOut(42723) = 133;
        tabCyNum(42723) = 13300;

        tabRank(42761:42764) = -1;

        tabCyNumOut(42780:42783) = 136;
        tabCyNum(42780:42783) = 13600;
        tabRank(42784:42790) = tabRank(42783);

        tabCyNumOut(42799:42802) = 137;
        tabCyNum(42799:42802) = 13700;
        tabRank(42803:42809) = tabRank(42802);
        tabCyNumOut(42810) = 137;
        tabCyNum(42810) = 13700;

        tabCyNumOut(42913:42916) = 143;
        tabCyNum(42913:42916) = 14300;
        tabRank(42917:42923) = tabRank(42916);

        tabCyNumOut(42932:42935) = 144;
        tabCyNum(42932:42935) = 14400;
        tabRank(42936:42942) = tabRank(42935);

        tabRank(42955:42961) = tabRank(42954);

        % 20240918

        tabRank(43103:43106) = -1;

        tabCyNumOut(43114) = 152;

        idToDel = setdiff(43638:43827, [43649, 43668, 43687, 43706, 43725, 43744, 43763, 43782, 43801, 43820]);
        tabRank(idToDel) = -1;

        tabRank(43980:43983) = -1;
        tabRank(43999:44002) = -1;

        tabRank(44589:44592) = -1;
        tabRank(44608:44611) = -1;

        tabRank(45258:45261) = -1;

        tabRank(63132:63138) = -1;

        tabRank(71153:71175) = -1;
        tabRank(72064:72093) = -1;
        tabRank(72314:72323) = -1;

        tabDone(68554:69135) = 1;
        tabDone(69156:70053) = 1;
        tabDone(70059:70283) = 1;
        tabDone(70581:71155) = 1;
        tabDone(71176:72063) = 1;
        tabDone(72094:72313) = 1;

        idF = find(ismember(tabCyNumRaw, [109:117 120 126 129 134 135 138:142 146:152 155:175 179 183 ]) & (tabProfNumRaw == 0) & (tabDeep == 1));
        tabDeep(idF) = 0;

      case 5907088
         % during cycle (21, 0) transmission, the float
         % transmitted old memorized data
         id21 = find((tabCyNumRaw == 21) & (tabProfNumRaw == 0) & (tabPackType == 253));
         idOk = find((tabCyNumRaw == 21) & (tabProfNumRaw == 0) & ((tabRank == tabRank(id21(1))) | (tabRank == tabRank(id21(2)))));
         idAll = find((tabCyNumRaw == 21) & (tabProfNumRaw == 0));
         idDel = setdiff(idAll, idOk);
         tabRank(idDel) = -1;
         tabDone(idDel) = 1;
         allList = idOk(1):idOk(end);
         koList = allList(tabRank(allList) == -1);
         tabDone(koList) = 1;

         id21bis = find((tabCyNumRaw == 22) & (tabProfNumRaw == 0) & (tabPackType == 253) & (tabPhaseNumRaw == 1), 1, 'first');
         idAll = find(tabRank == tabRank(id21bis));
         idDel = setdiff(idAll, id21bis);
         tabRank(idDel) = -1;
         tabDone(idDel) = 1;
         
         idFirst = find((tabCyNumRaw == 22) & (tabProfNumRaw == 0) & (tabPhaseNumRaw == 1) & (tabPackType == 253));
         idLast = find((tabCyNumRaw == 22) & (tabProfNumRaw == 0) & (tabPhaseNumRaw == 12) & (tabPackType == 253));
         allList = idFirst:idLast-1;
         koList = allList(tabRank(allList) == -1);
         tabDone(koList) = 1;

      case 6903091
         % do not consider packets received during float resets
         idDelStart = find((tabCyNumRaw == 127) & (tabPhaseNumRaw == g_decArgo_phaseEndOfProf), 1, 'first');
         idDelStop = find((tabCyNumRaw == 127) & (tabPackType == 248), 1, 'last');
         tabRank(idDelStart:idDelStop) = -1;
         tabDone(idDelStart:idDelStop) = 1;

         tabRank(28859:28871) = -1;
         tabDone(28859:28871) = 1;

         tabRank(28903:28916) = -1;
         tabDone(28903:28916) = 1;

         tabRank(28917:28929) = -1;
         tabDone(28917:28929) = 1;

         id = find((tabCyNumRaw == 38) & (tabPackType == 250));
         tabDone(id) = 1;

         % remove progamation packets transmitted twice
         % idDelStart = find((tabCyNumRaw == 7) & (tabPackType == 249) & (tabPhaseNumRaw == g_decArgo_phaseSurfWait), 1, 'first');
         % idDelStop = find((tabCyNumRaw == 8) & (tabPackType == 248), 1, 'first');
         % tabRank(idDelStart:idDelStop) = -1;
         % tabDone(idDelStart:idDelStop) = 1;
         % 
         % idDelStart = find((tabCyNumRaw == 39) & (tabPackType == 249) & (tabPhaseNumRaw == g_decArgo_phaseSurfWait), 1, 'first');
         % idDelStop = find((tabCyNumRaw == 40) & (tabPackType == 248), 1, 'first');
         % tabRank(idDelStart:idDelStop) = -1;
         % tabDone(idDelStart:idDelStop) = 1;
         % 
         % idDelStart = find((tabCyNumRaw == 67) & (tabPackType == 249) & (tabPhaseNumRaw == g_decArgo_phaseSurfWait), 1, 'first');
         % idDelStop = find((tabCyNumRaw == 68) & (tabPackType == 248), 1, 'first');
         % tabRank(idDelStart:idDelStop) = -1;
         % tabDone(idDelStart:idDelStop) = 1;
         % 
         % idDelStart = find((tabCyNumRaw == 75) & (tabPackType == 249) & (tabPhaseNumRaw == g_decArgo_phaseSurfWait), 1, 'first');
         % idDelStop = find((tabCyNumRaw == 76) & (tabPackType == 248), 1, 'first');
         % tabRank(idDelStart:idDelStop) = -1;
         % tabDone(idDelStart:idDelStop) = 1;
         % 
         % idDelStart = find((tabCyNumRaw == 106) & (tabPackType == 249) & (tabPhaseNumRaw == g_decArgo_phaseSurfWait), 1, 'first');
         % idDelStop = find((tabCyNumRaw == 107) & (tabPackType == 248), 1, 'first');
         % tabRank(idDelStart:idDelStop) = -1;
         % tabDone(idDelStart:idDelStop) = 1;
         % 
         % idDelStart = find((tabCyNumRaw == 155) & (tabPackType == 249) & (tabPhaseNumRaw == g_decArgo_phaseSurfWait), 1, 'first');
         % idDelStop = find((tabCyNumRaw == 156) & (tabPackType == 248), 1, 'first');
         % tabRank(idDelStart:idDelStop) = -1;
         % tabDone(idDelStart:idDelStop) = 1;
         % 
         % idDelStart = find((tabCyNumRaw == 159) & (tabPackType == 249) & (tabPhaseNumRaw == g_decArgo_phaseSurfWait), 1, 'first');
         % idDelStop = find((tabCyNumRaw == 160) & (tabPackType == 248), 1, 'first');
         % tabRank(idDelStart:idDelStop) = -1;
         % tabDone(idDelStart:idDelStop) = 1;
         % 
         % idDelStart = find((tabCyNumRaw == 162) & (tabPackType == 249) & (tabPhaseNumRaw == g_decArgo_phaseSurfWait), 1, 'first');
         % idDelStop = find((tabCyNumRaw == 163) & (tabPackType == 248), 1, 'first');
         % tabRank(idDelStart:idDelStop) = -1;
         % tabDone(idDelStart:idDelStop) = 1;
         % 
         % tabRank(28859:28871) = -1;
         % tabDone(28859:28871) = 1;
         % 
         % tabRank(28903:28915) = -1;
         % tabDone(28903:28915) = 1;
         % 
         % tabRank(28917:28929) = -1;
         % tabDone(28917:28929) = 1;
         % 
         % idDelStart = find((tabCyNumRaw == 167) & (tabPackType == 249) & (tabPhaseNumRaw == g_decArgo_phaseSurfWait), 1, 'first');
         % idDelStop = find((tabCyNumRaw == 168) & (tabPackType == 248), 1, 'first');
         % tabRank(idDelStart:idDelStop) = -1;
         % tabDone(idDelStart:idDelStop) = 1;

      case 6904235
         % OCR data of cycle 124,0 have been transmitted twice
         id = find((tabCyNumRaw == 124) & (tabProfNumRaw == 0));
         tabRank(id) = tabRank(id(1));
         tabDelayed(id) = 1;
         % id = find((tabCyNumRaw == 125) & (tabProfNumRaw == 0) & (tabPackType == 253) & (tabPhaseNumRaw == 1));
         % tabRank(id) = -1;
         % id = find((tabCyNumRaw == 124) & (tabProfNumRaw == 0) & (tabPackType == 250) & (tabSensorType == 2));
         % tabRank(id(2)) = -1;
         id = find((tabCyNumRaw == 124) & (tabProfNumRaw == 0) & (tabCyNumFile > 124));
         tabRank(id) = -1;

         % OCR data of cycle 125,0 have been transmitted twice
         id = find((tabCyNumRaw == 125) & (tabProfNumRaw == 0));
         tabRank(id) = tabRank(id(2));
         tabDelayed(id) = 1;
         tabDeep(id) = 1;
         id = find((tabCyNumRaw == 125) & (tabProfNumRaw == 0) & (tabPackType == 253) & (tabPhaseNumRaw == 1));
         tabRank(id) = -1;
         % id = find((tabCyNumRaw == 124) & (tabProfNumRaw == 0) & (tabPackType == 250) & (tabSensorType == 2));
         % tabRank(id(2)) = -1;
         id = find((tabCyNumRaw == 125) & (tabProfNumRaw == 0) & (tabCyNumFile > 125) & (tabPackType == 250));
         tabRank(id) = -1;

         id = find((tabCyNumRaw == 126) & (tabProfNumRaw == 0) & (tabPackType == 253) & (tabPhaseNumRaw == 1));
         tabRank(id) = -1;

      case 6990639
         % cycle 1 missed for unknown reason
         idRank = find(tabRank ~= -1);
         tabRank(idRank) = tabRank(idRank) + 1;
         idF = find(tabCyNumRaw == 1);
         tabRank(idF) = 1;
         tabDone(idF) = 1;

         % cycle 5 missed for unknown reason
         idF4 = find(tabCyNumRaw == 4, 1);
         idRank = find((tabRank ~= -1) & (tabRank > tabRank(idF4)));
         tabRank(idRank) = tabRank(idRank) + 1;
         idF = find(tabCyNumRaw == 5);
         tabRank(idF) = tabRank(idF4) + 1;
         tabDone(idF) = 1;

      case 6904114
         % the float has been reset at sea after cycle (196, 0) and cycle numbers
         % started from 1

         % change the cycle number of useful EOL data (to remove unused ones)
         id = find((tabCyNumRaw == 196) & (tabPackType == 253) & (tabPhaseNumRaw == g_decArgo_phaseEndOfLife));
         tabCyNumRaw(id) = 195;

         % remove unused data
         id = find((tabCyNumRaw == 196) & (tabPhaseNumRaw ~= g_decArgo_phaseSurfWait));
         tabRank(id) = -1;

      case 6903876
         % during cycle #189 transmissions, already transmitted data are transmitted once again
         id = find((tabCyNumFile == 189) & (tabDone == 0));
         tabDone(id) = 1;
         id2 = find((tabCyNumRaw ~= 189) & (tabSession == tabSession(id(end))));
         tabRank(id2) = -1;

         id = find((tabCyNumFile == 190) & (tabDone == 0));
         tabDone(id) = 1;
         id2 = find((tabCyNumRaw == 190) & (tabPhaseNumRaw == 1), 1, 'first');
         id3 = find((tabPhaseNumRaw ~= 1) & (tabPhaseNumRaw ~= -1) & (tabSession == tabSession(id2)));
         tabRank(id3) = -1;

      case 4903711
         % some data of cycle (105, 0) are transmitted in file with cycle number
         % 106, moreover part of ECO drift data are transmitted twice in these
         % files
         idPrec = find((tabCyNumFile == 105) & (tabDone == 1) & (tabPackType == 253), 1, 'last');
         id = find(((tabCyNumFile == 105) | (tabCyNumFile == 106)) & (tabDone == 0));
         tabDone(id) = 1;
         tabDelayed(id) = 0;
         idRank = find((tabRank ~= -1) & (tabRank > tabRank(idPrec)));
         tabRank(idRank) = tabRank(idRank) + 1;
         tabRank(id) = tabRank(idPrec) + 1;

         id = find((tabCyNumFile == 106) & (tabPhaseNumRaw == 1) & (tabPackType == 253), 1, 'last');
         tabCyNum(id) = 10500;

         % try to remove the duplicated ECO drift measurements
         tabRank(32859:32876) = -1;

      case 5906990
         % during cycle (58, 0) and (59, 0) transmissions, already transmitted data are transmitted once again
         id = find((tabCyNumFile == 60) & ((tabCyNumRaw == 58) | (tabCyNumRaw == 59)) & (tabPackType == 0));
         tabRank(id) = -1;

      % case 7901007
      %    idFirst = find(tabCyNumRaw == 2510, 1, 'first');
      %    idLast = find(tabCyNumRaw == 2511, 1, 'first');
      %    idRank = find((tabRank ~= -1) & (tabRank >= tabRank(idLast)));
      %    tabRank(idRank) = tabRank(idRank) + 1;
      %    tabRank(idFirst:idLast) = tabRank(idFirst-1) + 1;

   end
end

% sort rank numbers according to cycle numbers
rank = 1;
cyNumList = unique(tabCyNum);
for cyNum = cyNumList
   idForCy = find(tabCyNum == cyNum);
   rankNumList = setdiff(unique(tabRank(idForCy)), -1);
   for rankNum = rankNumList
      idForRankCy = idForCy(find(tabRank(idForCy) == rankNum));
      tabRankByCycle(idForRankCy) = rank;
      rank = rank + 1;
   end
end

% update tabCompleted array
rankByCycleList = unique(tabRankByCycle);
rankByCycleList(rankByCycleList < 0) = [];
for cyId = 1:length(rankByCycleList)
   idForCheck = find(tabRankByCycle == rankByCycleList(cyId));

   % check current session contents
   [completed, ~, ~] = check_buffer(idForCheck, tabPackType, tabPhaseNumRaw, tabSensorType, tabSensorDataType, tabExpNbDesc, tabExpNbDrift, tabExpNbAsc, 0, 1);
   if (completed == 1)
      tabCompleted(idForCheck) = 1;
   else
      tabCompleted(idForCheck) = 0;
   end
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% WRITE CYCLE INFORMATION
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% check received data
fprintf('BUFF_INFO: Float #%d : FIRMWARE VERSION : %s\n', ...
   g_decArgo_floatNum, g_decArgo_floatFirmware);

% check that all SBD files are used
if (any(tabDone == 0))
   fprintf('\nERROR: Float #%d : %d SBD files are not used\n\n', ...
      g_decArgo_floatNum, length(find(tabDone == 0)));
end

% create list of expected cycle numbers
cyNumList = [];
for cyNum = 0:max(fix(tabCyNum/100))
   cyMin = cyNum*100;
   cyNumList = [cyNumList cyMin];
   cyMax = max(tabCyNum(find((tabCyNum >= cyMin) & (tabCyNum < cyMin+100))));
   cyNumList = [cyNumList cyMin:cyMax];
end
cyNumList = unique(cyNumList);
cyNumOut = 0:length(cyNumList)-1;
for idCy = 1:length(cyNumList)
   cyNum = cyNumList(idCy);
   idForCy = find(tabCyNum == cyNum);
   if (isempty(idForCy))
      fprintf('BUFF_INFO: Float #%d Cycle #%3d: FloatCy #%3d FloatProf #%2d: - NO DATA\n', ...
         g_decArgo_floatNum, cyNumOut(idCy), fix(cyNum/100), cyNum-fix(cyNum/100)*100);
   else
      rankNumList = setdiff(unique(tabRank(idForCy), 'stable'), -1);
      for rankNum = rankNumList
         idForRankCy = idForCy(find(tabRank(idForCy) == rankNum));
         tabCyNumOut(idForRankCy) = cyNumOut(idCy);
         idRankCy = idForRankCy(1);
         
         if (tabDeep(idRankCy) == 1)
            deepStr = 'DEEP CYCLE   ';
         elseif (tabDeep(idRankCy) == 0)
            deepStr = 'SURFACE CYCLE';
         end
         
         delayedStr = 'UNKNOWN      ';
         if (tabDelayed(idRankCy) == 0)
            delayedStr = 'NOT DELAYED  ';
         elseif (tabDelayed(idRankCy) == 1)
            delayedStr = 'ICE DELAYED  ';
         elseif (tabDelayed(idRankCy) == 2)
            delayedStr = 'TRANS DELAYED';
         end
         
         if (tabCompleted(idRankCy) == 1)
            completedStr = 'COMPLETED';
         elseif (tabGo(idRankCy) == 1)
            completedStr = 'UNCOMPLETED (DECODED)';
         else
            completedStr = 'UNCOMPLETED (STILL WAITING)';
         end
         
         sessionList = unique(tabSession(idForRankCy));
         sessionStr = sprintf('#%d ', sessionList);
         sessionListStr = sprintf(' - %d session(s) (%s)', length(sessionList), sessionStr(1:end-1));
         
         piDecStr = '';
         if (tabGo(idRankCy) == 2)
            piDecStr = ' - DECODED WITH ''PROCESS_REMAINING_BUFFERS'' FLAG';
         end
         
         fprintf('BUFF_INFO: Float #%d Cycle #%3d: FloatCy #%3d FloatProf #%2d: %4d SBD - %s - %s - %s%s%s\n', ...
            g_decArgo_floatNum, cyNumOut(idCy), fix(cyNum/100), cyNum-fix(cyNum/100)*100, ...
            length(idForRankCy), deepStr, delayedStr, completedStr, sessionListStr, piDecStr);
         
         if (tabCompleted(idRankCy) == 0)
            [~, ~, why] = check_buffer(idForRankCy, ...
               tabPackType, tabPhaseNumRaw, tabSensorType, tabSensorDataType, tabExpNbDesc, tabExpNbDrift, tabExpNbAsc, 1);
            for idL = 1:length(why)
               fprintf('   -> %s\n', why{idL});
            end
         end
      end
   end
end

% output data
o_decodedData = a_decodedData;
tabCyNumOutCell = num2cell(tabCyNumOut);
[o_decodedData.cyNumOut] = deal(tabCyNumOutCell{:});
tabCyNumCell = num2cell(tabCyNum);
[o_decodedData.cyNum] = deal(tabCyNumCell{:});
tabRankByCycleCell = num2cell(tabRankByCycle);
[o_decodedData.rankByCycle] = deal(tabRankByCycleCell{:});
tabDeepCell = num2cell(tabDeep);
[o_decodedData.deep] = deal(tabDeepCell{:});

if (~isempty(g_decArgo_outputCsvFileId))
   % CSV output
   csvFilepathName = [g_decArgo_dirOutputCsvFile '\' num2str(g_decArgo_floatNum) '_buffers_' datestr(now, 'yyyymmddTHHMMSS') '.csv'];
   fId = fopen(csvFilepathName, 'wt');
   if (fId ~= -1)

      header = '#;Rank;RnkByCycle;Session;SesDeep;Base;Date;DiffDate;CyNumOut;CyNum;CyNumFile;CyNumRaw;ProfNumRaw;PhaseNumRaw;Deep;Done;Delayed;Completed;Go;PackType;SensorType;SensorDataType;ExpNbDesc;tabExpNbDrift;tabExpNbAsc;PackTypeInfo';
      fprintf(fId, '%s\n', header);

      for idL = 1:length(tabPackType)

         if (idL > 1)
            if (tabSession(idL) ~= tabSession(idL-1))
               fprintf(fId, '%d\n', -1);
            end
         end

         if (tabDiffDate(idL) == -1)
            diffDate = '';
         else
            diffDate = format_time_dec_argo(tabDiffDate(idL)*24);
         end

         fprintf(fId, '%d;%d;%d;%d;%d;%d;%s;%s;%d;%d;%d;%d;%d;%d;%d;%d;%d;%d;%d;%d;%d;%d;%d;%d;%d;%s\n', ...
            idL, ...
            tabRank(idL), ...
            tabRankByCycle(idL), ...
            tabSession(idL), ...
            tabSessionDeep(idL), ...
            tabBase(idL), ...
            julian_2_gregorian_dec_argo(tabDate(idL)), ...
            diffDate, ...
            tabCyNumOut(idL), ...
            tabCyNum(idL), ...
            tabCyNumFile(idL), ...
            tabCyNumRaw(idL), ...
            tabProfNumRaw(idL), ...
            tabPhaseNumRaw(idL), ...
            tabDeep(idL), ...
            tabDone(idL), ...
            tabDelayed(idL), ...
            tabCompleted(idL), ...
            tabGo(idL), ...
            tabPackType(idL), ...
            tabSensorType(idL), ...
            tabSensorDataType(idL), ...
            tabExpNbDesc(idL), ...
            tabExpNbDrift(idL), ...
            tabExpNbAsc(idL), ...
            get_pack_type_desc(tabPackType(idL), tabSensorType(idL), tabSensorDataType(idL), tabPhaseNumRaw(idL), a_decoderId) ...
            );

      end

      fclose(fId);
   end
end

return

% ------------------------------------------------------------------------------
% Check buffer completion.
%
% SYNTAX :
%  [o_completed, o_deep, o_whyStr] = check_buffer( ...
%    a_idForCheck, a_tabPackType, a_tabPhaseNum, a_tabSensorType, a_tabSensorDataType, ...
%    a_tabExpNbDesc, a_tabExpNbDrift, a_tabExpNbAsc, a_finalCheckFlag)
%
% INPUT PARAMETERS :
%   a_idForCheck        : Id list of SBD to be checked
%   a_tabPackType       : SBD packet types
%   a_tabPhaseNum       : SBD packet phase
%   a_tabSensorType     : SBD packet sensor type
%   a_tabSensorDataType : SBD packet sensor data type
%   a_tabExpNbDesc      : expected number of descending data packets
%   a_tabExpNbDrift     : expected number of drift data packets
%   a_tabExpNbAsc       : expected number of ascending data packets
%   a_whyFlag           : if set to 1, print why the buffer is not completed
%   a_finalCheckFlag    : if set to 1, it is the final check (known errors
%                         should be corrected)
%
% OUTPUT PARAMETERS :
%   o_completed : 1 if the buffer is completed, 0 otherwise
%   o_deep      : 1 if it is a deep cycle, 0 if it is a surface cycle
%   o_whyStr    : outpout strings that explain why the buffer is not
%                 completed
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   01/10/2019 - RNU - creation
% ------------------------------------------------------------------------------
function [o_completed, o_deep, o_whyStr] = check_buffer( ...
   a_idForCheck, a_tabPackType, a_tabPhaseNum, a_tabSensorType, a_tabSensorDataType, ...
   a_tabExpNbDesc, a_tabExpNbDrift, a_tabExpNbAsc, a_whyFlag, a_finalCheckFlag)

% output parameter initialization
o_completed = 0;
o_deep = 0;
o_whyStr = '';

% sensor list
global g_decArgo_sensorList;

% cycle phases
global g_decArgo_phasePreMission;
global g_decArgo_phaseSurfWait;
global g_decArgo_phaseDsc2Prk;
global g_decArgo_phaseParkDrift;
global g_decArgo_phaseDsc2Prof;
global g_decArgo_phaseProfDrift;
global g_decArgo_phaseAscProf;
global g_decArgo_phaseSatTrans;
global g_decArgo_phaseEndOfLife;


% check buffer completion
sensorList = g_decArgo_sensorList;
nbSensorTechList = zeros(size(sensorList));
sensorExpNbDesc = ones(size(sensorList))*-1;
sensorExpNbDrift = ones(size(sensorList))*-1;
sensorExpNbAsc = ones(size(sensorList))*-1;
sensorRecNbDesc = zeros(size(sensorList));
sensorRecNbDrift = zeros(size(sensorList));
sensorRecNbAsc = zeros(size(sensorList));

idVectorTech = find(a_tabPackType(a_idForCheck) == 253);
if (~isempty(idVectorTech))
   if (a_tabPhaseNum(a_idForCheck(idVectorTech)) == g_decArgo_phaseSatTrans)
      
      % transmission after a deep cycle
      % we expect:
      % - one float technical packet (253) with phase g_decArgo_phaseSatTrans (#12)
      % - one sensor technical packet (250) for each sensor (two for OCR)
      % - as many measurements (0) as mentionned in the sensor technical packet
      
      for idS = 1:length(sensorList)
         idSensorTech = find((a_tabPackType(a_idForCheck) == 250) & (a_tabSensorType(a_idForCheck) == sensorList(idS)));
         if (~isempty(idSensorTech))
            nbSensorTechList(idS) = length(idSensorTech);
            sensorExpNbDesc(idS) = a_tabExpNbDesc(a_idForCheck(idSensorTech(1)));
            sensorExpNbDrift(idS) = a_tabExpNbDrift(a_idForCheck(idSensorTech(1)));
            sensorExpNbAsc(idS) = a_tabExpNbAsc(a_idForCheck(idSensorTech(1)));
         end
         
         sensorRecNbDesc(idS) = length(find( ...
            (a_tabPackType(a_idForCheck) == 0) & ...
            ismember(a_tabSensorDataType(a_idForCheck), get_sensor_data_type_list(sensorList(idS))) & ...
            ismember(a_tabPhaseNum(a_idForCheck), [g_decArgo_phaseDsc2Prk g_decArgo_phaseDsc2Prof])));
         sensorRecNbDrift(idS) = length(find( ...
            (a_tabPackType(a_idForCheck) == 0) & ...
            ismember(a_tabSensorDataType(a_idForCheck), get_sensor_data_type_list(sensorList(idS))) & ...
            ismember(a_tabPhaseNum(a_idForCheck), [g_decArgo_phaseParkDrift g_decArgo_phaseProfDrift])));
         sensorRecNbAsc(idS) = length(find( ...
            (a_tabPackType(a_idForCheck) == 0) & ...
            ismember(a_tabSensorDataType(a_idForCheck), get_sensor_data_type_list(sensorList(idS))) & ...
            ismember(a_tabPhaseNum(a_idForCheck), [g_decArgo_phaseAscProf])));
         
      end
      
      % we don't know if, when the packet counters overflow, the reported value
      % is stuck to 255 or it is provided modulo 256 so we manage both cases
      sensorExpNbDescBis = sensorExpNbDesc;
      sensorRecNbDescBis = sensorRecNbDesc;
      sensorRecNbDescBis(sensorExpNbDescBis == 255) = [];
      sensorExpNbDescBis(sensorExpNbDescBis == 255) = [];
      sensorExpNbDriftBis = sensorExpNbDrift;
      sensorRecNbDriftBis = sensorRecNbDrift;
      sensorRecNbDriftBis(sensorExpNbDriftBis == 255) = [];
      sensorExpNbDriftBis(sensorExpNbDriftBis == 255) = [];
      sensorExpNbAscBis = sensorExpNbAsc;
      sensorRecNbAscBis = sensorRecNbAsc;
      sensorRecNbAscBis(sensorExpNbAscBis == 255) = [];
      sensorExpNbAscBis(sensorExpNbAscBis == 255) = [];
      idSensorOcr = find(sensorList == 2);
      if (~any(nbSensorTechList(setdiff(1:length(sensorList), idSensorOcr)) ~= 1) && ...
            ~any(nbSensorTechList(idSensorOcr) ~= 2) && ...
            ~any(sensorExpNbDescBis ~= mod(sensorRecNbDescBis, 256)) && ...
            ~any(sensorExpNbDriftBis ~= mod(sensorRecNbDriftBis, 256)) && ...
            ~any(sensorExpNbAscBis ~= mod(sensorRecNbAscBis, 256)))
         o_completed = 1;
         if (any(a_tabPackType(a_idForCheck) == 0))
            o_deep = 1;
         else
            o_deep = 0;
         end
      end
      
      if (a_whyFlag && ~o_completed)
         for idS = 1:length(sensorList)
            if (sensorList(idS) == 2)
               if (nbSensorTechList(idS) ~= 2)
                  if (nbSensorTechList(idS) < 2)
                     o_whyStr{end+1} = sprintf('%d %s sensor tech packet(s) is missing', ...
                        2-nbSensorTechList(idS), get_sensor_desc(sensorList(idS)));
                  else
                     o_whyStr{end+1} = sprintf('%d %s sensor tech packet(s) is unexpected', ...
                        nbSensorTechList(idS)-2, get_sensor_desc(sensorList(idS)));
                  end
               end
            else
               if (nbSensorTechList(idS) ~= 1)
                  if (nbSensorTechList(idS) < 1)
                     o_whyStr{end+1} = [get_sensor_desc(sensorList(idS)) ' sensor tech packet is missing'];
                  else
                     o_whyStr{end+1} = sprintf('%d %s sensor tech packet(s) is unexpected', ...
                        nbSensorTechList(idS)-1, get_sensor_desc(sensorList(idS)));
                  end
               end
            end
         end
         for idS = 1:length(sensorList)
            if (sensorExpNbDesc ~= -1)
               if (sensorExpNbDesc(idS) ~= mod(sensorRecNbDesc(idS), 256))
                  if (sensorExpNbDesc(idS) > mod(sensorRecNbDesc(idS), 256))
                     o_whyStr{end+1} = sprintf('%s: %d descending data packets are MISSING', ...
                        get_sensor_desc(sensorList(idS)), ...
                        sensorExpNbDesc(idS)-mod(sensorRecNbDesc(idS), 256));
                  else
                     o_whyStr{end+1} = sprintf('%s: %d descending data packets are NOT EXPECTED', ...
                        get_sensor_desc(sensorList(idS)), ...
                        -sensorExpNbDesc(idS)-mod(sensorRecNbDesc(idS), 256));
                  end
               end
               if (sensorExpNbDrift(idS) ~= mod(sensorRecNbDrift(idS), 256))
                  if (sensorExpNbDrift(idS) > mod(sensorRecNbDrift(idS), 256))
                     o_whyStr{end+1} = sprintf('%s: %d drift data packets are MISSING', ...
                        get_sensor_desc(sensorList(idS)), ...
                        sensorExpNbDrift(idS)-mod(sensorRecNbDrift(idS), 256));
                  else
                     o_whyStr{end+1} = sprintf('%s: %d drift data packets are NOT EXPECTED', ...
                        get_sensor_desc(sensorList(idS)), ...
                        -sensorExpNbDrift(idS)-mod(sensorRecNbDrift(idS), 256));
                  end
               end
               if (sensorExpNbAsc(idS) ~= mod(sensorRecNbAsc(idS), 256))
                  if (sensorExpNbAsc(idS) > mod(sensorRecNbAsc(idS), 256))
                     o_whyStr{end+1} = sprintf('%s: %d ascending data packets are MISSING', ...
                        get_sensor_desc(sensorList(idS)), ...
                        sensorExpNbAsc(idS)-mod(sensorRecNbAsc(idS), 256));
                  else
                     o_whyStr{end+1} = sprintf('%s: %d ascending data packets are NOT EXPECTED', ...
                        get_sensor_desc(sensorList(idS)), ...
                        -sensorExpNbAsc(idS)-mod(sensorRecNbAsc(idS), 256));
                  end
               end
            end
         end
      end
      
   elseif (a_tabPhaseNum(a_idForCheck(idVectorTech)) == g_decArgo_phasePreMission)
      
      % prelude cycle
      % we expect:
      % - one float technical packet (253) with phase g_decArgo_phasePreMission (#0)
      % - all configuration packets (248, 249, 254, 255)
      
      idRudicsParam = find(a_tabPackType(a_idForCheck) == 248);
      idSensorParam = find(a_tabPackType(a_idForCheck) == 249);
      idPtPgParam = find(a_tabPackType(a_idForCheck) == 254);
      idPvPmParam = find(a_tabPackType(a_idForCheck) == 255);
      if (~isempty(idRudicsParam) && ~isempty(idSensorParam) && ...
            ~isempty(idPtPgParam) && ~isempty(idPvPmParam))
         o_completed = 1;
         o_deep = 0;
      end
      
      if (a_whyFlag && ~o_completed)
         if (~isempty(idRudicsParam))
            o_whyStr{end+1} = 'Rudics parameter packet is missing';
         end
         if (~isempty(idSensorParam))
            o_whyStr{end+1} = 'Sensor parameter packet is missing';
         end
         if (~isempty(idPtPgParam))
            o_whyStr{end+1} = 'PT & PG parameter packet is missing';
         end
         if (~isempty(idPvPmParam))
            o_whyStr{end+1} = 'PV & PM parameter packet is missing';
         end
      end
      
   elseif (a_tabPhaseNum(a_idForCheck(idVectorTech)) == g_decArgo_phaseSurfWait)
      
      if (~a_finalCheckFlag)

         % surface cycle
         % we expect:
         % - one float technical packet (253) with phase g_decArgo_phaseSurfWait (#1)
         % - bug of the firmware 3.01: one sensor technical packet (250) for each sensor (two for OCR)

         for idS = 1:length(sensorList)
            idSensorTech = find((a_tabPackType(a_idForCheck) == 250) & (a_tabSensorType(a_idForCheck) == sensorList(idS)));
            if (~isempty(idSensorTech))
               nbSensorTechList(idS) = length(idSensorTech);
            end
         end

         idSensorOcr = find(sensorList == 2);
         if (~any(nbSensorTechList(setdiff(1:length(sensorList), idSensorOcr)) ~= 1) && ...
               ~any(nbSensorTechList(idSensorOcr) ~= 2))
            o_completed = 1;
            o_deep = 0;
         end

         if (a_whyFlag && ~o_completed)
            for idS = 1:length(sensorList)
               if (sensorList(idS) == 2)
                  if (nbSensorTechList(idS) ~= 2)
                     o_whyStr{end+1} = sprintf('%d %s sensor tech packet(s) is missing', ...
                        nbSensorTechList(idS)-2, get_sensor_desc(sensorList(idS)));
                  end
               else
                  if (nbSensorTechList(idS) ~= 1)
                     o_whyStr{end+1} = [get_sensor_desc(sensorList(idS)) ' sensor tech packet is missing'];
                  end
               end
            end
         end
      else

         o_completed = 1;
         o_deep = 0;
      end
      
   elseif (a_tabPhaseNum(a_idForCheck(idVectorTech)) == g_decArgo_phaseEndOfLife)

      if (length(a_idForCheck) == 1)
         o_completed = 1;
         o_deep = 0;
      end
      
   end
else
   if (a_whyFlag && ~o_completed)
      o_whyStr{end+1} = 'Vector tech packet is missing - at least (analysis stopped)';
   end
end

return

% ------------------------------------------------------------------------------
% Convert packet type number into description string.
%
% SYNTAX :
%  [o_packTypeDesc] = get_pack_type_desc( ...
%    a_packType, a_sensorType, a_sensorDataType, a_phaseNum, a_decoderId)
%
% INPUT PARAMETERS :
%   a_packType       : packet type number
%   a_sensorType     : packet sensor type number
%   a_sensorDataType : packet sensor data type number
%   a_phaseNum       : packet phase number
%   a_decoderId      : float decoder Id
%
% OUTPUT PARAMETERS :
%   o_packTypeDesc : packet type description
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   01/10/2019 - RNU - creation
% ------------------------------------------------------------------------------
function [o_packTypeDesc] = get_pack_type_desc( ...
   a_packType, a_sensorType, a_sensorDataType, a_phaseNum, a_decoderId)

% output parameter initialization
o_packTypeDesc = '';

switch (a_decoderId)
   case {111, 113, 114, 115, 116}
      switch (a_packType)
         case 0
            % sensor data
            o_packTypeDesc = ['Data: ' get_data_desc(a_sensorDataType) '- Phase: ' get_phase_desc(a_phaseNum)];
         case 247
            % rudics parameters
            o_packTypeDesc = 'Grounding data';
         case 248
            % rudics parameters
            o_packTypeDesc = 'Rudics parameters';
         case 249
            % sensor parameters
            o_packTypeDesc = ['Sensor parameters - Phase: ' get_phase_desc(a_phaseNum)];
         case 250
            % sensor technical data
            o_packTypeDesc = [get_sensor_desc(a_sensorType) ' sensor technical data'];
         case 251
            % PC sensor parameters
            o_packTypeDesc = 'PC sensor parameters';
         case 252
            % vector pressure data
            o_packTypeDesc = ['Vector pressure data - Phase: ' get_phase_desc(a_phaseNum)];
         case 253
            % vector technical data
            o_packTypeDesc = ['Vector technical data - Phase: ' get_phase_desc(a_phaseNum)];
         case 254
            % PT & PG parameters
            o_packTypeDesc = 'PT & PG parameters';
         case 255
            % PV & PM parameters
            o_packTypeDesc = 'PV & PM parameters';
         otherwise
            fprintf('WARNING: Unknown packet type #%d for decoderId #%d\n', ...
               a_packType, a_decoderId);
      end
   otherwise
      fprintf('WARNING: Nothing done yet in get_pack_type_desc for decoderId #%d\n', ...
         a_decoderId);
end

return

% ------------------------------------------------------------------------------
% Convert packet data type number into description string.
%
% SYNTAX :
%  [o_dataDesc] = get_data_desc(a_sensorDataType)
%
% INPUT PARAMETERS :
%   a_sensorDataType : packet sensor data type number
%
% OUTPUT PARAMETERS :
%   o_dataDesc : packet data type description
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   01/10/2019 - RNU - creation
% ------------------------------------------------------------------------------
function [o_dataDesc] = get_data_desc(a_sensorDataType)

% output parameter initialization
o_dataDesc = '';

switch (a_sensorDataType)
   case 0
      o_dataDesc = 'CTD mean';
   case 1
      o_dataDesc = 'CTD stdev&media,';
   case 2
      o_dataDesc = 'CTD raw';
   case 3
      o_dataDesc = 'OPTODE mean';
   case 4
      o_dataDesc = 'OPTODE stdev&media,';
   case 5
      o_dataDesc = 'OPTODE raw';
   case 6
      o_dataDesc = 'ECO2 mean';
   case 7
      o_dataDesc = 'ECO2 stdev&media,';
   case 8
      o_dataDesc = 'ECO2 raw';
   case 9
      o_dataDesc = 'ECO3 mean';
   case 10
      o_dataDesc = 'ECO3 stdev&media,';
   case 11
      o_dataDesc = 'ECO3 raw';
   case 12
      o_dataDesc = 'OCR mean';
   case 13
      o_dataDesc = 'OCR stdev&media,';
   case 14
      o_dataDesc = 'OCR raw';
   case 18
      o_dataDesc = 'cROVER mean';
   case 19
      o_dataDesc = 'cROVER stdev&media,';
   case 20
      o_dataDesc = 'cROVER raw';
   case 21
      o_dataDesc = 'SUNA mean';
   case 22
      o_dataDesc = 'SUNA stdev&media,';
   case 23
      o_dataDesc = 'SUNA raw';
   case 24
      o_dataDesc = 'SUNA APF frame';
   case 25
      o_dataDesc = 'SUNA APF frame 2';
   case 46
      o_dataDesc = 'SEAFET mean';
   case 47
      o_dataDesc = 'SEAFET stdev&media,';
   case 48
      o_dataDesc = 'SEAFET raw';
   otherwise
      fprintf('WARNING: Nothing done yet in get_data_desc for sensorDataType #%d\n', ...
         a_sensorDataType);
end

return

% ------------------------------------------------------------------------------
% Convert phase number into description string.
%
% SYNTAX :
%  [o_phaseDesc] = get_phase_desc(a_phaseNum)
%
% INPUT PARAMETERS :
%   a_phaseNum : phase number
%
% OUTPUT PARAMETERS :
%   o_phaseDesc : phase description
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   01/10/2019 - RNU - creation
% ------------------------------------------------------------------------------
function [o_phaseDesc] = get_phase_desc(a_phaseNum)

% output parameter initialization
o_phaseDesc = '';

switch (a_phaseNum)
   case 0
      o_phaseDesc = 'pre mission';
   case 1
      o_phaseDesc = 'surf wait';
   case 2
      o_phaseDesc = 'init new cycle';
   case 3
      o_phaseDesc = 'init new prof';
   case 4
      o_phaseDesc = 'buoy reduction';
   case 5
      o_phaseDesc = 'desc 2 park';
   case 6
      o_phaseDesc = 'park drift';
   case 7
      o_phaseDesc = 'desc 2 prof';
   case 8
      o_phaseDesc = 'prof drift';
   case 9
      o_phaseDesc = 'asc prof';
   case 10
      o_phaseDesc = 'emergence';
   case 11
      o_phaseDesc = 'data processing';
   case 12
      o_phaseDesc = 'sat trans';
   case 13
      o_phaseDesc = 'end of profile';
   case 14
      o_phaseDesc = 'end of life';
   case 15
      o_phaseDesc = 'emergency ascent';
   case 16
      o_phaseDesc = 'user dialog';
   case 17
      o_phaseDesc = 'buoy invertion';
   otherwise
      fprintf('WARNING: Nothing done yet in get_phase_desc for phaseNum #%d\n', ...
         a_phaseNum);
end

return

% ------------------------------------------------------------------------------
% Convert sensor number into description string.
%
% SYNTAX :
%  [o_sensorDesc] = get_sensor_desc(a_sensorType)
%
% INPUT PARAMETERS :
%   a_sensorType : sensor number
%
% OUTPUT PARAMETERS :
%   o_sensorDesc : sensor description
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   01/10/2019 - RNU - creation
% ------------------------------------------------------------------------------
function [o_sensorDesc] = get_sensor_desc(a_sensorType)

% output parameter initialization
o_sensorDesc = '';

switch (a_sensorType)
   case 0
      o_sensorDesc = 'CTD';
   case 1
      o_sensorDesc = 'OPTODE';
   case 2
      o_sensorDesc = 'OCR';
   case 3
      o_sensorDesc = 'ECO';
   case 4
      o_sensorDesc = 'SEAFET';
   case 5
      o_sensorDesc = 'cROVER';
   case 6
      o_sensorDesc = 'SUNA';
   otherwise
      fprintf('WARNING: Nothing done yet in get_sensor_desc for sensorType #%d\n', ...
         a_sensorType);
end

return

% ------------------------------------------------------------------------------
% Retrieve data type number list associated to a given sensor.
%
% SYNTAX :
%  [o_sensorDataTypeList] = get_sensor_data_type_list(a_sensorType)
%
% INPUT PARAMETERS :
%   a_sensorType : sensor number
%
% OUTPUT PARAMETERS :
%   o_sensorDataTypeList : data type number list
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   01/10/2019 - RNU - creation
% ------------------------------------------------------------------------------
function [o_sensorDataTypeList] = get_sensor_data_type_list(a_sensorType)

% output parameter initialization
o_sensorDataTypeList = [];

% sensor list
global g_decArgo_sensorMountedOnFloat;


switch (a_sensorType)
   case 0
      o_sensorDataTypeList = 0:2;
   case 1
      o_sensorDataTypeList = 3:5;
   case 2
      o_sensorDataTypeList = 12:14;
   case 3
      if (ismember('ECO2', g_decArgo_sensorMountedOnFloat))
         o_sensorDataTypeList = 6:8;
      elseif (ismember('ECO3', g_decArgo_sensorMountedOnFloat))
         o_sensorDataTypeList = 9:11;
      end
   case 4
      o_sensorDataTypeList = 46:48;
   case 5
      o_sensorDataTypeList = 18:20;
   case 6
      o_sensorDataTypeList = 21:25;
   otherwise
      fprintf('WARNING: Nothing done yet in get_sensor_data_type_list for sensorType #%d\n', ...
         a_sensorType);
end

return

% ------------------------------------------------------------------------------
% Set a new cycle number value in the decoded data structures.
%
% SYNTAX :
%  [o_decodedData] = modify_cycle_num(a_decodedData, a_newCyNum)
%
% INPUT PARAMETERS :
%   a_decodedData : input decoded data
%   a_newCyNum    : new cycle number to set
%
% OUTPUT PARAMETERS :
%   o_decodedData : output decoded data
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   01/25/2022 - RNU - creation
% ------------------------------------------------------------------------------
function [o_decodedData] = modify_cycle_num(a_decodedData, a_newCyNum)

% output parameter initialization
o_decodedData = a_decodedData;

% current float WMO number
global g_decArgo_floatNum;


% apply offset to cycle number and profile number in data stuctures
o_decodedData.cyNumFile = a_newCyNum;
o_decodedData.cyNumRaw = a_newCyNum;
o_decodedData.cyProfPhaseList(3) = a_newCyNum;

switch (o_decodedData.packType)
   case 250
      for id = 1:length(o_decodedData.decData)
         o_decodedData.decData{id}(1) = a_newCyNum;
      end
   case 252
      o_decodedData.decData{1}(1) = a_newCyNum;
      o_decodedData.decData{2}(1) = a_newCyNum;
      o_decodedData.decData{3}(1) = a_newCyNum;
      o_decodedData.decData{4}(1) = a_newCyNum;
   case 253
      o_decodedData.decData(4) = a_newCyNum;
   otherwise
      fprintf('ERROR: Float #%d : packet type #%d not managed yet in ''modify_cycle_num'' function\n', ...
         g_decArgo_floatNum, o_decodedData.packType);
end

return

% ------------------------------------------------------------------------------
% Set a new cycle number value in the decoded data structures.
%
% SYNTAX :
 % [o_decodedData] = modify_cycle_and_prof_num(a_decodedData, a_newCyNum, a_newProfNum)
%
% INPUT PARAMETERS :
%   a_decodedData : input decoded data
%   a_newCyNum    : new cycle number to set
%   a_newCyNum    : new profile number to set
%
% OUTPUT PARAMETERS :
%   o_decodedData : output decoded data
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   04/03/20236 - RNU - creation
% ------------------------------------------------------------------------------
function [o_decodedData] = modify_cycle_and_prof_num(a_decodedData, a_newCyNum, a_newProfNum)

% output parameter initialization
o_decodedData = a_decodedData;

% current float WMO number
global g_decArgo_floatNum;


% apply offset to cycle number and profile number in data stuctures
o_decodedData.cyNumFile = a_newCyNum;
o_decodedData.cyNumRaw = a_newCyNum;
o_decodedData.profNumRaw = a_newProfNum;
o_decodedData.cyProfPhaseList(3) = a_newCyNum;
o_decodedData.cyProfPhaseList(4) = a_newProfNum;

switch (o_decodedData.packType)
   case 248
      o_decodedData.decData(4) = a_newCyNum;
      o_decodedData.decData(5) = a_newProfNum;
   case {254, 255}
      o_decodedData.decData(2) = a_newCyNum;
      o_decodedData.decData(3) = a_newProfNum;
   otherwise
      fprintf('ERROR: Float #%d : packet type #%d not managed yet in ''modify_cycle_num'' function\n', ...
         g_decArgo_floatNum, o_decodedData.packType);
end

return

% ------------------------------------------------------------------------------
% Update cycle number in decoded data.
%
% SYNTAX :
%  [o_decodedData] = update_cycle_number(a_decodedData, a_CyNumOffset)
%
% INPUT PARAMETERS :
%   a_decodedData : input decoded data
%   a_CyNumOffset : offset in cycle numbers
%
% OUTPUT PARAMETERS :
%   o_decodedData : output decoded data
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   11/04/2022 - RNU - creation
% ------------------------------------------------------------------------------
function [o_decodedData] = update_cycle_number(a_decodedData, a_CyNumOffset)

% output parameters initialization
o_decodedData = a_decodedData;

% current float WMO number
global g_decArgo_floatNum;


for id = 1:length(o_decodedData)

   decodedData = o_decodedData(id);

   if (decodedData.cyProfPhaseList(3) < a_CyNumOffset)
      decodedData.cyProfPhaseList(3) = decodedData.cyProfPhaseList(3) + a_CyNumOffset;
   end
   if (decodedData.cyNumRaw < a_CyNumOffset)
      decodedData.cyNumRaw = decodedData.cyNumRaw + a_CyNumOffset;
   end
   if (decodedData.cyNumFile < a_CyNumOffset)
      decodedData.cyNumFile = decodedData.cyNumFile + a_CyNumOffset;
   end

   switch (decodedData.packType)

      %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
      case {0, 247, 250, 252}
         % sensor data
         % grounding data
         % sensor tech data
         % float pressure data

         for idDec = 1:length(decodedData.decData)
            decData = decodedData.decData{idDec};
            if (decData(1) < a_CyNumOffset)
               decData(1) = decData(1) + a_CyNumOffset;
            end
            decodedData.decData{idDec} = decData;
         end

         %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
      case {248, 254, 255}
         % RUDICS parameters
         % float prog technical data
         % float prog param data

         if (decodedData.decData(2) < a_CyNumOffset)
            decodedData.decData(2) = decodedData.decData(2) + a_CyNumOffset;
         end

         %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
      case {249, 253}
         % sensor parameters
         % float technical data

         if (decodedData.decData(4) < a_CyNumOffset)
            decodedData.decData(4) = decodedData.decData(4) + a_CyNumOffset;
         end

      otherwise
         fprintf('WARNING: Float #%d: Nothing done yet for packet type #%d\n', ...
            g_decArgo_floatNum, ...
            decodedData.packType);
   end

   o_decodedData(id) = decodedData;
end

return

% % ------------------------------------------------------------------------------
% % Update cycle number in decoded data.
% %
% % SYNTAX :
% %  [o_decodedData] = update_cycle_number(a_decodedData, a_CyNumOffset)
% %
% % INPUT PARAMETERS :
% %   a_decodedData : input decoded data
% %   a_CyNumOffset : offset in cycle numbers
% %
% % OUTPUT PARAMETERS :
% %   o_decodedData : output decoded data
% %
% % EXAMPLES :
% %
% % SEE ALSO :
% % AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% % ------------------------------------------------------------------------------
% % RELEASES :
% %   11/04/2022 - RNU - creation
% % ------------------------------------------------------------------------------
% function [o_decodedData] = update_cycle_number2(a_decodedData, a_CyNumOffset)
% 
% % output parameters initialization
% o_decodedData = a_decodedData;
% 
% % current float WMO number
% global g_decArgo_floatNum;
% 
% 
% for id = 1:length(o_decodedData)
% 
%    decodedData = o_decodedData(id);
% 
%    % if (decodedData.cyProfPhaseList(3) < a_CyNumOffset)
%       decodedData.cyProfPhaseList(3) = decodedData.cyProfPhaseList(3) + a_CyNumOffset;
%    % end
%    % if (decodedData.cyNumRaw < a_CyNumOffset)
%       decodedData.cyNumRaw = decodedData.cyNumRaw + a_CyNumOffset;
%    % end
%    % if (decodedData.cyNumFile < a_CyNumOffset)
%       decodedData.cyNumFile = decodedData.cyNumFile + a_CyNumOffset;
%    % end
% 
%    switch (decodedData.packType)
% 
%       %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%       case {0, 247, 250, 252}
%          % sensor data
%          % grounding data
%          % sensor tech data
%          % float pressure data
% 
%          for idDec = 1:length(decodedData.decData)
%             decData = decodedData.decData{idDec};
%             % if (decData(1) < a_CyNumOffset)
%                decData(1) = decData(1) + a_CyNumOffset;
%             % end
%             decodedData.decData{idDec} = decData;
%          end
% 
%          %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%       case {248, 254, 255}
%          % RUDICS parameters
%          % float prog technical data
%          % float prog param data
% 
%          % if (decodedData.decData(2) < a_CyNumOffset)
%             decodedData.decData(2) = decodedData.decData(2) + a_CyNumOffset;
%          % end
% 
%          %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%       case {249, 253}
%          % sensor parameters
%          % float technical data
% 
%          % if (decodedData.decData(4) < a_CyNumOffset)
%             decodedData.decData(4) = decodedData.decData(4) + a_CyNumOffset;
%          % end
% 
%       otherwise
%          fprintf('WARNING: Float #%d: Nothing done yet for packet type #%d\n', ...
%             g_decArgo_floatNum, ...
%             decodedData.packType);
%    end
% 
%    o_decodedData(id) = decodedData;
% end
% 
% return
