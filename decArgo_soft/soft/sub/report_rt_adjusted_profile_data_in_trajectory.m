% ------------------------------------------------------------------------------
% Report in trajectory data the RT adjustments done in profile data.
%
% SYNTAX :
%  [o_tabTrajNMeas, o_tabTrajNCycle] = ...
%    report_rt_adjusted_profile_data_in_trajectory( ...
%    a_tabTrajNMeas, a_tabTrajNCycle, a_tabProfiles, a_decoderId)
%
% INPUT PARAMETERS :
%   a_tabTrajNMeas  : input N_MEASUREMENT trajectory data
%   a_tabTrajNCycle : input N_CYCLE trajectory data
%   a_tabProfiles   : input profile structures
%   a_decoderId     : float decoder Id
%
% OUTPUT PARAMETERS :
%   o_tabTrajNMeas  : output N_MEASUREMENT trajectory data
%   o_tabTrajNCycle : output N_CYCLE trajectory data
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   06/28/2021 - RNU - creation
% ------------------------------------------------------------------------------
function [o_tabTrajNMeas, o_tabTrajNCycle] = ...
   report_rt_adjusted_profile_data_in_trajectory( ...
   a_tabTrajNMeas, a_tabTrajNCycle, a_tabProfiles, a_decoderId)

% output parameters initialization
o_tabTrajNMeas = a_tabTrajNMeas;
o_tabTrajNCycle = a_tabTrajNCycle;

% lists of managed decoders
global g_decArgo_decoderIdListNke;
global g_decArgo_decoderIdListNova;
global g_decArgo_decoderIdListProfWithDatedLev;

% global measurement codes
global g_MC_DescProf;
global g_MC_DescProfDeepestBin;
global g_MC_AscProfDeepestBin;
global g_MC_AscProf;


for idProf = 1:length(a_tabProfiles)
   profile = a_tabProfiles(idProf);
   if (~isempty(profile.paramDataMode) && any(profile.paramDataMode == 'A'))
      
      refMeasCodeList = [];
      if (profile.direction == 'A')
         refMeasCodeList = g_MC_AscProfDeepestBin;
      elseif (ismember(a_decoderId, [g_decArgo_decoderIdListNke g_decArgo_decoderIdListNova]))
         refMeasCodeList = g_MC_DescProfDeepestBin;
      end

      if (ismember(a_decoderId, g_decArgo_decoderIdListProfWithDatedLev))
         if (profile.direction == 'A')
            refMeasCodeList = [refMeasCodeList g_MC_AscProf];
         elseif (ismember(refMeasCodeList, [g_decArgo_decoderIdListNke g_decArgo_decoderIdListNova]))
            refMeasCodeList = [refMeasCodeList g_MC_DescProf];
         end
      end

      if (~isempty(refMeasCodeList))

         idStructForCyNum = find([o_tabTrajNMeas.outputCycleNumber] == profile.outputCycleNumber); % nominal case: only one

         for idS = 1:length(idStructForCyNum)
            tabTrajNMeas = o_tabTrajNMeas(idStructForCyNum(idS));

            idMeasList = find(([tabTrajNMeas.tabMeas.profNumForReport] == profile.profNumForReport) & ...
               ismember([tabTrajNMeas.tabMeas.measCode], refMeasCodeList));
            if (~isempty(idMeasList))
               tabTrajNMeas.tabMeas(idMeasList) = ...
                  update_meas(tabTrajNMeas.tabMeas(idMeasList), profile);

               o_tabTrajNMeas(idStructForCyNum(idS)) = tabTrajNMeas;
            end
         end
      end
   end
end

% update DATA_MODE
if (~isempty(o_tabTrajNCycle))
   if (any([o_tabTrajNCycle.dataMode] ~= 'A'))
      idCyList = find([o_tabTrajNCycle.dataMode] ~= 'A');
      for idCy = 1:length(idCyList)
         idStruct = find([o_tabTrajNMeas.outputCycleNumber] == o_tabTrajNCycle(idCyList(idCy)).outputCycleNumber); % nominal case: only one
         for idS = 1:length(idStruct)
            tabTrajNMeas = o_tabTrajNMeas(idStruct(idS));
            if (any([tabTrajNMeas.tabMeas.paramDataMode] == 'A'))
               o_tabTrajNCycle(idCyList(idCy)).dataMode = 'A';
               break
            end
         end
      end
   end
end

return

% ------------------------------------------------------------------------------
% Report in one trajectory measurement the RT adjustment done in profile data.
%
% SYNTAX :
%  [o_nMeas] = update_meas(a_nMeas, a_profile)
%
% INPUT PARAMETERS :
%   a_nMeas   : input trajectory measurement
%   a_profile : input profile data
%
% OUTPUT PARAMETERS :
%   o_nMeas : output trajectory measurement
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   10/19/2026 - RNU - creation
% ------------------------------------------------------------------------------
function [o_nMeas] = update_meas(a_nMeas, a_profile)

% output parameters initialization
o_nMeas = a_nMeas;

% QC flag values (numerical)
global g_decArgo_qcDef;


% list of profile adjusted parameters
idParam = find(a_profile.paramDataMode == 'A');
adjParamaNameList = {a_profile.paramList(idParam).name};

% get list of common parameters
commonParamList = intersect({o_nMeas(1).paramList.name}, {a_profile.paramList.name}, 'stable');

% collect profile data for common parameters
profData = [];
for idParam = 1:length(commonParamList)
   [~, firstCol, lastCol] = get_param_data_index(a_profile, commonParamList{idParam});
   profData = [profData a_profile.data(:, firstCol:lastCol)];
end

% process TRAJ data
for idM = 1:length(a_nMeas)

   % collect TRAJ data for common parameters
   trajData = [];
   for idParam = 1:length(commonParamList)
      [~, firstCol, lastCol] = get_param_data_index(o_nMeas(idM), commonParamList{idParam});
      trajData = [trajData o_nMeas(idM).paramData(:, firstCol:lastCol)];
   end

   % find associated profile level(s)
   idLevel = find(sum(profData == trajData, 2) == length(trajData));

   if (~isempty(idLevel))

      for idP = 1:length(adjParamaNameList)
         if (any(strcmp({o_nMeas(idM).paramList.name}, adjParamaNameList{idP})))

            % the current adjusted parameter is in the TRAJ file => update the
            % concerned measurement
            for idLoop = 1:2
               if (idLoop == 1)
                  inputStruct = a_profile;
               else
                  inputStruct = o_nMeas(idM);
               end
               [idParam, firstCol, lastCol] = get_param_data_index(inputStruct, adjParamaNameList{idP});

               if (idLoop == 1)

                  % store profile adjusted data for the concerned level(s)
                  profDataAdj = a_profile.dataAdj(idLevel, firstCol:lastCol);
                  if (~isempty(a_profile.dataAdjQc))
                     profDataAdjQc = a_profile.dataAdjQc(idLevel, idParam);
                  else
                     profDataAdjQc = [];
                  end
                  if (~isempty(a_profile.dataAdjError))
                     profDataAdjError = a_profile.dataAdjError(idLevel, firstCol:lastCol);
                  else
                     profDataAdjError = [];
                  end

                  % in case of multiple levels, be sure that the adjusted value is the
                  % same
                  ok = 1;
                  if (length(profDataAdj) > 1)
                     if (length(unique(profDataAdj)) > 1)
                        ok = 0;
                     else
                        if (~isempty(profDataAdjQc))
                           if (length(unique(profDataAdjQc)) > 1)
                              ok = 0;
                           end
                        end
                        if (~isempty(profDataAdjError))
                           if (length(unique(profDataAdjError)) > 1)
                              ok = 0;
                           end
                        end
                     end
                  end
                  if (ok == 1)
                     profDataAdj = unique(profDataAdj);
                     profDataAdjQc = unique(profDataAdjQc);
                     profDataAdjError = unique(profDataAdjError);
                  else
                     %                fprintf('WARNING: Float #%d cycle #%d%c: one MEAS found multiple (%d) times in profile\n', ...
                     %                   g_decArgo_floatNum, a_profile.outputCycleNumber, a_profile.direction, length(idLevel));
                     break
                  end

               else

                  % even if the parameter is adjusted some level may not be
                  paramFillValue = get_prof_param_fill_value(o_nMeas(idM));
                  if (profDataAdj ~= paramFillValue)

                     % store adjusted data
                     if (isempty(o_nMeas(idM).paramDataAdj))
                        o_nMeas(idM).paramDataMode = repmat(' ', 1, length(o_nMeas(idM).paramList));
                        o_nMeas(idM).paramDataAdj = repmat(double(paramFillValue), size(o_nMeas(idM).paramData, 1), 1);
                     end
                     o_nMeas(idM).paramDataMode(idParam) = 'A';
                     o_nMeas(idM).paramDataAdj(:, firstCol:lastCol) = profDataAdj;

                     if (~isempty(profDataAdjQc))
                        if (isempty(o_nMeas(idM).paramDataAdjQc))
                           o_nMeas(idM).paramDataAdjQc = ones(size(o_nMeas(idM).paramDataAdj, 1), length(o_nMeas(idM).paramList))*g_decArgo_qcDef;
                        end
                        o_nMeas(idM).paramDataAdjQc(:, idParam) = profDataAdjQc;
                     end

                     if (~isempty(profDataAdjError))
                        if (isempty(o_nMeas(idM).paramDataAdjError))
                           o_nMeas(idM).paramDataAdjError = repmat(double(paramFillValue), size(o_nMeas(idM).paramData, 1), 1);
                        end
                        o_nMeas(idM).paramDataAdjError(:, firstCol:lastCol) = profDataAdjError;
                     end

                     % check consistency of o_nMeas output
                     if (~isempty(o_nMeas(idM).paramDataMode))
                        if (all(o_nMeas(idM).paramDataMode == ' '))
                           o_nMeas(idM).paramDataMode = [];
                           o_nMeas(idM).paramDataAdj = [];
                           o_nMeas(idM).paramDataAdjQc = [];
                           o_nMeas(idM).paramDataAdjError = [];
                        end
                     end
                  end
               end
            end
         end
      end
   end
end

return
