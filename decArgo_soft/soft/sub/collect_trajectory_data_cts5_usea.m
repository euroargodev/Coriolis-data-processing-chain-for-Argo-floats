% ------------------------------------------------------------------------------
% Collect trajectory data for CST5-USEA floats.
%
% SYNTAX :
%  [o_tabTrajIndex, o_tabTrajData] = collect_trajectory_data_cts5_usea( ...
%    a_tabProfiles, a_tabDrift, a_tabDesc2Prof, a_tabDeepDrift, a_tabSurf, a_tabTech, a_subSurfaceMeas)
%
% INPUT PARAMETERS :
%   a_tabProfiles    : profile data
%   a_tabDrift       : drift measurement data
%   a_tabDesc2Prof   : descent 2 prof measurement data
%   a_tabDeepDrift   : deep drift measurement data
%   a_tabSurf        : surface measurement data
%   a_tabTech        : float technical data
%   a_subSurfaceMeas : unique sub surface measurement
%
% OUTPUT PARAMETERS :
%   o_tabTrajIndex : collected trajectory index information
%   o_tabTrajData  : collected trajectory data
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   09/22/2020 - RNU - creation
% ------------------------------------------------------------------------------
function [o_tabTrajIndex, o_tabTrajData] = collect_trajectory_data_cts5_usea( ...
   a_tabProfiles, a_tabDrift, a_tabDesc2Prof, a_tabDeepDrift, a_tabSurf, a_tabTech, a_subSurfaceMeas)

% output parameters initialization
o_tabTrajIndex = [];
o_tabTrajData = [];

% cycle phases
global g_decArgo_phaseSatTrans;
global g_decArgo_phaseEndOfLife;

% global measurement codes
global g_MC_DescProf;
global g_MC_DescProfDeepestBin;
global g_MC_DriftAtPark;
global g_MC_Desc2Prof;
global g_MC_DriftAtProf;
global g_MC_AscProfDeepestBin;
global g_MC_AscProf;
global g_MC_LastAscPumpedCtd;
global g_MC_InAirSeriesOfMeasPartOfSurfaceSequenceRelativeToTST;

% current float WMO number
global g_decArgo_floatNum;

% current cycle number
global g_decArgo_cycleNum;

% current cycle and pattern number
global g_decArgo_cycleNumFloat;
global g_decArgo_patternNumFloat;

% decoded event data
global g_decArgo_eventDataTraj;


COMPARISON_FLAG = 0;

% array to store traj data from APMT technical data and from event data
NB_LINES = 10000;
tabTrajIndexAll = nan(NB_LINES, 4);
tabTrajDataAll = cell(NB_LINES, 1);
lineNum = 1;

% retrieve trajectory information from APMT technical data
for idPack = 1:size(a_tabTech, 1)
   
   cycleNumber = a_tabTech{idPack, 1};
   profileNumber = a_tabTech{idPack, 2};
   phaseNumber = a_tabTech{idPack, 3};
   techData = a_tabTech{idPack, 4};

   groupList = cell2mat(techData)';
   groupList = [groupList.group];
   uGroupList = unique(groupList(find(groupList > 0)));
   for idG = 1:length(uGroupList)
      idF = find(groupList == uGroupList(idG));
      tabTrajIndexAll(lineNum, :) = [techData{idF(1)}.measCode cycleNumber profileNumber phaseNumber];
      tabTrajDataAll(lineNum) = {techData(idF)};
      lineNum = lineNum + 1;
      if (lineNum > size(tabTrajIndexAll, 1))
         tabTrajIndexAll = cat(1, tabTrajIndexAll, nan(NB_LINES, 4));
         tabTrajDataAll = cat(1, tabTrajDataAll, cell(NB_LINES, 1));
      end
   end
   idF = find(groupList == 0);
   for idG = idF
      tabTrajIndexAll(lineNum, :) = [techData{idG}.measCode cycleNumber profileNumber phaseNumber];
      tabTrajDataAll(lineNum) = {techData(idG)};
      lineNum = lineNum + 1;
      if (lineNum > size(tabTrajIndexAll, 1))
         tabTrajIndexAll = cat(1, tabTrajIndexAll, nan(NB_LINES, 4));
         tabTrajDataAll = cat(1, tabTrajDataAll, cell(NB_LINES, 1));
      end
   end
end

% retrieve trajectory information from event data
if (~isempty(g_decArgo_eventDataTraj))
   
   groupList = cell2mat(g_decArgo_eventDataTraj)';
   groupList = [groupList.group];
   uGroupList = unique(groupList(find(groupList > 0)));
   for idG = 1:length(uGroupList)
      idF = find(groupList == uGroupList(idG));
      tabTrajIndexAll(lineNum, :) = [g_decArgo_eventDataTraj{idF(1)}.measCode g_decArgo_eventDataTraj{idF(1)}.cycleNumber g_decArgo_eventDataTraj{idF(1)}.patternNumber -1];
      tabTrajDataAll(lineNum) = {g_decArgo_eventDataTraj(idF)};
      lineNum = lineNum + 1;
      if (lineNum > size(tabTrajIndexAll, 1))
         tabTrajIndexAll = cat(1, tabTrajIndexAll, nan(NB_LINES, 4));
         tabTrajDataAll = cat(1, tabTrajDataAll, cell(NB_LINES, 1));
      end
   end
   idF = find(groupList == 0);
   for idG = idF
      tabTrajIndexAll(lineNum, :) = [g_decArgo_eventDataTraj{idG}.measCode g_decArgo_eventDataTraj{idG}.cycleNumber g_decArgo_eventDataTraj{idG}.patternNumber -1];
      tabTrajDataAll(lineNum) = {g_decArgo_eventDataTraj(idG)};
      lineNum = lineNum + 1;
      if (lineNum > size(tabTrajIndexAll, 1))
         tabTrajIndexAll = cat(1, tabTrajIndexAll, nan(NB_LINES, 4));
         tabTrajDataAll = cat(1, tabTrajDataAll, cell(NB_LINES, 1));
      end
   end
end
tabTrajIndexAll(lineNum:end, :) = [];
tabTrajDataAll(lineNum:end, :) = [];

if (~isempty(tabTrajIndexAll))
   
   % merge Tech and Event traj information
   idToDel = [];
   idFTraj = find(tabTrajIndexAll(:, 4) ~= -1);
   idFEvt = find(tabTrajIndexAll(:, 4) == -1);
   uEvtTrajMeasCode = unique(tabTrajIndexAll(idFEvt, 1));
   for idTrajMeasCode = 1:length(uEvtTrajMeasCode)
      idT = find(tabTrajIndexAll(idFTraj, 1) == uEvtTrajMeasCode(idTrajMeasCode));
      idE = find(tabTrajIndexAll(idFEvt, 1) == uEvtTrajMeasCode(idTrajMeasCode));
      if (~isempty(idT) && ~isempty(idE))
         idT = idFTraj(idT);
         idE = idFEvt(idE);
         
         if (COMPARISON_FLAG == 1)
            
            % possible parameters for traj data coming from Tech information:
            % JULD, LATITUDE, LONGITUDE, PRES, TEMP
            valTrajJuld = [];
            valTrajJuldAdj = [];
            valTrajLat = [];
            valTrajLon = [];
            valTrajPres = [];
            valTrajTemp = [];
            dataTraj = tabTrajDataAll{idT};
            for id = 1:length(dataTraj)
               data = dataTraj{id};
               switch (data.paramName)
                  case 'JULD'
                     valTrajJuld = julian_2_gregorian_dec_argo(data.value);
                     valTrajJuldAdj = julian_2_gregorian_dec_argo(data.valueAdj);
                  case 'LATITUDE'
                     valTrajLat = sprintf('%.5f', data.value);
                  case 'LONGITUDE'
                     valTrajLon = sprintf('%.5f', data.value);
                  case 'PRES'
                     valTrajPres = sprintf('%.2f', data.value);
                  case 'TEMP'
                     valTrajTemp = sprintf('%.1f', data.value);
               end
            end
            valEvtJuld = [];
            valEvtJuldAdj = [];
            valEvtLat = [];
            valEvtLon = [];
            valEvtPres = [];
            valEvtTemp = [];
            dataEvt = tabTrajDataAll{idE};
            for id = 1:length(dataEvt)
               data = dataEvt{id};
               switch (data.paramName)
                  case 'JULD'
                     valEvtJuld = julian_2_gregorian_dec_argo(data.value);
                     valEvtJuldAdj = julian_2_gregorian_dec_argo(data.valueAdj);
                  case 'LATITUDE'
                     valEvtLat = sprintf('%.5f', data.value);
                  case 'LONGITUDE'
                     valEvtLon = sprintf('%.5f', data.value);
                  case 'PRES'
                     valEvtPres = sprintf('%.2f', data.value);
                  case 'TEMP'
                     valEvtTemp = sprintf('%.1f', data.value);
               end
            end
            
            valJuldDiffer = 0;
            valJuldAdjDiffer = 0;
            valLatDiffer = 0;
            valLonDiffer = 0;
            valPresDiffer = 0;
            valTempDiffer = 0;
            if (~isempty(valTrajJuld) && ~isempty(valEvtJuld))
               if (~strcmp(valTrajJuld, valEvtJuld))
                  valJuldDiffer = 1;
               end
            end
            if (~isempty(valTrajJuldAdj) && ~isempty(valEvtJuldAdj))
               if (~strcmp(valTrajJuldAdj, valEvtJuldAdj))
                  valJuldAdjDiffer = 1;
               end
            end
            if (~isempty(valTrajLat) && ~isempty(valEvtLat))
               if (~strcmp(valTrajLat, valEvtLat))
                  valLatDiffer = 1;
               end
            end
            if (~isempty(valTrajLon) && ~isempty(valEvtLon))
               if (~strcmp(valTrajLon, valEvtLon))
                  valLonDiffer = 1;
               end
            end
            if (~isempty(valTrajPres) && ~isempty(valEvtPres))
               if (~strcmp(valTrajPres, valEvtPres))
                  valPresDiffer = 1;
               end
            end
            if (~isempty(valTrajTemp) && ~isempty(valEvtTemp))
               if (~strcmp(valTrajTemp, valEvtTemp))
                  valTempDiffer = 1;
               end
            end
            differ = valJuldDiffer+valJuldAdjDiffer+valLatDiffer+valLonDiffer+valPresDiffer+valTempDiffer;
            if (differ ~= 0)
               for id = 1:differ
                  if (valJuldDiffer ~= 0)
                     paramName = 'JULD';
                     valJuldDiffer = 0;
                     valTraj = valTrajJuld;
                     valEvt = valEvtJuld;
                  elseif (valJuldAdjDiffer ~= 0)
                     paramName = 'JULD';
                     valJuldAdjDiffer = 0;
                     valTraj = valTrajJuldAdj;
                     valEvt = valEvtJuldAdj;
                  elseif (valLatDiffer ~= 0)
                     paramName = 'LATITUDE';
                     valLatDiffer = 0;
                     valTraj = valTrajLat;
                     valEvt = valEvtLat;
                  elseif (valLonDiffer ~= 0)
                     paramName = 'LONGITUDE';
                     valLonDiffer = 0;
                     valTraj = valTrajLon;
                     valEvt = valEvtLon;
                  elseif (valPresDiffer ~= 0)
                     paramName = 'PRES';
                     valPresDiffer = 0;
                     valTraj = valTrajPres;
                     valEvt = valEvtPres;
                  elseif (valTempDiffer ~= 0)
                     paramName = 'TEMP';
                     valTempDiffer = 0;
                     valTraj = valTrajTemp;
                     valEvt = valEvtTemp;
                  end
                  
                  fprintf('WARNING: Float #%d Cycle #%d: (Cy,Ptn)=(%d,%d): Traj (from tech) and Event data differ for meas code %d and param ''%s'': traj=''%s'' and evt=''%s'' - using the Evt one\n', ...
                     g_decArgo_floatNum, ...
                     g_decArgo_cycleNum, ...
                     g_decArgo_cycleNumFloat, ...
                     g_decArgo_patternNumFloat, ...
                     uEvtTrajMeasCode(idTrajMeasCode), paramName, valTraj, valEvt);
               end
            end
         end
         idToDel = [idToDel; idT];
      end
   end
   tabTrajIndexAll(idToDel, :) = [];
   % fill unknown phase numbers
   if (any(tabTrajIndexAll(:, 4) == g_decArgo_phaseEndOfLife))
      % since EOL data could be received with tech file (g_decArgo_phaseSatTrans
      % phase)
      phase = g_decArgo_phaseEndOfLife;
   else
      phase = unique(tabTrajIndexAll(find(tabTrajIndexAll(:, 4) ~= -1), 4));
   end
   if (isempty(phase))
      phase = g_decArgo_phaseSatTrans;
   end
   tabTrajIndexAll(find(tabTrajIndexAll(:, 4) == -1), 4) = phase;
   tabTrajDataAll(idToDel) = [];
end

o_tabTrajIndex = tabTrajIndexAll;
o_tabTrajData = tabTrajDataAll;

% fill value for JULD parameter
paramJuld = get_netcdf_param_attributes('JULD');

% retrieve dated measurements
for idProf = 1:length(a_tabProfiles)
   
   profile = a_tabProfiles(idProf);
   
   if (profile.direction == 'A')
      measCode = g_MC_AscProf;
   else
      measCode = g_MC_DescProf;
   end
   
   datedMeasStruct = get_dated_meas_init_struct(profile.cycleNumber, ...
      profile.profileNumber, profile.phaseNumber);
   
   datedMeasStruct.paramList = profile.paramList;
   datedMeasStruct.paramNumberWithSubLevels = profile.paramNumberWithSubLevels;
   datedMeasStruct.paramNumberOfSubLevels = profile.paramNumberOfSubLevels;
   datedMeasStruct.paramQcNumberWithSubLevels = profile.paramQcNumberWithSubLevels;
   datedMeasStruct.paramQcNumberOfSubLevels = profile.paramQcNumberOfSubLevels;
   datedMeasStruct.dateList = profile.dateList;
   
   dates = profile.dates;
   idDated = find(dates ~= paramJuld.fillValue);
   
   datedMeasStruct.dates = profile.dates(idDated);
   datedMeasStruct.datesAdj = profile.datesAdj(idDated);
   datedMeasStruct.data = profile.data(idDated, :);
   if (~isempty(profile.ptsForDoxy))
      datedMeasStruct.ptsForDoxy = profile.ptsForDoxy(idDated, :);
   end
   datedMeasStruct.sensorNumber = profile.sensorNumber;
   datedMeasStruct.profNumForReport = profile.profNumForReport;

   o_tabTrajIndex = [o_tabTrajIndex;
      measCode  profile.cycleNumber profile.profileNumber profile.phaseNumber];
   o_tabTrajData = [o_tabTrajData; {{datedMeasStruct}}];
end

for idDrift = 1:length(a_tabDrift)
   
   drift = a_tabDrift(idDrift);
   
   datedMeasStruct = get_dated_meas_init_struct(drift.cycleNumber, ...
      drift.profileNumber, drift.phaseNumber);
   
   datedMeasStruct.paramList = drift.paramList;
   datedMeasStruct.paramDataMode = drift.paramDataMode;
   datedMeasStruct.paramNumberWithSubLevels = drift.paramNumberWithSubLevels;
   datedMeasStruct.paramNumberOfSubLevels = drift.paramNumberOfSubLevels;
   datedMeasStruct.paramQcNumberWithSubLevels = drift.paramQcNumberWithSubLevels;
   datedMeasStruct.paramQcNumberOfSubLevels = drift.paramQcNumberOfSubLevels;
   datedMeasStruct.dateList = drift.dateList;
   datedMeasStruct.dates = drift.dates;
   datedMeasStruct.datesAdj = drift.datesAdj;
   datedMeasStruct.data = drift.data;
   datedMeasStruct.dataAdj = drift.dataAdj;
   datedMeasStruct.ptsForDoxy = drift.ptsForDoxy;
   datedMeasStruct.sensorNumber = drift.sensorNumber;
   
   o_tabTrajIndex = [o_tabTrajIndex;
      g_MC_DriftAtPark  drift.cycleNumber drift.profileNumber drift.phaseNumber];
   o_tabTrajData = [o_tabTrajData; {{datedMeasStruct}}];
end

for idDesc2P = 1:length(a_tabDesc2Prof)
   
   desc2P = a_tabDesc2Prof(idDesc2P);
   
   datedMeasStruct = get_dated_meas_init_struct(desc2P.cycleNumber, ...
      desc2P.profileNumber, desc2P.phaseNumber);
   
   datedMeasStruct.paramList = desc2P.paramList;
   datedMeasStruct.paramDataMode = desc2P.paramDataMode;
   datedMeasStruct.paramNumberWithSubLevels = desc2P.paramNumberWithSubLevels;
   datedMeasStruct.paramNumberOfSubLevels = desc2P.paramNumberOfSubLevels;
   datedMeasStruct.paramQcNumberWithSubLevels = desc2P.paramQcNumberWithSubLevels;
   datedMeasStruct.paramQcNumberOfSubLevels = desc2P.paramQcNumberOfSubLevels;
   datedMeasStruct.dateList = desc2P.dateList;
   datedMeasStruct.dates = desc2P.dates;
   datedMeasStruct.datesAdj = desc2P.datesAdj;
   datedMeasStruct.data = desc2P.data;
   datedMeasStruct.dataAdj = desc2P.dataAdj;
   datedMeasStruct.ptsForDoxy = desc2P.ptsForDoxy;
   datedMeasStruct.sensorNumber = desc2P.sensorNumber;
   
   o_tabTrajIndex = [o_tabTrajIndex;
      g_MC_Desc2Prof  desc2P.cycleNumber desc2P.profileNumber desc2P.phaseNumber];
   o_tabTrajData = [o_tabTrajData; {{datedMeasStruct}}];
end

for idDrift = 1:length(a_tabDeepDrift)
   
   drift = a_tabDeepDrift(idDrift);
   
   datedMeasStruct = get_dated_meas_init_struct(drift.cycleNumber, ...
      drift.profileNumber, drift.phaseNumber);
   
   datedMeasStruct.paramList = drift.paramList;
   datedMeasStruct.paramDataMode = drift.paramDataMode;
   datedMeasStruct.paramNumberWithSubLevels = drift.paramNumberWithSubLevels;
   datedMeasStruct.paramNumberOfSubLevels = drift.paramNumberOfSubLevels;
   datedMeasStruct.paramQcNumberWithSubLevels = drift.paramQcNumberWithSubLevels;
   datedMeasStruct.paramQcNumberOfSubLevels = drift.paramQcNumberOfSubLevels;
   datedMeasStruct.dateList = drift.dateList;
   datedMeasStruct.dates = drift.dates;
   datedMeasStruct.datesAdj = drift.datesAdj;
   datedMeasStruct.data = drift.data;
   datedMeasStruct.dataAdj = drift.dataAdj;
   datedMeasStruct.ptsForDoxy = drift.ptsForDoxy;
   datedMeasStruct.sensorNumber = drift.sensorNumber;
   
   o_tabTrajIndex = [o_tabTrajIndex;
      g_MC_DriftAtProf  drift.cycleNumber drift.profileNumber drift.phaseNumber];
   o_tabTrajData = [o_tabTrajData; {{datedMeasStruct}}];
end

% compute deepest bin of each profile
profInfo = [];
for idProf = 1:length(a_tabProfiles)
   
   profile = a_tabProfiles(idProf);
   
   [~, idPres, ~] = get_param_data_index(profile, 'PRES');
   if (~isempty(idPres))           
      direction = 2;
      if (profile.direction == 'D')
         direction = 1;
      end
      
      pres = profile.data(:, idPres);
      [~, idMax] = max(pres);
      
      profInfo = [profInfo;
         profile.cycleNumber profile.profileNumber direction max(pres) idMax idProf profile.profNumForReport];
   end
end

if (~isempty(profInfo))
   cycleProfDirList = unique(profInfo(:, 1:3), 'rows');
   for idCyPrDir = 1:size(cycleProfDirList, 1)
      cyNum = cycleProfDirList(idCyPrDir, 1);
      profNum = cycleProfDirList(idCyPrDir, 2);
      dirNum = cycleProfDirList(idCyPrDir, 3);
      
      if (dirNum == 2)
         measCode = g_MC_AscProfDeepestBin;
      else
         measCode = g_MC_DescProfDeepestBin;
      end
      
      idProf = find((profInfo(:, 1) == cyNum) & ...
         (profInfo(:, 2) == profNum) & ...
         (profInfo(:, 3) == dirNum));
      if (~isempty(idProf))
         [~, idMax] = max(profInfo(idProf, 4));
         idProfMax = idProf(idMax);
         
         profile = a_tabProfiles(profInfo(idProfMax, 6));

         datedMeasStruct = get_dated_meas_init_struct(cyNum, ...
            profNum, profile.phaseNumber);

         datedMeasStruct.paramList = profile.paramList;
         datedMeasStruct.paramNumberWithSubLevels = profile.paramNumberWithSubLevels;
         datedMeasStruct.paramNumberOfSubLevels = profile.paramNumberOfSubLevels;
         datedMeasStruct.paramQcNumberWithSubLevels = profile.paramQcNumberWithSubLevels;
         datedMeasStruct.paramQcNumberOfSubLevels = profile.paramQcNumberOfSubLevels;
         datedMeasStruct.dateList = profile.dateList;
         datedMeasStruct.dates = profile.dates(profInfo(idProfMax, 5));
         datedMeasStruct.datesAdj = profile.datesAdj(profInfo(idProfMax, 5));
         datedMeasStruct.data = profile.data(profInfo(idProfMax, 5), :);
         if (~isempty(profile.ptsForDoxy))
            datedMeasStruct.ptsForDoxy = profile.ptsForDoxy(profInfo(idProfMax, 5), :);
         end
         datedMeasStruct.sensorNumber = profile.sensorNumber;
         datedMeasStruct.profNumForReport = profInfo(idProfMax, 7);

         o_tabTrajIndex = [o_tabTrajIndex;
            measCode cyNum profNum profile.phaseNumber];
         o_tabTrajData = [o_tabTrajData; {{datedMeasStruct}}];
      end
   end
end

% retrieve subsurface measurement
if (~isempty(a_subSurfaceMeas))
   
   subSurfMeas = get_sub_surface_meas_init_struct(g_decArgo_cycleNumFloat, ...
      g_decArgo_patternNumFloat);
   
   subSurfMeas.juld = a_subSurfaceMeas(1);
   subSurfMeas.juldAdj = adjust_time_cts5(subSurfMeas.juld);
   subSurfMeas.pres = a_subSurfaceMeas(2);
   subSurfMeas.temp = a_subSurfaceMeas(3);
   subSurfMeas.psal = a_subSurfaceMeas(4);
   
   o_tabTrajIndex = [o_tabTrajIndex;
      g_MC_LastAscPumpedCtd g_decArgo_cycleNumFloat g_decArgo_patternNumFloat -1];
   o_tabTrajData = [o_tabTrajData; {{subSurfMeas}}];
end

% IN AIR measurements
for idSurf = 1:length(a_tabSurf)
   
   surf = a_tabSurf(idSurf);
   
   surfMeasStruct = get_dated_meas_init_struct(surf.cycleNumber, ...
      surf.profileNumber, surf.phaseNumber);

   surfMeasStruct.paramList = surf.paramList;
   surfMeasStruct.paramNumberWithSubLevels = surf.paramNumberWithSubLevels;
   surfMeasStruct.paramNumberOfSubLevels = surf.paramNumberOfSubLevels;
   surfMeasStruct.paramQcNumberWithSubLevels = surf.paramQcNumberWithSubLevels;
   surfMeasStruct.paramQcNumberOfSubLevels = surf.paramQcNumberOfSubLevels;
   surfMeasStruct.dateList = surf.dateList;
   surfMeasStruct.dates = surf.dates;
   surfMeasStruct.datesAdj = surf.datesAdj;
   surfMeasStruct.data = surf.data;
   surfMeasStruct.ptsForDoxy = surf.ptsForDoxy;
   surfMeasStruct.sensorNumber = surf.sensorNumber;
   
   o_tabTrajIndex = [o_tabTrajIndex;
      g_MC_InAirSeriesOfMeasPartOfSurfaceSequenceRelativeToTST  surf.cycleNumber surf.profileNumber surf.phaseNumber];
   o_tabTrajData = [o_tabTrajData; {{surfMeasStruct}}];
end

return

% ------------------------------------------------------------------------------
% Get the basic structure to store unique sub surface measurement.
%
% SYNTAX :
%  [o_subSurfaceMeasStruct] = get_sub_surface_meas_init_struct(a_cycleNum, a_profNum)
%
% INPUT PARAMETERS :
%   a_cycleNum : cycle number
%   a_profNum  : profile number
%
% OUTPUT PARAMETERS :
%   o_subSurfaceMeasStruct : initialized structure
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   09/22/2020 - RNU - creation
% ------------------------------------------------------------------------------
function [o_subSurfaceMeasStruct] = get_sub_surface_meas_init_struct(a_cycleNum, a_profNum)

% output parameters initialization
o_subSurfaceMeasStruct = struct( ...
   'cycleNumber', a_cycleNum, ...
   'profileNumber', a_profNum, ...
   'juld', '', ...
   'juldAdj', '', ...
   'pres', '', ...
   'temp', '', ...
   'psal', '');

return
