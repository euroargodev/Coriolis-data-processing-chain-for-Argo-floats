% ------------------------------------------------------------------------------
% Parse APMT configuration files.
%
% SYNTAX :
%  [o_configData] = read_apmt_config(a_inputFilePathName, a_decoderId)
%
% INPUT PARAMETERS :
%   a_inputFilePathName : APMT configuration file path name
%   a_decoderId         : float decoder Id
%
% OUTPUT PARAMETERS :
%   o_configData : APMT configuration data
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   02/21/2017 - RNU - creation
% ------------------------------------------------------------------------------
function [o_configData] = read_apmt_config(a_inputFilePathName, a_decoderId)

% output parameters initialization
o_configData = [];


if ~(exist(a_inputFilePathName, 'file') == 2)
   fprintf('ERROR: read_apmt_config: File not found: %s\n', a_inputFilePathName);
   return
end

% create the configuration info structure
[configSectionList, configInfoStruct] = init_config_info_struct(a_decoderId);

% open the file and read the data
fId = fopen(a_inputFilePathName, 'r');
if (fId == -1)
   fprintf('ERROR: Unable to open file: %s\n', a_inputFilePathName);
   return
end
data = [];
while (1)
   line = fgetl(fId);
   if (isempty(line))
      continue
   end
   if (line == -1)
      break
   end
   data{end+1} = line;
end
fclose(fId);

% delete the part of the file padded with 0x1A
stop = 0;
while(~stop && ~isempty(data))
   uLastLine = unique(data{end});
   if ((length(uLastLine) == 1) && (uLastLine == hex2dec('1a')))
      data(end) = [];
   else
      stop = 1;
   end
end

% parse the data according to expected sections
configData = [];
currentStruct = [];
currentSectionNum = -1;
newSectionNum = -1;
for idL = 1:length(data)
   line = data{idL};

   % look for a new section header
   if (line(1) == '[')
      for idSection = 1:length(configSectionList)
         sectionName = configSectionList{idSection};
         if (strcmp(line, ['[' sectionName ']']))
            newSectionNum = idSection;
            break
         end
      end
      if (newSectionNum == -1)
         for idSection = 1:length(configSectionList)
            sectionName = configSectionList{idSection};
            if (sectionName(end) == '_')
               if (~isempty(strfind(line, sectionName)))
                  newSectionName = line(2:end-1);
                  configSectionList{end+1} = newSectionName;
                  configInfoStruct.(newSectionName) = configInfoStruct.(sectionName);
                  newSectionNum = length(configSectionList);
                  break
               end
            end
         end
      end
      if (newSectionNum == -1)
         fprintf('WARNING: read_apmt_config: Unexpected section (%s) found in file (%s)\n', ...
            line(2:end-1), a_inputFilePathName);
         newSectionNum = 0;
      end
   end
   
   % consider the new section
   if (newSectionNum ~= -1)
      if ((currentSectionNum ~= -1) && (currentSectionNum ~= 0))
         fieldName = configSectionList{currentSectionNum};
         if (~isfield(configData, fieldName)) % if multiple configurations are present in the file, only the first one should be considered (see 3aa9_091_01_apmt.ini)
            configData.(fieldName).raw = currentStruct;
            configData.(fieldName).num = [];
            configData.(fieldName).name = [];
            configData.(fieldName).fmt = [];
            configData.(fieldName).data = [];
         end
      end
      currentStruct = [];
      currentSectionNum = newSectionNum;
      newSectionNum = -1;
      continue
   end

   currentStruct{end+1} = line;
end

if ((currentSectionNum ~= -1) && (currentSectionNum ~= 0))
   fieldName = configSectionList{currentSectionNum};
   if (~isfield(configData, fieldName)) % if multiple configurations are present in the file, only the first one should be considered (see 3aa9_091_01_apmt.ini)
      configData.(fieldName).raw = currentStruct;
      configData.(fieldName).num = [];
      configData.(fieldName).name = [];
      configData.(fieldName).fmt = [];
      configData.(fieldName).data = [];
   end
end

% remove config information of sensors that are not in EMAP_1.P2 list
configData = clean_config_data(configData);

% retrieve technical information
fieldNames = fieldnames(configData);
for idF = 1:length(fieldNames)
   if (strcmp(fieldNames{idF}, 'MODEL'))
      continue
   end
   if (strcmp(fieldNames{idF}, 'GUI'))
      continue
   end
   if (strcmp(fieldNames{idF}, 'SENSOR_13'))
      continue
   end
   if (strcmp(fieldNames{idF}, 'SENSOR_16'))
      continue
   end
   if (strcmp(fieldNames{idF}, 'EXTTRIG'))
      continue
   end
   rawData = configData.(fieldNames{idF}).raw;
   for idI = 1:length(rawData)
      data = rawData{idI};

      % present in float 6902968 (first CTS5 UVP), should not be considered
      % should be considered from CTS5-USEA version (decId 126)
      if (a_decoderId == 124)
         if (strcmp(data, 'P60=0'))
            continue
         end
      elseif (ismember(a_decoderId, [128, 129, 130, 131, 132, 133, 135, 137, 138, 141, 142]))
         allowedNum = [configInfoStruct.(fieldNames{idF}){:}];
         allowedNum = [allowedNum.num];
         idFEq = strfind(data, '=');
         if (~isempty(idFEq))
            paramNum = str2double(data(2:idFEq(1)-1));
            if (~ismember(paramNum, allowedNum))
               fprintf('INFO: read_apmt_config: Parameter [%s].P%d is not in the configuration of decId %d floats - ignored\n', ...
                  fieldNames{idF}, paramNum, a_decoderId);
               continue
            end
         end
      end
      idFEq = strfind(data, '=');
      % manage known errors
      if (isempty(idFEq))
         if (strcmp(data, 'P6False'))
            dataOri = data;
            data = 'P6=False';
            fprintf('WARNING: read_apmt_config: ''%s'' replaced by ''%s'' in the ''%s'' section of the file: %s\n', ...
               dataOri, data, fieldNames{idF}, a_inputFilePathName);
            idFEq = strfind(data, '=');
         end
      end
      if (~isempty(idFEq))
         paramNum = str2num(data(2:idFEq(1)-1));
         paramInfoStruct = configInfoStruct.(fieldNames{idF}){paramNum+1};
         configData.(fieldNames{idF}).num{end+1} = paramInfoStruct.num;
         configData.(fieldNames{idF}).name{end+1} = paramInfoStruct.name;
         configData.(fieldNames{idF}).fmt{end+1} = paramInfoStruct.fmtOut;

         %          if ~(strcmp(fieldNames{idF}, 'TECHNICAL') && ((paramNum == 23) || (paramNum == 24)))
         [val, count, errmsg, nextindex] = sscanf(data(idFEq(1)+1:end), paramInfoStruct.fmtIn);
         if (isempty(errmsg))
            configData.(fieldNames{idF}).data{end+1} = val;
         else
            fprintf('WARNING: read_apmt_config: Unable to read data ''%s'' of section ''%s'' in file (%s)\n', ...
               data, fieldNames{idF}, a_inputFilePathName);
            configData.(fieldNames{idF}).data{end+1} = [];
         end
         %          else
         %             % multi dimentionnal parameter
         %             dataCell = split(data(idFEq(1)+1:end), ';');
         %             dataTab = cellfun(@str2num, dataCell);
         %             configData.(fieldNames{idF}).data{end+1} = dataTab';
         %          end
      else
         if (~any(strfind(data, '->')))
            fprintf('ERROR: read_apmt_config: ''='' not found in file (%s)\n', ...
               a_inputFilePathName);
         end
      end
   end
end

% duplicate SENSOR_14_PXX (RAMSES) into SENSOR_21_PXX (RAMSES2) except for XX = 54, 55, 56
if (isfield(configData, 'SENSOR_14') && isfield(configData, 'SENSOR_21'))
   for id = 1:length(configData.SENSOR_14.num)
      if (~ismember(configData.SENSOR_14.num{id}, [configData.SENSOR_21.num{:}]))
         configData.SENSOR_21.raw{end+1} = configData.SENSOR_14.raw{id};
         configData.SENSOR_21.num{end+1} = configData.SENSOR_14.num{id};
         configData.SENSOR_21.name{end+1} = configData.SENSOR_14.name{id};
         configData.SENSOR_21.fmt{end+1} = configData.SENSOR_14.fmt{id};
         configData.SENSOR_21.data{end+1} = configData.SENSOR_14.data{id};
      end
   end
end

o_configData = configData;

return

% ------------------------------------------------------------------------------
% Get the basic structure to read APMT configuration.
%
% SYNTAX :
%  [o_configSectionList, o_configInfoStruct] = init_config_info_struct(a_decoderId)
%
% INPUT PARAMETERS :
%   a_decoderId : float decoder Id
%
% OUTPUT PARAMETERS :
%   o_configSectionList : list of sections
%   o_configInfoStruct  : information on each section
%
% EXAMPLES :
%
% SEE ALSO : 
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   10/16/2018 - RNU - creation
% ------------------------------------------------------------------------------
function [o_configSectionList, o_configInfoStruct] = init_config_info_struct(a_decoderId)

% output parameters initialization
o_configSectionList = [];
o_configInfoStruct = [];

switch (a_decoderId)
   case {121, 122, 123}
      [o_configSectionList, o_configInfoStruct] = init_config_info_struct_121_to_123;
   case {124, 125}
      [o_configSectionList, o_configInfoStruct] = init_config_info_struct_124_125;
   case {126, 136}
      [o_configSectionList, o_configInfoStruct] = init_config_info_struct_126_136;
   case {127, 134}
      [o_configSectionList, o_configInfoStruct] = init_config_info_struct_127_134;
   case {128}
      [o_configSectionList, o_configInfoStruct] = init_config_info_struct_128;
   case {129, 130, 131, 132, 133, 137, 141}
      [o_configSectionList, o_configInfoStruct] = init_config_info_struct_129_to_133_137_141;
   case {135, 138, 142}
      [o_configSectionList, o_configInfoStruct] = init_config_info_struct_135_138_142;
   case {139, 140, 143, 144}
      [o_configSectionList, o_configInfoStruct] = init_config_info_struct_139_140_143_144;
   otherwise
      fprintf('ERROR: Don''t know how to initialize decoding structure for decoder Id #%d\n', ...
         a_decoderId);
      return
end

return

% ------------------------------------------------------------------------------
% Remove config information of sensors that are not in EMAP_1.P2 list
%
% SYNTAX :
%  [o_configData] = clean_config_data(a_configData)
%
% INPUT PARAMETERS :
%   a_configData : input config data structure
%
% OUTPUT PARAMETERS :
%   o_configData : output config data structure
%
% EXAMPLES :
%
% SEE ALSO : 
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   02/05/2026 - RNU - creation
% ------------------------------------------------------------------------------
function [o_configData] = clean_config_data(a_configData)

% output parameters initialization
o_configData = a_configData;


% retrieve the list of sensor Ids from EMAP_1.P2
sensorList = [];
if (isfield(o_configData, 'EMAP_1'))
   data = o_configData.EMAP_1.raw;
   idF = strfind(data, 'P2=');
   idF = find(~cellfun(@isempty, idF));  
   data = data{idF};
   idFEq = strfind(data, '=');
   data = textscan(data(idFEq+1:end), '%s', 'delimiter', ';');
   sensorList = str2double(data{:});
end

% check configuration data
if (~isempty(sensorList))

   % 2 – DO
   % 3 – OCR
   % 4 – ECO
   % 5 – SBEPH
   % 6 – CROVER
   % 7 – SUNA
   % 8 – UVP6
   % 12 – ECOV2
   % 13 – EXTTRIG
   % 14 – RAMSES
   % 15 – OPUS
   % 17 – MPE
   % 18 – HYDROC
   % 20 – IMU
   % 21 – RAMSES2
   % 22 – FLTRIDER
   % 23 – PAL
   % 24 – TRIDENTE
   % 25 – SENSO
   % 26 – RINKO

   fieldNames = fieldnames(o_configData);
   itempToDel = [];
   for idF = 1:length(fieldNames)
      switch (upper(fieldNames{idF}))
         case 'DO'
            if (~any(sensorList == 2))
               itempToDel{end+1} = 'DO';
            end
         case 'SENSOR_02'
            if (~any(sensorList == 2))
               itempToDel{end+1} = 'SENSOR_02';
            end
         case 'OCR'
            if (~any(sensorList == 3))
               itempToDel{end+1} = 'OCR';
            end
         case 'SENSOR_03'
            if (~any(sensorList == 3))
               itempToDel{end+1} = 'SENSOR_03';
            end
         case 'ECO'
            if (~any(sensorList == 4))
               itempToDel{end+1} = 'ECO';
            end
         case 'SENSOR_04'
            if (~any(sensorList == 4))
               itempToDel{end+1} = 'SENSOR_04';
            end
         case 'SBEPH'
            if (~any(sensorList == 5))
               itempToDel{end+1} = 'SBEPH';
            end
         case 'SENSOR_05'
            if (~any(sensorList == 5))
               itempToDel{end+1} = 'SENSOR_05';
            end
         case 'CROVER'
            if (~any(sensorList == 6))
               itempToDel{end+1} = 'CROVER';
            end
         case 'SENSOR_06'
            if (~any(sensorList == 6))
               itempToDel{end+1} = 'SENSOR_06';
            end
         case 'SUNA'
            if (~any(sensorList == 7))
               itempToDel{end+1} = 'SUNA';
            end
         case 'SENSOR_07'
            if (~any(sensorList == 7))
               itempToDel{end+1} = 'SENSOR_07';
            end
         case 'UVP6'
            if (~any(sensorList == 8))
               itempToDel{end+1} = 'UVP6';
            end
         case 'SENSOR_08'
            if (~any(sensorList == 8))
               itempToDel{end+1} = 'SENSOR_08';
            end
         case 'ECOV2'
            if (~any(sensorList == 12))
               itempToDel{end+1} = 'ECOV2';
            end
         case 'SENSOR_12'
            if (~any(sensorList == 12))
               itempToDel{end+1} = 'SENSOR_12';
            end
         case 'RAMSES'
            if (~any(sensorList == 14))
               itempToDel{end+1} = 'RAMSES';
            end
         case 'SENSOR_14'
            if (~any(sensorList == 14))
               itempToDel{end+1} = 'SENSOR_14';
            end
         case 'OPUS'
            if (~any(sensorList == 15))
               itempToDel{end+1} = 'OPUS';
            end
         case 'SENSOR_15'
            if (~any(sensorList == 15))
               itempToDel{end+1} = 'SENSOR_15';
            end
         case 'MPE'
            if (~any(sensorList == 17))
               itempToDel{end+1} = 'MPE';
            end
         case 'SENSOR_17'
            if (~any(sensorList == 17))
               itempToDel{end+1} = 'SENSOR_17';
            end
         case 'HYDROC'
            if (~any(sensorList == 18))
               itempToDel{end+1} = 'HYDROC';
            end
         case 'SENSOR_18'
            if (~any(sensorList == 18))
               itempToDel{end+1} = 'SENSOR_18';
            end
         case 'IMU'
            if (~any(sensorList == 20))
               itempToDel{end+1} = 'IMU';
            end
         case 'SENSOR_20'
            if (~any(sensorList == 20))
               itempToDel{end+1} = 'SENSOR_20';
            end
         case 'RAMSES2'
            if (~any(sensorList == 21))
               itempToDel{end+1} = 'RAMSES2';
            end
         case 'SENSOR_21'
            if (~any(sensorList == 21))
               itempToDel{end+1} = 'SENSOR_21';
            end
         case 'FLTRIDER'
            if (~any(sensorList == 22))
               itempToDel{end+1} = 'FLTRIDER';
            end
         case 'SENSOR_22'
            if (~any(sensorList == 22))
               itempToDel{end+1} = 'SENSOR_22';
            end
         case 'PAL'
            if (~any(sensorList == 23))
               itempToDel{end+1} = 'PAL';
            end
         case 'SENSOR_23'
            if (~any(sensorList == 23))
               itempToDel{end+1} = 'SENSOR_23';
            end
         case 'TRIDENTE'
            if (~any(sensorList == 24))
               itempToDel{end+1} = 'TRIDENTE';
            end
         case 'SENSOR_24'
            if (~any(sensorList == 24))
               itempToDel{end+1} = 'SENSOR_24';
            end
         case 'SENSO'
            if (~any(sensorList == 25))
               itempToDel{end+1} = 'SENSO';
            end
         case 'SENSOR_25'
            if (~any(sensorList == 25))
               itempToDel{end+1} = 'SENSOR_25';
            end
         case 'RINKO'
            if (~any(sensorList == 26))
               itempToDel{end+1} = 'RINKO';
            end
         case 'SENSOR_26'
            if (~any(sensorList == 26))
               itempToDel{end+1} = 'SENSOR_26';
            end
      end
   end

   % retrieve useless configuration data
   for idField = 1:length(itempToDel)
      o_configData = rmfield(o_configData, itempToDel{idField});
   end
end

return