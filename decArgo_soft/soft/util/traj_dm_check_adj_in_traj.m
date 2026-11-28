% ------------------------------------------------------------------------------
% Report statistics on DM adjustments found in a TRAJ file.
%
% SYNTAX :
%   traj_dm_check_adj_in_traj or traj_dm_check_adj_in_traj(6900189, 7900118)
%
% INPUT PARAMETERS :
%   varargin : WMO number of floats to process
%
% OUTPUT PARAMETERS :
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   03/28/2026 - RNU - creation
% ------------------------------------------------------------------------------
function traj_dm_check_adj_in_traj(varargin)

% top directory of input NetCDF files
DIR_INPUT_NC_FILES = 'C:\Users\jprannou\_DATA\TRAJ_DM_2026\OUT\ADJUSTMENT\';
DIR_INPUT_NC_FILES = 'C:\Users\jprannou\_DATA\TRAJ_DM_2026\OUT\';

% default list of floats to process
FLOAT_LIST_FILE_NAME = 'C:\Users\jprannou\_RNU\TRAJ_DM_2026\list\_done_55.txt';

% directory to store the log file
DIR_LOG_FILE = 'C:\Users\jprannou\_RNU\DecArgo_soft\work\log\';

% directory to store the csv file
DIR_CSV_FILE = 'C:\Users\jprannou\_RNU\DecArgo_soft\work\csv\';

% measurement codes initialization
init_measurement_codes;

% default values initialization
init_default_values;


if (nargin == 0)
   floatListFileName = FLOAT_LIST_FILE_NAME;

   % floats to process come from floatListFileName
   if ~(exist(floatListFileName, 'file') == 2)
      fprintf('ERROR: File not found: %s\n', floatListFileName);
      return
   end

   fprintf('Floats from list: %s\n', floatListFileName);
   floatList = load(floatListFileName);
else
   % floats to process come from input parameters
   floatList = cell2mat(varargin);
end

% create and start log file recording
if (nargin == 0)
   [pathstr, name, ext] = fileparts(floatListFileName);
   name = ['_' name];
else
   name = sprintf('_%d', floatList);
end

currentTime = datestr(now, 'yyyymmddTHHMMSS');

logFile = [DIR_LOG_FILE '/' 'traj_dm_check_adj_in_traj' name '_' currentTime '.log'];
diary(logFile);
tic;

% process the floats
fileInfoAll = [];
nbFloats = length(floatList);
for idFloat = 1:nbFloats

   floatNum = floatList(idFloat);
   floatNumStr = num2str(floatNum);
   fprintf('%03d/%03d %s\n', idFloat, nbFloats, floatNumStr);

   ncFileDir = [DIR_INPUT_NC_FILES '/' num2str(floatNum) '/'];

   if (exist(ncFileDir, 'dir') == 7)

      % convert trajectory file
      trajFileName = sprintf('%d_Dtraj.nc', floatNum);
      trajFilePathName = [ncFileDir '/' trajFileName];

      if ~(exist(trajFilePathName, 'file') == 2)
         fprintf('WARNING: Float %d: File not found: %s\n', trajFileName);
         continue
      end

      fileInfo = get_traj_file_info(trajFilePathName, floatNum);
      fileInfoAll = [fileInfoAll; fileInfo];

   else
      fprintf('WARNING: Directory not found: %s\n', ncFileDir);
   end
end

% create output CSV file
csvFilepathName = [DIR_CSV_FILE '\traj_dm_check_adj_in_traj' name '_' currentTime '.csv'];
fId = fopen(csvFilepathName, 'wt');
if (fId == -1)
   fprintf('ERROR: Error while creating file : %s\n', csvFilepathName);
   return
end
header = 'WMO;CyNum;Meas code;Nb MC;JULD DM;PRES DM;TEMP DM;PSAL DM';

fprintf(fId, '%s\n', header);

floats = unique(fileInfoAll(:, 1));
nbFloats = length(floats);
for idFloat = 1:nbFloats
   floatNum = floats(idFloat);
   idF = find(fileInfoAll(:, 1) == floatNum);

   mcList = unique(fileInfoAll(idF, 3));
   if (any(mcList == 7030)) % necessarily at the end
      id703 = find(mcList <= 703, 1, 'last');
      if (~isempty(id703))
         mcList(id703+2:end) = mcList(id703+1:end-1);
         mcList(id703+1) = 7030;
      end
   end

   for idMc = 1:length(mcList)
      measCode = mcList(idMc);
      idMc = find((fileInfoAll(:, 1) == floatNum) & (fileInfoAll(:, 3) == measCode));

      if (measCode == 703)
         measCodeStr = get_meas_code_name(measCode);
         measCodeStr = [measCodeStr ' (GPS loc)'];
      elseif (measCode == 7030)
         measCodeStr = get_meas_code_name(703);
         measCodeStr = [measCodeStr ' (Iridium loc)'];
      else
         measCodeStr = get_meas_code_name(measCode);
      end

      nbMC = sum(fileInfoAll(idMc, 4));

      juldDm = fileInfoAll(idMc, 5);
      if (all(juldDm == -1))
         juldDmStr = 'na';
      elseif (any(juldDm == -1))
         juldDmStr = 'anomaly';
      else
         juldDm = sum(juldDm);
         if (juldDm == nbMC)
            juldDmStr = 'D';
         else
            juldDmStr = sprintf('"%.1f"', juldDm*100/nbMC);
         end
      end
      presDm = fileInfoAll(idMc, 6);
      if (all(presDm == -1))
         presDmStr = 'na';
      elseif (any(presDm == -1))
         presDmStr = 'anomaly';
      else
         presDm = sum(presDm);
         if (presDm == nbMC)
            presDmStr = 'D';
         else
            presDmStr = sprintf('"%.1f"', presDm*100/nbMC);
         end
      end
      tempDm = fileInfoAll(idMc, 6);
      if (all(tempDm == -1))
         tempDmStr = 'na';
      elseif (any(tempDm == -1))
         tempDmStr = 'anomaly';
      else
         tempDm = sum(tempDm);
         if (tempDm == nbMC)
            tempDmStr = 'D';
         else
            tempDmStr = sprintf('"%.1f"', tempDm*100/nbMC);
         end
      end
      psalDm = fileInfoAll(idMc, 6);
      if (all(psalDm == -1))
         psalDmStr = 'na';
      elseif (any(psalDm == -1))
         psalDmStr = 'anomaly';
      else
         psalDm = sum(psalDm);
         if (psalDm == nbMC)
            psalDmStr = 'D';
         else
            psalDmStr = sprintf('"%.1f"', psalDm*100/nbMC);
         end
      end

      fprintf(fId, '%d;all;%s;%d;%s;%s;%s;%s\n', ...
         floatNum, ...
         measCodeStr, ...
         nbMC, ...
         juldDmStr, ...
         presDmStr, ...
         tempDmStr, ...
         psalDmStr);
   end

   fprintf(fId, '%d\n', ...
      floatNum);

   cyNumList = unique(fileInfoAll(idF, 2));
   for idCy = 1:length(cyNumList)
      cyNum = cyNumList(idCy);
      idC = find((fileInfoAll(:, 1) == floatNum) & (fileInfoAll(:, 2) == cyNum));

      mcList = unique(fileInfoAll(idC, 3));
      for idMc = 1:length(mcList)
         measCode = mcList(idMc);
         idMc = find((fileInfoAll(:, 1) == floatNum) & (fileInfoAll(:, 2) == cyNum) & (fileInfoAll(:, 3) == measCode));

         if (measCode == 703)
            measCodeStr = get_meas_code_name(measCode);
            measCodeStr = [measCodeStr ' (GPS loc)'];
         elseif (measCode == 7030)
            measCodeStr = get_meas_code_name(703);
            measCodeStr = [measCodeStr ' (Iridium loc)'];
         else
            measCodeStr = get_meas_code_name(measCode);
         end

         nbMC = fileInfoAll(idMc, 4);
         % if (nbMC > 1)
         %    a=1
         % end

         juldDm = fileInfoAll(idMc, 5);
         if (juldDm == -1)
            juldDmStr = 'na';
         elseif (juldDm == nbMC)
            juldDmStr = 'D';
         else
            juldDmStr = sprintf('"%.1f"', juldDm*100/nbMC);
         end
         presDm = fileInfoAll(idMc, 6);
         if (presDm == -1)
            presDmStr = 'na';
         elseif (presDm == nbMC)
            presDmStr = 'D';
         else
            presDmStr = sprintf('"%.1f"', presDm*100/nbMC);
         end
         tempDm = fileInfoAll(idMc, 6);
         if (tempDm == -1)
            tempDmStr = 'na';
         elseif (tempDm == nbMC)
            tempDmStr = 'D';
         else
            tempDmStr = sprintf('"%.1f"', tempDm*100/nbMC);
         end
         psalDm = fileInfoAll(idMc, 6);
         if (psalDm == -1)
            psalDmStr = 'na';
         elseif (psalDm == nbMC)
            psalDmStr = 'D';
         else
            psalDmStr = sprintf('"%.1f"', psalDm*100/nbMC);
         end

         fprintf(fId, '%d;%d;%s;%d;%s;%s;%s;%s\n', ...
            floatNum, ...
            cyNum, ...
            measCodeStr, ...
            nbMC, ...
            juldDmStr, ...
            presDmStr, ...
            tempDmStr, ...
            psalDmStr);
      end
   end

   fprintf(fId, '%d\n', ...
      floatNum);
end

fclose(fId);

ellapsedTime = toc;
fprintf('done (Elapsed time is %.1f seconds)\n', ellapsedTime);

diary off;

return

% ------------------------------------------------------------------------------
% Retrieve adjustments information from one DM TRAJ file.
%
% SYNTAX :
%  traj_dm_check_adj_in_traj_file(a_inputPathFileName, a_outputPathFileName, a_auxfileFlag)
%
% INPUT PARAMETERS :
%   a_trajPathFileName : input NetCDF TRAJ file path name
%   a_floatNum         : float WMO number
%
% OUTPUT PARAMETERS :
%   o_fileInfo : adjustments information
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   03/28/2026 - RNU - creation
% ------------------------------------------------------------------------------
function [o_fileInfo] = get_traj_file_info(a_trajPathFileName, a_floatNum)

% output parameters initialization
o_fileInfo = [];


% retrieve TRAJ data
wantedVars = [ ...
   {'CYCLE_NUMBER'} ...
   {'CYCLE_NUMBER_ADJUSTED'} ...
   {'MEASUREMENT_CODE'} ...
   {'POSITION_ACCURACY'} ...
   {'JULD_DATA_MODE'} ...
   {'JULD'} ...
   {'JULD_QC'} ...
   {'JULD_ADJUSTED'} ...
   {'JULD_ADJUSTED_QC'} ...
   {'TRAJECTORY_PARAMETERS'} ...
   {'TRAJECTORY_PARAMETER_DATA_MODE'} ...
   {'PRES'} ...
   {'PRES_QC'} ...
   {'PRES_ADJUSTED'} ...
   {'PRES_ADJUSTED_QC'} ...
   {'TEMP'} ...
   {'TEMP_QC'} ...
   {'TEMP_ADJUSTED'} ...
   {'TEMP_ADJUSTED_QC'} ...
   {'PSAL'} ...
   {'PSAL_QC'} ...
   {'PSAL_ADJUSTED'} ...
   {'PSAL_ADJUSTED_QC'} ...
   ];
ncTrajData = get_data_from_nc_file(a_trajPathFileName, wantedVars);

cycleNumber = get_data_from_name('CYCLE_NUMBER', ncTrajData);
cycleNumberAdjusted = get_data_from_name('CYCLE_NUMBER_ADJUSTED', ncTrajData);
measurementCode = get_data_from_name('MEASUREMENT_CODE', ncTrajData);
positionAccuracy = get_data_from_name('POSITION_ACCURACY', ncTrajData);
juldDataMode = get_data_from_name('JULD_DATA_MODE', ncTrajData);
juld = get_data_from_name('JULD', ncTrajData);
juldQc = get_data_from_name('JULD_QC', ncTrajData)';
juldAdj = get_data_from_name('JULD_ADJUSTED', ncTrajData);
juldAdjQc = get_data_from_name('JULD_ADJUSTED_QC', ncTrajData)';
trajectoryParameters = get_data_from_name('TRAJECTORY_PARAMETERS', ncTrajData);
trajectoryParameterDataMode = get_data_from_name('TRAJECTORY_PARAMETER_DATA_MODE', ncTrajData);
pres = get_data_from_name('PRES', ncTrajData);
presQc = get_data_from_name('PRES_QC', ncTrajData)';
presAdj = get_data_from_name('PRES_ADJUSTED', ncTrajData);
presAdjQc = get_data_from_name('PRES_ADJUSTED_QC', ncTrajData)';
temp = get_data_from_name('TEMP', ncTrajData);
tempQc = get_data_from_name('TEMP_QC', ncTrajData)';
tempAdj = get_data_from_name('TEMP_ADJUSTED', ncTrajData);
tempAdjQc = get_data_from_name('TEMP_ADJUSTED_QC', ncTrajData)';
psal = get_data_from_name('PSAL', ncTrajData);
psalQc = get_data_from_name('PSAL_QC', ncTrajData)';
psalAdj = get_data_from_name('PSAL_ADJUSTED', ncTrajData);
psalAdjQc = get_data_from_name('PSAL_ADJUSTED_QC', ncTrajData)';

% retrieve N_PARAM Id of each parameter
[~, nParam] = size(trajectoryParameters);
presParamId = nan;
tempParamId = nan;
psalParamId = nan;
for idParam = 1:nParam
   paramName = deblank(trajectoryParameters(:, idParam)');
   if (~isempty(paramName))
      if (strcmp(paramName, 'PRES'))
         presParamId = idParam;
      elseif (strcmp(paramName, 'TEMP'))
         tempParamId = idParam;
      elseif (strcmp(paramName, 'PSAL'))
         psalParamId = idParam;
      end
   end
end

cyNumList = unique(cycleNumber);

dmInfo = [];
cpt = 1;
for idCy = 1:length(cyNumList)
   cyNum = cyNumList(idCy);
   idMc = find(cycleNumber == cyNum);
   mcList = unique(measurementCode(idMc));
   for idMc = 1:length(mcList)
      measCode = mcList(idMc);

      if (measCode == 703)
         nbLoop = 2;
      else
         nbLoop = 1;
      end
      for loopNum = 1:nbLoop
         if (measCode == 703)
            if (loopNum == 1)
               idMc = find((cycleNumber == cyNum) & (measurementCode == measCode) & (positionAccuracy == 'G'));
            else
               idMc = find((cycleNumber == cyNum) & (measurementCode == measCode) & (positionAccuracy ~= 'G'));
               measCode = 7030;
            end
         else
            idMc = find((cycleNumber == cyNum) & (measurementCode == measCode));
         end

         nbMc = length(idMc);
         % if (nbMc > 1)
         %    a=1
         % end

         juldDM = juldDataMode(idMc)';
         presDM = trajectoryParameterDataMode(presParamId, idMc);
         tempDM = trajectoryParameterDataMode(tempParamId, idMc);
         psalDM = trajectoryParameterDataMode(psalParamId, idMc);

         if (cpt > size(dmInfo, 1))
            dmInfo = cat(1, dmInfo, nan(1000, 8));
         end

         dmInfo(cpt, 1) = a_floatNum;
         dmInfo(cpt, 2) = cyNum;
         dmInfo(cpt, 3) = measCode;
         dmInfo(cpt, 4) = nbMc;
         if (all(juldDM == ' '))
            dmInfo(cpt, 5) = -1;
         else
            dmInfo(cpt, 5) = sum(juldDM == 'D');
         end
         if (all(presDM == ' '))
            dmInfo(cpt, 6) = -1;
         else
            dmInfo(cpt, 6) = sum(presDM == 'D');
         end
         if (all(tempDM == ' '))
            dmInfo(cpt, 7) = -1;
         else
            dmInfo(cpt, 7) = sum(tempDM == 'D');
         end
         if (all(psalDM == ' '))
            dmInfo(cpt, 8) = -1;
         else
            dmInfo(cpt, 8) = sum(psalDM == 'D');
         end

         cpt = cpt + 1;
      end
   end
end
dmInfo(cpt:end, :) = [];

o_fileInfo = dmInfo;

return
