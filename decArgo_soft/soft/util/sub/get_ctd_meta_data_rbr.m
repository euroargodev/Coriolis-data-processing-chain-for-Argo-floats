% ------------------------------------------------------------------------------
% Read the CTD calibration file and retrieve useful data.
%
% SYNTAX :
%    [o_ctdCalibData] = get_ctd_meta_data_rbr(a_ctdConfigDirName, a_floatNum)
%
% INPUT PARAMETERS :
%   a_ctdConfigDirName : directory of CTD calibration data file
%   a_floatNum         : float WMO number
%
% OUTPUT PARAMETERS :
%   o_ctdCalibData : CTD calibaration data information
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   11/02/2026 - RNU - creation
% ------------------------------------------------------------------------------
function [o_ctdCalibData] = get_ctd_meta_data_rbr(a_ctdConfigDirName, a_floatNum)

% output parameters initialization
o_ctdCalibData = [];


% redtrieve caliabration data structure and reference equations
[ctdCalibData, presRefEq, tempRefEq, psalRefEq, tempCndcRefEq] = get_ctd_calib_struct;

% we can have .txt and .json files
% if both are present we will use the .json one

% look for the CTD .json calibration file
found = 0;
ctdConfigDirName = [a_ctdConfigDirName '/RBR'];
files = dir([ctdConfigDirName '/' num2str(a_floatNum) '_*.json']);
if (~isempty(files))
   found = 1;
   ctdJsonFileName = [ctdConfigDirName '/' files(1).name];

   % retrieve calibration information
   calData = fileread(ctdJsonFileName);
   calData = jsondecode(calData);
   calDataStr = jsonencode(calData, 'PrettyPrint', true);

   paramFieldNames = [ ...
      {'PARAMETER_UNITS'} {'UNITS'}; ...
      {'PARAMETER_ACCURACY'} {'ACCURACY'}; ...
      {'PARAMETER_RESOLUTION'} {'RESOLUTION'}; ...
      {'PREDEPLOYMENT_CALIB_EQUATION'} {'CALIB_EQUATION'}; ...
      {'PREDEPLOYMENT_CALIB_DATE'} {'CALIB_DATE'}];

   for idP = 1:length(calData.PARAMETERS)
      calDataParam = calData.PARAMETERS(idP);
      for idS = 1:length(calData.SENSORS)
         if (strcmp(calDataParam.PARAMETER_SENSOR, calData.SENSORS(idS).SENSOR))
            break
         end
      end
      calDataSensor = calData.SENSORS(idS);
      paramStruct = ctdCalibData.(calDataParam.PARAMETER(10:end));

      fieldNames = fields(calDataParam);
      fieldNames(strcmp('parameter_vendorinfo', fieldNames) | ...
         strcmp('predeployment_vendorinfo', fieldNames)) = [];
      for id = 1:length(fieldNames)
         fieldNameIn = fieldNames{id};
         if (strcmp(fieldNameIn, 'PREDEPLOYMENT_CALIB_COEFFICIENT_LIST'))
            calDataParamCoef = calDataParam.PREDEPLOYMENT_CALIB_COEFFICIENT_LIST;
            fieldNames2 = fields(calDataParamCoef);
            for id2 = 1:length(fieldNames2)
               fieldNameIn2 = fieldNames2{id2};
               prefix = ['RBR_' calDataSensor.SENSOR(14:end) '_COEF_'];
               fieldNameOut2 = [prefix fieldNameIn2];
               paramStruct.(fieldNameOut2) = calDataParamCoef.(fieldNameIn2);
            end
         else
            idF = find(strcmp(fieldNameIn, paramFieldNames(:, 1)), 1);
            if (~isempty(idF))
               fieldNameOut = paramFieldNames{idF, 2};
               value = calDataParam.(fieldNameIn);
               switch (fieldNameOut)
                  case {'UNITS', 'ACCURACY', 'RESOLUTION'}
                     idF2 = strfind(value, ' ');
                     if (~isempty(idF2))
                        value = value(1:idF2(1)-1);
                     end
                  case 'CALIB_DATE'
                     value = datestr(datenum(value, 'yyyy-mm-dd'), 'yyyymmddHHMMSS');
               end
               paramStruct.(fieldNameOut) = value;
            end
         end
      end

      fieldNames = fields(calDataSensor);
      fieldNames(strcmp('sensor_vendorinfo', fieldNames)) = [];
      for id = 1:length(fieldNames)
         value = calDataSensor.(fieldNames{id});
         if ((length(value) > 10) && ismember(fieldNames{id}, [{'SENSOR'} {'SENSOR_MAKER'} {'SENSOR_MODEL'}]))
            value = value(10:end);
         end
         paramStruct.(fieldNames{id}) = value;
      end

      ctdCalibData.(calDataParam.PARAMETER(10:end)) = paramStruct;
   end
end

if (~found)
   % look for the CTD .txt calibration file
   ctdConfigDirName = [a_ctdConfigDirName '/RBR'];
   files = dir([ctdConfigDirName '/' num2str(a_floatNum) '_*.txt']);
   if (~isempty(files))

      % retrieve calibration information
      ctdCalFileName = [ctdConfigDirName '/' files(1).name];
      fId = fopen(ctdCalFileName, 'r');
      if (fId ~= -1)

         calData = [];
         while (1)
            line = fgetl(fId);
            if (line == -1)
               break
            end
            calData{end+1} = line;
         end
         fclose(fId);

         % retrieve useful information
         usefulList = [ ...
            {'CTD_PRES'} ...
            {'CTD_TEMP'} ...
            {'CTD_CNDC'} ...
            {'CTD_TEMP_CNDC'} ...
            {'PRES'} ...
            {'TEMP'} ...
            {'PSAL'} ...
            {'TEMP_CNDC'} ...
            ];
         configName = [];
         configValue = [];
         for idL = 1:length(calData)
            line = calData{idL};

            idF = strfind(line, ':');
            if (~isempty(idF))
               labels = split(line(1:idF(1)-1), ' ');
               if (ismember(labels{1}, usefulList))
                  fieldName = [labels{1} '_' labels{2}];
                  fieldValue = strtrim(line(idF(1)+1:end));
                  if (any(strfind(fieldName, '_ACCURACY')) || any(strfind(fieldName, '_RESOLUTION')))
                     idF2 = strfind(fieldValue, ' ');
                     fieldValue = fieldValue(1:idF2(1)-1);
                  end
                  configName{end+1} = fieldName;
                  configValue{end+1} = fieldValue;
               end
            end
         end

         for idC = 1:length(configName)
            switch (configName{idC})

               case 'CTD_PRES_SENSOR_MAKER'
                  ctdCalibData.PRES.SENSOR_MAKER = configValue{idC};
               case 'CTD_PRES_SENSOR_MODEL'
                  ctdCalibData.PRES.SENSOR_MODEL = configValue{idC};
               case 'CTD_PRES_SENSOR_SERIAL_NO'
                  ctdCalibData.PRES.SENSOR_SERIAL_NO = configValue{idC};
               case 'PRES_PARAMETER_UNITS'
                  ctdCalibData.PRES.UNITS = configValue{idC};
               case 'PRES_PARAMETER_ACCURACY'
                  ctdCalibData.PRES.ACCURACY = configValue{idC};
               case 'PRES_PARAMETER_RESOLUTION'
                  ctdCalibData.PRES.RESOLUTION = configValue{idC};
               case 'PRES_PREDEPLOYMENT_CALIB_EQUATION'
                  ctdCalibData.PRES.CALIB_EQUATION = configValue{idC};
               case 'PRES_PREDEPLOYMENT_CALIB_COEFFICIENT'
                  calibCoef = configValue{idC};
                  calibCoef = textscan(calibCoef, '%s', 'delimiter', ',');
                  calibCoef = strtrim(calibCoef{:});
                  for id = 1:length(calibCoef)
                     coef = textscan(calibCoef{id}, '%s', 'delimiter', '=');
                     coef = strtrim(coef{:});
                     ctdCalibData.PRES.(['RBR_PRES_COEF_' coef{1}]) = coef{2};
                  end
               case 'PRES_PREDEPLOYMENT_CALIB_COMMENT'
                  calibComment = configValue{idC};
                  calibComment = textscan(calibComment, '%s', 'delimiter', ':');
                  calibComment = strtrim(calibComment{:});
                  idF = find(strcmp('Calibration date', calibComment), 1);
                  if (~isempty(idF))
                     ctdCalibData.PRES.CALIB_DATE = datestr(datenum(calibComment{idF+1}, 'yy-mm-dd'), 'yyyymmddHHMMSS');
                  end

               case 'CTD_TEMP_SENSOR_MAKER'
                  ctdCalibData.TEMP.SENSOR_MAKER = configValue{idC};
               case 'CTD_TEMP_SENSOR_MODEL'
                  ctdCalibData.TEMP.SENSOR_MODEL = configValue{idC};
               case 'CTD_TEMP_SENSOR_SERIAL_NO'
                  ctdCalibData.TEMP.SENSOR_SERIAL_NO = configValue{idC};
               case 'TEMP_PARAMETER_UNITS'
                  ctdCalibData.TEMP.UNITS = configValue{idC};
               case 'TEMP_PARAMETER_ACCURACY'
                  ctdCalibData.TEMP.ACCURACY = configValue{idC};
               case 'TEMP_PARAMETER_RESOLUTION'
                  ctdCalibData.TEMP.RESOLUTION = configValue{idC};
               case 'TEMP_PREDEPLOYMENT_CALIB_EQUATION'
                  ctdCalibData.TEMP.CALIB_EQUATION = configValue{idC};
               case 'TEMP_PREDEPLOYMENT_CALIB_COEFFICIENT'
                  calibCoef = configValue{idC};
                  calibCoef = textscan(calibCoef, '%s', 'delimiter', ',');
                  calibCoef = strtrim(calibCoef{:});
                  for id = 1:length(calibCoef)
                     coef = textscan(calibCoef{id}, '%s', 'delimiter', '=');
                     coef = strtrim(coef{:});
                     ctdCalibData.TEMP.(['RBR_TEMP_COEF_' coef{1}]) = coef{2};
                  end
               case 'TEMP_PREDEPLOYMENT_CALIB_COMMENT'
                  calibComment = configValue{idC};
                  calibComment = textscan(calibComment, '%s', 'delimiter', ':');
                  calibComment = strtrim(calibComment{:});
                  idF = find(strcmp('Calibration date', calibComment), 1);
                  if (~isempty(idF))
                     ctdCalibData.TEMP.CALIB_DATE = datestr(datenum(calibComment{idF+1}, 'yy-mm-dd'), 'yyyymmddHHMMSS');
                  end

               case 'CTD_CNDC_SENSOR_MAKER'
                  ctdCalibData.PSAL.SENSOR_MAKER = configValue{idC};
               case 'CTD_CNDC_SENSOR_MODEL'
                  ctdCalibData.PSAL.SENSOR_MODEL = configValue{idC};
               case 'CTD_CNDC_SENSOR_SERIAL_NO'
                  ctdCalibData.PSAL.SENSOR_SERIAL_NO = configValue{idC};
               case 'PSAL_PARAMETER_UNITS'
                  ctdCalibData.PSAL.UNITS = configValue{idC};
               case 'PSAL_PARAMETER_ACCURACY'
                  ctdCalibData.PSAL.ACCURACY = configValue{idC};
               case 'PSAL_PARAMETER_RESOLUTION'
                  ctdCalibData.PSAL.RESOLUTION = configValue{idC};
               case 'PSAL_PREDEPLOYMENT_CALIB_EQUATION'
                  ctdCalibData.PSAL.CALIB_EQUATION = configValue{idC};
               case 'PSAL_PREDEPLOYMENT_CALIB_COEFFICIENT'
                  calibCoef = configValue{idC};
                  calibCoef = textscan(calibCoef, '%s', 'delimiter', ',');
                  calibCoef = strtrim(calibCoef{:});
                  for id = 1:length(calibCoef)
                     coef = textscan(calibCoef{id}, '%s', 'delimiter', '=');
                     coef = strtrim(coef{:});
                     ctdCalibData.PSAL.(['RBR_CNDC_COEF_' coef{1}]) = coef{2};
                  end
               case 'PSAL_PREDEPLOYMENT_CALIB_COMMENT'
                  calibComment = configValue{idC};
                  calibComment = textscan(calibComment, '%s', 'delimiter', ':');
                  calibComment = strtrim(calibComment{:});
                  idF = find(strcmp('Calibration date', calibComment), 1);
                  if (~isempty(idF))
                     ctdCalibData.PSAL.CALIB_DATE = datestr(datenum(calibComment{idF+1}, 'yy-mm-dd'), 'yyyymmddHHMMSS');
                  end

               case 'CTD_TEMP_CNDC_SENSOR_MAKER'
                  ctdCalibData.TEMP_CNDC.SENSOR_MAKER = configValue{idC};
               case 'CTD_TEMP_CNDC_SENSOR_MODEL'
                  ctdCalibData.TEMP_CNDC.SENSOR_MODEL = configValue{idC};
               case 'CTD_TEMP_CNDC_SENSOR_SERIAL_NO'
                  ctdCalibData.TEMP_CNDC.SENSOR_SERIAL_NO = configValue{idC};
               case 'TEMP_CNDC_PARAMETER_UNITS'
                  ctdCalibData.TEMP_CNDC.UNITS = configValue{idC};
               case 'TEMP_CNDC_PARAMETER_ACCURACY'
                  ctdCalibData.TEMP_CNDC.ACCURACY = configValue{idC};
               case 'TEMP_CNDC_PARAMETER_RESOLUTION'
                  ctdCalibData.TEMP_CNDC.RESOLUTION = configValue{idC};
               case 'TEMP_CNDC_PREDEPLOYMENT_CALIB_EQUATION'
                  ctdCalibData.TEMP_CNDC.CALIB_EQUATION = configValue{idC};
               case 'TEMP_CNDC_PREDEPLOYMENT_CALIB_COEFFICIENT'
                  calibCoef = configValue{idC};
                  calibCoef = textscan(calibCoef, '%s', 'delimiter', ',');
                  calibCoef = strtrim(calibCoef{:});
                  for id = 1:length(calibCoef)
                     coef = textscan(calibCoef{id}, '%s', 'delimiter', '=');
                     coef = strtrim(coef{:});
                     ctdCalibData.TEMP_CNDC.(['RBR_TEMP_CNDC_COEF_' coef{1}]) = coef{2};
                  end
               case 'TEMP_CNDC_PREDEPLOYMENT_CALIB_COMMENT'
                  calibComment = configValue{idC};
                  calibComment = textscan(calibComment, '%s', 'delimiter', ':');
                  calibComment = strtrim(calibComment{:});
                  idF = find(strcmp('Calibration date', calibComment), 1);
                  if (~isempty(idF))
                     ctdCalibData.TEMP_CNDC.CALIB_DATE = datestr(datenum(calibComment{idF+1}, 'yy-mm-dd'), 'yyyymmddHHMMSS');
                  end

               otherwise
                  fprintf('ERROR: Float %d: Not managed CTD meta-data ''%s''\n', ...
                     a_floatNum, configName{idC});
            end
         end
      else
         fprintf('ERROR: Float %d: Unable to open file: %s\n', ...
            a_floatNum, ctdCalFileName);
      end
   end
end

if (~found)
   fprintf('ERROR: Float %d: No CTD calibration file found (in "%s")\n', ...
      a_floatNum, ctdConfigDirName);
end

% check that the calibration equation is the expected one
for idS = 1:4
   if (idS == 1)
      sensorStruct = ctdCalibData.PRES;
      refEq = presRefEq;
      paramName = 'PRES';
   elseif (idS == 2)
      sensorStruct = ctdCalibData.TEMP;
      refEq = tempRefEq;
      paramName = 'TEMP';
   elseif (idS == 3)
      sensorStruct = ctdCalibData.PSAL;
      refEq = psalRefEq;
      paramName = 'PSAL';
   elseif (idS == 4)
      sensorStruct = ctdCalibData.TEMP_CNDC;
      refEq = tempCndcRefEq;
      paramName = 'TEMP_CNDC';
   end

   if (~isempty(sensorStruct.CALIB_EQUATION))
      if (~any(strcmp(sensorStruct.CALIB_EQUATION, refEq)))
         fprintf('ERROR: Float %d: ''%s'' calibration equation is not one of the expected ones ("%s")\n', ...
            a_floatNum, paramName, sensorStruct.CALIB_EQUATION);
      end
   end
end

% create output structure
for idS = 1:4
   if (idS == 1)
      sensorStruct = ctdCalibData.PRES;
      prefix = 'RBR_PRES_';
   elseif (idS == 2)
      sensorStruct = ctdCalibData.TEMP;
      prefix = 'RBR_TEMP_';
   elseif (idS == 3)
      sensorStruct = ctdCalibData.PSAL;
      prefix = 'RBR_PSAL_';
   elseif (idS == 4)
      sensorStruct = ctdCalibData.TEMP_CNDC;
      prefix = 'RBR_TEMP_CNDC_';
   end

   fieldNames = fields(sensorStruct);
   for id = 1:length(fieldNames)
      fieldNameIn = fieldNames{id};
      if ((length(fieldNameIn) > length(prefix)) && strcmp(fieldNameIn(1:length(prefix)), prefix))
         fieldNameOut = fieldNameIn;
      else
         fieldNameOut = [prefix fieldNameIn];
      end
      o_ctdCalibData.(fieldNameOut) = sensorStruct.(fieldNameIn);
   end
end

return

% ------------------------------------------------------------------------------
% Get the basic structure to store CTD calibration data.
%
% SYNTAX :
%    [o_ctdCalibStruct, o_presRefEquation, o_tempRefEquation, ...
%      o_psalRefEquation, o_tempCndcRefEquation] = get_ctd_calib_struct
%
% INPUT PARAMETERS :
%
% OUTPUT PARAMETERS :
%   o_ctdCalibData        : CTD calibaration data information
%   o_presRefEquation     : PRES reference calibration equation(s)
%   o_tempRefEquation     : TEMP reference calibration equation(s)
%   o_psalRefEquation     : PSAL reference calibration equation(s)
%   o_tempCndcRefEquation : TEMP_CNDC reference calibration equation(s)
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   11/02/2026 - RNU - creation
% ------------------------------------------------------------------------------
function [o_ctdCalibStruct, o_presRefEquation, o_tempRefEquation, ...
   o_psalRefEquation, o_tempCndcRefEquation] = get_ctd_calib_struct

PRES = [];
PRES.ACCURACY = [];
PRES.RESOLUTION = [];
PRES.UNITS = [];
PRES.CALIB_DATE = [];
PRES.CALIB_EQUATION = [];
PRES.RBR_PRES_COEF_C0 = 'not available';
PRES.RBR_PRES_COEF_C1 = 'not available';
PRES.RBR_PRES_COEF_C2 = 'not available';
PRES.RBR_PRES_COEF_C3 = 'not available';
PRES.RBR_PRES_COEF_X0 = 'not available';
PRES.RBR_PRES_COEF_X1 = 'not available';
PRES.RBR_PRES_COEF_X2 = 'not available';
PRES.RBR_PRES_COEF_X3 = 'not available';
PRES.RBR_PRES_COEF_X4 = 'not available';
PRES.RBR_PRES_COEF_X5 = 'not available';
PRES.SENSOR = [];
PRES.SENSOR_MAKER = [];
PRES.SENSOR_MODEL = [];
PRES.SENSOR_SERIAL_NO = [];
PRES.SENSOR_FIRMWARE_VERSION = [];

TEMP = [];
TEMP.ACCURACY = [];
TEMP.RESOLUTION = [];
TEMP.UNITS = [];
TEMP.CALIB_DATE = [];
TEMP.CALIB_EQUATION = [];
TEMP.RBR_TEMP_COEF_C0 = 'not available';
TEMP.RBR_TEMP_COEF_C1 = 'not available';
TEMP.RBR_TEMP_COEF_C2 = 'not available';
TEMP.RBR_TEMP_COEF_C3 = 'not available';
TEMP.SENSOR = [];
TEMP.SENSOR_MAKER = [];
TEMP.SENSOR_MODEL = [];
TEMP.SENSOR_SERIAL_NO = [];
TEMP.SENSOR_FIRMWARE_VERSION = [];

PSAL = [];
PSAL.ACCURACY = [];
PSAL.RESOLUTION = [];
PSAL.UNITS = [];
PSAL.CALIB_DATE = [];
PSAL.CALIB_EQUATION = [];
PSAL.RBR_CNDC_COEF_C0 = 'not available';
PSAL.RBR_CNDC_COEF_C1 = 'not available';
PSAL.RBR_CNDC_COEF_C2 = 'not available';
PSAL.RBR_CNDC_COEF_X0 = 'not available';
PSAL.RBR_CNDC_COEF_X1 = 'not available';
PSAL.RBR_CNDC_COEF_X2 = 'not available';
PSAL.RBR_CNDC_COEF_X3 = 'not available';
PSAL.RBR_CNDC_COEF_X4 = 'not available';
PSAL.RBR_CNDC_COEF_X5 = 'not available';
PSAL.RBR_CNDC_COEF_X6 = 'not available';
PSAL.SENSOR = [];
PSAL.SENSOR_MAKER = [];
PSAL.SENSOR_MODEL = [];
PSAL.SENSOR_SERIAL_NO = [];
PSAL.SENSOR_FIRMWARE_VERSION = [];

TEMP_CNDC = [];
TEMP_CNDC.ACCURACY = [];
TEMP_CNDC.RESOLUTION = [];
TEMP_CNDC.UNITS = [];
TEMP_CNDC.CALIB_DATE = [];
TEMP_CNDC.CALIB_EQUATION = [];
TEMP_CNDC.RBR_TEMP_CNDC_COEF_C0 = 'not available';
TEMP_CNDC.RBR_TEMP_CNDC_COEF_C1 = 'not available';
TEMP_CNDC.RBR_TEMP_CNDC_COEF_C2 = 'not available';
TEMP_CNDC.RBR_TEMP_CNDC_COEF_C3 = 'not available';
TEMP_CNDC.SENSOR = [];
TEMP_CNDC.SENSOR_MAKER = [];
TEMP_CNDC.SENSOR_MODEL = [];
TEMP_CNDC.SENSOR_SERIAL_NO = [];
TEMP_CNDC.SENSOR_FIRMWARE_VERSION = [];

% output parameters
o_ctdCalibStruct = struct( ...
   'PRES', PRES, ...
   'TEMP', TEMP, ...
   'PSAL', PSAL, ...
   'TEMP_CNDC', TEMP_CNDC ...
   );

o_presRefEquation = [{'Pcorr = X0+(Pmeas-X0-X1*(Tpres-X5)-X2*(Tpres-X5)^2-X3*(Tpres-X5)^3)/(1+X4*(Tpres-X5)); Pmeas = C0+C1*VR+C2*VR^2+C3*VR^3;'}];
o_tempRefEquation = [{'Temperature = 1/(C0+C1*ln(1/VR-1)+C2*ln(1/VR-1)^2+C3*ln(1/VR-1)^3)-273.15;'}];
o_psalRefEquation = [{'Salinity = PSS-78 (Temperature, Ccorr, Hydrostatic Pressure); Ccorr = (Cmeas-X0*(Tcond-X5))/(1+ X1*(Tcond-X5)+X2*(Pcorr-X6)+X3*(Pcorr-X6)^2+X4*(Pcorr-X6)^3); Cmeas = C0+C1*C2*VR;'}];
o_tempCndcRefEquation = [{'Temperature = 1/(C0+C1*ln(1/VR-1)+C2*ln(1/VR-1)^2+C3*ln(1/VR-1)^3)-273.15;'}];

return
