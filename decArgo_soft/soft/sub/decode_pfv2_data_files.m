% ------------------------------------------------------------------------------
% Decode float files.
%
% SYNTAX :
%  [o_floatData] = decode_pfv2_data_files(a_fileInfo, a_decoderId)
%
% INPUT PARAMETERS :
%   a_fileInfo  : float data files input information
%   a_decoderId : float decoder Id
%
% OUTPUT PARAMETERS :
%   o_floatData : float data information
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHORS  : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   09/02/2024 - RNU - creation
% ------------------------------------------------------------------------------
function [o_floatData] = decode_pfv2_data_files(a_fileInfo, a_decoderId)

% output parameters initialization
o_floatData = [];

% current float WMO number
global g_decArgo_floatNum;

% sensor Id list
global g_decArgo_pfv2SensorIdList;
g_decArgo_pfv2SensorIdList = [];


% add decoding data to file information
NB_LINES = size(a_fileInfo, 1)*6; % for RUDICS format where we can have one line for each of the 6 PHASEs
floatData = cat(2, ...
   cat(2, repmat({nan}, NB_LINES, 10), cell(NB_LINES, 1)), ...
   cell(NB_LINES, size(a_fileInfo, 2)));
floatFileList = a_fileInfo(:, 2);
cpt = 1;
for idFile = 1:length(floatFileList)

   fileName = floatFileList{idFile};

   if (any(strfind(fileName,'_selftest.hex')))
      fileTypeStr = 'SelfTest';
   elseif (any(strfind(fileName,'_setting.xml')))
      fileTypeStr = 'Config';
   elseif (any(strfind(fileName,'_SBD_cmd.txt')))
      fileTypeStr = 'Command';
   elseif (any(strfind(fileName,'_script.txt')))
      fileTypeStr = 'Command';
   elseif (any(strfind(fileName,'TEC')))
      fileTypeStr = 'Tech';
   elseif (any(strfind(fileName,'EOL')))
      fileTypeStr = 'Eol';
   else
      fileTypeStr = 'DataMeas';
   end

   switch (fileTypeStr)

      case {'SelfTest', 'Tech', 'Eol'}

         techData = decode_pfv2_tech_file(fileName, a_decoderId);

         % CSV output: techData = [fileType missionNum cycleNum {fileName} reportedDate {tabEvt} {nan} {nan} {nan} {nan} {tabEvtBis}];
         % NetCDF output: techData = [fileType missionNum cycleNum {fileName} reportedDate {tabTech} {tabTechTime} {tabTraj} {tabBuoy} {tabSpy} {tabTechBis}];

         if (~isempty(techData))
            floatData{cpt, 1} = techData{1}; % fileType
            floatData{cpt, 2} = techData{2}; % missionNum
            floatData{cpt, 3} = techData{3}; % cycleNum
            floatData{cpt, 4} = techData{4}; % fileName

            floatData{cpt, 5} = techData{6}; % tabTechEvt or tabTech
            floatData{cpt, 6} = techData{7}; % tabTechTime
            floatData{cpt, 7} = techData{8}; % tabTechTraj
            floatData{cpt, 8} = techData{9}; % tabTechBuoy
            floatData{cpt, 9} = techData{10}; % tabTechSpy

            floatData{cpt, 10} = techData{5}; % selfTestDate or cycleLastDate

            floatData{cpt, 11} = techData{11}; % tabTechBis (i.e. tech data but not for the current mission or cycle)
         else
            floatData{cpt, 1} = -1; % fileType
         end

         floatData(cpt, 12:end) = a_fileInfo(idFile, :);
         cpt = cpt + 1;

      case {'DataMeas'}

         measData = decode_pfv2_data_file(fileName, a_decoderId);

         % measData = [fileType missionNum cycleNum {fileName} sensorNum formatNum measData measLastDate];

         for idData = 1: size(measData, 1)
            measDataOne = measData(idData, :);
            if (~isempty(measData))
               floatData{cpt, 1} = measDataOne{1}; % fileType
               floatData{cpt, 2} = measDataOne{2}; % missionNum
               floatData{cpt, 3} = measDataOne{3}; % cycleNum
               floatData{cpt, 4} = measDataOne{4}; % fileName

               floatData{cpt, 5} = measDataOne{5}; % sensorNum
               floatData{cpt, 6} = measDataOne{6}; % formatNum
               floatData{cpt, 7} = measDataOne{7}; % measData

               floatData{cpt, 10} = measDataOne{8}; % measLastDate
            else
               floatData{cpt, 1} = -1; % fileType
            end

            floatData(cpt, 12:end) = a_fileInfo(idFile, :);
            cpt = cpt + 1;
         end

      case {'Config'}

         confData = decode_pfv2_config_file(fileName);

         % confData = [fileType missionNum cycleNum {fileName} settingDate {confLabels} {confValues}];

         if (~isempty(confData))
            floatData{cpt, 1} = confData{1}; % fileType
            floatData{cpt, 2} = confData{2}; % missionNum
            floatData{cpt, 3} = confData{3}; % cycleNum
            floatData{cpt, 4} = confData{4}; % fileName

            floatData{cpt, 5} = confData{6}; % confLabels
            floatData{cpt, 6} = confData{7}; % confValues

            floatData{cpt, 10} = confData{5}; % settingDate

            floatData(cpt, 12:end) = a_fileInfo(idFile, :);
            cpt = cpt + 1;
         end

      case {'Command'}
         % not used
         
         % fileType = 40;
         % floatData{cpt, 1} = fileType; % fileType
         % 
         % fileNameDate = datenum(fileName(1:12), 'yyyymmddHHMMSS') - g_decArgo_janFirst1950InMatlab;
         % floatData{cpt, 10} = fileNameDate; % date found in file name
         % 
         % floatData(cpt, 12:end) = a_fileInfo(idFile, :);
         % cpt = cpt + 1;

      otherwise
         fprintf('ERROR: Float #%d: File type (%s) not implemented yet for file %s\n', ...
            g_decArgo_floatNum, ...
            fileType, ...
            fileName);
         break
   end
end
floatData(cpt:end, :) = [];

% remove inconsistent data files
idDel = find([floatData{:, 1}] == -1);
floatData(idDel, :) = [];

% reassign delayed TECH data
idTechList = find(~cellfun(@isempty, floatData(:, 11)));
for idT = idTechList'
   techTab = floatData{idT, 11};
   missionNum = techTab{1};
   cycleNum = techTab{2};
   techStructTab = techTab{3};
   idF = find(([floatData{:, 1}] == floatData{idT, 1}) & ([floatData{:, 2}] == missionNum) & ([floatData{:, 3}] == cycleNum));
   if (~isempty(idF))
      floatData(idF, 5) = {[floatData{idF, 5} techStructTab]};
   else
      fprintf('WARNING: Float #%d: Cannot assign (yet) delayed TECH data to the correct mission (#%d) and cycle (#%d)\n', ...
         g_decArgo_floatNum, ...
         missionNum, ...
         cycleNum);
   end
end
floatData(:, 11) = [];

% in case new mission has been created at sea
missionList = [floatData{:, 2}];
missionList(isnan(missionList)) = [];
missionNum = unique(missionList);
if (length(missionNum) > 1)
   fprintf('ERROR: Float #%d: Multi mission data files received, not implemented yet\n', ...
      g_decArgo_floatNum);
   return
end

% in case some files have no date
if (any(isnan([floatData{:, 10}])))
   fprintf('ERROR: Float #%d: Some files are not dated - need to check why to improve the code\n', ...
      g_decArgo_floatNum);
end

% sort received files cycle (according to their associated date)
[~, idSort] = sort([floatData{:, 10}]);
floatData = floatData(idSort, :);

% set missionNum and cycleNum to configuration data
% the one of the previous TECH #2 or data file
confId = find([floatData{:, 1}] == 30);
refId = find(ismember([floatData{:, 1}], [12 20:25]));
for id = confId
   floatData{id, 2} = missionNum;
   idF = find([floatData{refId, 10}] <= floatData{id, 10}, 1, 'last');
   if (isempty(idF))
      floatData{id, 3} = 0;
   else
      floatData{id, 3} = floatData{refId(idF), 3};
   end
end

% set missionNum and cycleNum to selftest data
% the one + 1 of the previous TECH #2 or data file
selfTestId = find([floatData{:, 1}] == 10);
refId = find(ismember([floatData{:, 1}], [12 20:25]));
for id = selfTestId
   floatData{id, 2} = missionNum;
   idF = find([floatData{refId, 10}] <= floatData{id, 10}, 1, 'last');
   if (isempty(idF))
      floatData{id, 3} = 0;
   else
      floatData{id, 3} = floatData{refId(idF), 3} + 1;
   end
end

% manage known anomalies of the first Arvor PFV2 Deep prototype firmware
if (a_decoderId == 403)
   floatData = create_drift_data_403(floatData);
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% specific PFV2
if (g_decArgo_floatNum == 9999998)
   % desc2park sampled data of cycle #1 have been transmitted 5 times for CTD
   % data and 6 times for DO data
   idF1 = find(([floatData{:, 1}] == 20) & ([floatData{:, 3}] == 1));
   idF2 = find([floatData{idF1, 5}] == 4);
   idF = idF1(idF2);
   % CTD: 270 values transmitted 5 times
   floatData{idF, 7} = floatData{idF, 7}(1:270, :);
   idF2 = find([floatData{idF1, 5}] == 2);
   idF = idF1(idF2);
   % DO: 295 values transmitted 6 times
   floatData{idF, 7} = floatData{idF, 7}(1:295, :);
end
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% list of sensor Ids
idData = find(ismember([floatData{:, 1}], [20:25]));
g_decArgo_pfv2SensorIdList = unique([floatData{idData, 5}]);

o_floatData = floatData;

return

% ------------------------------------------------------------------------------
% Create drift phase (park drift, deep park drift and surface drift) data
% (because all the sampled measurements are assigned to ascend and descend
% profiles).
%
% SYNTAX :
%  [o_floatData] = create_drift_data_403(a_floatData)
%
% INPUT PARAMETERS :
%   a_floatData : input float data information
%
% OUTPUT PARAMETERS :
%   o_floatData : output float data information
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHORS  : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   01/15/2026 - RNU - creation
% ------------------------------------------------------------------------------
function [o_floatData] = create_drift_data_403(a_floatData)

% output parameters initialization
o_floatData = [];

% current float WMO number
global g_decArgo_floatNum;


% collect list of cycles with data measurements
idData = find(ismember([a_floatData{:, 1}], 20:25));
cyNumList = unique([a_floatData{idData, 3}]);
floatDataNewTab = [];
for cyNumId = 1:length(cyNumList)

   cyNum = cyNumList(cyNumId);

   % get the number of data sampled for each phase and sensor
   nbMeasTab = get_expected_number_of_samples_pfv2(cyNum, a_floatData);
   if (isnan(nbMeasTab))
      fprintf('ERROR: Float #%d Cycle#%d: TECH #2 message not received - unable to create drift data\n', ...
         g_decArgo_floatNum, cyNum);
      continue
   end

   % process descending measurements
   idDataDescCycle = find(([a_floatData{:, 3}] == cyNum) & ismember([a_floatData{:, 1}], 20:23));
   sensorNumList = unique([a_floatData{idDataDescCycle, 5}], 'stable');
   for sensorNum = sensorNumList
      idDataDesc = find([a_floatData{idDataDescCycle, 5}] == sensorNum);
      data = [];
      for idL = idDataDesc
         data = cat(1, data, a_floatData{idDataDescCycle(idL), 7});
      end

      idF = find(nbMeasTab(:, end) == sensorNum);
      if (isempty(idF))
         fprintf('ERROR: Float #%d Cycle#%d: Inconsistent data - unable to create drift data\n', ...
            g_decArgo_floatNum, cyNum);
         continue
      end
      nbMeas = nbMeasTab(idF, 1:end-1);
      if (sum(nbMeas(1:4)) ~= size(data, 1))
         fprintf('ERROR: Float #%d Cycle#%d: Inconsistent data - unable to create drift data\n', ...
            g_decArgo_floatNum, cyNum);
         continue
      end

      % split data according to expected numbers
      cpt = 1;
      for idPhase = 0:3
         if (nbMeas(idPhase+1) ~= 0)
            floatDataNew = a_floatData(idDataDescCycle(idDataDesc(1)), :);
            floatDataNew{1} = idPhase + 20;
            dataNew = data(cpt:cpt+nbMeas(idPhase+1)-1, :);
            cpt = cpt+nbMeas(idPhase+1);
            floatDataNew{7} = dataNew;

            floatDataNewTab = [floatDataNewTab; ...
               {nan {idDataDescCycle(idDataDesc)} floatDataNew}];
         end
      end
   end

   % process ascending measurements
   idDataDescCycle = find(([a_floatData{:, 3}] == cyNum) & ismember([a_floatData{:, 1}], 24:25));
   sensorNumList = unique([a_floatData{idDataDescCycle, 5}], 'stable');
   for sensorNum = sensorNumList
      idDataDesc = find([a_floatData{idDataDescCycle, 5}] == sensorNum);
      data = [];
      for idL = idDataDesc
         data = cat(1, data, a_floatData{idDataDescCycle(idL), 7});
      end

      idF = find(nbMeasTab(:, end) == sensorNum);
      if (isempty(idF))
         fprintf('ERROR: Float #%d Cycle#%d: Inconsistent data - unable to create drift data\n', ...
            g_decArgo_floatNum, cyNum);
         continue
      end
      nbMeas = nbMeasTab(idF, 1:end-1);
      if (sum(nbMeas(5:6)) ~= size(data, 1))
         fprintf('ERROR: Float #%d Cycle#%d: Inconsistent data - unable to create drift data\n', ...
            g_decArgo_floatNum, cyNum);
         continue
      end

      % split data according to expected numbers
      cpt = 1;
      for idPhase = 4:5
         if (nbMeas(idPhase+1) ~= 0)
            floatDataNew = a_floatData(idDataDescCycle(idDataDesc(1)), :);
            floatDataNew{1} = idPhase + 20;
            dataNew = data(cpt:cpt+nbMeas(idPhase+1)-1, :);
            cpt = cpt+nbMeas(idPhase+1);
            floatDataNew{7} = dataNew;

            floatDataNewTab = [floatDataNewTab; ...
               {nan {idDataDescCycle(idDataDesc)} floatDataNew}];
         end
      end
   end

   % % process descending measurements
   % idDataDesc = find(([a_floatData{:, 3}] == cyNum) & ismember([a_floatData{:, 1}], 20:23));
   % for idL = idDataDesc
   %    floatData = a_floatData(idL, :);
   %    sensorNum = floatData{5};
   %    data = floatData{7};
   % 
   %    idF = find(nbMeasTab(:, end) == sensorNum);
   %    if (isempty(idF))
   %       fprintf('ERROR: Float #%d Cycle#%d: Inconsistent data - unable to create drift data\n', ...
   %          g_decArgo_floatNum, cyNum);
   %       continue
   %    end
   %    nbMeas = nbMeasTab(idF, 1:end-1);
   %    if (sum(nbMeas(1:4)) ~= size(data, 1))
   %       fprintf('ERROR: Float #%d Cycle#%d: Inconsistent data - unable to create drift data\n', ...
   %          g_decArgo_floatNum, cyNum);
   %       continue
   %    end
   % 
   %    % split data according to expected numbers
   %    cpt = 1;
   %    for idPhase = 0:3
   %       if (nbMeas(idPhase+1) ~= 0)
   %          floatDataNew = a_floatData(idL, :);
   %          floatDataNew{1} = idPhase + 20;
   %          dataNew = data(cpt:cpt+nbMeas(idPhase+1)-1, :);
   %          cpt = cpt+nbMeas(idPhase+1);
   %          floatDataNew{7} = dataNew;
   % 
   %          floatDataNewTab = [floatDataNewTab; ...
   %             {idL {floatDataNew}}];
   %       end
   %    end
   % end
   % 
   % % process ascending measurements
   % idDataDesc = find(([a_floatData{:, 3}] == cyNum) & ismember([a_floatData{:, 1}], 24:25));
   % for idL = idDataDesc
   %    floatData = a_floatData(idL, :);
   %    sensorNum = floatData{5};
   %    data = floatData{7};
   % 
   %    idF = find(nbMeasTab(:, end) == sensorNum);
   %    if (isempty(idF))
   %       fprintf('ERROR: Float #%d Cycle#%d: Inconsistent data - unable to create drift data\n', ...
   %          g_decArgo_floatNum, cyNum);
   %       continue
   %    end
   %    nbMeas = nbMeasTab(idF, 1:end-1);
   %    if (sum(nbMeas(5:6)) ~= size(data, 1))
   %       fprintf('ERROR: Float #%d Cycle#%d: Inconsistent data - unable to create drift data\n', ...
   %          g_decArgo_floatNum, cyNum);
   %       continue
   %    end
   % 
   %    % split data according to expected numbers
   %    cpt = 1;
   %    for idPhase = 4:5
   %       if (nbMeas(idPhase+1) ~= 0)
   %          floatDataNew = a_floatData(idL, :);
   %          floatDataNew{1} = idPhase + 20;
   %          dataNew = data(cpt:cpt+nbMeas(idPhase+1)-1, :);
   %          cpt = cpt+nbMeas(idPhase+1);
   %          floatDataNew{7} = dataNew;
   % 
   %          floatDataNewTab = [floatDataNewTab; ...
   %             {idL {floatDataNew}}];
   %       end
   %    end
   % end
end

% check consistency
id1 = 1;
while (id1 <= size(floatDataNewTab, 1))
   delList1 = floatDataNewTab{id1, 2}{:};
   if (length(delList1) > 1)
      for id2 = id1+1:id1+length(delList1)-1
         delList2 = floatDataNewTab{id2, 2}{:};
         if ~((length(delList2) == length(delList1)) && ...
               (sum(delList2 == delList1) == length(delList1)))
            fprintf('ERROR: Float #%d: Inconsistent data - unable to create drift data\n', ...
               g_decArgo_floatNum);
            o_floatData = a_floatData;
            return
         end
      end
      for id3 = id1:id1+length(delList1)-1
         floatDataNewTab{id3, 1} = delList1(id3-id1+1);
      end
      id1 = id1 + length(delList1);
   else
      floatDataNewTab{id1, 1} = delList1;
      id1 = id1 + 1;
   end
end

% insert split data in output float data
if (~isempty(floatDataNewTab))
   insertId = [floatDataNewTab{:, 1}];
   nbLines = size(a_floatData, 1) + size(floatDataNewTab, 1) - length(unique(insertId));
   o_floatData = cell(nbLines, size(a_floatData, 2));
   cpt = 1;
   for idL = 1:size(a_floatData, 1)
      idF = find(insertId == idL);
      if (isempty(idF))
         o_floatData(cpt, :) = a_floatData(idL, :);
         cpt = cpt + 1;
      else
         for id = idF
            o_floatData(cpt, :) = {floatDataNewTab{id, 3}{:}};
            cpt = cpt + 1;
         end
      end
   end
end

return
