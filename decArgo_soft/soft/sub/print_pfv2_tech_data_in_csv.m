% ------------------------------------------------------------------------------
% Print technical data in a CSV file.
%
% SYNTAX :
% print_pfv2_tech_data_in_csv(a_floatData)
%
% INPUT PARAMETERS :
%   a_floatData : float data information
%                 1: fileType
%                 2: missionNum
%                 3: cycleNum
%                 4: fileName
%                 5: tabTechEvt or tabTech or measData or confLabels
%                 6: tabTechTime or confValues
%                 7: tabTechTraj
%                 8: tabTechBuoy
%                 9: tabTechSpy
%                 10: selfTestDate or settingDate
%                 11: float HEX base file Name
%                 12: float final file name
%                 13: zip file size
%                 14: final file size
%                 15: SBD file information (1: SBD file name, 2: SBD file date, 3: SBD file size, 4: data file size
%
% OUTPUT PARAMETERS :
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHORS  : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   09/02/2024 - RNU - creation
% ------------------------------------------------------------------------------
function print_pfv2_tech_data_in_csv(a_floatData)

% current float WMO number
global g_decArgo_floatNum;

% output CSV file Id
global g_decArgo_outputCsvFileId;

% last surface time
global g_decArgo_lastSurfTime;

% breakup period start time
global g_decArgo_breakupStartTime;


if (isempty(a_floatData))
   return
end

iceEvtList = [
   [2 700100]; ...
   [2 700102]; ...
   [3 201100]; ...
   [4 200500]; ...
   [4 200501]; ...
   [5 300000]; ...
   [5 300001]; ...
   [10 300100]; ...
   [10 300101]; ...
   [10 300102]; ...
   [10 300103]; ...
   [6 200400]; ...
   [6 200401]; ...
   [6 200402]; ...
   [7 700004]; ...
   [8 201000]; ...
   [8 201001]; ...
   [9 101300]; ...
   ];

fileType = a_floatData{1};
missionNum = a_floatData{2};
cycleNum = a_floatData{3};
fileName = a_floatData{4};
tabEvt = a_floatData{5};
selfTestDate = a_floatData{10};

switch (fileType)

   case 10 % seltTest
      missionNum = -1;
      cycleNum = -1;
      fileTypeStr = 'SelfTest';

      fprintf(g_decArgo_outputCsvFileId, '0;%d;%d;%d;%s;File name;%s;File date; %s\n', ...
         g_decArgo_floatNum, ...
         missionNum, ...
         cycleNum, ...
         fileTypeStr, ...
         fileName, ...
         julian_2_gregorian_dec_argo(selfTestDate));

   case 11 % tech_1

      fileTypeStr = 'Tech_1';

      fprintf(g_decArgo_outputCsvFileId, '0;%d;%d;%d;%s;File name;%s\n', ...
         g_decArgo_floatNum, ...
         missionNum, ...
         cycleNum, ...
         fileTypeStr, ...
         fileName);

   case 12 % tech_2

      fileTypeStr = 'Tech_2';

      fprintf(g_decArgo_outputCsvFileId, '1;%d;%d;%d;%s;File name;%s\n', ...
         g_decArgo_floatNum, ...
         missionNum, ...
         cycleNum, ...
         fileTypeStr, ...
         fileName);

   case 13 % Eol

      fileTypeStr = 'Eol';

      fprintf(g_decArgo_outputCsvFileId, '0;%d;%d;%d;%s;File name;%s\n', ...
         g_decArgo_floatNum, ...
         missionNum, ...
         cycleNum, ...
         fileTypeStr, ...
         fileName);

   otherwise
      fprintf('ERROR: Float #%d: File type (%d) not implemented yet for file %s\n', ...
         g_decArgo_floatNum, ...
         fileType, ...
         fileName);
      return
end

breakupStartTime = nan;
for idEvt = 1:length(tabEvt)
   evt = tabEvt(idEvt);

   addInfo1 = '';
   addInfo2 = '';
   addInfo3 = '';
   addInfo4 = '';
   if (ismember(evt.techId, iceEvtList(:, 2)))
      idF = find(evt.techId == iceEvtList(:, 2));
      flagIce = iceEvtList(idF, 1);

      if (evt.techId == 300001)
         if (any(strfind(evt.valueStr, '38 ('))) % 38: Ice – Breakup period
            idF = find([tabEvt(1:idEvt-1).techId] == 300000, 1, 'last');
            breakupResultTimeStr = tabEvt(idF).valueStr;
            breakupResultTime = gregorian_2_julian_dec_argo(breakupResultTimeStr);
            if (~isnan(g_decArgo_breakupStartTime))
               addInfo2 = sprintf('%.2f', breakupResultTime - g_decArgo_breakupStartTime - 1);
            end
         elseif (any(strfind(evt.valueStr, '31 ('))) % 31: Satellite mask
            idF = find([tabEvt(1:idEvt-1).techId] == 300000, 1, 'last');
            breakupStartTimeStr = tabEvt(idF).valueStr;
            breakupStartTime = gregorian_2_julian_dec_argo(breakupStartTimeStr);
            addInfo1 = breakupStartTimeStr;
         elseif (any(strfind(evt.valueStr, '30 ('))) % 30: ISA dectection
            idF1 = find([tabEvt.techId] == 200401); % Detection counter
            idF2 = find([tabEvt.techId] == 200402); % Number max of detection before applying the breakup period
            if (str2double(tabEvt(idF1).valueStr) >= str2double(tabEvt(idF2).valueStr))
               idF = find([tabEvt(1:idEvt-1).techId] == 300000, 1, 'last');
               breakupStartTimeStr = tabEvt(idF).valueStr;
               breakupStartTime = gregorian_2_julian_dec_argo(breakupStartTimeStr);
               addInfo1 = breakupStartTimeStr;
            end
         end
      elseif (evt.techId == 300101)
         if (any(strfind(evt.valueStr, '29 ('))) % 29: Hanging
            idF = find([tabEvt(1:idEvt-1).techId] == 300100, 1, 'last');
            breakupStartTimeStr = tabEvt(idF).valueStr;
            breakupStartTime = gregorian_2_julian_dec_argo(breakupStartTimeStr);
            addInfo1 = breakupStartTimeStr;
         end
      end

      if (evt.techId == 700102)
         if (str2double(evt.valueStr) > 0)
            idF = find([tabEvt(1:idEvt-1).techId] == 700100, 1, 'last');
            lastSurfTimeStr = tabEvt(idF).valueStr;
            lastSurfTime = gregorian_2_julian_dec_argo(lastSurfTimeStr);
            g_decArgo_lastSurfTime = lastSurfTime;
            addInfo3 = lastSurfTimeStr;
         end
      elseif (evt.techId == 200500)
         isaResultTimeStr = evt.valueStr;
         isaResultTime = gregorian_2_julian_dec_argo(isaResultTimeStr);
         if (~isnan(g_decArgo_lastSurfTime))
            addInfo4 = sprintf('%.2f', isaResultTime - g_decArgo_lastSurfTime);
         end
      end
   else
      flagIce = 0;
   end

   fprintf(g_decArgo_outputCsvFileId, '%d;%d;%d;%d;%s;%s (%d);%s; %s; %s; %s; %s; %s\n', ...
      flagIce, ...
      g_decArgo_floatNum, ...
      missionNum, ...
      cycleNum, ...
      fileTypeStr, ...
      evt.class, ...
      evt.techId, ...
      evt.label, ...
      evt.valueStr, ...
      addInfo1, ...
      addInfo2, ...
      addInfo3, ...
      addInfo4);
end
if (~isnan(breakupStartTime))
   g_decArgo_breakupStartTime = breakupStartTime;
end

return
