% ------------------------------------------------------------------------------
% Update the cycle number information of the Iridium mail data structure.
%
% SYNTAX :
%  update_mail_data_ir_sbd_delayed(a_tabSbdFileName, a_tabCycleNumber, a_launchDate)
%
% INPUT PARAMETERS :
%   a_sbdFileNameList : list of Iridium mail files to update
%   a_tabCycleNumber  : list of associated cycle numbers
%   a_launchDate      : float launch date
%
% OUTPUT PARAMETERS :
%
% EXAMPLES :
%
% SEE ALSO : 
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   12/17/2018 - RNU - creation
% ------------------------------------------------------------------------------
function update_mail_data_ir_sbd_delayed(a_tabSbdFileName, a_tabCycleNumber, a_launchDate)

% array to store Iridium mail contents
global g_decArgo_iridiumMailData;

% current float WMO number
global g_decArgo_floatNum;


% set a_cycleNumber cycle number to the mail files
mailFileNameList = {g_decArgo_iridiumMailData.mailFileName};
for idFile = 1:length(a_tabSbdFileName)
   mailFileName = a_tabSbdFileName{idFile};
   mailFileName = [mailFileName(1:end-4) '.txt'];
   idF = find(strcmp(mailFileName, mailFileNameList) == 1, 1);
   if (~isempty(idF))
      g_decArgo_iridiumMailData(idF).cycleNumber = a_tabCycleNumber(idFile);
   end
end

% specific
if (ismember(g_decArgo_floatNum, [6903230, 6903256, 6902957, 6901880, 6903800, ...
      6904236, 3901645, 6904080, 6903000, 7900555, 6903212, 6903703, 1902575, ...
      6903866, 6903867, 5906866, 3902474, 6904097, 7900543, 3902461, 3902005, ...
      3902006, 6903766, 6904067, 6904068, 7900595, 7901091, 3902004, 6902989]))
   switch g_decArgo_floatNum
      case 6903230
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] == gregorian_2_julian_dec_argo('2018/06/26 06:02:14'));
         if (~isempty(idF))
            g_decArgo_iridiumMailData(idF).cycleNumber = 13;
         end
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] == gregorian_2_julian_dec_argo('2019/05/12 05:55:33'));
         if (~isempty(idF))
            g_decArgo_iridiumMailData(idF).cycleNumber = 45;
         end
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] == gregorian_2_julian_dec_argo('2023/02/20 06:56:47'));
         if (~isempty(idF))
            g_decArgo_iridiumMailData(idF).cycleNumber = 183;
         end
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] == gregorian_2_julian_dec_argo('2024/01/26 07:23:16'));
         if (~isempty(idF))
            g_decArgo_iridiumMailData(idF).cycleNumber = 217;
         end
      case 6903256
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] == gregorian_2_julian_dec_argo('2019/06/10 21:25:38'));
         if (~isempty(idF))
            g_decArgo_iridiumMailData(idF).cycleNumber = 11;
         end
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] == gregorian_2_julian_dec_argo('2026/06/28 01:36:16'));
         if (~isempty(idF))
            g_decArgo_iridiumMailData(idF).cycleNumber = 270;
         end
      case 6902957
         idF = find(fix([g_decArgo_iridiumMailData.timeOfSessionJuld]) == fix(gregorian_2_julian_dec_argo('2020/10/22 00:00:00')));
         if (~isempty(idF))
            [g_decArgo_iridiumMailData(idF).cycleNumber] = deal(119);
         end
         idF = find(fix([g_decArgo_iridiumMailData.timeOfSessionJuld]) == fix(gregorian_2_julian_dec_argo('2020/10/23 00:00:00')));
         if (~isempty(idF))
            [g_decArgo_iridiumMailData(idF).cycleNumber] = deal(120);
         end
         idF = find(fix([g_decArgo_iridiumMailData.timeOfSessionJuld]) == fix(gregorian_2_julian_dec_argo('2020/10/24 00:00:00')));
         if (~isempty(idF))
            [g_decArgo_iridiumMailData(idF).cycleNumber] = deal(121);
         end
      case 6901880
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] == gregorian_2_julian_dec_argo('2020/10/04 06:19:35'));
         if (~isempty(idF))
            g_decArgo_iridiumMailData(idF).cycleNumber = 61;
         end
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] == gregorian_2_julian_dec_argo('2020/11/03 06:22:17'));
         if (~isempty(idF))
            g_decArgo_iridiumMailData(idF).cycleNumber = 64;
         end
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] == gregorian_2_julian_dec_argo('2021/11/28 06:22:20'));
         if (~isempty(idF))
            g_decArgo_iridiumMailData(idF).cycleNumber = 103;
         end
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] == gregorian_2_julian_dec_argo('2022/06/16 06:37:50'));
         if (~isempty(idF))
            g_decArgo_iridiumMailData(idF).cycleNumber = 123;
         end
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] == gregorian_2_julian_dec_argo('2022/06/16 06:45:52'));
         if (~isempty(idF))
            g_decArgo_iridiumMailData(idF).cycleNumber = 123;
         end
      case 6903800
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] > gregorian_2_julian_dec_argo('2021/10/12 06:34:57'));
         if (~isempty(idF))
            [g_decArgo_iridiumMailData(idF).cycleNumber] = deal(34);
         end
      case 6904236
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] == gregorian_2_julian_dec_argo('2020/04/27 05:28:39'));
         if (~isempty(idF))
            g_decArgo_iridiumMailData(idF).cycleNumber = 34;
         end
      case 3901645
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] == gregorian_2_julian_dec_argo('2021/05/30 06:06:23'));
         if (~isempty(idF))
            g_decArgo_iridiumMailData(idF).cycleNumber = 89;
         end
      case 6904080
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] == gregorian_2_julian_dec_argo('2022/08/31 06:33:59'));
         if (~isempty(idF))
            g_decArgo_iridiumMailData(idF).cycleNumber = 21;
         end
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] == gregorian_2_julian_dec_argo('2022/08/31 06:36:36'));
         if (~isempty(idF))
            g_decArgo_iridiumMailData(idF).cycleNumber = 21;
         end
      case 6903000
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] == gregorian_2_julian_dec_argo('2024/04/09 17:27:21'));
         if (~isempty(idF))
            g_decArgo_iridiumMailData(idF).cycleNumber = 145;
         end
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] == gregorian_2_julian_dec_argo('2024/05/21 09:33:56'));
         if (~isempty(idF))
            g_decArgo_iridiumMailData(idF).cycleNumber = 153;
         end
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] == gregorian_2_julian_dec_argo('2026/02/15 19:09:32'));
         if (~isempty(idF))
            g_decArgo_iridiumMailData(idF).cycleNumber = 275;
         end
      case 7900555
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] == gregorian_2_julian_dec_argo('2024/07/06 21:47:02'));
         if (~isempty(idF))
            g_decArgo_iridiumMailData(idF).cycleNumber = 156;
         end
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] == gregorian_2_julian_dec_argo('2024/08/16 18:03:38'));
         if (~isempty(idF))
            g_decArgo_iridiumMailData(idF).cycleNumber = 160;
         end
      case 6903212
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] == gregorian_2_julian_dec_argo('2023/10/14 09:04:58'));
         if (~isempty(idF))
            g_decArgo_iridiumMailData(idF).cycleNumber = 248;
         end
      case 6903703
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] > gregorian_2_julian_dec_argo('2022/01/31 22:59:16'));
         if (~isempty(idF))
            % [g_decArgo_iridiumMailData(idF).cycleNumber] = deal(ones(1, length(idF))*114);
            [g_decArgo_iridiumMailData(idF).cycleNumber] = deal(114);
         end
      case 1902575
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] == gregorian_2_julian_dec_argo('2024/12/13 23:14:46'));
         if (~isempty(idF))
            g_decArgo_iridiumMailData(idF).cycleNumber = 38;
         end
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] == gregorian_2_julian_dec_argo('2026/03/28 13:05:55'));
         if (~isempty(idF))
            g_decArgo_iridiumMailData(idF).cycleNumber = 84;
         end
      case 6903866
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] == gregorian_2_julian_dec_argo('2025/04/01 17:24:33'));
         if (~isempty(idF))
            g_decArgo_iridiumMailData(idF).cycleNumber = 248;
         end
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] == gregorian_2_julian_dec_argo('2026/02/18 20:07:13'));
         if (~isempty(idF))
            g_decArgo_iridiumMailData(idF).cycleNumber = 281;
         end
      case 6903867
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] == gregorian_2_julian_dec_argo('2025/06/28 20:21:12'));
         if (~isempty(idF))
            g_decArgo_iridiumMailData(idF).cycleNumber = 258;
         end
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] == gregorian_2_julian_dec_argo('2026/05/08 04:26:46'));
         if (~isempty(idF))
            g_decArgo_iridiumMailData(idF).cycleNumber = 290;
         end
      case 5906866
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] == gregorian_2_julian_dec_argo('2025/06/21 17:09:19'));
         if (~isempty(idF))
            g_decArgo_iridiumMailData(idF).cycleNumber = 95;
         end
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] == gregorian_2_julian_dec_argo('2025/12/01 20:13:14'));
         if (~isempty(idF))
            g_decArgo_iridiumMailData(idF).cycleNumber = 111;
         end
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] == gregorian_2_julian_dec_argo('2026/07/24 20:25:24'));
         if (~isempty(idF))
            g_decArgo_iridiumMailData(idF).cycleNumber = 134;
         end
      case 3902474
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] == gregorian_2_julian_dec_argo('2025/12/27 04:29:39'));
         if (~isempty(idF))
            g_decArgo_iridiumMailData(idF).cycleNumber = 126;
         end
      case 6904097
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] == gregorian_2_julian_dec_argo('2021/02/27 06:57:23'));
         if (~isempty(idF))
            g_decArgo_iridiumMailData(idF).cycleNumber = 23;
         end
      case 7900543
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] == gregorian_2_julian_dec_argo('2020/03/18 05:51:50'));
         if (~isempty(idF))
            g_decArgo_iridiumMailData(idF).cycleNumber = 10;
         end
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] == gregorian_2_julian_dec_argo('2020/04/07 05:57:22'));
         if (~isempty(idF))
            g_decArgo_iridiumMailData(idF).cycleNumber = 12;
         end
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] == gregorian_2_julian_dec_argo('2020/11/03 05:58:31'));
         if (~isempty(idF))
            g_decArgo_iridiumMailData(idF).cycleNumber = 33;
         end
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] == gregorian_2_julian_dec_argo('2021/11/28 05:54:19'));
         if (~isempty(idF))
            g_decArgo_iridiumMailData(idF).cycleNumber = 72;
         end
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] == gregorian_2_julian_dec_argo('2025/01/24 19:03:12'));
         if (~isempty(idF))
            g_decArgo_iridiumMailData(idF).cycleNumber = 186;
         end
      case 3902461
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] == gregorian_2_julian_dec_argo('2026/01/19 18:22:54'));
         if (~isempty(idF))
            g_decArgo_iridiumMailData(idF).cycleNumber = 76;
         end
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] == gregorian_2_julian_dec_argo('2026/01/19 18:44:51'));
         if (~isempty(idF))
            g_decArgo_iridiumMailData(idF).cycleNumber = 76;
         end
      case 3902005
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] == gregorian_2_julian_dec_argo('2025/06/20 15:10:50'));
         if (~isempty(idF))
            g_decArgo_iridiumMailData(idF).cycleNumber = 255;
         end
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] == gregorian_2_julian_dec_argo('2025/06/20 15:28:25'));
         if (~isempty(idF))
            g_decArgo_iridiumMailData(idF).cycleNumber = 255;
         end
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] == gregorian_2_julian_dec_argo('2025/06/20 16:22:19'));
         if (~isempty(idF))
            g_decArgo_iridiumMailData(idF).cycleNumber = 255;
         end
      case 3902006
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] == gregorian_2_julian_dec_argo('2025/11/15 18:09:46'));
         if (~isempty(idF))
            g_decArgo_iridiumMailData(idF).cycleNumber = 109;
         end
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] == gregorian_2_julian_dec_argo('2026/03/18 06:12:09'));
         if (~isempty(idF))
            g_decArgo_iridiumMailData(idF).cycleNumber = 121;
         end
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] == gregorian_2_julian_dec_argo('2026/04/17 21:12:04'));
         if (~isempty(idF))
            g_decArgo_iridiumMailData(idF).cycleNumber = 124;
         end
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] == gregorian_2_julian_dec_argo('2026/05/08 07:33:00'));
         if (~isempty(idF))
            g_decArgo_iridiumMailData(idF).cycleNumber = 126;
         end
      case 6903766
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] == gregorian_2_julian_dec_argo('2024/04/18 02:25:25'));
         if (~isempty(idF))
            g_decArgo_iridiumMailData(idF).cycleNumber = 319;
         end
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] == gregorian_2_julian_dec_argo('2024/04/18 02:37:07'));
         if (~isempty(idF))
            g_decArgo_iridiumMailData(idF).cycleNumber = 319;
         end
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] == gregorian_2_julian_dec_argo('2024/04/23 04:25:12'));
         if (~isempty(idF))
            g_decArgo_iridiumMailData(idF).cycleNumber = 320;
         end
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] == gregorian_2_julian_dec_argo('2024/04/28 06:27:39'));
         if (~isempty(idF))
            g_decArgo_iridiumMailData(idF).cycleNumber = 321;
         end
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] == gregorian_2_julian_dec_argo('2024/05/18 14:23:21'));
         if (~isempty(idF))
            g_decArgo_iridiumMailData(idF).cycleNumber = 325;
         end
      case 6904067
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] == gregorian_2_julian_dec_argo('2024/11/19 18:18:21'));
         if (~isempty(idF))
            g_decArgo_iridiumMailData(idF).cycleNumber = 143;
         end
      case 6904068
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] == gregorian_2_julian_dec_argo('2026/08/01 02:25:54'));
         if (~isempty(idF))
            g_decArgo_iridiumMailData(idF).cycleNumber = 206;
         end
      case 7900595
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] == gregorian_2_julian_dec_argo('2025/06/14 09:20:39'));
         if (~isempty(idF))
            g_decArgo_iridiumMailData(idF).cycleNumber = 216;
         end
      case 7901091
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] == gregorian_2_julian_dec_argo('2025/02/04 22:40:06'));
         if (~isempty(idF))
            g_decArgo_iridiumMailData(idF).cycleNumber = 593;
         end
      case 3902004
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] == gregorian_2_julian_dec_argo('2025/01/05 00:30:38'));
         if (~isempty(idF))
            g_decArgo_iridiumMailData(idF).cycleNumber = 233;
         end
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] == gregorian_2_julian_dec_argo('2025/12/18 19:28:46'));
         if (~isempty(idF))
            g_decArgo_iridiumMailData(idF).cycleNumber = 302;
         end
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] == gregorian_2_julian_dec_argo('2026/01/18 03:08:48'));
         if (~isempty(idF))
            g_decArgo_iridiumMailData(idF).cycleNumber = 308;
         end
      case 6902989
         idF = find([g_decArgo_iridiumMailData.timeOfSessionJuld] == gregorian_2_julian_dec_argo('2025/10/19 14:03:28'));
         if (~isempty(idF))
            g_decArgo_iridiumMailData(idF).cycleNumber = 240;
         end
   end
end

% assign remaining mail files according to transmission time
idFCy = find([g_decArgo_iridiumMailData.cycleNumber] == -1);
for id = 1:length(idFCy)
   idBefore = find(([g_decArgo_iridiumMailData.timeOfSessionJuld] < g_decArgo_iridiumMailData(idFCy(id)).timeOfSessionJuld) & ...
      ([g_decArgo_iridiumMailData.cycleNumber] ~= -1), 1, 'last');
   idAfter = find(([g_decArgo_iridiumMailData.timeOfSessionJuld] > g_decArgo_iridiumMailData(idFCy(id)).timeOfSessionJuld) & ...
      ([g_decArgo_iridiumMailData.cycleNumber] ~= -1), 1, 'first');
   if (~isempty(idBefore) && ~isempty(idAfter))
      if ((g_decArgo_iridiumMailData(idFCy(id)).timeOfSessionJuld - g_decArgo_iridiumMailData(idBefore).timeOfSessionJuld) > ...
            (g_decArgo_iridiumMailData(idAfter).timeOfSessionJuld - g_decArgo_iridiumMailData(idFCy(id)).timeOfSessionJuld))
         g_decArgo_iridiumMailData(idFCy(id)).cycleNumber = g_decArgo_iridiumMailData(idAfter).cycleNumber;
      else
         g_decArgo_iridiumMailData(idFCy(id)).cycleNumber = g_decArgo_iridiumMailData(idBefore).cycleNumber;
      end
   elseif (~isempty(idBefore))
      g_decArgo_iridiumMailData(idFCy(id)).cycleNumber = g_decArgo_iridiumMailData(idBefore).cycleNumber;
   elseif (~isempty(idAfter))
      g_decArgo_iridiumMailData(idFCy(id)).cycleNumber = g_decArgo_iridiumMailData(idAfter).cycleNumber;
   end
end

% mail used only for parameter packets should be assigned to cycle number -1 (to
% be ignored)
idPreLaunch = find([g_decArgo_iridiumMailData.timeOfSessionJuld] < a_launchDate);
if (~isempty(idPreLaunch))
   [g_decArgo_iridiumMailData(idPreLaunch).cycleNumber] = deal(-1);
end

return
