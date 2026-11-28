% ------------------------------------------------------------------------------
% Read and decode FLOATRIDER .eng file and create CSV or NetCDF output
% (depending of decoder used).
%
% SYNTAX :
% [o_outputFilePathNameList] = decode_floatrider_eng_file( ...
%    a_inputFilePathNameList, a_cycleNum, a_outputDirName)
%
% INPUT PARAMETERS :
%   a_inputFilePathNameList : list of input file path names
%   a_cycleNum              : cycle number
%   a_outputDirName         : output directory
%
% OUTPUT PARAMETERS :
%   o_outputFilePathNameList : list of output file path names
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   04/20/2026 - RNU - creation
% ------------------------------------------------------------------------------
function [o_outputFilePathNameList] = decode_floatrider_eng_file( ...
   a_inputFilePathNameList, a_cycleNum, a_outputDirName)

% current float WMO number
global g_decArgo_floatNum;

% output CSV file Id
global g_decArgo_outputCsvFileId;

% default values
global g_decArgo_janFirst1950InMatlab;

% to store FLOATRIDER data
global g_decArgo_floatriderData;

% output parameters initialization
o_outputFilePathNameList = [];


ncData = [];
ncData.type1 = [];
ncData.type2 = [];
ncData.type3 = [];
for idFile = 1:length(a_inputFilePathNameList)
   filePathName = a_inputFilePathNameList{idFile};

   [~, fileName, fileExtension] = fileparts(filePathName);
   outputFileName = [fileName, fileExtension];
   if (any(strfind(outputFileName, 'logavg')))
      type = 2;
   elseif (any(strfind(outputFileName, 'motors')))
      type = 3;
   else
      type = 1;
   end

   % read the input file
   if ~(exist(filePathName, 'file') == 2)
      fprintf('ERROR: Float #%d: Input file not found: %s\n', g_decArgo_floatNum, filePathName);
      return
   end

   fId = fopen(filePathName, 'r');
   if (fId == -1)
      fprintf('ERROR: Float #%d: Error while opening file: %s\n', g_decArgo_floatNum, filePathName);
      return
   end
   data = fread(fId);
   fclose(fId);

   data = data';
   idStartLine = find(data == 37); % '%'
   dataStart = -1;
   dataStop = -1;
   dataMeas = [];
   metaStruct = [];
   for id = 1 :length(idStartLine)

      idF1 = find(data(idStartLine(id):end) == 58, 1, 'first'); % ':'
      idF2 = find(data(idStartLine(id):end) == 10, 1, 'first'); % EOL
      paramName = char(data(idStartLine(id)+1:idStartLine(id)+idF1-2));

      if (strcmp(paramName, 'start'))
         dataStart = idStartLine(id) + idF2;

         paramValue = strtrim(char(data(idStartLine(id)+idF1+1:idStartLine(id)+idF2-2)));
         metaStruct.(paramName) = paramValue;
      end

      if (strcmp(paramName, 'stop'))
         dataStop = idStartLine(id) - 1;
      end

      if (((dataStart == -1) && (dataStop == -1)) || ((dataStart ~= -1) && (dataStop ~= -1)))
         paramValue = strtrim(char(data(idStartLine(id)+idF1+1:idStartLine(id)+idF2-2)));
         metaStruct.(paramName) = paramValue;
      end
   end
   if (((dataStart ~= -1) && (dataStop ~= -1)) && (dataStart ~= dataStop))
      dataMeas = data(dataStart:dataStop);
   end

   startTime = nan;
   if (isfield(metaStruct, 'start'))
      startStr = metaStruct.start;
      [val, count, errmsg, nextIndex] = sscanf(startStr, '%d');
      if (isempty(errmsg) && (count == 7))
         val(3) = val(3) + 1900;
         dateStr = sprintf('%02d%02d%04d%02d%02d%02d%03d', val);
         startTime = datenum(dateStr, 'mmddyyyyHHMMSSFFF');
      end
   end
   stopTime = nan;
   if (isfield(metaStruct, 'stop'))
      stopStr = metaStruct.stop;
      [val, count, errmsg, nextIndex] = sscanf(stopStr, '%d');
      if (isempty(errmsg) && (count == 7))
         val(3) = val(3) + 1900;
         dateStr = sprintf('%02d%02d%04d%02d%02d%02d%03d', val);
         stopTime = datenum(dateStr, 'mmddyyyyHHMMSSFFF');
      end
   end
   
   colName = [];
   time = [];
   dataVal = [];
   if (~isempty(dataMeas))

      colName = {'time'};
      if (isfield(metaStruct, 'columns'))
         colStr = metaStruct.columns;
         idB = find(colStr == 32); % ' '
         for idC = 1:length(idB)
            if (idC > 1)
               colName{end+1} = colStr(idB(idC-1)+1:idB(idC)-1);
            else
               colName{end+1} = colStr(1:idB(idC)-1);
            end
         end
         if (~isempty(idB))
            colName{end+1} = colStr(idB(idC)+1:end);
         else
            colName{end+1} = colStr(1:end);
         end
      end

      if (type == 2)

         numcol = length(colName) - 1;
         tabNbBits = repmat(32, 1, (length(dataMeas)-1)/4);
         dataMeasRaw = get_bits(1, tabNbBits, dataMeas);
         dataValRaw =  typecast(uint32(swapbytes(uint32(dataMeasRaw))), 'single');
         dataVal = reshape(dataValRaw, [numcol, length(dataValRaw)/numcol])';

      else

         idEol = find(dataMeas == 10); % EOL
         numCol = length(find(dataMeas(1:idEol(1)-1) == 32)) + 1; % ' '
         dataVal = nan(length(idEol), numCol);
         cpt = 1;
         for idL = 1 :length(idEol)
            if (idL > 1)
               dataStr = dataMeas(idEol(idL-1)+1:idEol(idL)-1);
            else
               dataStr = dataMeas(1:idEol(idL)-1);
            end
            if (isempty(dataStr))
               break
            end
            idB = find(dataStr == 32); % ' '
            for idC = 1:length(idB)
               if (idC > 1)
                  dataValStr = dataStr(idB(idC-1)+1:idB(idC)-1);
               else
                  dataValStr = dataStr(1:idB(idC)-1);
               end
               dataVal(cpt, idC) = str2double(char(dataValStr));
            end
            if (~isempty(idB))
               dataValStr = dataStr(idB(idC)+1:end);
               dataVal(cpt, length(idB)+1) = str2double(char(dataValStr));
            else
               dataValStr = dataStr(1:end);
               dataVal(cpt, 1) = str2double(char(dataValStr));
            end
            cpt = cpt + 1;
         end
         dataVal(cpt:end, :) = [];
      end

      time = nan(size(dataVal, 1), 1);
      navg = nan;
      if (isfield(metaStruct, 'navg'))
         navg = str2double(metaStruct.navg);
      end
      nfft = nan;
      if (isfield(metaStruct, 'nfft'))
         nfft = str2double(metaStruct.nfft);
      end
      fs = nan;
      if (isfield(metaStruct, 'effectivesamplerate'))
         fs = str2double(metaStruct.effectivesamplerate);
      end

      time(1) = startTime + ((0.5 * (navg + 1) * nfft)/fs)/86400;
      for idL = 2:size(dataVal, 1)
         time(idL) = time(idL-1) + ((navg * nfft)/fs)/86400;
         if (type == 1)
            dataVal(idL, :) = dataVal(idL-1, :) + dataVal(idL, :);
         end
      end

   end

   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

   if (~isempty(g_decArgo_outputCsvFileId))

      % CSV output

      outputFileName = [outputFileName(1:end-4) '.csv'];
      filePathNameOut = [a_outputDirName outputFileName];

      fId = fopen(filePathNameOut, 'wt');
      if (fId == -1)
         fprintf('ERROR: Float #%d: Error while creating file: %s\n', g_decArgo_floatNum, filePathNameOut);
         return
      end

      fields = fieldnames(metaStruct);
      for idF = 1:length(fields)
         if ~(strcmp(fields{idF}, 'start') || strcmp(fields{idF}, 'stop'))
            fprintf(fId, '%%%s: %s\n', fields{idF}, metaStruct.(fields{idF}));
         elseif (strcmp(fields{idF}, 'start'))
            fprintf(fId, '%%%s: %s\n', fields{idF}, datestr(startTime, 'yyyy/mm/dd HH:MM:SS.FFF'));
         elseif (strcmp(fields{idF}, 'stop'))
            fprintf(fId, '%%%s: %s\n', fields{idF}, datestr(stopTime, 'yyyy/mm/dd HH:MM:SS.FFF'));
         end
      end

      if (~isempty(colName))
         colNameStr = sprintf('%s ', colName{:});
         fprintf(fId, '%%data: %s\n', colNameStr(1:end-1));

         timeStr = cellstr(datestr(time, 'yyyy/mm/dd HH:MM:SS.FFF'));
         dataStr = cell(size(dataVal, 1), 1);
         fmtData = [repmat({'%s;'}, size(dataVal, 1), 1) repmat({'%g;'}, size(dataVal, 1), size(dataVal, 2))];
         for idL = 1:size(dataVal, 1)
            dataL = dataVal(idL, :);
            dataStrTmp = sprintf([fmtData{idL, :}], timeStr{idL}, dataL);
            dataStr{idL} = dataStrTmp(1:end-1);
         end
         fprintf(fId, '%s\n', dataStr{:});
      end

      fclose(fId);

      o_outputFilePathNameList{end+1} = filePathNameOut;

   else

      % storage for NetCDF output
      if (type == 1)
         outputncFileName = [outputFileName(1:end-4) '.nc'];
         ncFilePathNameOut = [a_outputDirName outputncFileName];

         ncData.type1.metaStruct = metaStruct;
         ncData.type1.time = time;
         ncData.type1.data = dataVal;
      elseif (type == 2)
         ncData.type2.metaStruct = metaStruct;
         ncData.type2.time = time;
         ncData.type2.data = dataVal;
      elseif (type == 3)
         ncData.type3.metaStruct = metaStruct;
         ncData.type3.time = time;
         ncData.type3.data = dataVal;
      end
   end
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% generate one NetCDF file from 3 .eng input files data

if (isempty(g_decArgo_outputCsvFileId))

   currentDate = datestr(now_utc, 'yyyymmddHHMMSS');

   paramJuld = get_netcdf_param_attributes('JULD');
   paramPres = get_netcdf_param_attributes('PRES');
   
   % create TIME axis
   time1 = ncData.type1.time;
   time2 = ncData.type2.time;
   time3 = ncData.type3.time;
   timeAll = [time1; time2; time3];
   timeNum = [ones(size(time1)); ones(size(time2))*2; ones(size(time3))*3];
   [timeAll, ~, ic] = unique(timeAll);
   idMap1 = ic(timeNum == 1);
   idMap2 = ic(timeNum == 2);
   idMap3 = ic(timeNum == 3);

   juldVal =  timeAll - g_decArgo_janFirst1950InMatlab;
   timeDim = length(juldVal);

   % create associated PRES axis (interpolated from other sensors PRES vs time data)
   pres = ones(size(timeAll))*paramPres.fillValue;

   if (~isempty(g_decArgo_floatriderData))
      idCy = find([g_decArgo_floatriderData{:, 1}] == a_cycleNum);
      if (~isempty(idCy))

         juldPresAll = g_decArgo_floatriderData{idCy, 3};
         presAll = g_decArgo_floatriderData{idCy, 4};
         [juldPresAll, ia, ic] = unique(juldPresAll);
         presAll = presAll(ia);

         idDel = find((juldPresAll == paramJuld.fillValue) | (presAll == paramPres.fillValue));
         juldPresAll(idDel) = [];
         presAll(idDel) = [];

         presIntData = interp1(juldPresAll, presAll, juldVal, 'linear');

         pres(~isnan(presIntData)) = presIntData(~isnan(presIntData));
      end
   end

   tempAvg = ones(size(timeAll))*99999;
   if (~isempty(ncData.type1.data))
      tempAvgVal = ncData.type1.data;
      tempAvgVal(isnan(tempAvgVal)) = 99999;
      tempAvg(idMap1) = tempAvgVal;
   end

   tempVar = ones(size(timeAll))*99999;
   if (~isempty(ncData.type2.data))
      tempVarVal = ncData.type2.data(:, 1);
      tempVarVal(isnan(tempVarVal)) = 99999;
      tempVar(idMap2) = tempVarVal;
   end

   tempSpectra = ones(size(timeAll, 1), 12)*99999;
   if (~isempty(ncData.type2.data))
      tempSpectraVal = ncData.type2.data(:, 2:end);
      tempSpectraVal(isnan(tempSpectraVal)) = 99999;
      tempSpectra(idMap2, :) = tempSpectraVal;
   end

   motorOnOff = ones(size(timeAll))*99999;
   if (~isempty(ncData.type3.data))
      motorOnOffVal = ncData.type3.data(:, 1);
      motorOnOffVal(isnan(motorOnOffVal)) = 99999;
      motorOnOff(idMap3) = motorOnOffVal;
   end

   motorSample = ones(size(timeAll))*99999;
   if (~isempty(ncData.type3.data))
      motorSampleVal = ncData.type3.data(:, 2);
      motorSampleVal(isnan(motorSampleVal)) = 99999;
      motorSample(idMap3) = motorSampleVal;
   end

   % create and open NetCDF file
   fCdf = netcdf.create(ncFilePathNameOut, 'NC_CLOBBER');
   if (isempty(fCdf))
      fprintf('ERROR: Unable to create NetCDF output file: %s\n', ncFilePathNameOut);
      return
   end

   try

      %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
      % DEFINE MODE BEGIN
      %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

      % create dimensions
      dateTimeDimId = netcdf.defDim(fCdf, 'DATE_TIME', 14);
      juldDimId = netcdf.defDim(fCdf, 'JULD', timeDim);
      nvalues12 = netcdf.defDim(fCdf, 'N_VALUES12', 12);

      %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
      % global attributes

      globalVarId = netcdf.getConstant('NC_GLOBAL');
      netcdf.putAtt(fCdf, globalVarId, 'title', 'FloatRider data');

      netcdf.putAtt(fCdf, globalVarId, 'container', ncData.type1.metaStruct.container);
      netcdf.putAtt(fCdf, globalVarId, 'samplerate', ncData.type1.metaStruct.samplerate);
      netcdf.putAtt(fCdf, globalVarId, 'effectivesamplerate', ncData.type1.metaStruct.effectivesamplerate);
      netcdf.putAtt(fCdf, globalVarId, 'channels', ncData.type1.metaStruct.channels);
      netcdf.putAtt(fCdf, globalVarId, 'channel', ncData.type1.metaStruct.channel);
      netcdf.putAtt(fCdf, globalVarId, 'binaryoutput', ncData.type1.metaStruct.binaryoutput);
      netcdf.putAtt(fCdf, globalVarId, 'nfft', ncData.type1.metaStruct.nfft);
      netcdf.putAtt(fCdf, globalVarId, 'navg', ncData.type1.metaStruct.navg);
      netcdf.putAtt(fCdf, globalVarId, 'GD', ncData.type1.metaStruct.GD);
      netcdf.putAtt(fCdf, globalVarId, 'comment', ncData.type1.metaStruct.comment);
      netcdf.putAtt(fCdf, globalVarId, 'serialnum', ncData.type1.metaStruct.serialnum);
      netcdf.putAtt(fCdf, globalVarId, 'osc', ncData.type1.metaStruct.osc);
      netcdf.putAtt(fCdf, globalVarId, 'logmap', ncData.type1.metaStruct.logmap);
      netcdf.putAtt(fCdf, globalVarId, 'start', ncData.type1.metaStruct.start);
      netcdf.putAtt(fCdf, globalVarId, 'stop', ncData.type1.metaStruct.stop);
      netcdf.putAtt(fCdf, globalVarId, 'samplesprocessed', ncData.type1.metaStruct.samplesprocessed);
      netcdf.putAtt(fCdf, globalVarId, 'totaldespike', ncData.type1.metaStruct.totaldespike);
      netcdf.putAtt(fCdf, globalVarId, 'columns1', ncData.type1.metaStruct.columns);
      netcdf.putAtt(fCdf, globalVarId, 'columns2', ncData.type2.metaStruct.columns);
      netcdf.putAtt(fCdf, globalVarId, 'columns3', ncData.type3.metaStruct.columns);

      netcdf.putAtt(fCdf, globalVarId, 'time_coverage_start', datestr(startTime, 'yyyy-mm-ddTHH:MM:SS.FFFZ'));
      netcdf.putAtt(fCdf, globalVarId, 'time_coverage_end', datestr(stopTime, 'yyyy-mm-ddTHH:MM:SS.FFFZ'));

      %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
      % general information on the file

      referenceDateTimeVarId = netcdf.defVar(fCdf, 'REFERENCE_DATE_TIME', 'NC_CHAR', dateTimeDimId);
      netcdf.putAtt(fCdf, referenceDateTimeVarId, 'long_name', 'Date of reference for Julian days');
      netcdf.putAtt(fCdf, referenceDateTimeVarId, 'conventions', 'YYYYMMDDHHMISS');
      netcdf.putAtt(fCdf, referenceDateTimeVarId, '_FillValue', ' ');

      dateCreationVarId = netcdf.defVar(fCdf, 'DATE_CREATION', 'NC_CHAR', dateTimeDimId);
      netcdf.putAtt(fCdf, dateCreationVarId, 'long_name', 'Date of file creation');
      netcdf.putAtt(fCdf, dateCreationVarId, 'conventions', 'YYYYMMDDHHMISS');
      netcdf.putAtt(fCdf, dateCreationVarId, '_FillValue', ' ');

      %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
      % measurements

      juldVarId = netcdf.defVar(fCdf, 'JULD', 'NC_DOUBLE', juldDimId);
      netcdf.putAtt(fCdf, juldVarId, 'long_name', 'Julian day (UTC) of each measurement relative to REFERENCE_DATE_TIME');
      netcdf.putAtt(fCdf, juldVarId, 'standard_name', 'time');
      netcdf.putAtt(fCdf, juldVarId, 'units', 'days since 1950-01-01 00:00:00 UTC');
      netcdf.putAtt(fCdf, juldVarId, 'conventions', 'Relative julian days with decimal part (as parts of day)');
      netcdf.putAtt(fCdf, juldVarId, '_FillValue', double(999999));

      presVarId = netcdf.defVar(fCdf, 'PRES', 'NC_FLOAT', juldDimId);
      netcdf.putAtt(fCdf, presVarId, 'long_name', 'Sea water pressure, equals 0 at sea-level');
      netcdf.putAtt(fCdf, presVarId, 'standard_name', 'sea_water_pressure');
      netcdf.putAtt(fCdf, presVarId, 'units', 'decibar');
      netcdf.putAtt(fCdf, presVarId, '_FillValue', single(99999));

      tempAvgVarId = netcdf.defVar(fCdf, 'FP07_TEMPERATURE_AVERAGE_COUNT', 'NC_INT', juldDimId);
      netcdf.putAtt(fCdf, tempAvgVarId, 'units', 'count');
      netcdf.putAtt(fCdf, tempAvgVarId, '_FillValue', int32(99999));
      netcdf.putAtt(fCdf, tempAvgVarId, 'column_name', 'sigmean(1,0)');

      tempVarVarId = netcdf.defVar(fCdf, 'FP07_TEMPERATURE_VARIANCE_COUNT', 'NC_FLOAT', juldDimId);
      netcdf.putAtt(fCdf, tempVarVarId, 'units', 'count');
      netcdf.putAtt(fCdf, tempVarVarId, '_FillValue', single(99999));
      netcdf.putAtt(fCdf, tempVarVarId, 'column_name', 'sigvar');

      tempSpectraVarId = netcdf.defVar(fCdf, 'FP07_TEMPERATURE_SPECTRA_COUNT', 'NC_FLOAT', fliplr([juldDimId nvalues12]));
      netcdf.putAtt(fCdf, tempSpectraVarId, 'units', 'count');
      netcdf.putAtt(fCdf, tempSpectraVarId, '_FillValue', single(99999));
      netcdf.putAtt(fCdf, tempSpectraVarId, 'column_name', 'cf_0.3 cf_0.5 cf_0.8 cf_1.1 cf_1.6 cf_2.4 cf_3.6 cf_5.8 cf_9.3 cf_14.9 cf_24.0 cf_38.7');

      motorOnOffVarId = netcdf.defVar(fCdf, 'MOTOR_ON_OFF', 'NC_INT', juldDimId);
      netcdf.putAtt(fCdf, motorOnOffVarId, 'units', 'dimensionless');
      netcdf.putAtt(fCdf, motorOnOffVarId, '_FillValue', int32(99999));
      netcdf.putAtt(fCdf, motorOnOffVarId, 'column_name', 'onoff');

      motorSampleVarId = netcdf.defVar(fCdf, 'MOTOR_SAMPLE', 'NC_INT', juldDimId);
      netcdf.putAtt(fCdf, motorSampleVarId, 'units', 'count');
      netcdf.putAtt(fCdf, motorSampleVarId, '_FillValue', int32(99999));
      netcdf.putAtt(fCdf, motorSampleVarId, 'column_name', 'sample');

      %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
      % DEFINE MODE END
      %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

      netcdf.endDef(fCdf);

      %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
      % general information on the file

      netcdf.putVar(fCdf, referenceDateTimeVarId, '19500101000000');

      netcdf.putVar(fCdf, dateCreationVarId, currentDate);

      %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
      % measurements

      netcdf.putVar(fCdf, juldVarId, juldVal);
      netcdf.putVar(fCdf, presVarId, pres);
      netcdf.putVar(fCdf, tempAvgVarId, tempAvg);
      netcdf.putVar(fCdf, tempVarVarId, tempVar);
      netcdf.putVar(fCdf, tempSpectraVarId, tempSpectra');
      netcdf.putVar(fCdf, motorOnOffVarId, motorOnOff');
      netcdf.putVar(fCdf, motorSampleVarId, motorSample');

      netcdf.close(fCdf);

      o_outputFilePathNameList{end+1} = ncFilePathNameOut;

   catch MException
      netcdf.close(fCdf);
      rethrow(MException)
   end
end

return
