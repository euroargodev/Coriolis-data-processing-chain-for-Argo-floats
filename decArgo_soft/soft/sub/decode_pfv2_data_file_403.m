% ------------------------------------------------------------------------------
% Decode measurement file.
%
% SYNTAX :
% [o_measData] = decode_pfv2_data_file_403(a_fileName)
%
% INPUT PARAMETERS :
%   a_fileName : measurement file name
%
% OUTPUT PARAMETERS :
%   o_measData : decoded measurement data
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHORS  : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   01/14/2026 - RNU - creation
% ------------------------------------------------------------------------------
function [o_measData] = decode_pfv2_data_file_403(a_fileName)

% output parameters initialization
o_measData = [];

% current float WMO number
global g_decArgo_floatNum;

% SBD sub-directories
global g_decArgo_archiveDataDirectory;


% retrieve information from file name
[val, count, errmsg, ~] = sscanf(a_fileName, 'M%dC%dS%dF%d.hex');
if (isempty(errmsg) && (count == 4))
   missionNum = val(1);
   cycleNum = val(2);
   sensorNum = val(3);
   formatNum = val(4);
else
   fprintf('ERROR: Float #%d: Inconsistent DATA file name : %s\n', ...
      g_decArgo_floatNum, a_fileName);
   return
end

% read file data
filePathName = [g_decArgo_archiveDataDirectory '/' a_fileName];
fId = fopen(filePathName, 'r');
if (fId == -1)
   fprintf('ERROR: Float #%d: Error while opening file : %s\n', ...
      g_decArgo_floatNum, a_fileName);
   return
end
dataIn = fread(fId);
fclose(fId);

% process data
MEAS_DATA_LINE = 10;
MEAS_DATA_COL = 8;
switch (sensorNum)
   case 1 % SBE41

      switch (formatNum)
         case {0, 1, 2}
            fprintf('ERROR: Float #%d: Format #%d of sensor #%d not implemented yet\n', ...
               g_decArgo_floatNum, ...
               formatNum, sensorNum);
            return
         otherwise
            fprintf('ERROR: Float #%d: Unexpected data format (#%d for sensor #%d) in file %\n', ...
               g_decArgo_floatNum, ...
               formatNum, sensorNum, a_fileName);
            return
      end

   case 2 % Aanderaa 4330

      switch (formatNum)
         case 0

            curByte = 1;
            measData = nan(MEAS_DATA_LINE, MEAS_DATA_COL);
            cpt = 1;
            while (curByte <= length(dataIn))

               if (cpt > size(measData, 1))
                  measData = cat(1, measData, nan(MEAS_DATA_LINE, MEAS_DATA_COL));
               end

               if (curByte+3 <= length(dataIn))
                  [dataEpoch, curByte] = get_bytes_pfv2(dataIn, curByte, 4);
                  if (dataEpoch == hex2dec('0xffffffff'))
                     if (curByte+2 <= length(dataIn))
                        [phase, curByte] = get_bytes_pfv2(dataIn, curByte, 1);
                        [zone, curByte] = get_bytes_pfv2(dataIn, curByte, 1);
                        [treatment, curByte] = get_bytes_pfv2(dataIn, curByte, 1);
                     else
                        fprintf('ERROR: Float #%d: Unexpected end of file in file : %s\n', ...
                           g_decArgo_floatNum, a_fileName);
                        break
                     end
                  else
                     if (curByte+7 <= length(dataIn))
                        [presCount, curByte] = get_bytes_pfv2(dataIn, curByte, 2);
                        [C1PhaseDoxyCount, curByte] = get_bytes_pfv2(dataIn, curByte, 2);
                        [C2PhaseDoxyCount, curByte] = get_bytes_pfv2(dataIn, curByte, 2);
                        [tempDoxyCount, curByte] = get_bytes_pfv2(dataIn, curByte, 2);

                        measJuld = epoch2000_2_julian(dataEpoch);
                        measData(cpt, 1) = measJuld;
                        measData(cpt, 2) = presCount/10 - 100;
                        measData(cpt, 3) = C1PhaseDoxyCount/500 - 40;
                        measData(cpt, 4) = C2PhaseDoxyCount/500 - 40;
                        measData(cpt, 5) = tempDoxyCount/1000 - 10;
                        measData(cpt, 6) = zone;
                        measData(cpt, 7) = treatment;
                        measData(cpt, 8) = phase;
                        cpt = cpt + 1;
                     else
                        fprintf('ERROR: Float #%d: Unexpected end of file in file : %s\n', ...
                           g_decArgo_floatNum, a_fileName);
                        break
                     end
                  end
               else
                  fprintf('ERROR: Float #%d: Unexpected end of file in file : %s\n', ...
                     g_decArgo_floatNum, a_fileName);
                  break
               end
            end
            measData(cpt:end, :) = [];

         case {1, 2}
            fprintf('ERROR: Float #%d: Format #%d of sensor #%d not implemented yet\n', ...
               g_decArgo_floatNum, ...
               formatNum, sensorNum);
            return

         otherwise
            fprintf('ERROR: Float #%d: Unexpected data format (#%d for sensor #%d) in file %\n', ...
               g_decArgo_floatNum, ...
               formatNum, sensorNum, a_fileName);
            return
      end

   case 3 % RBRargo3

      switch (formatNum)
         case {0, 1, 2, 3, 4, 5, 6, 7, 8}
            fprintf('ERROR: Float #%d: Format #%d of sensor #%d not implemented yet\n', ...
               g_decArgo_floatNum, ...
               formatNum, sensorNum);
            return
         otherwise
            fprintf('ERROR: Float #%d: Unexpected data format (#%d for sensor #%d) in file %\n', ...
               g_decArgo_floatNum, ...
               formatNum, sensorNum, a_fileName);
            return
      end

   case 4 % SBE61

      switch (formatNum)
         case 0

            curByte = 1;
            measData = nan(MEAS_DATA_LINE, MEAS_DATA_COL);
            cpt = 1;
            while (curByte <= length(dataIn))

               if (cpt > size(measData, 1))
                  measData = cat(1, measData, nan(MEAS_DATA_LINE, MEAS_DATA_COL));
               end

               if (curByte+3 <= length(dataIn))
                  [dataEpoch, curByte] = get_bytes_pfv2(dataIn, curByte, 4);
                  if (dataEpoch == hex2dec('0xffffffff'))
                     if (curByte+2 <= length(dataIn))
                        [phase, curByte] = get_bytes_pfv2(dataIn, curByte, 1);
                        [zone, curByte] = get_bytes_pfv2(dataIn, curByte, 1);
                        [treatment, curByte] = get_bytes_pfv2(dataIn, curByte, 1);
                     else
                        fprintf('ERROR: Float #%d: Unexpected end of file in file : %s\n', ...
                           g_decArgo_floatNum, a_fileName);
                        break
                     end
                  else
                     if (curByte+5 <= length(dataIn))
                        [presCount, curByte] = get_bytes_pfv2(dataIn, curByte, 2);
                        [tempCount, curByte] = get_bytes_pfv2(dataIn, curByte, 2);
                        [psalCount, curByte] = get_bytes_pfv2(dataIn, curByte, 2);

                        measJuld = epoch2000_2_julian(dataEpoch);
                        measData(cpt, 1) = measJuld;
                        measData(cpt, 2) = presCount/10 - 100;
                        measData(cpt, 3) = tempCount/1000 - 10;
                        measData(cpt, 4) = psalCount/1000;
                        % measData(cpt, 5) not used
                        measData(cpt, 6) = zone;
                        measData(cpt, 7) = treatment;
                        measData(cpt, 8) = phase;
                        cpt = cpt + 1;
                     else
                        fprintf('ERROR: Float #%d: Unexpected end of file in file : %s\n', ...
                           g_decArgo_floatNum, a_fileName);
                        break
                     end
                  end
               else
                  fprintf('ERROR: Float #%d: Unexpected end of file in file : %s\n', ...
                     g_decArgo_floatNum, a_fileName);
                  break
               end
            end
            measData(cpt:end, :) = [];

         case {1}
            fprintf('ERROR: Float #%d: Format #%d of sensor #%d not implemented yet\n', ...
               g_decArgo_floatNum, ...
               formatNum, sensorNum);
            return

         otherwise
            fprintf('ERROR: Float #%d: Unexpected data format (#%d for sensor #%d) in file %\n', ...
               g_decArgo_floatNum, ...
               formatNum, sensorNum, a_fileName);
            return
      end

   otherwise
      fprintf('ERROR: Float #%d: Unexpected sensor number (%d) in file %\n', ...
         g_decArgo_floatNum, ...
         sensorNum, ...
         a_fileName);
      return
end

% set file type (phase num + 20) for global management of input files
phaseList = unique(measData(:, 8));
for phaseNum = phaseList'
   switch (phaseNum) % phase
      case 0 % Descent to parking
         fileType = 20;
      case 1 % Parking drift
         fileType = 21;
      case 2 % Descent to profile
         fileType = 22;
      case 3 % Profile drift
         fileType = 23;
      case 4 % Ascent
         fileType = 24;
      case 5 % Surface
         fileType = 25;
      otherwise
         fprintf('ERROR: Float #%d: Phase #%d not managed yet\n', ...
            g_decArgo_floatNum, phaseNum);
         continue
   end

   idF = find(measData(:, 8) == phaseNum);
   o_measData = [o_measData; ...
      [fileType missionNum cycleNum {a_fileName} sensorNum formatNum measData(idF, 1:end-1) max(measData(idF, 1))]];
end

return
