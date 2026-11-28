% ------------------------------------------------------------------------------
% Decode PROVOR packet data.
%
% SYNTAX :
%  [o_decodedData] = decode_prv_data_ir_sbd_224_226_227( ...
%    a_tabData, a_sbdFileName, a_sbdFileDate, a_launchDate, a_decoderId)
%
% INPUT PARAMETERS :
%   a_tabData     : data packet to decode
%   a_sbdFileName : SBD file name
%   a_sbdFileName : SBD file date
%   a_launchDate  : float launch date
%   a_decoderId   : float decoder Id
%
% OUTPUT PARAMETERS :
%   o_decodedData : decoded data
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   01/08/2021 - RNU - creation
% ------------------------------------------------------------------------------
function [o_decodedData] = decode_prv_data_ir_sbd_224_226_227( ...
   a_tabData, a_sbdFileName, a_sbdFileDate, a_launchDate, a_decoderId)

% output parameters initialization
o_decodedData = [];

% current float WMO number
global g_decArgo_floatNum;

% default values
global g_decArgo_janFirst1950InMatlab;
global g_decArgo_dateDef;
global g_decArgo_presCountsDef;
global g_decArgo_tempCountsDef;
global g_decArgo_salCountsDef;
global g_decArgo_c1C2PhaseDoxyCountsDef;
global g_decArgo_tempDoxyCountsDef;

% decoder Id check flag
global g_decArgo_decIdCheckFlag;

% Provor/Arvor hydraulic type check flag
global g_decArgo_provorArvorHydraulicTypeCheckFlag;


% packet type
packType = a_tabData(1);

% consider only parameter packets for data received before launch date
if (a_sbdFileDate < a_launchDate)
   if (~ismember(packType, [5, 7]))
      return
   end
end

% message data frame
msgData = a_tabData(2:end);

% structure to store decoded data
decodedData = get_decoded_data_init_struct;
decodedData.fileName = a_sbdFileName;
decodedData.fileDate = a_sbdFileDate;
decodedData.rawData = msgData;
decodedData.packType = packType;

% decode packet data

switch (packType)

   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

   case 0
      % technical packet #1

      % first item bit number
      firstBit = 1;
      % item bit lengths
      tabNbBits = [ ...
         16 8 16 16 ...
         8 8 8 16 16 16 8 8 ...
         16 16 16 8 8 16 16 ...
         8 8 8 16 16 8 8 ...
         16 16 8 8 16 ...
         8 8 8 8 16 16 ...
         16 16 8 ...
         repmat(8, 1, 12) ...
         8 8 16 8 8 8 16 8 8 16 8 16 8 ...
         repmat(8, 1, 7) ...
         16 ...
         8 ...
         ];
      % get item bits
      tabTech1 = get_bits(firstBit, tabNbBits, msgData);

      cycleNum = tabTech1(1);
      iridiumSession = tabTech1(2);

      % check decoder Id
      if (g_decArgo_decIdCheckFlag == 0)
         check_decoder_id(tabTech1(3), a_decoderId, g_decArgo_floatNum);
      end

      % compute the offset between float days and julian days
      julD2FloatDayOffset = -1;
      startDateInfo = [tabTech1(5:7); tabTech1(9)];
      if (any(startDateInfo ~= 0))
         cycleStartDateDay = datenum(sprintf('%02d%02d%02d', tabTech1(5:7)), 'ddmmyy') - g_decArgo_janFirst1950InMatlab;
         julD2FloatDayOffset = cycleStartDateDay - tabTech1(8);
      end

      % compute float time
      floatTime = datenum(sprintf('%02d%02d%02d%02d%02d%02d', tabTech1(41:46)), 'HHMMSSddmmyy') - g_decArgo_janFirst1950InMatlab;

      % pressure sensor offset
      tabTech1(47) = twos_complement_dec_argo(tabTech1(47), 8)/10;

      % compute GPS location
      if (tabTech1(56) == 0)
         signLat = 1;
      else
         signLat = -1;
      end
      gpsLocLat = signLat*(tabTech1(53) + (tabTech1(54) + ...
         tabTech1(55)/10000)/60);
      if (tabTech1(60) == 0)
         signLon = 1;
      else
         signLon = -1;
      end
      gpsLocLon = signLon*(tabTech1(57) + (tabTech1(58) + ...
         tabTech1(59)/10000)/60);

      % retrieve EOL flag
      eolFlag = tabTech1(66);

      % clock offset
      tabTech1(73) = twos_complement_dec_argo(tabTech1(73), 16);

      % store clock offset
      if (tabTech1(61)) % clock offset is relevant only on a valid GPS fix
         store_clock_offset_prv_ir(cycleNum, floatTime, tabTech1(73));
      end

      tabTech1 = [packType tabTech1(1:73)' floatTime gpsLocLon gpsLocLat a_sbdFileDate];

      decodedData.decData = {tabTech1};
      decodedData.cyNumRaw = cycleNum;
      decodedData.irSession = iridiumSession;
      decodedData.eolFlag = eolFlag;
      decodedData.julD2FloatDayOffset = julD2FloatDayOffset;

      %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   case 4
      % technical packet #2

      % first item bit number
      firstBit = 1;
      % item bit lengths
      tabNbBits = [ ...
         16 8 ...
         8 8 8 8 8 16 16 8 16 16 8 8 ...
         repmat(16, 1, 6) ...
         8 16 8 16 8 8 16 8 16 8 8 ...
         8 16 16 8 8 ...
         repmat(8, 1, 4) ...
         16 8 16 ...
         repmat(8, 1, 9) 16 repmat(8, 1, 8) 32 16 ...
         repmat(8, 1, 12) ...
         ];
      % get item bits
      tabTech2 = get_bits(firstBit, tabNbBits, msgData);

      cycleNum = tabTech2(1);
      iridiumSession = tabTech2(2);

      % check Provor/Arvor hydraulic type
      if (g_decArgo_provorArvorHydraulicTypeCheckFlag == 0)
         check_provor_arvor_hydraulic_type(tabTech2(58), a_decoderId, g_decArgo_floatNum);
      end

      % compute last reset date
      floatLastResetTime = datenum(sprintf('%02d%02d%02d', tabTech2(46:51)), 'HHMMSSddmmyy') - g_decArgo_janFirst1950InMatlab;

      tabTech2 = [packType tabTech2(1:63)' a_sbdFileDate];

      decodedData.decData = {tabTech2};
      decodedData.cyNumRaw = cycleNum;
      decodedData.irSession = iridiumSession;
      decodedData.resetDate = floatLastResetTime;
      decodedData.expNbDesc = tabTech2(4);
      decodedData.expNbDrift = tabTech2(5);
      decodedData.expNbAsc = tabTech2(6);

      %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   case {1, 2, 3, 13, 14}
      % CTD packets

      % first item bit number
      firstBit = 1;
      % item bit lengths
      tabNbBits = [ ...
         16 16 8 8 ...
         repmat(16, 1, 45) ...
         repmat(8, 1, 3) ...
         ];
      % get item bits
      ctdValues = get_bits(firstBit, tabNbBits, msgData);

      cycleNum = ctdValues(1);

      if (~any(ctdValues(2:end) ~= 0))
         fprintf('WARNING: Float #%d, Cycle #%d: One empty packet type #%d has been received\n', ...
            g_decArgo_floatNum, cycleNum, ...
            packType);
         return
      end

      % there are 15 PTS measurements per packet

      % store raw data values
      tabDate = [];
      tabPres = [];
      tabTemp = [];
      tabPsal = [];
      for idBin = 1:15
         if (idBin > 1)
            measDate = g_decArgo_dateDef;
         else
            measDate = ctdValues(2)/24 + ctdValues(3)/1440 + ctdValues(4)/86400;
         end

         pres = ctdValues(3*(idBin-1)+5);
         temp = ctdValues(3*(idBin-1)+6);
         psal = ctdValues(3*(idBin-1)+7);

         if ~((pres == 0) && (temp == 0) && (psal == 0))
            tabDate = [tabDate; measDate];
            tabPres = [tabPres; pres];
            tabTemp = [tabTemp; temp];
            tabPsal = [tabPsal; psal];
         else
            tabDate = [tabDate; g_decArgo_dateDef];
            tabPres = [tabPres; g_decArgo_presCountsDef];
            tabTemp = [tabTemp; g_decArgo_tempCountsDef];
            tabPsal = [tabPsal; g_decArgo_salCountsDef];
         end
      end

      dataCTD = [packType ctdValues(1) tabDate' ones(1, length(tabDate))*-1 tabPres' tabTemp' tabPsal'];

      decodedData.decData = {dataCTD};
      decodedData.cyNumRaw = cycleNum;

      %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   case {15, 16, 17, 18, 19}
      % CTD packets with coils temperature

      % first item bit number
      firstBit = 1;
      % item bit lengths
      tabNbBits = [ ...
         16 16 8 8 ...
         repmat(16, 1, 44) ...
         repmat(8, 1, 5) ...
         ];
      % get item bits
      ctdValues = get_bits(firstBit, tabNbBits, msgData);

      cycleNum = ctdValues(1);

      if (~any(ctdValues(2:end) ~= 0))
         fprintf('WARNING: Float #%d, Cycle #%d: One empty packet type #%d has been received\n', ...
            g_decArgo_floatNum, cycleNum, ...
            packType);
         return
      end

      % there are 11 PTS+CoilsTemp measurements per packet

      % store raw data values
      tabDate = [];
      tabPres = [];
      tabTemp = [];
      tabPsal = [];
      tabCoilsTemp = [];
      for idBin = 1:11
         if (idBin > 1)
            measDate = g_decArgo_dateDef;
         else
            measDate = ctdValues(2)/24 + ctdValues(3)/1440 + ctdValues(4)/86400;
         end

         pres = ctdValues(4*(idBin-1)+5);
         temp = ctdValues(4*(idBin-1)+6);
         psal = ctdValues(4*(idBin-1)+7);
         coilsTemp = ctdValues(4*(idBin-1)+8);

         if ~((pres == 0) && (temp == 0) && (psal == 0) && (coilsTemp == 0))
            tabDate = [tabDate; measDate];
            tabPres = [tabPres; pres];
            tabTemp = [tabTemp; temp];
            tabPsal = [tabPsal; psal];
            tabCoilsTemp = [tabCoilsTemp; coilsTemp];
         else
            tabDate = [tabDate; g_decArgo_dateDef];
            tabPres = [tabPres; g_decArgo_presCountsDef];
            tabTemp = [tabTemp; g_decArgo_tempCountsDef];
            tabPsal = [tabPsal; g_decArgo_salCountsDef];
            tabCoilsTemp = [tabCoilsTemp; g_decArgo_tempCountsDef];
         end
      end

      dataCTD = [packType ctdValues(1) tabDate' ones(1, length(tabDate))*-1 tabPres' tabTemp' tabPsal' tabCoilsTemp'];

      decodedData.decData = {dataCTD};
      decodedData.cyNumRaw = cycleNum;

      %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   case {25, 27, 28, 29, 30}
      % CTD packets with corrected salinity

      % first item bit number
      firstBit = 1;
      % item bit lengths
      tabNbBits = [ ...
         16 16 8 8 ...
         repmat(16, 1, 44) ...
         repmat(8, 1, 5) ...
         ];
      % get item bits
      ctdValues = get_bits(firstBit, tabNbBits, msgData);

      cycleNum = ctdValues(1);

      if (~any(ctdValues(2:end) ~= 0))
         fprintf('WARNING: Float #%d, Cycle #%d: One empty packet type #%d has been received\n', ...
            g_decArgo_floatNum, cycleNum, ...
            packType);
         return
      end

      % there are 11 PTS+Scor measurements per packet

      % store raw data values
      tabDate = [];
      tabPres = [];
      tabTemp = [];
      tabPsal = [];
      tabPsalCor = [];
      for idBin = 1:11
         if (idBin > 1)
            measDate = g_decArgo_dateDef;
         else
            measDate = ctdValues(2)/24 + ctdValues(3)/1440 + ctdValues(4)/86400;
         end

         pres = ctdValues(4*(idBin-1)+5);
         temp = ctdValues(4*(idBin-1)+6);
         psal = ctdValues(4*(idBin-1)+7);
         psalCor = ctdValues(4*(idBin-1)+8);

         if ~((pres == 0) && (temp == 0) && (psal == 0) && (psalCor == 0))
            tabDate = [tabDate; measDate];
            tabPres = [tabPres; pres];
            tabTemp = [tabTemp; temp];
            tabPsal = [tabPsal; psal];
            tabPsalCor = [tabPsalCor; psalCor];
         else
            tabDate = [tabDate; g_decArgo_dateDef];
            tabPres = [tabPres; g_decArgo_presCountsDef];
            tabTemp = [tabTemp; g_decArgo_tempCountsDef];
            tabPsal = [tabPsal; g_decArgo_salCountsDef];
            tabPsalCor = [tabPsalCor; g_decArgo_salCountsDef];
         end
      end

      dataCTD = [packType ctdValues(1) tabDate' ones(1, length(tabDate))*-1 tabPres' tabTemp' tabPsal' tabPsalCor'];

      decodedData.decData = {dataCTD};
      decodedData.cyNumRaw = cycleNum;

      %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   case {36, 37, 38, 39, 40}
      % CTD packets with corrected salinity replacing salinity

      % first item bit number
      firstBit = 1;
      % item bit lengths
      tabNbBits = [ ...
         16 16 8 8 ...
         repmat(16, 1, 45) ...
         repmat(8, 1, 3) ...
         ];
      % get item bits
      ctdValues = get_bits(firstBit, tabNbBits, msgData);

      cycleNum = ctdValues(1);

      if (~any(ctdValues(2:end) ~= 0))
         fprintf('WARNING: Float #%d, Cycle #%d: One empty packet type #%d has been received\n', ...
            g_decArgo_floatNum, cycleNum, ...
            packType);
         return
      end

      % there are 15 PTScor measurements per packet

      % store raw data values
      tabDate = [];
      tabPres = [];
      tabTemp = [];
      tabPsalCor = [];
      for idBin = 1:15
         if (idBin > 1)
            measDate = g_decArgo_dateDef;
         else
            measDate = ctdValues(2)/24 + ctdValues(3)/1440 + ctdValues(4)/86400;
         end

         pres = ctdValues(3*(idBin-1)+5);
         temp = ctdValues(3*(idBin-1)+6);
         psalCor = ctdValues(3*(idBin-1)+7);

         if ~((pres == 0) && (temp == 0) && (psalCor == 0))
            tabDate = [tabDate; measDate];
            tabPres = [tabPres; pres];
            tabTemp = [tabTemp; temp];
            tabPsalCor = [tabPsalCor; psalCor];
         else
            tabDate = [tabDate; g_decArgo_dateDef];
            tabPres = [tabPres; g_decArgo_presCountsDef];
            tabTemp = [tabTemp; g_decArgo_tempCountsDef];
            tabPsalCor = [tabPsalCor; g_decArgo_salCountsDef];
         end
      end

      dataCTD = [packType ctdValues(1) tabDate' ones(1, length(tabDate))*-1 tabPres' tabTemp' tabPsalCor'];

      decodedData.decData = {dataCTD};
      decodedData.cyNumRaw = cycleNum;

      %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   case {8, 9, 10, 11, 12}
      % CTDO packets

      % first item bit number
      firstBit = 1;
      % item bit lengths
      tabNbBits = [ ...
         16 16 8 8 ...
         repmat(16, 1, 42) ...
         repmat(8, 1, 9) ...
         ];
      % get item bits
      ctdoValues = get_bits(firstBit, tabNbBits, msgData);

      cycleNum = ctdoValues(1);

      if (~any(ctdoValues(2:end) ~= 0))
         fprintf('WARNING: Float #%d, Cycle #%d: One empty packet type #%d has been received\n', ...
            g_decArgo_floatNum, cycleNum, ...
            packType);
         return
      end

      % there are 7 PTSO measurements per packet

      % store raw data values
      tabDate = [];
      tabPres = [];
      tabTemp = [];
      tabPsal = [];
      tabC1Phase = [];
      tabC2Phase = [];
      tabTempDoxy = [];
      for idBin = 1:7
         if (idBin > 1)
            measDate = g_decArgo_dateDef;
         else
            measDate = ctdoValues(2)/24 + ctdoValues(3)/1440 + ctdoValues(4)/86400;
         end

         pres = ctdoValues(6*(idBin-1)+5);
         temp = ctdoValues(6*(idBin-1)+6);
         psal = ctdoValues(6*(idBin-1)+7);
         c1Phase = ctdoValues(6*(idBin-1)+8);
         c2Phase = ctdoValues(6*(idBin-1)+9);
         tempDoxy = ctdoValues(6*(idBin-1)+10);

         if ~((pres == 0) && (temp == 0) && (psal == 0) && (c1Phase == 0) && (c2Phase == 0) && (tempDoxy == 0))
            tabDate = [tabDate; measDate];
            tabPres = [tabPres; pres];
            tabTemp = [tabTemp; temp];
            tabPsal = [tabPsal; psal];
            tabC1Phase = [tabC1Phase; c1Phase];
            tabC2Phase = [tabC2Phase; c2Phase];
            tabTempDoxy = [tabTempDoxy; tempDoxy];
         else
            tabDate = [tabDate; g_decArgo_dateDef];
            tabPres = [tabPres; g_decArgo_presCountsDef];
            tabTemp = [tabTemp; g_decArgo_tempCountsDef];
            tabPsal = [tabPsal; g_decArgo_salCountsDef];
            tabC1Phase = [tabC1Phase; g_decArgo_c1C2PhaseDoxyCountsDef];
            tabC2Phase = [tabC2Phase; g_decArgo_c1C2PhaseDoxyCountsDef];
            tabTempDoxy = [tabTempDoxy; g_decArgo_tempDoxyCountsDef];
         end
      end

      dataCTDO = [packType ctdoValues(1) tabDate' ones(1, length(tabDate))*-1 tabPres' tabTemp' tabPsal' tabC1Phase' tabC2Phase' tabTempDoxy'];

      decodedData.decData = {dataCTDO};
      decodedData.cyNumRaw = cycleNum;

      % specific
      % float 6904224 : MC 27 was erroneously set to 1 through a command whereas
      % there is no optode mounted on the float
      if (g_decArgo_floatNum == 6904224)
         if (all((tabC1Phase == 65535) | (tabC1Phase == g_decArgo_c1C2PhaseDoxyCountsDef)) && ...
               all((tabC2Phase == 65535) | (tabC2Phase == g_decArgo_c1C2PhaseDoxyCountsDef)) && ...
               all((tabTempDoxy == 65535) | (tabTempDoxy == g_decArgo_tempDoxyCountsDef)))
            idDef = find((tabPres == 0) & (tabTemp == 0) & (tabPsal == 0));
            tabDate(idDef) = g_decArgo_dateDef;
            tabPres(idDef) = g_decArgo_presCountsDef;
            tabTemp(idDef) = g_decArgo_tempCountsDef;
            tabPsal(idDef) = g_decArgo_salCountsDef;

            tabDateNew = ones(15, 1)*g_decArgo_dateDef;
            tabPresNew = ones(15, 1)*g_decArgo_presCountsDef;
            tabTempNew = ones(15, 1)*g_decArgo_tempCountsDef;
            tabPsalNew = ones(15, 1)*g_decArgo_salCountsDef;

            tabDateNew(1:length(tabDate)) = tabDate;
            tabPresNew(1:length(tabPres)) = tabPres;
            tabTempNew(1:length(tabTemp)) = tabTemp;
            tabPsalNew(1:length(tabPsal)) = tabPsal;

            packTypeNew = convert_pack_type(packType);
            dataCTD = [packTypeNew ctdoValues(1) tabDateNew' ones(1, length(tabDateNew))*-1 tabPresNew' tabTempNew' tabPsalNew'];

            decodedData.packType = packTypeNew;
            decodedData.decData = {dataCTD};
            decodedData.cyNumRaw = cycleNum;
         end
      end

      %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   case {20, 21, 22, 23, 24}
      % CTDO packets with coils temperature

      % first item bit number
      firstBit = 1;
      % item bit lengths
      tabNbBits = [ ...
         16 16 8 8 ...
         repmat(16, 1, 42) ...
         repmat(8, 1, 9) ...
         ];
      % get item bits
      ctdoValues = get_bits(firstBit, tabNbBits, msgData);

      cycleNum = ctdoValues(1);

      if (~any(ctdoValues(2:end) ~= 0))
         fprintf('WARNING: Float #%d, Cycle #%d: One empty packet type #%d has been received\n', ...
            g_decArgo_floatNum, cycleNum, ...
            packType);
         return
      end

      % there are 6 PTSO+CoilsTemp measurements per packet

      % store raw data values
      tabDate = [];
      tabPres = [];
      tabTemp = [];
      tabPsal = [];
      tabCoilsTemp = [];
      tabC1Phase = [];
      tabC2Phase = [];
      tabTempDoxy = [];
      for idBin = 1:6
         if (idBin > 1)
            measDate = g_decArgo_dateDef;
         else
            measDate = ctdoValues(2)/24 + ctdoValues(3)/1440 + ctdoValues(4)/86400;
         end

         pres = ctdoValues(7*(idBin-1)+5);
         temp = ctdoValues(7*(idBin-1)+6);
         psal = ctdoValues(7*(idBin-1)+7);
         coilsTemp = ctdoValues(7*(idBin-1)+8);
         c1Phase = ctdoValues(7*(idBin-1)+9);
         c2Phase = ctdoValues(7*(idBin-1)+10);
         tempDoxy = ctdoValues(7*(idBin-1)+11);

         if ~((pres == 0) && (temp == 0) && (psal == 0) && (coilsTemp == 0) && (c1Phase == 0) && (c2Phase == 0) && (tempDoxy == 0))
            tabDate = [tabDate; measDate];
            tabPres = [tabPres; pres];
            tabTemp = [tabTemp; temp];
            tabPsal = [tabPsal; psal];
            tabCoilsTemp = [tabCoilsTemp; coilsTemp];
            tabC1Phase = [tabC1Phase; c1Phase];
            tabC2Phase = [tabC2Phase; c2Phase];
            tabTempDoxy = [tabTempDoxy; tempDoxy];
         else
            tabDate = [tabDate; g_decArgo_dateDef];
            tabPres = [tabPres; g_decArgo_presCountsDef];
            tabTemp = [tabTemp; g_decArgo_tempCountsDef];
            tabPsal = [tabPsal; g_decArgo_salCountsDef];
            tabCoilsTemp = [tabCoilsTemp; g_decArgo_tempCountsDef];
            tabC1Phase = [tabC1Phase; g_decArgo_c1C2PhaseDoxyCountsDef];
            tabC2Phase = [tabC2Phase; g_decArgo_c1C2PhaseDoxyCountsDef];
            tabTempDoxy = [tabTempDoxy; g_decArgo_tempDoxyCountsDef];
         end
      end

      dataCTDO = [packType ctdoValues(1) tabDate' ones(1, length(tabDate))*-1 tabPres' tabTemp' tabPsal' tabCoilsTemp' tabC1Phase' tabC2Phase' tabTempDoxy'];

      decodedData.decData = {dataCTDO};
      decodedData.cyNumRaw = cycleNum;

      % specific
      % float 6904224 : MC 27 was erroneously set to 1 through a command whereas
      % there is no optode mounted on the float
      if (g_decArgo_floatNum == 6904224)
         if (all((tabC1Phase == 65535) | (tabC1Phase == g_decArgo_c1C2PhaseDoxyCountsDef)) && ...
               all((tabC2Phase == 65535) | (tabC2Phase == g_decArgo_c1C2PhaseDoxyCountsDef)) && ...
               all((tabTempDoxy == 65535) | (tabTempDoxy == g_decArgo_tempDoxyCountsDef)))
            idDef = find((tabPres == 0) & (tabTemp == 0) & (tabPsal == 0) & (tabCoilsTemp == 0));
            tabDate(idDef) = g_decArgo_dateDef;
            tabPres(idDef) = g_decArgo_presCountsDef;
            tabTemp(idDef) = g_decArgo_tempCountsDef;
            tabPsal(idDef) = g_decArgo_salCountsDef;
            tabCoilsTemp(idDef) = g_decArgo_tempCountsDef;

            tabDateNew = ones(11, 1)*g_decArgo_dateDef;
            tabPresNew = ones(11, 1)*g_decArgo_presCountsDef;
            tabTempNew = ones(11, 1)*g_decArgo_tempCountsDef;
            tabPsalNew = ones(11, 1)*g_decArgo_salCountsDef;
            tabCoilsTempNew = ones(11, 1)*g_decArgo_tempCountsDef;

            tabDateNew(1:length(tabDate)) = tabDate;
            tabPresNew(1:length(tabPres)) = tabPres;
            tabTempNew(1:length(tabTemp)) = tabTemp;
            tabPsalNew(1:length(tabPsal)) = tabPsal;
            tabCoilsTempNew(1:length(tabCoilsTemp)) = tabCoilsTemp;

            packTypeNew = convert_pack_type(packType);
            dataCTD = [packTypeNew ctdoValues(1) tabDateNew' ones(1, length(tabDateNew))*-1 tabPresNew' tabTempNew' tabPsalNew' tabCoilsTempNew'];

            decodedData.packType = packTypeNew;
            decodedData.decData = {dataCTD};
            decodedData.cyNumRaw = cycleNum;
         end
      end

      %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   case {31, 32, 33, 34, 35}
      % CTDO packets with corrected salinity

      % first item bit number
      firstBit = 1;
      % item bit lengths
      tabNbBits = [ ...
         16 16 8 8 ...
         repmat(16, 1, 42) ...
         repmat(8, 1, 9) ...
         ];
      % get item bits
      ctdoValues = get_bits(firstBit, tabNbBits, msgData);

      cycleNum = ctdoValues(1);

      if (~any(ctdoValues(2:end) ~= 0))
         fprintf('WARNING: Float #%d, Cycle #%d: One empty packet type #%d has been received\n', ...
            g_decArgo_floatNum, cycleNum, ...
            packType);
         return
      end

      % there are 6 PTSO+Scor measurements per packet

      % store raw data values
      tabDate = [];
      tabPres = [];
      tabTemp = [];
      tabPsal = [];
      tabPsalCor = [];
      tabC1Phase = [];
      tabC2Phase = [];
      tabTempDoxy = [];
      for idBin = 1:6
         if (idBin > 1)
            measDate = g_decArgo_dateDef;
         else
            measDate = ctdoValues(2)/24 + ctdoValues(3)/1440 + ctdoValues(4)/86400;
         end

         pres = ctdoValues(7*(idBin-1)+5);
         temp = ctdoValues(7*(idBin-1)+6);
         psal = ctdoValues(7*(idBin-1)+7);
         psalCor = ctdoValues(7*(idBin-1)+8);
         c1Phase = ctdoValues(7*(idBin-1)+9);
         c2Phase = ctdoValues(7*(idBin-1)+10);
         tempDoxy = ctdoValues(7*(idBin-1)+11);

         if ~((pres == 0) && (temp == 0) && (psal == 0) && (psalCor == 0) && (c1Phase == 0) && (c2Phase == 0) && (tempDoxy == 0))
            tabDate = [tabDate; measDate];
            tabPres = [tabPres; pres];
            tabTemp = [tabTemp; temp];
            tabPsal = [tabPsal; psal];
            tabPsalCor = [tabPsalCor; psalCor];
            tabC1Phase = [tabC1Phase; c1Phase];
            tabC2Phase = [tabC2Phase; c2Phase];
            tabTempDoxy = [tabTempDoxy; tempDoxy];
         else
            tabDate = [tabDate; g_decArgo_dateDef];
            tabPres = [tabPres; g_decArgo_presCountsDef];
            tabTemp = [tabTemp; g_decArgo_tempCountsDef];
            tabPsal = [tabPsal; g_decArgo_salCountsDef];
            tabPsalCor = [tabPsalCor; g_decArgo_salCountsDef];
            tabC1Phase = [tabC1Phase; g_decArgo_c1C2PhaseDoxyCountsDef];
            tabC2Phase = [tabC2Phase; g_decArgo_c1C2PhaseDoxyCountsDef];
            tabTempDoxy = [tabTempDoxy; g_decArgo_tempDoxyCountsDef];
         end
      end

      dataCTDO = [packType ctdoValues(1) tabDate' ones(1, length(tabDate))*-1 tabPres' tabTemp' tabPsal' tabPsalCor' tabC1Phase' tabC2Phase' tabTempDoxy'];

      decodedData.decData = {dataCTDO};
      decodedData.cyNumRaw = cycleNum;

      % specific
      % float 6904224 : MC 27 was erroneously set to 1 through a command whereas
      % there is no optode mounted on the float
      if (g_decArgo_floatNum == 6904224)
         if (all((tabC1Phase == 65535) | (tabC1Phase == g_decArgo_c1C2PhaseDoxyCountsDef)) && ...
               all((tabC2Phase == 65535) | (tabC2Phase == g_decArgo_c1C2PhaseDoxyCountsDef)) && ...
               all((tabTempDoxy == 65535) | (tabTempDoxy == g_decArgo_tempDoxyCountsDef)))
            idDef = find((tabPres == 0) & (tabTemp == 0) & (tabPsal == 0) & (tabPsalCor == 0));
            tabDate(idDef) = g_decArgo_dateDef;
            tabPres(idDef) = g_decArgo_presCountsDef;
            tabTemp(idDef) = g_decArgo_tempCountsDef;
            tabPsal(idDef) = g_decArgo_salCountsDef;
            tabPsalCor(idDef) = g_decArgo_salCountsDef;

            tabDateNew = ones(11, 1)*g_decArgo_dateDef;
            tabPresNew = ones(11, 1)*g_decArgo_presCountsDef;
            tabTempNew = ones(11, 1)*g_decArgo_tempCountsDef;
            tabPsalNew = ones(11, 1)*g_decArgo_salCountsDef;
            tabPsalCorNew = ones(11, 1)*g_decArgo_salCountsDef;

            tabDateNew(1:length(tabDate)) = tabDate;
            tabPresNew(1:length(tabPres)) = tabPres;
            tabTempNew(1:length(tabTemp)) = tabTemp;
            tabPsalNew(1:length(tabPsal)) = tabPsal;
            tabPsalCorNew(1:length(tabPsalCor)) = tabPsalCor;

            packTypeNew = convert_pack_type(packType);
            dataCTD = [packTypeNew ctdoValues(1) tabDateNew' ones(1, length(tabDateNew))*-1 tabPresNew' tabTempNew' tabPsalNew' tabPsalCorNew'];

            decodedData.packType = packTypeNew;
            decodedData.decData = {dataCTD};
            decodedData.cyNumRaw = cycleNum;
         end
      end

      %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   case {41, 42, 43, 44, 45}
      % CTDO packets with corrected salinity replacing salinity

      % first item bit number
      firstBit = 1;
      % item bit lengths
      tabNbBits = [ ...
         16 16 8 8 ...
         repmat(16, 1, 42) ...
         repmat(8, 1, 9) ...
         ];
      % get item bits
      ctdoValues = get_bits(firstBit, tabNbBits, msgData);

      cycleNum = ctdoValues(1);

      if (~any(ctdoValues(2:end) ~= 0))
         fprintf('WARNING: Float #%d, Cycle #%d: One empty packet type #%d has been received\n', ...
            g_decArgo_floatNum, cycleNum, ...
            packType);
         return
      end

      % there are 7 PTScorO measurements per packet

      % store raw data values
      tabDate = [];
      tabPres = [];
      tabTemp = [];
      tabPsalCor = [];
      tabC1Phase = [];
      tabC2Phase = [];
      tabTempDoxy = [];
      for idBin = 1:7
         if (idBin > 1)
            measDate = g_decArgo_dateDef;
         else
            measDate = ctdoValues(2)/24 + ctdoValues(3)/1440 + ctdoValues(4)/86400;
         end

         pres = ctdoValues(6*(idBin-1)+5);
         temp = ctdoValues(6*(idBin-1)+6);
         psalCor = ctdoValues(6*(idBin-1)+7);
         c1Phase = ctdoValues(6*(idBin-1)+8);
         c2Phase = ctdoValues(6*(idBin-1)+9);
         tempDoxy = ctdoValues(6*(idBin-1)+10);

         if ~((pres == 0) && (temp == 0) && (psalCor == 0) && (c1Phase == 0) && (c2Phase == 0) && (tempDoxy == 0))
            tabDate = [tabDate; measDate];
            tabPres = [tabPres; pres];
            tabTemp = [tabTemp; temp];
            tabPsalCor = [tabPsalCor; psalCor];
            tabC1Phase = [tabC1Phase; c1Phase];
            tabC2Phase = [tabC2Phase; c2Phase];
            tabTempDoxy = [tabTempDoxy; tempDoxy];
         else
            tabDate = [tabDate; g_decArgo_dateDef];
            tabPres = [tabPres; g_decArgo_presCountsDef];
            tabTemp = [tabTemp; g_decArgo_tempCountsDef];
            tabPsalCor = [tabPsalCor; g_decArgo_salCountsDef];
            tabC1Phase = [tabC1Phase; g_decArgo_c1C2PhaseDoxyCountsDef];
            tabC2Phase = [tabC2Phase; g_decArgo_c1C2PhaseDoxyCountsDef];
            tabTempDoxy = [tabTempDoxy; g_decArgo_tempDoxyCountsDef];
         end
      end

      dataCTDO = [packType ctdoValues(1) tabDate' ones(1, length(tabDate))*-1 tabPres' tabTemp' tabPsalCor' tabC1Phase' tabC2Phase' tabTempDoxy'];

      decodedData.decData = {dataCTDO};
      decodedData.cyNumRaw = cycleNum;

      % specific
      % float 6904224 : MC 27 was erroneously set to 1 through a command whereas
      % there is no optode mounted on the float
      if (g_decArgo_floatNum == 6904224)
         if (all((tabC1Phase == 65535) | (tabC1Phase == g_decArgo_c1C2PhaseDoxyCountsDef)) && ...
               all((tabC2Phase == 65535) | (tabC2Phase == g_decArgo_c1C2PhaseDoxyCountsDef)) && ...
               all((tabTempDoxy == 65535) | (tabTempDoxy == g_decArgo_tempDoxyCountsDef)))
            idDef = find((tabPres == 0) & (tabTemp == 0) & (tabPsalCor == 0));
            tabDate(idDef) = g_decArgo_dateDef;
            tabPres(idDef) = g_decArgo_presCountsDef;
            tabTemp(idDef) = g_decArgo_tempCountsDef;
            tabPsalCor(idDef) = g_decArgo_salCountsDef;

            tabDateNew = ones(15, 1)*g_decArgo_dateDef;
            tabPresNew = ones(15, 1)*g_decArgo_presCountsDef;
            tabTempNew = ones(15, 1)*g_decArgo_tempCountsDef;
            tabPsalCorNew = ones(15, 1)*g_decArgo_salCountsDef;

            tabDateNew(1:length(tabDate)) = tabDate;
            tabPresNew(1:length(tabPres)) = tabPres;
            tabTempNew(1:length(tabTemp)) = tabTemp;
            tabPsalCorNew(1:length(tabPsalCor)) = tabPsalCor;

            packTypeNew = convert_pack_type(packType);
            dataCTD = [packTypeNew ctdoValues(1) tabDateNew' ones(1, length(tabDateNew))*-1 tabPresNew' tabTempNew' tabPsalCorNew'];

            decodedData.packType = packTypeNew;
            decodedData.decData = {dataCTD};
            decodedData.cyNumRaw = cycleNum;
         end
      end

      %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   case 5
      % parameter packet #1

      if (a_decoderId == 224)

         % Arvor-ARN-Ice RBR Iridium 5.49

         % first item bit number
         firstBit = 1;
         % item bit lengths
         tabNbBits = [ ...
            16 repmat(8, 1, 7) 16 ...
            repmat(16, 1, 4) repmat(8, 1, 7) repmat(16, 1, 4) 8 16 16 16 8 8 8 16 16 repmat(8, 1, 6) 16 16 ...
            16 repmat(8, 1, 5) 16 repmat(8, 1, 5) 16 8 16 repmat(8, 1, 12) 16 16 16 ...
            repmat(8, 1, 4) ...
            ];
         % get item bits
         tabParam1 = get_bits(firstBit, tabNbBits, msgData);

         cycleNum = tabParam1(1);

         % compute float time
         floatTime = datenum(sprintf('%02d%02d%02d%02d%02d%02d', tabParam1(3:8)), 'HHMMSSddmmyy') - g_decArgo_janFirst1950InMatlab;

         % calibration coefficients
         tabParam1(70) = tabParam1(70)/1000;
         if (tabParam1(71) < 32768) % 32768 = 65536/2
            tabParam1(71) = -tabParam1(71);
         else
            tabParam1(71) = 65536 - tabParam1(71);
         end

         floatParam1 = [packType tabParam1(1:71)' floatTime a_sbdFileDate];

         decodedData.decData = {floatParam1};
         decodedData.cyNumRaw = cycleNum;

      elseif ((a_decoderId == 226) || (a_decoderId == 227))

         % Arvor-ARN-Ice RBR 1 Hz Iridium 5.51
         % Arvor-ARN-Ice RBR 1 Hz + auto corrected PSAL Iridium 5.52

         % first item bit number
         firstBit = 1;
         % item bit lengths
         tabNbBits = [ ...
            16 repmat(8, 1, 7) 16 ...
            repmat(16, 1, 4) repmat(8, 1, 7) repmat(16, 1, 4) 8 16 16 16 8 8 8 16 16 repmat(8, 1, 6) 16 16 8 8 8 ...
            16 repmat(8, 1, 5) 16 repmat(8, 1, 5) 16 8 16 repmat(8, 1, 12) 16 16 16 ...
            repmat(8, 1, 1) ...
            ];
         % get item bits
         tabParam1 = get_bits(firstBit, tabNbBits, msgData);

         cycleNum = tabParam1(1);

         % compute float time
         floatTime = datenum(sprintf('%02d%02d%02d%02d%02d%02d', tabParam1(3:8)), 'HHMMSSddmmyy') - g_decArgo_janFirst1950InMatlab;

         % calibration coefficients
         tabParam1(73) = tabParam1(73)/1000;
         if (tabParam1(74) < 32768) % 32768 = 65536/2
            tabParam1(74) = -tabParam1(74);
         else
            tabParam1(74) = 65536 - tabParam1(74);
         end

         floatParam1 = [packType tabParam1(1:74)' floatTime a_sbdFileDate];

         decodedData.decData = {floatParam1};
         decodedData.cyNumRaw = cycleNum;

      end

      %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   case 7
      % parameter packet #2

      % first item bit number
      firstBit = 1;
      % item bit lengths
      tabNbBits = [ ...
         16 repmat(8, 1, 7) 16 ...
         16 16 8 8 8 16 16 8 8 16 repmat(8, 1, 5)  16 ...
         repmat(8, 1, 66) ...
         ];
      % get item bits
      tabParam2 = get_bits(firstBit, tabNbBits, msgData);

      cycleNum = tabParam2(1);

      % compute float time
      floatTime = datenum(sprintf('%02d%02d%02d%02d%02d%02d', tabParam2(3:8)), 'HHMMSSddmmyy') - g_decArgo_janFirst1950InMatlab;

      % reference temperature (IC5)
      tabParam2(15) = twos_complement_dec_argo(tabParam2(15), 16)/1000;

      floatParam2 = [packType tabParam2(1:25)' floatTime a_sbdFileDate];

      decodedData.decData = {floatParam2};
      decodedData.cyNumRaw = cycleNum;

      %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   case 6
      % EV or pump packet

      % first item bit number
      firstBit = 1;
      % item bit lengths
      tabNbBits = [ ...
         16 16 16 ...
         repmat([8 16 16 16], 1, 13) ...
         repmat(8, 1, 2) ...
         ];
      % get item bits
      tabHy = get_bits(firstBit, tabNbBits, msgData);

      cycleNum = tabHy(1);

      % there are 13 EV/pump actions per packet

      % store data values
      tabEvAct = [];
      tabPumpAct = [];
      for idBin = 1:13
         if (idBin == 1)
            refDate = tabHy(2) + tabHy(3)/1440;
         end

         type = tabHy(4*(idBin-1)+4);
         refTime = tabHy(4*(idBin-1)+5);
         pres = twos_complement_dec_argo(tabHy(4*(idBin-1)+6), 16);
         duration = tabHy(4*(idBin-1)+7);

         if ~((refTime == 0) && (pres == 0) && (duration == 0))
            date = refDate+refTime/1440;
            if (type == 0)
               tabEvAct = [tabEvAct; ...
                  packType cycleNum date g_decArgo_dateDef pres duration];
            else
               tabPumpAct = [tabPumpAct; ...
                  packType cycleNum date g_decArgo_dateDef pres duration];
            end
         end
      end

      decodedData.decData = {{tabEvAct} {tabPumpAct}};
      decodedData.cyNumRaw = cycleNum;

   otherwise
      fprintf('WARNING: Float #%d: Nothing done yet for packet type #%d\n', ...
         g_decArgo_floatNum, ...
         packType);
      return
end

% parameter packets received before launch date are assigned to cycle number -1
if (a_sbdFileDate < a_launchDate)
   decodedData.cyNumRaw = -1;
end

o_decodedData = decodedData;

return

% ------------------------------------------------------------------------------
% Convert packet types from CTDO to CTD
%
% SYNTAX :
% [o_packType] = convert_pack_type(a_packType)
%
% INPUT PARAMETERS :
%   a_packType : input pack type
%
% OUTPUT PARAMETERS :
%   o_packType : output pack type
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   02/06/2026 - RNU - creation
% ------------------------------------------------------------------------------
function [o_packType] = convert_pack_type(a_packType)

switch (a_packType)
   case 8
      o_packType = 1;
   case 9
      o_packType = 2;
   case 10
      o_packType = 3;
   case 11
      o_packType = 13;
   case 12
      o_packType = 14;
   case 20
      o_packType = 15;
   case 21
      o_packType = 16;
   case 22
      o_packType = 17;
   case 23
      o_packType = 18;
   case 24
      o_packType = 19;

   case 31
      o_packType = 25;
   case 32
      o_packType = 27;
   case 33
      o_packType = 28;
   case 34
      o_packType = 29;
   case 35
      o_packType = 30;
   case 41
      o_packType = 19;
   case 42
      o_packType = 36;
   case 43
      o_packType = 38;
   case 44
      o_packType = 39;
   case 45
      o_packType = 40;
end

return