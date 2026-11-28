% ------------------------------------------------------------------------------
% Retrieve the list of cycle numbers, pattern numbers for CTS5-USEA floats.
%
% SYNTAX :
%  [o_cycleList, o_cyclePatternList] = get_cycle_ptn_cts5_usea(a_decoderId)
%
% INPUT PARAMETERS :
%   a_decoderId : float decoder Id
%
% OUTPUT PARAMETERS :
%   o_cycleList        : list of cycle numbers
%   o_cyclePatternList : list of pattern numbers
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   09/22/2020 - RNU - creation
% ------------------------------------------------------------------------------
function [o_cycleList, o_cyclePatternList] = get_cycle_ptn_cts5_usea(a_decoderId)

% output parameters initialization
o_cycleList = [];
o_cyclePatternList = [];

% current float WMO number
global g_decArgo_floatNum;

% input data dir
global g_decArgo_archiveDirectory;

% prefix of data file names
global g_decArgo_filePrefixCts5;

% type of files to consider
global g_decArgo_fileTypeListCts5;

% RT processing flag
global g_decArgo_realtimeFlag;

% report information structure
global g_decArgo_reportStruct;

% first float cycle number to consider
global g_decArgo_firstCycleNumFloat;

% global default values
global g_decArgo_janFirst1950InMatlab;

% output CSV file Id
global g_decArgo_outputCsvFileId;

global g_decArgo_processRemainingBuffers;


% collect cycles and patterns to consider
cycleList = [];
cyclePatternList = [];
cyclePatternProg = [];
for idType = 1:size(g_decArgo_fileTypeListCts5, 1)
   files = dir([g_decArgo_archiveDirectory '/' [g_decArgo_filePrefixCts5 g_decArgo_fileTypeListCts5{idType, 2}]]);
   for idFile = 1:length(files)
      fileName = files(idFile).name;

      if (g_decArgo_realtimeFlag == 1)
         % store information for the XML report
         g_decArgo_reportStruct.inputFiles = [g_decArgo_reportStruct.inputFiles ...
            {[g_decArgo_archiveDirectory '/' fileName]}];
      end

      switch (g_decArgo_fileTypeListCts5{idType, 1})
         case {2}
            % don't consider metadata.xml file because cycle # and pattern # may
            % be wrong (see 6903706)
         case {3}
            % only cycle #, no pattern #
            [val, count, errmsg, nextindex] = sscanf(fileName(1:g_decArgo_fileTypeListCts5{idType, 4}), [g_decArgo_filePrefixCts5 g_decArgo_fileTypeListCts5{idType, 3}]);
            if (isempty(errmsg) && (count == 1))
               cycleList = [cycleList; val(1)];
            end
         otherwise
            % cycle # and pattern #
            [val, count, errmsg, nextindex] = sscanf(fileName(1:g_decArgo_fileTypeListCts5{idType, 4}), [g_decArgo_filePrefixCts5 g_decArgo_fileTypeListCts5{idType, 3}]);
            if (isempty(errmsg) && (count == 2))
               % retrieve pattern list from *.ini configuration file
               if (g_decArgo_fileTypeListCts5{idType, 1} == 1)
                  if (val(1) >= g_decArgo_firstCycleNumFloat)
                     cyPtnProg = get_cycle_ptn_prog([g_decArgo_archiveDirectory '/' fileName], a_decoderId);
                     cyclePatternProg = [cyclePatternProg; val' cyPtnProg];
                  end
               end
               cyclePatternList = [cyclePatternList; val' files(idFile).datenum-g_decArgo_janFirst1950InMatlab];
            end
      end
   end
end
cyPtnList = cyclePatternList;

cyclePatternList = cyclePatternList(:, 1:2);
cyclePatternList = unique(cyclePatternList, 'rows');
if (any((cyclePatternList(:, 1) == g_decArgo_firstCycleNumFloat) & (cyclePatternList(:, 2) == 0)))
   idStart = find((cyclePatternList(:, 1) == g_decArgo_firstCycleNumFloat) & (cyclePatternList(:, 2) == 0));
   cyclePatternList = cyclePatternList(idStart:end, :);
end
if (any(cycleList == g_decArgo_firstCycleNumFloat))
   idStart = find(cycleList == g_decArgo_firstCycleNumFloat);
   cycleList = cycleList(idStart:end);
end
cycleList = [cycleList; cyclePatternList(:, 1)];
cycleList = unique(cycleList);

% set output parameters
o_cycleList = cycleList;
o_cyclePatternList = cyclePatternList;

% find delayed data transmission
[~, idSort] = sort(cyPtnList(:, 3));
cyPtnList = cyPtnList(idSort, :);
idDel = find(cyPtnList(:, 1) < g_decArgo_firstCycleNumFloat);
cyPtnList(idDel, :) = [];

buffList = find(diff(cyPtnList(:, 3)) > 1/24);
idStart = 1;
buffInfo = [];
buffCpt = 1;
prevDate = nan;
for idB = 1:length(buffList)+1
   if (idB <= length(buffList))
      idStop = buffList(idB);
   else
      idStop = size(cyPtnList, 1);
   end
   cyPtnListCur = cyPtnList(idStart:idStop, :);
   idStart = idStop + 1;

   cyPtnListCurU = unique(cyPtnListCur(:, 1:2), 'rows', 'stable');

   diffTransDate = min(cyPtnListCur(:, 3)) - prevDate;
   prevDate = max(cyPtnListCur(:, 3));
   firstDate = min(cyPtnListCur(:, 3));
   lastDate = max(cyPtnListCur(:, 3));

   delayed = 0;
   if (size(cyPtnListCurU, 1) > 1)
      cyPtnListCurU2 = cyPtnListCurU;
      cyPtnListCurU2((cyPtnListCurU2(:, 2) == 0), :) = [];
      if (size(cyPtnListCurU2, 1) > 1)
         delayed = 1;
      end
   end

   buffInfo = [buffInfo; ...
      [buffCpt diffTransDate firstDate lastDate delayed {cyPtnListCurU}]];
   buffCpt = buffCpt + 1;
end

% create the list of expected cycles and patterns
cyPtnExpected = [];
cyNum = cyclePatternProg(1, 1);
cyNew = cyNum;
prog = cyclePatternProg(1, 3:end);
cyList = cyNum:max(cyclePatternProg(:, 1));
ptnList = [0 find(~isnan(prog) & (prog ~= 0))];
cpt = 2;
idCy = 1;
while (cpt <= size(cyclePatternProg, 1))
   while (idCy <= length(cyList))
      stop = 0;
      cyNew = cyList(idCy);
      for idPtn = 1:length(ptnList)
         ptnNew = ptnList(idPtn);
         if (~isempty(cyPtnExpected) && (any((cyPtnExpected(:, 1) == cyNew) & (cyPtnExpected(:, 2) == ptnNew))))
            continue
         end
         cyPtnExpected = [cyPtnExpected; cyNew ptnNew];
         if (cpt <= size(cyclePatternProg, 1))
            if ((cyclePatternProg(cpt, 1) == cyNew) && (cyclePatternProg(cpt, 2) == ptnNew))
               if (any(cyclePatternProg(cpt, 3:end) ~= prog))
                  prog = cyclePatternProg(cpt, 3:end);

                  % cyList = cyNew+1:max(cyclePatternProg(:, 1));
                  ptnList = [0 find(~isnan(prog) & (prog ~= 0))];

                  stop = 1;
               end
               cpt = cpt + 1;
            end
         end
         if (stop)
            idCy = idCy - 1;
            break
         end
      end
      idCy = idCy + 1;
   end
end
% add remaining cycles and patterns (from last configuration until last one)
cyNum = cyNew + 1;
ptnList = find(~isnan(prog) & (prog ~= 0));
for cyNew = cyNum:max(cyclePatternList(:, 1))
   for ptnNew = [0 ptnList]
      cyPtnExpected = [cyPtnExpected; cyNew ptnNew];
   end
end
% add output cycle numbers to the list
cyPtnExpected = [cyPtnExpected nan(size(cyPtnExpected, 1), 1)];
for idC = 1:size(cyPtnExpected, 1)
   if (idC == 1)
      if (cyPtnExpected(idC, 2) == 0)
         cyNum = 0;
      else
         cyNum = 1;
      end
   else
      if (cyPtnExpected(idC, 2) ~= 0)
         cyNum = cyNum + 1;
      end
   end
   cyPtnExpected(idC, 3) = cyNum;
end

% see 2901931, 2901932 for an example of delayed data with pattern # > 1
fprintf('\n');
fprintf('#   - TYPE    - TRANS DIFF - FIRST FILE TIME     - LAST FILE TIME      - TRANS SPAN  - CY_PTN - PROG_PTN                                => ARGO_CY (not used)\n');
fprintf('-------------------------------------------------------------------------------------------------------------------------------------------------------------\n');
for idL = 1:size(buffInfo, 1)
   if (~buffInfo{idL, 5})
      delayedStr = 'NOMINAL';
   else
      delayedStr = 'DELAYED';
   end
   diffTransDateStr = '';
   if (~isnan(buffInfo{idL, 2}))
      diffTransDateStr = format_time_dec_argo(buffInfo{idL, 2}*24);
   end
   diffDateStr = format_time_dec_argo((buffInfo{idL, 4}-buffInfo{idL, 3})*24);
   cyPtList = buffInfo{idL, 6};
   cyPtnProg = nan(size(cyPtList, 1), 10);
   for id = 1:size(cyPtList, 1)
      idF = find((cyclePatternProg(:, 1) == cyPtList(id, 1)) & ...
         (cyclePatternProg(:, 2) == cyPtList(id, 2)));
      if (~isempty(idF))
         cyPtnProg(id, :) = cyclePatternProg(idF, 3:end);
      end
   end
   if (~isempty(cyPtnExpected))
      idF = find((cyPtnExpected(:, 1) == cyPtList(1, 1)) & ...
         (cyPtnExpected(:, 2) == cyPtList(1, 2)), 1);
      expectedCycle = cyPtnExpected(idF, 3);
   else
      expectedCycle = nan;
   end
   fprintf('%3d - %s - %10s - %s - %s - %11s -  %3d_%d - %3d %3d %3d %3d %3d %3d %3d %3d %3d %3d => %3d\n', ...
      buffInfo{idL, 1}, ...
      delayedStr, ...
      diffTransDateStr, ...
      julian_2_gregorian_dec_argo(buffInfo{idL, 3}), ...
      julian_2_gregorian_dec_argo(buffInfo{idL, 4}), ...
      diffDateStr, ...
      cyPtList(1, :), ...
      cyPtnProg(1, :), ...
      expectedCycle);
   for id = 2:size(cyPtList, 1)
      if (~isempty(cyPtnExpected))
         idF = find((cyPtnExpected(:, 1) == cyPtList(id, 1)) & ...
            (cyPtnExpected(:, 2) == cyPtList(id, 2)), 1);
         expectedCycle = cyPtnExpected(idF, 3);
      else
         expectedCycle = nan;
      end
      fprintf('%s -  %3d_%d - %3d %3d %3d %3d %3d %3d %3d %3d %3d %3d => %3d\n', ...
         repmat(' ', 1, 84), ...
         cyPtList(id, :), ...
         cyPtnProg(id, :), ...
         expectedCycle);
   end
end
fprintf('\n');

% in NetCDF output mode, we only process data received until the last not
% delayed transmission session
if (isempty(g_decArgo_outputCsvFileId))
   if (g_decArgo_processRemainingBuffers == 0)
      idLast = find([buffInfo{:, 5}] == 0, 1, 'last');
      if (idLast < size(buffInfo, 1))

         cyPtnListToProcess = cat(1, buffInfo{1:idLast, 6});
         cyPtnListToProcessTmp = unique(cyPtnListToProcess(:, 1)*10 + cyPtnListToProcess(:, 2));

         % set output parameters
         o_cycleList = unique(fix(cyPtnListToProcessTmp/10));
         o_cyclePatternList = [fix(cyPtnListToProcessTmp/10) cyPtnListToProcessTmp-fix(cyPtnListToProcessTmp/10)*10];

         % print list of not processed data
         cyPtnListAll = cat(1, buffInfo{:, 6});
         cyPtnListAllTmp = unique(cyPtnListAll(:, 1)*10 + cyPtnListAll(:, 2));
         cyPtnListTmpUnused = setdiff(cyPtnListAllTmp, cyPtnListToProcessTmp);
         cyPtnListUnused = [fix(cyPtnListTmpUnused/10) cyPtnListTmpUnused-fix(cyPtnListTmpUnused/10)*10];

         fprintf('WARNING: Float #%d: The float is still transmitting stored data, the following %d cycles data are not processed:', ...
            g_decArgo_floatNum, size(cyPtnListUnused, 1));
         c = '';
         for id = 1:size(cyPtnListUnused, 1)
            fprintf('%c %d_%d', c, cyPtnListUnused(id, 1), cyPtnListUnused(id, 2))
            c = ',';
         end
         fprintf('\n');
      end
   end
end

% THE FOLLOWING CODE IS NOT USED: cycle number prediction cannot be done mainly
% because profile #0 may or may not be a new cycle
% % predict final cycle numbers (i.e. consider delayed cycles)
% % 1- create the map of all possible cycles
% cyclePatternList1 = cyclePatternList;
% while (any(diff(cyclePatternList1(:, 1)) > 1))
%    idMis = find(diff(cyclePatternList1(:, 1)) > 1, 1);
%    startCy = cyclePatternList1(idMis, 1);
%    stopCy = cyclePatternList1(idMis+1, 1);
%    maxPattStopCy = max(cyclePatternList1(cyclePatternList1(:, 1) == stopCy, 2));
%    cyclePatternList02 = nan((stopCy-startCy+1)*maxPattStopCy, 2);
%    cpt = 1;
%    for idC = startCy:stopCy
%       for idP = 0:maxPattStopCy
%          cyclePatternList02(cpt, 1) = idC;
%          cyclePatternList02(cpt, 2) = idP;
%          cpt = cpt + 1;
%       end
%    end
%    cyclePatternList01 = cyclePatternList1(1:idMis, :);
%    cyclePatternList03 = cyclePatternList1(idMis+1:end, :);
%    cyclePatternList1 = cat(1, cyclePatternList01, cyclePatternList02);
%    cyclePatternList1 = cat(1, cyclePatternList1, cyclePatternList03);
%    cyclePatternListTmp = cyclePatternList1(:, 1)*10 + cyclePatternList1(:, 2);
%    [~, idSort] = sort(cyclePatternListTmp);
%    cyclePatternList1 = cyclePatternList1(idSort, :);
%    cyclePatternList1 = unique(cyclePatternList1, 'rows');
% end
% cyclePatternList1 = cat(2, cyclePatternList1, nan(size(cyclePatternList1, 1), 1));
% % 2- set the final cycle number
% idFStart = find((cyclePatternList1(:, 1) == g_decArgo_firstCycleNumFloat) & ...
%    (cyclePatternList1(:, 2) == 0));
% if (~isempty(idFStart))
%    cyclePatternList1(idFStart, 3) = 0;
% else
%    idFStart = find((cyclePatternList1(:, 1) == g_decArgo_firstCycleNumFloat) & ...
%       (cyclePatternList1(:, 2) == 1));
%    cyclePatternList1(idFStart, 3) = 1;
% end
% if (~isempty(idFStart))
%    for idC = idFStart+1:size(cyclePatternList1, 1)
%       if (cyclePatternList1(idC, 2) == 0)
%          % if (cyclePatternList1(idC-1, 2) == 0)
%          %    cyclePatternList1(idC, 3) = cyclePatternList1(idC-1, 3) + 1;
%          % else
%          cyclePatternList1(idC, 3) = cyclePatternList1(idC-1, 3);
%          % end
%       else
%          cyclePatternList1(idC, 3) = cyclePatternList1(idC-1, 3) + 1;
%       end
%    end
% end
% % 3- update the map of received cycles
% cyclePatternList = cat(2, cyclePatternList, nan(size(cyclePatternList, 1), 1));
% for idC = 1:size(cyclePatternList, 1)
%    idF = find((cyclePatternList1(:, 1) == cyclePatternList(idC, 1)) & ...
%       (cyclePatternList1(:, 2) == cyclePatternList(idC, 2)));
%    cyclePatternList(idC, 3) = cyclePatternList1(idF, 3);
% end

return

% ------------------------------------------------------------------------------
% Retrieve the list of enabled pattern numbers from a configuration file.
%
% SYNTAX :
%  [o_cyPtnProg] = get_cycle_ptn_prog(a_iniFilePathName, a_decoderId)
%
% INPUT PARAMETERS :
%   a_iniFilePathName : configuration file path name
%   a_decoderId       : float decoder Id
%
% OUTPUT PARAMETERS :
%   o_cyPtnProg : pattern enabled/disables list
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   08/27/2026 - RNU - creation
% ------------------------------------------------------------------------------
function [o_cyPtnProg] = get_cycle_ptn_prog(a_iniFilePathName, a_decoderId)

% output parameters initialization
o_cyPtnProg = nan(1, 10);

% read apmt configuration
apmtConfig = read_apmt_config(a_iniFilePathName, a_decoderId);

for idPtn = 1:10
   ptnStr = sprintf('PATTERN_%02d', idPtn);
   if (isfield(apmtConfig, ptnStr) && isfield(apmtConfig.(ptnStr), 'data'))
      if (strcmpi(apmtConfig.(ptnStr).data{1}, 'True'))
         o_cyPtnProg(idPtn) = 1;
      else
         o_cyPtnProg(idPtn) = 0;
      end
   end
end

return

% ------------------------------------------------------------------------------
% UNUSED VERSION WITH ARGO CYCLE PREDICTION
% ------------------------------------------------------------------------------

% % ------------------------------------------------------------------------------
% % Retrieve the list of cycle numbers, pattern numbers for CTS5-USEA floats.
% %
% % SYNTAX :
% %  [o_cycleList, o_cyclePatternList] = get_cycle_ptn_cts5_usea(a_decoderId)
% %
% % INPUT PARAMETERS :
% %   a_decoderId : float decoder Id
% %
% % OUTPUT PARAMETERS :
% %   o_cycleList        : list of cycle numbers
% %   o_cyclePatternList : list of pattern numbers
% %
% % EXAMPLES :
% %
% % SEE ALSO :
% % AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% % ------------------------------------------------------------------------------
% % RELEASES :
% %   09/22/2020 - RNU - creation
% % ------------------------------------------------------------------------------
% function [o_cycleList, o_cyclePatternList] = get_cycle_ptn_cts5_usea(a_decoderId)
% 
% % output parameters initialization
% o_cycleList = [];
% o_cyclePatternList = [];
% 
% % input data dir
% global g_decArgo_archiveDirectory;
% 
% % prefix of data file names
% global g_decArgo_filePrefixCts5;
% 
% % type of files to consider
% global g_decArgo_fileTypeListCts5;
% 
% % RT processing flag
% global g_decArgo_realtimeFlag;
% 
% % report information structure
% global g_decArgo_reportStruct;
% 
% % first float cycle number to consider
% global g_decArgo_firstCycleNumFloat;
% 
% % global default values
% global g_decArgo_janFirst1950InMatlab;
% 
% % list of expected (cycle, pattern) list (from configuration file received)
% global g_decArgo_cts5ExpectedCyclePtnList;
% 
% 
% % collect cycles and patterns to consider
% cycleList = [];
% cyclePatternList = [];
% cyclePatternProg = [];
% for idType = 1:size(g_decArgo_fileTypeListCts5, 1)
%    files = dir([g_decArgo_archiveDirectory '/' [g_decArgo_filePrefixCts5 g_decArgo_fileTypeListCts5{idType, 2}]]);
%    for idFile = 1:length(files)
%       fileName = files(idFile).name;
% 
%       if (g_decArgo_realtimeFlag == 1)
%          % store information for the XML report
%          g_decArgo_reportStruct.inputFiles = [g_decArgo_reportStruct.inputFiles ...
%             {[g_decArgo_archiveDirectory '/' fileName]}];
%       end
% 
%       switch (g_decArgo_fileTypeListCts5{idType, 1})
%          case {2}
%             % don't consider metadata.xml file because cycle # and pattern # may
%             % be wrong (see 6903706)
%          case {3}
%             % only cycle #, no pattern #
%             [val, count, errmsg, nextindex] = sscanf(fileName(1:g_decArgo_fileTypeListCts5{idType, 4}), [g_decArgo_filePrefixCts5 g_decArgo_fileTypeListCts5{idType, 3}]);
%             if (isempty(errmsg) && (count == 1))
%                cycleList = [cycleList; val(1)];
%             end
%          otherwise
%             % cycle # and pattern #
%             [val, count, errmsg, nextindex] = sscanf(fileName(1:g_decArgo_fileTypeListCts5{idType, 4}), [g_decArgo_filePrefixCts5 g_decArgo_fileTypeListCts5{idType, 3}]);
%             if (isempty(errmsg) && (count == 2))
%                % retrieve pattern list from *.ini configuration file
%                if (g_decArgo_fileTypeListCts5{idType, 1} == 1)
%                   if (val(1) >= g_decArgo_firstCycleNumFloat)
%                      cyPtnProg = get_cycle_ptn_prog([g_decArgo_archiveDirectory '/' fileName], a_decoderId);
%                      cyclePatternProg = [cyclePatternProg; val' cyPtnProg];
%                   end
%                end
%                cyclePatternList = [cyclePatternList; val' files(idFile).datenum-g_decArgo_janFirst1950InMatlab];
%             end
%       end
%    end
% end
% cyPtnList = cyclePatternList;
% 
% cyclePatternList = cyclePatternList(:, 1:2);
% cyclePatternList = unique(cyclePatternList, 'rows');
% if (any((cyclePatternList(:, 1) == g_decArgo_firstCycleNumFloat) & (cyclePatternList(:, 2) == 0)))
%    idStart = find((cyclePatternList(:, 1) == g_decArgo_firstCycleNumFloat) & (cyclePatternList(:, 2) == 0));
%    cyclePatternList = cyclePatternList(idStart:end, :);
% end
% if (any(cycleList == g_decArgo_firstCycleNumFloat))
%    idStart = find(cycleList == g_decArgo_firstCycleNumFloat);
%    cycleList = cycleList(idStart:end);
% end
% cycleList = [cycleList; cyclePatternList(:, 1)];
% cycleList = unique(cycleList);
% 
% % set output parameters
% o_cycleList = cycleList;
% o_cyclePatternList = cyclePatternList;
% 
% % create the list of expected cycles and patterns
% cyPtnExpected = [];
% cyNum = cyclePatternProg(1, 1);
% cyNew = cyNum;
% prog = cyclePatternProg(1, 3:end);
% cyList = cyNum:max(cyclePatternProg(:, 1));
% ptnList = [0 find(~isnan(prog) & (prog ~= 0))];
% cpt = 2;
% idCy = 1;
% while (cpt <= size(cyclePatternProg, 1))
%    while (idCy <= length(cyList))
%       stop = 0;
%       cyNew = cyList(idCy);
%       for idPtn = 1:length(ptnList)
%          ptnNew = ptnList(idPtn);
%          if (~isempty(cyPtnExpected) && (any((cyPtnExpected(:, 1) == cyNew) & (cyPtnExpected(:, 2) == ptnNew))))
%             continue
%          end
%          cyPtnExpected = [cyPtnExpected; cyNew ptnNew];
%          if (cpt <= size(cyclePatternProg, 1))
%             if ((cyclePatternProg(cpt, 1) == cyNew) && (cyclePatternProg(cpt, 2) == ptnNew))
%                if (any(cyclePatternProg(cpt, 3:end) ~= prog))
%                   prog = cyclePatternProg(cpt, 3:end);
% 
%                   % cyList = cyNew+1:max(cyclePatternProg(:, 1));
%                   ptnList = [0 find(~isnan(prog) & (prog ~= 0))];
% 
%                   stop = 1;
%                end
%                cpt = cpt + 1;
%             end
%          end
%          if (stop)
%             idCy = idCy - 1;
%             break
%          end
%       end
%       idCy = idCy + 1;
%    end
% end
% % add remaining cycles and patterns (from last configuration until last one)
% cyNum = cyNew + 1;
% ptnList = find(~isnan(prog) & (prog ~= 0));
% for cyNew = cyNum:max(cyclePatternList(:, 1))
%    for ptnNew = [0 ptnList]
%       cyPtnExpected = [cyPtnExpected; cyNew ptnNew];
%    end
% end
% % add output cycle numbers to the list
% cyPtnExpected = [cyPtnExpected nan(size(cyPtnExpected, 1), 1)];
% for idC = 1:size(cyPtnExpected, 1)
%    if (idC == 1)
%       if (cyPtnExpected(idC, 2) == 0)
%          cyNum = 0;
%       else
%          cyNum = 1;
%       end
%    else
%       if (cyPtnExpected(idC, 2) ~= 0)
%          cyNum = cyNum + 1;
%       end
%    end
%    cyPtnExpected(idC, 3) = cyNum;
% end
% g_decArgo_cts5ExpectedCyclePtnList = cyPtnExpected;
% 
% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% % FOR OUTPUT LOG ONLY
% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 
% % check delayed data
% [~, idSort] = sort(cyPtnList(:, 3));
% cyPtnList = cyPtnList(idSort, :);
% idDel = find(cyPtnList(:, 1) < g_decArgo_firstCycleNumFloat);
% cyPtnList(idDel, :) = [];
% 
% buffList = find(diff(cyPtnList(:, 3)) > 1/24);
% idStart = 1;
% buffInfo = [];
% buffCpt = 1;
% prevDate = nan;
% for idB = 1:length(buffList)+1
%    if (idB <= length(buffList))
%       idStop = buffList(idB);
%    else
%       idStop = size(cyPtnList, 1);
%    end
%    cyPtnListCur = cyPtnList(idStart:idStop, :);
%    idStart = idStop + 1;
% 
%    cyPtnListCurU = unique(cyPtnListCur(:, 1:2), 'rows', 'stable');
% 
%    diffTransDate = min(cyPtnListCur(:, 3)) - prevDate;
%    prevDate = max(cyPtnListCur(:, 3));
%    firstDate = min(cyPtnListCur(:, 3));
%    lastDate = max(cyPtnListCur(:, 3));
% 
%    delayed = 0;
%    if (size(cyPtnListCurU, 1) > 1)
%       delayed = 1;
%    end
% 
%    buffInfo = [buffInfo; ...
%       [buffCpt diffTransDate firstDate lastDate delayed {cyPtnListCurU}]];
%    buffCpt = buffCpt + 1;
% end
% 
% % see 2901931, 2901932 for an example of delayed data with pattern # > 1
% % if (any([buffInfo{:, 5}] == 1))
%    fprintf('#   - TYPE    - TRANS DIFF - FIRST FILE TIME     - LAST FILE TIME      - TRANS SPAN  - CY_PTN - PROG_PTN                                => ARGO_CY\n');
%    fprintf('--------------------------------------------------------------------------------------------------------------------------------------------------\n');
%    for idL = 1:size(buffInfo, 1)
%       if (~buffInfo{idL, 5})
%          delayedStr = 'NOMINAL';
%       else
%          delayedStr = 'DELAYED';
%       end
%       diffTransDateStr = '';
%       if (~isnan(buffInfo{idL, 2}))
%          diffTransDateStr = format_time_dec_argo(buffInfo{idL, 2}*24);
%       end
%       diffDateStr = format_time_dec_argo((buffInfo{idL, 4}-buffInfo{idL, 3})*24);
%       cyPtList = buffInfo{idL, 6};
%       cyPtnProg = nan(size(cyPtList, 1), 10);
%       for id = 1:size(cyPtList, 1)
%          idF = find((cyclePatternProg(:, 1) == cyPtList(id, 1)) & ...
%             (cyclePatternProg(:, 2) == cyPtList(id, 2)));
%          if (~isempty(idF))
%             cyPtnProg(id, :) = cyclePatternProg(idF, 3:end);
%          end
%       end
%       idF = find((cyPtnExpected(:, 1) == cyPtList(1, 1)) & ...
%          (cyPtnExpected(:, 2) == cyPtList(1, 2)), 1);
%       fprintf('%3d - %s - %10s - %s - %s - %11s -  %3d_%d - %3d %3d %3d %3d %3d %3d %3d %3d %3d %3d => %3d\n', ...
%          buffInfo{idL, 1}, ...
%          delayedStr, ...
%          diffTransDateStr, ...
%          julian_2_gregorian_dec_argo(buffInfo{idL, 3}), ...
%          julian_2_gregorian_dec_argo(buffInfo{idL, 4}), ...
%          diffDateStr, ...
%          cyPtList(1, :), ...
%          cyPtnProg(1, :), ...
%          cyPtnExpected(idF, 3));
%       for id = 2:size(cyPtList, 1)
%          idF = find((cyPtnExpected(:, 1) == cyPtList(id, 1)) & ...
%             (cyPtnExpected(:, 2) == cyPtList(id, 2)), 1);
%          fprintf('%s -  %3d_%d - %3d %3d %3d %3d %3d %3d %3d %3d %3d %3d => %3d\n', ...
%             repmat(' ', 1, 84), ...
%             cyPtList(id, :), ...
%             cyPtnProg(id, :), ...
%             cyPtnExpected(idF, 3));
%       end
%    end
% % end
% 
% idDel = find(cyclePatternList(:, 1) < g_decArgo_firstCycleNumFloat);
% cyclePatternList(idDel, :) = [];
% 
% cyclePatternList((cyclePatternList(:, 2) == 0), :) = [];
% cyclePatternListNum = cyclePatternList(:, 1)*10 + cyclePatternList(:, 2);
% 
% cyPtnExpected((cyPtnExpected(:, 2) == 0), :) = [];
% cyPtnExpectedNum = cyPtnExpected(:, 1)*10 + cyPtnExpected(:, 2);
% 
% missCyPtnList = setdiff(cyPtnExpectedNum, cyclePatternListNum);
% notExpectedCyPtnList = setdiff(cyclePatternListNum, cyPtnExpectedNum);
% 
% if (~isempty(missCyPtnList))
%    missCyList = fix(missCyPtnList/10);
%    missPtnList = missCyPtnList - missCyList*10;
%    fprintf('\nMissing cycles (%d) :', length(missCyPtnList));
%    c = '';
%    for id = 1:length(missCyPtnList)
%       fprintf('%c %d_%d', c, missCyList(id), missPtnList(id))
%       c = ',';
%    end
%    fprintf('\n');
% end
% 
% if (~isempty(notExpectedCyPtnList))
%    notExpCyList = fix(notExpectedCyPtnList/10);
%    notExpPtnList = notExpectedCyPtnList - notExpCyList*10;
%    fprintf('\nNot expected cycles (%d) :', length(notExpectedCyPtnList));
%    c = '';
%    for id = 1:length(notExpectedCyPtnList)
%       fprintf('%c %d_%d', c, notExpCyList(id), notExpPtnList(id))
%       c = ',';
%    end
%    fprintf('\n');
% end
% 
% % THE FOLLOWING CODE IS NOT USED: cycle number prediction cannot be done mainly
% % because profile #0 may or may not be a new cycle
% % % predict final cycle numbers (i.e. consider delayed cycles)
% % % 1- create the map of all possible cycles
% % cyclePatternList1 = cyclePatternList;
% % while (any(diff(cyclePatternList1(:, 1)) > 1))
% %    idMis = find(diff(cyclePatternList1(:, 1)) > 1, 1);
% %    startCy = cyclePatternList1(idMis, 1);
% %    stopCy = cyclePatternList1(idMis+1, 1);
% %    maxPattStopCy = max(cyclePatternList1(cyclePatternList1(:, 1) == stopCy, 2));
% %    cyclePatternList02 = nan((stopCy-startCy+1)*maxPattStopCy, 2);
% %    cpt = 1;
% %    for idC = startCy:stopCy
% %       for idP = 0:maxPattStopCy
% %          cyclePatternList02(cpt, 1) = idC;
% %          cyclePatternList02(cpt, 2) = idP;
% %          cpt = cpt + 1;
% %       end
% %    end
% %    cyclePatternList01 = cyclePatternList1(1:idMis, :);
% %    cyclePatternList03 = cyclePatternList1(idMis+1:end, :);
% %    cyclePatternList1 = cat(1, cyclePatternList01, cyclePatternList02);
% %    cyclePatternList1 = cat(1, cyclePatternList1, cyclePatternList03);
% %    cyclePatternListTmp = cyclePatternList1(:, 1)*10 + cyclePatternList1(:, 2);
% %    [~, idSort] = sort(cyclePatternListTmp);
% %    cyclePatternList1 = cyclePatternList1(idSort, :);
% %    cyclePatternList1 = unique(cyclePatternList1, 'rows');
% % end
% % cyclePatternList1 = cat(2, cyclePatternList1, nan(size(cyclePatternList1, 1), 1));
% % % 2- set the final cycle number
% % idFStart = find((cyclePatternList1(:, 1) == g_decArgo_firstCycleNumFloat) & ...
% %    (cyclePatternList1(:, 2) == 0));
% % if (~isempty(idFStart))
% %    cyclePatternList1(idFStart, 3) = 0;
% % else
% %    idFStart = find((cyclePatternList1(:, 1) == g_decArgo_firstCycleNumFloat) & ...
% %       (cyclePatternList1(:, 2) == 1));
% %    cyclePatternList1(idFStart, 3) = 1;
% % end
% % if (~isempty(idFStart))
% %    for idC = idFStart+1:size(cyclePatternList1, 1)
% %       if (cyclePatternList1(idC, 2) == 0)
% %          % if (cyclePatternList1(idC-1, 2) == 0)
% %          %    cyclePatternList1(idC, 3) = cyclePatternList1(idC-1, 3) + 1;
% %          % else
% %          cyclePatternList1(idC, 3) = cyclePatternList1(idC-1, 3);
% %          % end
% %       else
% %          cyclePatternList1(idC, 3) = cyclePatternList1(idC-1, 3) + 1;
% %       end
% %    end
% % end
% % % 3- update the map of received cycles
% % cyclePatternList = cat(2, cyclePatternList, nan(size(cyclePatternList, 1), 1));
% % for idC = 1:size(cyclePatternList, 1)
% %    idF = find((cyclePatternList1(:, 1) == cyclePatternList(idC, 1)) & ...
% %       (cyclePatternList1(:, 2) == cyclePatternList(idC, 2)));
% %    cyclePatternList(idC, 3) = cyclePatternList1(idF, 3);
% % end
% 
% return
