% ------------------------------------------------------------------------------
% Retrieve, from TECH #2 information, the number of data sampled for each phase
% and each sensor.
%
% SYNTAX :
% [o_nMeasTab] = get_expected_number_of_samples_pfv2(a_cyNum, a_floatData)
%
% INPUT PARAMETERS :
%   a_cyNum     : cycle number
%   a_floatData : input float data information
%
% OUTPUT PARAMETERS :
%   o_nMeasTab : number of data sampled per phase and sensor
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHORS  : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   01/20/2026 - RNU - creation
% ------------------------------------------------------------------------------
function [o_nMeasTab] = get_expected_number_of_samples_pfv2(a_cyNum, a_floatData)

% output parameters initialization
o_nMeasTab = [];

% output CSV file Id
global g_decArgo_outputCsvFileId;


% retrieve Id of TECH #2 data of the cycle
idTech2 = find(([a_floatData{:, 1}] == 12) & ([a_floatData{:, 3}] == a_cyNum));
if (isempty(idTech2))
   o_nMeasTab = nan;
   return
end

if (~isempty(g_decArgo_outputCsvFileId))

   % profile phases
   idSensor = find([a_floatData{idTech2, 5}.techId] == 900004);
   if (~isempty(idSensor))
      idPhase = find([a_floatData{idTech2, 5}.techId] == 900003);
      idZ1 = find([a_floatData{idTech2, 5}.techId] == 900005);
      idZ2 = find([a_floatData{idTech2, 5}.techId] == 900007);
      idZ3 = find([a_floatData{idTech2, 5}.techId] == 900009);
      idZ4 = find([a_floatData{idTech2, 5}.techId] == 900011);
      idZ5 = find([a_floatData{idTech2, 5}.techId] == 900013);
      for id = 1:length(idSensor)
         sensorNum = str2double(a_floatData{idTech2, 5}(idSensor(id)).valueStr);
         phaseNum = str2double(a_floatData{idTech2, 5}(idPhase(id)).valueStr);
         nbZ1 = str2double(a_floatData{idTech2, 5}(idZ1(id)).valueStr);
         nbZ2 = str2double(a_floatData{idTech2, 5}(idZ2(id)).valueStr);
         nbZ3 = str2double(a_floatData{idTech2, 5}(idZ3(id)).valueStr);
         nbZ4 = str2double(a_floatData{idTech2, 5}(idZ4(id)).valueStr);
         nbZ5 = str2double(a_floatData{idTech2, 5}(idZ5(id)).valueStr);
         nb = nbZ1 + nbZ2 + nbZ3 + nbZ4 + nbZ5;

         if (isempty(o_nMeasTab))
            o_nMeasTab = zeros(1, 7); % one column per phase + a last one for sensor number
            idL = 1;
         else
            idL = find(o_nMeasTab(:, end) == sensorNum);
            if (isempty(idL))
               o_nMeasTab = [o_nMeasTab; zeros(1, 7)];
               idL = size(o_nMeasTab, 1);
            end
         end
         o_nMeasTab(idL, phaseNum+1) = nb;
         o_nMeasTab(idL, end) = sensorNum;
      end
   end

   % drift phases
   idSensor = find([a_floatData{idTech2, 5}.techId] == 900104);
   if (~isempty(idSensor))
      idPhase = find([a_floatData{idTech2, 5}.techId] == 900103);
      idNb = find([a_floatData{idTech2, 5}.techId] == 900105);
      for id = 1:length(idSensor)
         sensorNum = str2double(a_floatData{idTech2, 5}(idSensor(id)).valueStr);
         phaseNum = str2double(a_floatData{idTech2, 5}(idPhase(id)).valueStr);
         nb = str2double(a_floatData{idTech2, 5}(idNb(id)).valueStr);

         if (isempty(o_nMeasTab))
            o_nMeasTab = zeros(1, 7);
            idL = 1;
         else
            idL = find(o_nMeasTab(:, end) == sensorNum);
            if (isempty(idL))
               o_nMeasTab = [o_nMeasTab; zeros(1, 7)];
               idL = size(o_nMeasTab, 1);
            end
         end
         o_nMeasTab(idL, phaseNum+1) = nb;
         o_nMeasTab(idL, end) = sensorNum;
      end
   end
else
   for idT = idTech2
      idTech = find(ismember([a_floatData{idT, 5}.techId], [900015, 900016, 900017, 900106, 900107, 900108]));
      for id = 1:length(idTech)
         tech = a_floatData{idT, 5}(idTech(id));
         sensorNum = tech.sensorNum;
         phaseNum = tech.phaseNum;
         nb = str2double(tech.value);

         if (isempty(o_nMeasTab))
            o_nMeasTab = zeros(1, 7);
            idL = 1;
         else
            idL = find(o_nMeasTab(:, end) == sensorNum);
            if (isempty(idL))
               o_nMeasTab = [o_nMeasTab; zeros(1, 7)];
               idL = size(o_nMeasTab, 1);
            end
         end
         o_nMeasTab(idL, phaseNum+1) = o_nMeasTab(idL, phaseNum+1) + nb;
         o_nMeasTab(idL, end) = sensorNum;
      end
   end
end

return
