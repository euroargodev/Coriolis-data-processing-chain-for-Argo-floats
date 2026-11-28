% ------------------------------------------------------------------------------
% Create data files from transmitted files.
%
% SYNTAX :
% [o_fileInfo] = create_data_files_pfv2_rudics(a_launchDate, a_floatEndDate, ...
%   a_inputDirName, a_outputDataDirName, a_outputDataGzDirName, a_onlySettingFlag)
%
% INPUT PARAMETERS :
%   a_launchDate          : launch date
%   a_floatEndDate        : end date of the data to process
%   a_inputDirName        : name of input file directory
%   a_outputDataDirName   : name of output data file directory
%   a_outputDataGzDirName : name of output compressed data file directory
%   a_onlySettingFlag     : 1 if only for setting files generation, 0 otherwise
%
% OUTPUT PARAMETERS :
%   o_fileInfo : float data files information
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHORS  : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%  01/12/2026 - RNU - creation
% ------------------------------------------------------------------------------
function [o_fileInfo] = create_data_files_pfv2_rudics(a_launchDate, a_floatEndDate, ...
   a_inputDirName, a_outputDataDirName, a_outputDataGzDirName, a_onlySettingFlag)

% output parameters initialization
o_fileInfo = [];

% current float WMO number
global g_decArgo_floatNum;

% default values
global g_decArgo_janFirst1950InMatlab;
global g_decArgo_dateDef;

% list of CTS5 files
global g_decArgo_arvorPfv2FileTypeListCopy;

% delay to recover config messages before launch date
global g_decArgo_maxIntervalToRecoverConfigMessageBeforeLaunchDate;


% File information
% 1: file number
% 2: file final name
% 3: file original name
% 4: file split number
% 5: file date

% get list of expected files
fileNameList = [];
for idType = 1:length(g_decArgo_arvorPfv2FileTypeListCopy)
   files = dir([a_inputDirName '/' g_decArgo_arvorPfv2FileTypeListCopy{idType}]);
   for idFile = 1:length(files)
      fileNameList{end+1} = files(idFile).name;
   end
end

% estimate float end date (under the asumption that only one mission is performed)
if (~a_onlySettingFlag)
   endDecodingDate = a_floatEndDate;
   if (endDecodingDate == g_decArgo_dateDef)

      infoTab = [];
      for idFile = 1:length(fileNameList)
         fileName = fileNameList{idFile};
         idM = strfind(fileName, '_M');
         idC = strfind(fileName, 'C');
         if (~isempty(idM) && ~isempty(idC))
            missionNum = str2double(fileName(idM+2:idC(1)-1));
            fileInfo = dir([a_inputDirName '/' fileName]);
            fileDate = datenum(fileInfo.date, 'dd-mmmm-yyyy HH:MM:SS') - g_decArgo_janFirst1950InMatlab;
            if (fileDate >= a_launchDate)
               if (isempty(infoTab))
                  infoTab = [missionNum fileDate];
               else
                  idL = find(infoTab(:, 1) == missionNum);
                  if (isempty(idL))
                     infoTab = [infoTab; [missionNum fileDate]];
                  else
                     if (infoTab(idL, 2) < fileDate)
                        infoTab(idL, 2) = fileDate;
                     end
                  end
               end
            end
         end
      end

      if (isempty(infoTab))
         return
      end

      [missionNumber, idMin] = min(infoTab(:, 1));
      endDecodingDate = infoTab(idMin, 2);

      fprintf('BUFF_INFO: Float #%d: processing MISSION #%d files\n\n', ...
         g_decArgo_floatNum, ...
         missionNumber);
   end
else
   % to generate only settings files (for generate_json_float_meta_pfv2_ir_rudics(_rt))
   endDecodingDate = g_decArgo_dateDef;
end

% process received files
compressedDataFlag = 0;
cpt = 1;
fileDataTab = cell(length(fileNameList), 6);
for idFile = 1:length(fileNameList)
   fileName = fileNameList{idFile};

   % store data file information
   if (any(strfind(fileName, '.gz')))
      idF1 = strfind(fileName, '.gz');
      idF2 = strfind(fileName, '_');
      idF3 = strfind(fileName, '.');

      if (any(strfind(fileName, 'setting')) || any(strfind(fileName, 'seltest')))
         fileDateStr = fileName(idF2(1)+1:idF2(2)-1);
      else
         fileDateStr = fileName(idF2(end)+1:idF3(1)-1);
      end
      fileDate = datenum(fileDateStr, 'yyyymmddHHMMSS') - g_decArgo_janFirst1950InMatlab;

      if (length(fileName) > idF1+2)
         fileSplitNum = str2double(fileName(idF1+4:end));
         fileNameEnd = [fileName(idF2(1)+1:idF2(end)-1) fileName(idF3(1):end-7)];
      else
         fileSplitNum = 0;
         fileNameEnd = [fileName(idF2(1)+1:idF2(end)-1) fileName(idF3(1):end-3)];
      end

      % select only mission files
      if (fileDate < a_launchDate - g_decArgo_maxIntervalToRecoverConfigMessageBeforeLaunchDate)
         % fprintf('BUFF_WARNING: Float #%d: file "%s" ignored because dated before float launch date (%s)\n', ...
         %    g_decArgo_floatNum, ...
         %    fileNameEnd, julian_2_gregorian_dec_argo(a_launchDate));
         continue
      elseif (fileDate < a_launchDate)
         % fprintf('BUFF_WARNING: Float #%d: file "%s" processed for parameter packets only\n', ...
         %    g_decArgo_floatNum, ...
         %    fileNameEnd);
      end

      if (endDecodingDate ~= g_decArgo_dateDef)
         if (fileDate > endDecodingDate)
            % fprintf('BUFF_WARNING: Float #%d: file "%s" ignored because dated after float end date (%s)\n', ...
            %    g_decArgo_floatNum, ...
            %    fileNameEnd, julian_2_gregorian_dec_argo(endDecodingDate));
            continue
         end
      end

      fileNumber = str2double(fileName(1:idF2(1)-1));

      % open the file and read the data
      filePathName = [a_inputDirName '/' fileName];
      fId = fopen(filePathName, 'r');
      if (fId == -1)
         fprintf('ERROR: Unable to open file: %s\n', filePathName);
         return
      end
      data = fread(fId);
      fclose(fId);

      if (isempty(data))
         fprintf('BUFF_WARNING: Float #%d: No data in file "%s"\n', ...
            g_decArgo_floatNum, ...
            fileNameEnd);
         continue
      end

      % find the position of the last useful byte
      lastByteNum = get_last_byte_number(data, hex2dec('1a'));
      % keep only usefull data
      data = data(1:lastByteNum);

      fileDataTab{cpt, 1} = fileNumber;
      fileDataTab{cpt, 2} = fileNameEnd;
      fileDataTab{cpt, 3} = fileName;
      fileDataTab{cpt, 4} = fileSplitNum;
      fileDataTab{cpt, 5} = fileDate;
      fileDataTab{cpt, 6} = data;

      cpt = cpt + 1;
      compressedDataFlag = 1;
      % else
      %    fprintf('ERROR: Float #%d: Management of uncompressed RUDICS files is not implemented yet : %s\n', ...
      %       g_decArgo_floatNum, ...
      %       fileName);
      %    continue
   end
end
fileDataTab(cpt:end, :) = [];

% sort input files according to file number
[~, idSort] = sort([fileDataTab{:, 1}]);
fileDataTab = fileDataTab(idSort, :);

% remove duplicated files (Ex: M7C9TEC2.hex of float 9999998)
if (length([fileDataTab(:, 2)]) ~= length(unique([fileDataTab(:, 2)])))
   idDel = [];
   uFileList = unique([fileDataTab(:, 2)]);
   for idFile = 1:length(uFileList)
      fileName = uFileList{idFile};
      idF = find(strcmp(fileName, [fileDataTab(:, 2)]));
      if (length(idF) > 1)
         idKeep = idF(1);
         for id = idF(2:end)'
            if (length(fileDataTab{id, 6}) > length(fileDataTab{idKeep, 6}))
               idKeep = id;
            end
         end
         idDel = [idDel setdiff(idF, idKeep)];
      end
   end
   fileDataTab(idDel, :) = [];
end

if (any([fileDataTab{:, 4}] ~= 0))
   % concatenate data
   fprintf('ERROR: Float #%d: Management of split RUDICS files is not implemented yet : %s\n', ...
      g_decArgo_floatNum);
   return
end

% uncompress data files
if (compressedDataFlag)
   for idFile = 1:size(fileDataTab, 1)
      fileName = fileDataTab{idFile, 2};
      data = fileDataTab{idFile, 6};

      % create the compressed data file
      gzFilePathName = [a_outputDataGzDirName '/' fileName '.gz'];
      fId = fopen(gzFilePathName, 'w');
      if (fId == -1)
         fprintf('ERROR: Error while creating file : %s\n', ...
            gzFilePathName);
         continue
      end
      fwrite(fId, data);
      fclose(fId);

      % uncompress the file in the output directory
      try
         filePathName = gunzip(gzFilePathName, a_outputDataDirName);
      catch infos
         fprintf('ERROR: Float #%d: Failed while uncompressing file: %s (%s) - ignored\n', ...
            g_decArgo_floatNum, ...
            gzFilePathName, ...
            infos.message);
      end
   end
end

o_fileInfo = fileDataTab(:, 1:5);

return
