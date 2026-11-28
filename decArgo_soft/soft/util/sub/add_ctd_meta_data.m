% ------------------------------------------------------------------------------
% Add the CTD meta-data to the meta-data structure.
%
% SYNTAX :
%    [o_metaStruct] = add_ctd_meta_data(a_metaStruct, a_ctdConfigDirName, a_floatNum)
%
% INPUT PARAMETERS :
%   a_metaStruct       : input meta-data structure
%   a_ctdConfigDirName : directory of CTD calibration data file
%   a_floatNum         : float WMO number
%
% OUTPUT PARAMETERS :
%   o_metaStruct : output meta-data structure
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   11/02/2026 - RNU - creation
% ------------------------------------------------------------------------------
function [o_metaStruct] = add_ctd_meta_data(a_metaStruct, a_ctdConfigDirName, a_floatNum)

% output parameters initialization
o_metaStruct = a_metaStruct;


% determine the CTD maker
sensorList = a_metaStruct.SENSOR;
sensorMakerList = a_metaStruct.SENSOR_MAKER;
ctdMaker = '';
idF = find(strcmp('CTD_TEMP', sensorList), 1);
if (~isempty(idF))
   idF = find(strcmp('CTD_CNDC', sensorList), 1);
end
if (~isempty(idF))
   if (strcmp(sensorMakerList{idF}, 'SBE'))
      ctdMaker = 'SBE';
   elseif (strcmp(sensorMakerList{idF}, 'RBR'))
      ctdMaker = 'RBR';
   end
end

if (isempty(ctdMaker))
   fprintf('ERROR: Float %d: Unable to determine CTD maker - stop\n', ...
      a_floatNum);
   return
end

% retrieve CTD meta-data
switch (ctdMaker)
   case 'SBE'
      ctdMetaData = get_ctd_meta_data_sbe(a_ctdConfigDirName, a_floatNum);
   case 'RBR'
      ctdMetaData = get_ctd_meta_data_rbr(a_ctdConfigDirName, a_floatNum);
end

% check consistency of information that will not be used in "update_meta_data.m"
% compare CTD meta-data file data with BDD data
ctdSensorList = [ ...
   {'CTD_PRES'}; ...
   {'CTD_TEMP'}; ...
   {'CTD_CNDC'}; ...
   {'CTD_TEMP_CNDC'} ...
   ];
sensorMetaList = [ ...
   {'SENSOR_MAKER'}; ...
   {'SENSOR_MODEL'}; ...
   {'SENSOR_SERIAL_NO'} ...
   ];
ctdMetaField = [ ...
   {[ctdMaker '_PRES_SENSOR_MAKER']} {[ctdMaker '_PRES_SENSOR_MODEL']} {[ctdMaker '_PRES_SENSOR_SERIAL_NO']}; ...
   {[ctdMaker '_TEMP_SENSOR_MAKER']} {[ctdMaker '_TEMP_SENSOR_MODEL']} {[ctdMaker '_TEMP_SENSOR_SERIAL_NO']}; ...
   {[ctdMaker '_PSAL_SENSOR_MAKER']} {[ctdMaker '_PSAL_SENSOR_MODEL']} {[ctdMaker '_PSAL_SENSOR_SERIAL_NO']}; ...
   {[ctdMaker '_TEMP_CNDC_SENSOR_MAKER']} {[ctdMaker '_TEMP_CNDC_SENSOR_MODEL']} {[ctdMaker '_TEMP_CNDC_SENSOR_SERIAL_NO']} ...
   ];

for idS = 1:length(ctdSensorList)
   sensorName = ctdSensorList{idS};

   % look for current sensor name in meta-data sensor list
   if (isfield(o_metaStruct, 'SENSOR'))
      sensorNames = o_metaStruct.SENSOR;
      sensorNum = -1;
      for id = 1:length(sensorNames)
         if (strcmp(sensorName, sensorNames{id}))
            sensorNum = id;
            break
         end
      end
      if (sensorNum > 0)
         for idM = 1:length(sensorMetaList)
            metaName = sensorMetaList{idM};

            if (isfield(o_metaStruct, metaName) && isfield(ctdMetaData, ctdMetaField{idS, idM}))
               if (~isempty(o_metaStruct.(metaName)) && ~isempty(ctdMetaData.(ctdMetaField{idS, idM})))
                  metaDb = o_metaStruct.(metaName);
                  metaDb = metaDb{sensorNum};
                  metaFile = ctdMetaData.(ctdMetaField{idS, idM});
                  if (~strcmp(metaDb, metaFile))
                     fprintf('ERROR: Float #%d: Sensor ''%s'': ''%s'' differ in BDD (''%s'') and in calibration file (''%s'') - check consistency\n', ...
                        a_floatNum, sensorName, metaName, metaDb, metaFile);
                  end
               end
            end
         end
      end
   end
end

o_metaStruct.CALIBRATION_COEFFICIENT.CTD = ctdMetaData;

return
