% ------------------------------------------------------------------------------
% Read the CTD calibration file and retrieve useful data.
%
% SYNTAX :
%    [o_ctdCalibData] = get_ctd_meta_data_sbe(a_ctdConfigDirName, a_floatNum)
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
function [o_ctdCalibData] = get_ctd_meta_data_sbe(a_ctdConfigDirName, a_floatNum)

% output parameters initialization
o_ctdCalibData = [];


% redtrieve caliabration data structure and reference equations
[ctdCalibData, presRefEq, tempRefEq, psalRefEq] = get_ctd_calib_struct;

% in .cal we have only the coefficients
% in .json we have the coefficients and the equations
% we will process both finishing with .json to complete .cal coefficients

% look for the CTD .cal calibration file
found = 0;
ctdConfigDirName = [a_ctdConfigDirName '/SBE'];
files = dir([ctdConfigDirName '/' num2str(a_floatNum) '_*.cal']);
if (~isempty(files))
   found = 1;
   ctdCalFileName = [ctdConfigDirName '/' files(1).name];

   % retrieve calibration information
   fId = fopen(ctdCalFileName, 'r');
   if (fId ~= -1)

      calData = textscan(fId, '%s', 'delimiter', '=');
      fclose(fId);

      calData = calData{:};
      configName = strtrim(calData(1:2:end));
      configValue = strtrim(calData(2:2:end));

      for idS = 1:3
         if (idS == 1)
            sensorStruct = ctdCalibData.PRES;
            calibDate = 'PCALDATE';
         elseif (idS == 2)
            sensorStruct = ctdCalibData.TEMP;
            calibDate = 'TCALDATE';
         elseif (idS == 3)
            sensorStruct = ctdCalibData.PSAL;
            calibDate = 'CCALDATE';
         end
         fieldNames = fields(sensorStruct);
         for idC = 1:length(fieldNames)
            fieldName = fieldNames{idC};
            if (strcmp(fieldName, 'CALIB_DATE'))
               idF = find(strcmp(calibDate, configName), 1);
               if (~isempty(idF))
                  sensorStruct.(fieldName) = datestr(datenum(configValue{idF}, 'dd-mmm-yy'), 'yyyymmddHHMMSS');
               end
            elseif (strcmp(fieldName, 'SENSOR_SERIAL_NO'))
               idF = find(strcmp('SERIALNO', configName), 1);
               if (~isempty(idF))
                  sensorStruct.(fieldName) = configValue{idF};
               end
            elseif (strcmp(fieldName(1:4), 'SBE_'))
               if (idS == 3)
                  fieldName2 = fieldName(15:end);
                  if (length(fieldName2) == 1)
                     fieldName2 = ['C' fieldName2];
                  end
               else
                  fieldName2 = fieldName(15:end);
               end
               idF = find(strcmp(fieldName2, configName), 1);
               if (~isempty(idF))
                  sensorStruct.(fieldName) = configValue{idF};
               end
            else
               idF = find(strcmp(fieldName, configName), 1);
               if (~isempty(idF))
                  sensorStruct.(fieldName) = configValue{idF};
               end
            end
         end
         if (idS == 1)
            ctdCalibData.PRES = sensorStruct;
         elseif (idS == 2)
            ctdCalibData.TEMP = sensorStruct;
         elseif (idS == 3)
            ctdCalibData.PSAL = sensorStruct;
         end
      end
   else
      fprintf('ERROR: Unable to open file: %s\n', ctdCalFileName);
   end
end

% look for the CTD .json calibration file
files = dir([ctdConfigDirName '/' num2str(a_floatNum) '_*.json']);
if (~isempty(files))
   found = 1;
   ctdJsonFileName = [ctdConfigDirName '/' files(1).name];

   % retrieve calibration information
   calData = fileread(ctdJsonFileName);
   calData = jsondecode(calData);
   calDataStr = jsonencode(calData, 'PrettyPrint', true);

   paramFieldNames = [ ...
      {'PARAMETER_ACCURACY'} {'ACCURACY'}; ...
      {'PARAMETER_RESOLUTION'} {'RESOLUTION'}; ...
      {'PARAMETER_UNITS'} {'UNITS'}; ...
      {'PREDEPLOYMENT_CALIB_DATE'} {'CALIB_DATE'}; ...
      {'PREDEPLOYMENT_CALIB_EQUATION'} {'CALIB_EQUATION'}];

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
      fieldNames(strcmp('parameter_vendorinfo', fieldNames)) = [];
      for id = 1:length(fieldNames)
         fieldNameIn = fieldNames{id};
         if (strcmp(fieldNameIn, 'PREDEPLOYMENT_CALIB_COEFFICIENT_LIST'))
            calDataParamCoef = calDataParam.PREDEPLOYMENT_CALIB_COEFFICIENT_LIST;
            fieldNames2 = fields(calDataParamCoef);
            for id2 = 1:length(fieldNames2)
               fieldNameIn2 = fieldNames2{id2};
               prefix = ['SBE_' calDataSensor.SENSOR(14:end) '_COEF_'];
               fieldNameOut2 = [prefix fieldNameIn2];
               paramStruct.(fieldNameOut2) = calDataParamCoef.(fieldNameIn2);
            end
         else
            idF = find(strcmp(fieldNameIn, paramFieldNames(:, 1)), 1);
            if (~isempty(idF))
               fieldNameOut = paramFieldNames{idF, 2};
               if (strcmp(fieldNameOut, 'CALIB_DATE'))
                  paramStruct.(fieldNameOut) = datestr(datenum(calDataParam.(fieldNameIn)(1:20), 'yyyy-mm-dd HH:MM:SS'), 'yyyymmddHHMMSS');
               else
                  paramStruct.(fieldNameOut) = calDataParam.(fieldNameIn);
               end
            end
         end
      end

      fieldNames = fields(calDataSensor);
      fieldNames(end) = [];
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
   fprintf('ERROR: Float %d: No CTD calibration file found (in "%s")\n', ...
      a_floatNum, ctdConfigDirName);
end

% check that the calibration equation is the expected one
for idS = 1:3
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
   end

   if (~isempty(sensorStruct.CALIB_EQUATION))
      if (~any(strcmp(sensorStruct.CALIB_EQUATION, refEq)))
         fprintf('ERROR: Float %d: ''%s'' calibration equation is not one of the expected ones ("%s")\n', ...
            a_floatNum, paramName, sensorStruct.CALIB_EQUATION);
      end
   end
end

% create output structure (only one level depth)
for idS = 1:3
   if (idS == 1)
      sensorStruct = ctdCalibData.PRES;
      prefix = 'SBE_PRES_';
   elseif (idS == 2)
      sensorStruct = ctdCalibData.TEMP;
      prefix = 'SBE_TEMP_';
   elseif (idS == 3)
      sensorStruct = ctdCalibData.PSAL;
      prefix = 'SBE_PSAL_';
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
%    [o_ctdCalibStruct, o_presRefEquation, o_tempRefEquation, o_psalRefEquation] = get_ctd_calib_struct
%
% INPUT PARAMETERS :
%
% OUTPUT PARAMETERS :
%   o_ctdCalibData    : CTD calibaration data information
%   o_presRefEquation : PRES reference calibration equation(s)
%   o_tempRefEquation : TEMP reference calibration equation(s)
%   o_psalRefEquation : PSAL reference calibration equation(s)
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   11/02/2026 - RNU - creation
% ------------------------------------------------------------------------------
function [o_ctdCalibStruct, o_presRefEquation, o_tempRefEquation, o_psalRefEquation] = get_ctd_calib_struct

PRES = [];
PRES.ACCURACY = [];
PRES.RESOLUTION = [];
PRES.UNITS = [];
PRES.CALIB_DATE = [];
PRES.CALIB_EQUATION = [];
PRES.SBE_PRES_COEF_PTHA0 = 'not available';
PRES.SBE_PRES_COEF_PTHA1 = 'not available';
PRES.SBE_PRES_COEF_PTHA2 = 'not available';
PRES.SBE_PRES_COEF_PTCA0 = 'not available';
PRES.SBE_PRES_COEF_PTCA1 = 'not available';
PRES.SBE_PRES_COEF_PTCA2 = 'not available';
PRES.SBE_PRES_COEF_PTCB0 = 'not available';
PRES.SBE_PRES_COEF_PTCB1 = 'not available';
PRES.SBE_PRES_COEF_PTCB2 = 'not available';
PRES.SBE_PRES_COEF_PA0 = 'not available';
PRES.SBE_PRES_COEF_PA1 = 'not available';
PRES.SBE_PRES_COEF_PA2 = 'not available';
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
TEMP.SBE_TEMP_COEF_TA0 = 'not available';
TEMP.SBE_TEMP_COEF_TA1 = 'not available';
TEMP.SBE_TEMP_COEF_TA2 = 'not available';
TEMP.SBE_TEMP_COEF_TA3 = 'not available';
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
PSAL.SBE_CNDC_COEF_WBOTC = 'not available';
PSAL.SBE_CNDC_COEF_CTCOR = 'not available';
PSAL.SBE_CNDC_COEF_CPCOR = 'not available';
PSAL.SBE_CNDC_COEF_G = 'not available';
PSAL.SBE_CNDC_COEF_H = 'not available';
PSAL.SBE_CNDC_COEF_I = 'not available';
PSAL.SBE_CNDC_COEF_J = 'not available';
PSAL.SENSOR = [];
PSAL.SENSOR_MAKER = [];
PSAL.SENSOR_MODEL = [];
PSAL.SENSOR_SERIAL_NO = [];
PSAL.SENSOR_FIRMWARE_VERSION = [];

% output parameters
o_ctdCalibStruct = struct( ...
   'PRES', PRES, ...
   'TEMP', TEMP, ...
   'PSAL', PSAL ...
   );

o_presRefEquation = [];
o_tempRefEquation = [{'n = Instrument Output (counts); Temperature (degC ITS-90) = 1/{TA0 + TA1[ln(n)] + TA2[ln^2(n)] + TA3[ln^3(n)]} - 273.15'}];
o_psalRefEquation = [{'f = Instrument Output (Hz) * sqrt(1.0 + WBOTC * t) / 1000.0; t = temperature (degC ITS-90); p = pressure (dbar); d = CTCOR; e = CPCOR; Conductivity (S/m) = (G + H * f^2+ I * f^3 + J * f^4) / (1 + d * t + e * p); PSAL (psu) = PSS-78 (temperature, conductivity, hydrostatic pressure)'}];

return
