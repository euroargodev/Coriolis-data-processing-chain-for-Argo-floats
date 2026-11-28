% ------------------------------------------------------------------------------
% Update the Argo format of NetCDF files.
%
% SYNTAX :
%   nc_update_argo_format_convert_to_nc4_14aa or nc_update_argo_format_convert_to_nc4_14aa(6900189, 7900118)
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
%   10/26/2026 - RNU - V 14aa: convert from NetCDF-3 into NetCDF-4 format.
% ------------------------------------------------------------------------------
function nc_update_argo_format_convert_to_nc4_14aa(varargin)

% only to check or to do the job
DO_IT = 1;

% list of floats to process (if empty, all encountered files will be checked)
FLOAT_LIST_FILE_NAME = 'C:\Users\jprannou\_RNU\DecArgo_soft\lists\_apex_argos_all.txt';
FLOAT_LIST_FILE_NAME = '';

% top directory of NetCDF files to update
% (expected path to NetCDF files: DIR_INPUT_NC_FILES\dac\dac_name\wmo_number and
% DIR_INPUT_NC_FILES\auxiliary\dac_name\wmo_number if any)
DIR_INPUT_NC_FILES = 'C:\Users\jprannou\_DATA\OUT\nc3_2_nc4\nc_input_decArgo_test\';
DIR_INPUT_NC_FILES = 'C:\Users\jprannou\_DATA\B-PROF\';

% top directory of NetCDF updated files
DIR_OUTPUT_NC_FILES = 'C:\Users\jprannou\_DATA\B-PROF_OUT\';

% temporary directory used to update the files
DIR_TMP = 'C:\Users\jprannou\_DATA\OUT\nc3_2_nc4\tmp\';

% directory to store the log file
DIR_LOG_FILE = 'C:\Users\jprannou\_RNU\DecArgo_soft\work\log\';

% directory to store the XML file
DIR_XML_FILE = 'C:\Users\jprannou\_RNU\DecArgo_soft\work\xml\';

% directory to store the CSV file
DIR_CSV_FILE = 'C:\Users\jprannou\_RNU\DecArgo_soft\work\csv\';

% flags to generate CSV output for statistics
CSV_OUTPUT_FLAG = 1;

% flags to convert or not file types
CONVERT_META_FLAG = 0;
CONVERT_TECH_FLAG = 0;
CONVERT_TRAJ_FLAG = 0;
CONVERT_MULTI_PROF_FLAG = 0;
CONVERT_MULTI_S_PROF_FLAG = 0;
CONVERT_MONO_C_PROF_FLAG = 0;
CONVERT_MONO_B_PROF_FLAG = 1;
CONVERT_MONO_S_PROF_FLAG = 0;

CONVERT_META_AUX_FLAG = 0;
CONVERT_TECH_AUX_FLAG = 0;
CONVERT_TRAJ_AUX_FLAG = 0;
CONVERT_MONO_PROF_AUX_FLAG = 0;

% program version
global g_couf_ncUpdateArgoFormatVersion;
g_couf_ncUpdateArgoFormatVersion = '14aa';

% DOM node of XML report
global g_couf_xmlReportDOMNode;

% report information structure
global g_couf_floatNum;
global g_couf_reportData;
g_couf_reportData = [];
g_couf_reportData.float = [];
g_couf_reportData.fileType = [];
g_couf_reportData.file = [];
g_couf_reportData.duration = [];
g_couf_reportData.sizeBefore = [];
g_couf_reportData.sizeAfter = [];

% update or not the files
global g_couf_doItFlag;
g_couf_doItFlag = DO_IT;

% estimated default chunk size
global g_couf_defaultChunkSize;
g_couf_defaultChunkSize = nan;


% store the start time of the run
currentTime = datestr(now, 'yyyymmddTHHMMSSZ');

% startTime
ticStartTime = tic;

try

   % init the XML report
   init_xml_report(currentTime);

   % input parameters management
   floatList = [];
   if (nargin == 0)
      if (~isempty(FLOAT_LIST_FILE_NAME))
         floatListFileName = FLOAT_LIST_FILE_NAME;

         % floats to process come from floatListFileName
         if ~(exist(floatListFileName, 'file') == 2)
            fprintf('ERROR: File not found: %s\n', floatListFileName);
            return
         end

         fprintf('Floats from list: %s\n', floatListFileName);
         floatList = load(floatListFileName);
      end
   else
      % floats to process come from input parameters
      floatList = cell2mat(varargin);
   end

   % create a temporary directory for this run
   tmpDir = [DIR_TMP '/' 'nc_update_argo_format_convert_to_nc4_14aa_' currentTime];
   status = mkdir(tmpDir);
   if (status ~= 1)
      fprintf('ERROR: cannot create temporary directory (%s)\n', tmpDir);
      return
   end

   % create and start log file recording
   logFile = [DIR_LOG_FILE '/' 'nc_update_argo_format_convert_to_nc4_14aa_' currentTime '.log'];
   diary(logFile);

   DIR_INPUT_NC_FILES_ORI = DIR_INPUT_NC_FILES;
   DIR_OUTPUT_NC_FILES_ORI = DIR_OUTPUT_NC_FILES;

   % one loop for Argo files, one loop for AUX files
   for idLoop = 1:2
      if (idLoop == 1)
         if ~(any([CONVERT_META_FLAG CONVERT_TECH_FLAG CONVERT_TRAJ_FLAG ...
               CONVERT_MULTI_PROF_FLAG CONVERT_MULTI_S_PROF_FLAG ...
               CONVERT_MONO_C_PROF_FLAG CONVERT_MONO_B_PROF_FLAG ...
               CONVERT_MONO_S_PROF_FLAG] == 1))
            continue
         end

         DIR_INPUT_NC_FILES = [DIR_INPUT_NC_FILES_ORI '/dac/'];
         DIR_OUTPUT_NC_FILES = [DIR_OUTPUT_NC_FILES_ORI '/dac/'];
         if ~(exist(DIR_INPUT_NC_FILES, 'dir') == 7)
            fprintf('ERROR: expected directory for Argo files not found - stop (%s)\n', DIR_INPUT_NC_FILES);
            continue
         end
         if ~(exist(DIR_OUTPUT_NC_FILES, 'dir') == 7)
            mkdir(DIR_OUTPUT_NC_FILES);
         end
      else
         if ~(any([CONVERT_META_AUX_FLAG CONVERT_TECH_AUX_FLAG ...
               CONVERT_TRAJ_AUX_FLAG CONVERT_MONO_PROF_AUX_FLAG] == 1))
            continue
         end

         DIR_INPUT_NC_FILES = [DIR_INPUT_NC_FILES_ORI '/auxiliary/'];
         DIR_OUTPUT_NC_FILES = [DIR_OUTPUT_NC_FILES_ORI '/auxiliary/'];
         if ~(exist(DIR_INPUT_NC_FILES, 'dir') == 7)
            fprintf('ERROR: expected directory for AUX files not found - stop (%s)\n', DIR_INPUT_NC_FILES);
            continue
         end
         if ~(exist(DIR_OUTPUT_NC_FILES, 'dir') == 7)
            mkdir(DIR_OUTPUT_NC_FILES);
         end
      end

      dacDir = dir(DIR_INPUT_NC_FILES);
      for idDir = 1:length(dacDir)

         dacDirName = dacDir(idDir).name;
         dacDirPathNameIn = [DIR_INPUT_NC_FILES '/' dacDirName];
         if ((exist(dacDirPathNameIn, 'dir') == 7) && ~strcmp(dacDirName, '.') && ~strcmp(dacDirName, '..'))

            fprintf('\nProcessing directory: %s\n', dacDirName);

            dacDirPathNameOut = [DIR_OUTPUT_NC_FILES '/' dacDirName];
            if ~(exist(dacDirPathNameOut, 'dir') == 7)
               mkdir(dacDirPathNameOut);
            end

            floatNum = 1;
            floatDir = dir(dacDirPathNameIn);
            for idDir2 = 1:length(floatDir)

               floatDirName = floatDir(idDir2).name;
               floatDirPathNameIn = [dacDirPathNameIn '/' floatDirName];
               if ((exist(floatDirPathNameIn, 'dir') == 7) && ~strcmp(floatDirName, '.') && ~strcmp(floatDirName, '..'))

                  floatDirPathNameOut = [dacDirPathNameOut '/' floatDirName];
                  if ~(exist(floatDirPathNameOut, 'dir') == 7)
                     mkdir(floatDirPathNameOut);
                  end

                  [floatWmo, status] = str2num(floatDirName);
                  if (status == 1)

                     if ((isempty(floatList)) || (~isempty(floatList) && ismember(floatWmo, floatList)))

                        g_couf_floatNum = floatWmo;
                        fprintf('%03d/%03d %d\n', floatNum, length(floatDir)-2, floatWmo);

                        if (idLoop == 1)

                           % meta-data file
                           if (CONVERT_META_FLAG)
                              metaFileName = sprintf('%d_meta.nc', floatWmo);
                              metaFilePathName = [floatDirPathNameIn '/' metaFileName];
                              if (exist(metaFilePathName, 'file') == 2)
                                 fprintf('%s\n', metaFileName);
                                 ok = process_nc_file(metaFilePathName, tmpDir, 'meta');
                                 if (ok)
                                    move_file([tmpDir '/' metaFileName], [floatDirPathNameOut '/' metaFileName]);
                                 end
                              end
                           end

                           % tech file
                           if (CONVERT_TECH_FLAG)
                              techFileName = sprintf('%d_tech.nc', floatWmo);
                              techFilePathName = [floatDirPathNameIn '/' techFileName];
                              if (exist(techFilePathName, 'file') == 2)
                                 fprintf('%s\n', techFileName);
                                 ok = process_nc_file(techFilePathName, tmpDir, 'tech');
                                 if (ok)
                                    move_file([tmpDir '/' techFileName], [floatDirPathNameOut '/' techFileName]);
                                 end
                              end
                           end

                           % trajectory files
                           if (CONVERT_TRAJ_FLAG)
                              trajFiles = dir([floatDirPathNameIn '/' sprintf('%d_*traj.nc', floatWmo)]);
                              for idFile = 1:length(trajFiles)
                                 trajFileName = trajFiles(idFile).name;
                                 trajFilePathName = [floatDirPathNameIn '/' trajFileName];

                                 fprintf('%s\n', trajFileName);
                                 ok = process_nc_file(trajFilePathName, tmpDir, 'traj');
                                 if (ok)
                                    move_file([tmpDir '/' trajFileName], [floatDirPathNameOut '/' trajFileName]);
                                 end
                              end
                           end

                           % multi-profile files
                           if (CONVERT_MULTI_PROF_FLAG || CONVERT_MULTI_S_PROF_FLAG)
                              mProfFiles = dir([floatDirPathNameIn '/' sprintf('%d_*prof.nc', floatWmo)]);
                              for idFile = 1:length(mProfFiles)
                                 mProfFileName = mProfFiles(idFile).name;
                                 if (any(strfind(mProfFileName, '_Sprof')))
                                    if (CONVERT_MULTI_S_PROF_FLAG)
                                       fileType = 'multi_s-prof';
                                    else
                                       continue
                                    end
                                 else
                                    if (CONVERT_MULTI_PROF_FLAG)
                                       fileType = 'multi_c-prof';
                                    else
                                       continue
                                    end
                                 end

                                 mProfFilePathName = [floatDirPathNameIn '/' mProfFileName];

                                 fprintf('%s\n', mProfFileName);
                                 ok = process_nc_file(mProfFilePathName, tmpDir, fileType);
                                 if (ok)
                                    move_file([tmpDir '/' mProfFileName], [floatDirPathNameOut '/' mProfFileName]);
                                 end
                              end
                           end

                           % mono-profile files
                           if (CONVERT_MONO_C_PROF_FLAG || CONVERT_MONO_B_PROF_FLAG || CONVERT_MONO_S_PROF_FLAG)
                              profDirPathNameIn = [floatDirPathNameIn '/profiles'];
                              if (exist(profDirPathNameIn, 'dir') == 7)
                                 profFiles = dir([profDirPathNameIn '/' sprintf('*%d_*.nc', floatWmo)]);
                                 for idFile = 1:length(profFiles)
                                    profFileName = profFiles(idFile).name;
                                    if ((profFileName(1) == 'R') || (profFileName(1) == 'D'))
                                       if (CONVERT_MONO_C_PROF_FLAG)
                                          fileType = 'c-prof';
                                       else
                                          continue
                                       end
                                    elseif (profFileName(1) == 'B')
                                       if (CONVERT_MONO_B_PROF_FLAG)
                                          fileType = 'b-prof';
                                       else
                                          continue
                                       end
                                    elseif (profFileName(1) == 'S')
                                       if (CONVERT_MONO_S_PROF_FLAG)
                                          fileType = 's-prof';
                                       else
                                          continue
                                       end
                                    end

                                    profFilePathName = [profDirPathNameIn '/' profFileName];

                                    fprintf('%s\n', profFileName);
                                    ok = process_nc_file(profFilePathName, tmpDir, fileType);
                                    if (ok)
                                       profDirPathNameOut = [floatDirPathNameOut '/profiles'];
                                       if ~(exist(profDirPathNameOut, 'dir') == 7)
                                          mkdir(profDirPathNameOut);
                                       end
                                       move_file([tmpDir '/' profFileName], [profDirPathNameOut '/' profFileName]);
                                    end
                                 end
                              end
                           end

                        else

                           % meta-data AUX file
                           if (CONVERT_META_AUX_FLAG)
                              metaFileName = sprintf('%d_meta_aux.nc', floatWmo);
                              metaFilePathName = [floatDirPathNameIn '/' metaFileName];
                              if (exist(metaFilePathName, 'file') == 2)
                                 fprintf('%s\n', metaFileName);
                                 ok = process_nc_file(metaFilePathName, tmpDir, 'meta_aux');
                                 if (ok)
                                    move_file([tmpDir '/' metaFileName], [floatDirPathNameOut '/' metaFileName]);
                                 end
                              end
                           end

                           % tech AUX file
                           if (CONVERT_TECH_AUX_FLAG)
                              techFileName = sprintf('%d_tech_aux.nc', floatWmo);
                              techFilePathName = [floatDirPathNameIn '/' techFileName];
                              if (exist(techFilePathName, 'file') == 2)
                                 fprintf('%s\n', techFileName);
                                 ok = process_nc_file(techFilePathName, tmpDir, 'tech_aux');
                                 if (ok)
                                    move_file([tmpDir '/' techFileName], [floatDirPathNameOut '/' techFileName]);
                                 end
                              end
                           end

                           % trajectory AUX files
                           if (CONVERT_TRAJ_AUX_FLAG)
                              trajFileName = sprintf('%d_Rtraj_aux.nc', floatWmo);
                              trajFilePathName = [floatDirPathNameIn '/' trajFileName];
                              if (exist(trajFilePathName, 'file') == 2)
                                 fprintf('%s\n', trajFileName);
                                 ok = process_nc_file(trajFilePathName, tmpDir, 'traj_aux');
                                 if (ok)
                                    move_file([tmpDir '/' trajFileName], [floatDirPathNameOut '/' trajFileName]);
                                 end
                              end
                           end

                           % mono-profile AUX files
                           if (CONVERT_MONO_PROF_AUX_FLAG)
                              profDirPathNameIn = [floatDirPathNameIn '/profiles'];
                              if (exist(profDirPathNameIn, 'dir') == 7)
                                 profFiles = dir([profDirPathNameIn '/' sprintf('*%d_*_aux.nc', floatWmo)]);
                                 for idFile = 1:length(profFiles)
                                    profFileName = profFiles(idFile).name;
                                    profFilePathName = [profDirPathNameIn '/' profFileName];

                                    fprintf('%s\n', profFileName);
                                    ok = process_nc_file(profFilePathName, tmpDir, 'prof_aux');
                                    if (ok)
                                       profDirPathNameOut = [floatDirPathNameOut '/profiles'];
                                       if ~(exist(profDirPathNameOut, 'dir') == 7)
                                          mkdir(profDirPathNameOut);
                                       end
                                       move_file([tmpDir '/' profFileName], [profDirPathNameOut '/' profFileName]);
                                    end
                                 end
                              end
                           end
                        end
                        floatNum = floatNum + 1;
                     end
                  end
               end
            end
         end
      end
   end

   if (CSV_OUTPUT_FLAG)

      % create the CSV output file
      outputFileName = [DIR_CSV_FILE '/' 'nc_update_argo_format_convert_to_nc4_14aa_' currentTime '.csv'];
      fidOut = fopen(outputFileName, 'wt');
      if (fidOut == -1)
         return
      end
      header = 'Wmo;File type;File name;Conversion duration (sec);Size nc3 (Mb);Size nc4 (Mb);Size diff (Kb);Size diff (%)';
      fprintf(fidOut, '%s\n', header);

      totDuration = 0;
      totSizeBefore = 0;
      totSizeAfter = 0;
      for idFile = 1:length(g_couf_reportData.file)
         sizeDiff = 100*(g_couf_reportData.sizeAfter(idFile)-g_couf_reportData.sizeBefore(idFile))/g_couf_reportData.sizeBefore(idFile);
         fprintf(fidOut, '%d; %s; %s; %.1f; %.2f; %.2f; %.2f; %.2f\n', ...
            g_couf_reportData.float(idFile), ...
            g_couf_reportData.fileType{idFile}, ...
            g_couf_reportData.file{idFile}, ...
            g_couf_reportData.duration(idFile), ...
            g_couf_reportData.sizeBefore(idFile)/(1024*1024), ...
            g_couf_reportData.sizeAfter(idFile)/(1024*1024), ...
            (g_couf_reportData.sizeAfter(idFile)-g_couf_reportData.sizeBefore(idFile))/1024, ...
            sizeDiff);
         totDuration = totDuration + g_couf_reportData.duration(idFile);
         totSizeBefore = totSizeBefore + g_couf_reportData.sizeBefore(idFile);
         totSizeAfter = totSizeAfter + g_couf_reportData.sizeAfter(idFile);
      end
      sizeDiff = 100*(totSizeAfter-totSizeBefore)/totSizeBefore;
      fprintf(fidOut, '%s; %s; %s; %.1f; %.2f; %.2f; %.2f; %.2f\n', ...
         'TOTAL', ...
         '', ...
         '', ...
         totDuration, ...
         totSizeBefore/(1024*1024), ...
         totSizeAfter/(1024*1024), ...
         (totSizeAfter-totSizeBefore)/1024, ...
         sizeDiff);

      fclose(fidOut);
   end

   % remove the temporary directory of this run
   [status, message, messageid] = rmdir(tmpDir,'s');
   if (status ~= 1)
      fprintf('ERROR: cannot remove temporary directory (%s)\n', tmpDir);
   end

   diary off;

   % finalize XML report
   [status] = finalize_xml_report(ticStartTime, logFile, []);

catch

   diary off;

   % finalize XML report
   [status] = finalize_xml_report(ticStartTime, logFile, lasterror);

end

% create the XML report path file name
xmlFileName = [DIR_XML_FILE '/co041405_' currentTime '.xml'];

% save the XML report
xmlwrite(xmlFileName, g_couf_xmlReportDOMNode);
% if (strcmp(status, 'nok') == 1)
%    edit(xmlFileName);
% end

return

% ------------------------------------------------------------------------------
% Process one NetCDF file.
%
% SYNTAX :
%  process_nc_file(a_ncPathFileName, a_tmpDir, a_fileType)
%
% INPUT PARAMETERS :
%   a_ncPathFileName : name of the file to process
%   a_tmpDir         : available temporary directory
%   a_fileType       : file type
%
% OUTPUT PARAMETERS :
%   o_ok : ok flag (1 if the conertion succeeded, 0 otherwise)
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   10/26/2026 - RNU - creation
% ------------------------------------------------------------------------------
function [o_ok] = process_nc_file(a_ncPathFileName, a_tmpDir, a_fileType)

% output parameters initialization
o_ok = 0;

% program version
global g_couf_ncUpdateArgoFormatVersion;

% report information structure
global g_couf_floatNum;
global g_couf_reportData;

% estimated default chunk size
global g_couf_defaultChunkSize;


% retrieve the input file schema
outputFileSchema = ncinfo(a_ncPathFileName);

% if (strcmp(outputFileSchema.Format, 'classic'))

tic;

% update file format
outputFileSchema.Format = 'netcdf4_classic';

% report FillValue value in the dedicated structure variable field
for idVar = 1:length(outputFileSchema.Variables)
   varAttNames = {outputFileSchema.Variables(idVar).Attributes.Name};
   fillValId = find(strcmp(varAttNames, '_FillValue'));
   if ~isempty(fillValId)
      fillVal = outputFileSchema.Variables(idVar).Attributes(fillValId).Value;
      outputFileSchema.Variables(idVar).FillValue = fillVal;
      outputFileSchema.Variables(idVar).Attributes(fillValId) = [];
   end
end

% set the list of dimension we want to deflate
deflateDimList = [];
switch (a_fileType)
   case 'meta'
      % deflateDimList = [{'DATE_TIME'} {'STRING4096'} {'STRING1024'} {'STRING256'} {'STRING128'} {'STRING64'} {'STRING32'} {'STRING16'} {'STRING8'} {'STRING4'} {'STRING2'} {'N_PARAM'} {'N_SENSOR'} {'N_CONFIG_PARAM'} {'N_LAUNCH_CONFIG_PARAM'} {'N_MISSIONS'} {'N_POSITIONING_SYSTEM'} {'N_TRANS_SYSTEM'}];
      deflateDimList = [{'N_PARAM'} {'N_CONFIG_PARAM'} {'N_LAUNCH_CONFIG_PARAM'} {'N_MISSIONS'} ]; % N_MISSIONS is UNLIMITED
   case 'tech'
      % deflateDimList = [{'DATE_TIME'} {'STRING128'} {'STRING32'} {'STRING8'} {'STRING4'} {'STRING2'} {'N_TECH_MEASUREMENT'} {'N_TECH_PARAM'}];
      deflateDimList = [{'N_TECH_MEASUREMENT'} {'N_TECH_PARAM'}];
   case 'c-prof'
      % deflateDimList = [{'DATE_TIME'} {'STRING256'} {'STRING64'} {'STRING32'} {'STRING16'} {'STRING8'} {'STRING4'} {'STRING2'} {'N_PROF'} {'N_PARAM'} {'N_LEVELS'} {'N_CALIB'} {'N_HISTORY'}];
      deflateDimList = [{'N_PARAM'} {'N_LEVELS'} {'N_HISTORY'}];
   case 'b-prof'
      % deflateDimList = [{'DATE_TIME'} {'STRING256'} {'STRING64'} {'STRING32'} {'STRING16'} {'STRING8'} {'STRING4'} {'STRING2'} {'N_PROF'} {'N_PARAM'} {'N_LEVELS'} {'N_VALUESxxx'} {'N_CALIB'} {'N_HISTORY'}];
      deflateDimList = [{'N_PARAM'} {'N_LEVELS'} {'N_HISTORY'}];
   case 'multi_c-prof'
      % deflateDimList = [{'DATE_TIME'} {'STRING256'} {'STRING64'} {'STRING32'} {'STRING8'} {'STRING4'} {'STRING2'} {'N_PROF'} {'N_PARAM'} {'N_LEVELS'} {'N_CALIB'} {'N_HISTORY'}];
      deflateDimList = [{'N_PROF'} {'N_PARAM'} {'N_LEVELS'} {'N_CALIB'} {'N_HISTORY'}];
   case 'traj'
      % deflateDimList = [{'DATE_TIME'} {'STRING256'} {'STRING64'} {'STRING32'} {'STRING16'} {'STRING8'} {'STRING4'} {'STRING2'} {'N_PARAM'} {'N_MEASUREMENT'} {'N_VALUESxxx'} {'N_CYCLE'} {'N_CALIB_PARAM'} {'N_CALIB_JULD'} {'N_HISTORY'}];
      deflateDimList = [{'N_MEASUREMENT'} {'N_CYCLE'} {'N_CALIB_PARAM'} {'N_HISTORY'}];
   
   case 's-prof'
      % deflateDimList = [{'DATE_TIME'} {'STRING256'} {'STRING64'} {'STRING32'} {'STRING8'} {'STRING4'} {'STRING2'} {'N_PROF'} {'N_PARAM'} {'N_LEVELS'} {'N_CALIB'}];
      deflateDimList = [{'N_PARAM'} {'N_LEVELS'}];
   case 'multi_s-prof'
      % deflateDimList = [{'DATE_TIME'} {'STRING256'} {'STRING64'} {'STRING32'} {'STRING8'} {'STRING4'} {'STRING2'} {'N_PROF'} {'N_PARAM'} {'N_LEVELS'} {'N_CALIB'}];
      deflateDimList = [{'N_PROF'} {'N_PARAM'} {'N_LEVELS'} {'N_CALIB'}];

   case 'meta_aux'
      % deflateDimList = [{'DATE_TIME'} {'STRING8192'} {'STRING4096'} {'STRING1024'} {'STRING256'} {'STRING128'} {'STRING64'} {'STRING32'} {'STRING16'} {'STRING8'} {'STRING4'} {'STRING2'} {'N_FLOAT_META_DATA'} {'N_STATIC_CONFIG_PARAM'} {'N_LAUNCH_CONFIG_PARAM'} {'N_CONFIG_PARAM'} {'N_SENSOR'} {'N_PARAM'} {'N_MISSIONS'}];
      deflateDimList = [{'N_FLOAT_META_DATA'} {'N_STATIC_CONFIG_PARAM'} {'N_LAUNCH_CONFIG_PARAM'} {'N_CONFIG_PARAM'} {'N_SENSOR'} {'N_PARAM'} {'N_MISSIONS'}];
   case 'tech_aux'
      % deflateDimList = [{'DATE_TIME'} {'STRING1024'} {'STRING256'} {'STRING32'} {'STRING8'} {'STRING4'} {'STRING2'} {'N_TECH_AUX_LABEL'} {'N_TECH_MEAS_PARAM'} {'N_TECH_MEASUREMENT'} {'N_TECH_PARAM'}];
      deflateDimList = [{'N_TECH_AUX_LABEL'} {'N_TECH_MEAS_PARAM'} {'N_TECH_MEASUREMENT'} {'N_TECH_PARAM'}];
   case 'prof_aux'
      % deflateDimList = [{'DATE_TIME'} {'STRING256'} {'STRING64'} {'STRING32'} {'STRING16'} {'STRING8'} {'STRING4'} {'STRING2'} {'N_PROF'} {'N_PARAM'} {'N_LEVELS'} {'N_VALUESxxx'} {'N_CALIB'} {'N_HISTORY'}];
      deflateDimList = [{'N_PARAM'} {'N_LEVELS'}];

   case 'traj_aux'
      % deflateDimList = [{'DATE_TIME'} {'STRING64'} {'STRING32'} {'STRING16'} {'STRING8'} {'STRING4'} {'STRING2'} {'N_PARAM'} {'N_MEASUREMENT'} {'N_VALUESxxx'} {'N_CYCLE'} {'N_HISTORY'}];
      deflateDimList = [{'N_MEASUREMENT'} {'N_CYCLE'}];
end

% estimate the default chunk size
if (isnan(g_couf_defaultChunkSize))
   g_couf_defaultChunkSize = estimate_default_chunk_size(a_tmpDir);
end

% assign a deflate function to the variables indexed by dimensions of the
% deflateDimList
for idVar = 1:length(outputFileSchema.Variables)
   if (~isempty(outputFileSchema.Variables(idVar).Dimensions))
      dimList = {outputFileSchema.Variables(idVar).Dimensions.Name};
      if (~isempty(intersect(dimList, deflateDimList)))
         varDimChunkSize = [];
         idF = find([outputFileSchema.Variables(idVar).Dimensions.Unlimited] == 1);
         if (~isempty(idF))
            if (length(dimList) > 1)
               if (isscalar(idF))
                  % we will define the chunk size to use for the UNLIMITED
                  % dimension (the default chunking strategy set it to 1 which
                  % is not efficient while writing the data).
                  varTypeSize = get_size_from_data_type(outputFileSchema.Variables(idVar).Datatype);
                  varDimAll = outputFileSchema.Variables(idVar).Size;
                  varDimLimited = varDimAll;
                  varDimLimited(idF) = [];

                  % data size without unlimited dimension
                  varSizeLimited = prod(varDimLimited)*varTypeSize;

                  % compute the chunk size to set to the UNLIMITED dimension
                  expo = floor(log2(g_couf_defaultChunkSize*1024*1024/varSizeLimited));
                  chunkSize = 2^expo;
                  varDimChunkSize = varDimAll;
                  varDimChunkSize(idF) = chunkSize;
               else
                  fprintf('ERROR: More than one UNLIMITED dimension in file: %s\n', a_ncPathFileName);
               end
            end
         end
         outputFileSchema.Variables(idVar).ChunkSize = varDimChunkSize;
         outputFileSchema.Variables(idVar).DeflateLevel = 1;
         outputFileSchema.Variables(idVar).Shuffle = true;
      end
   end
end

% update output file schema with the correct N_HISTORY dimension
[outputFileSchema] = update_dim_in_nc_schema(outputFileSchema, ...
   'N_HISTORY', 1);

% create updated file
[~, fileName, fileExt] = fileparts(outputFileSchema.Filename);
outputFilePathName = [a_tmpDir '/' fileName fileExt];
ncwriteschema(outputFilePathName, outputFileSchema);

% update output file
fCdfIn = netcdf.open(a_ncPathFileName, 'NC_NOWRITE');
if (isempty(fCdfIn))
   fprintf('ERROR: Unable to open NetCDF input file: %s\n', a_ncPathFileName);
   return
end

try

   fCdfOut = netcdf.open(outputFilePathName, 'NC_WRITE');
   if (isempty(fCdfOut))
      fprintf('ERROR: Unable to open NetCDF output file: %s\n', outputFilePathName);
      return
   end

   try

      % copy data in updated file
      for idVar = 1:length(outputFileSchema.Variables)
         varName = outputFileSchema.Variables(idVar).Name;
         varData = netcdf.getVar(fCdfIn, netcdf.inqVarID(fCdfIn, varName));
         if (~isempty(varData))
            if (~isempty(outputFileSchema.Variables(idVar).Dimensions))
               dimList = {outputFileSchema.Variables(idVar).Dimensions.Name};
               if (isscalar(dimList))
                  netcdf.putVar(fCdfOut, netcdf.inqVarID(fCdfOut, varName), 0, length(varData), varData);
               else
                  startList = zeros(1, length(dimList));
                  countList = size(varData);
                  if (length(countList) < length(dimList))
                     countList = [countList ones(1, length(dimList)-length(countList))];
                  end
                  netcdf.putVar(fCdfOut, netcdf.inqVarID(fCdfOut, varName), startList, countList, varData);
               end
            else
               netcdf.putVar(fCdfOut, netcdf.inqVarID(fCdfOut, varName), varData);
            end
         end
      end

      % add history information that concerns the current program
      historyInstitution = 'IF';
      historySoftware = 'COUF';
      historySoftwareRelease = g_couf_ncUpdateArgoFormatVersion;
      historyDate = datestr(now_utc, 'yyyymmddHHMMSS');

      % retrieve the creation date of the updated file
      dateCreation = deblank(netcdf.getVar(fCdfOut, netcdf.inqVarID(fCdfOut, 'DATE_CREATION'))');

      % set the 'history' global attribute
      globalHistoryText = [datestr(datenum(dateCreation, 'yyyymmddHHMMSS'), 'yyyy-mm-ddTHH:MM:SSZ') ' creation; '];
      globalHistoryText = [globalHistoryText ...
         datestr(datenum(historyDate, 'yyyymmddHHMMSS'), 'yyyy-mm-ddTHH:MM:SSZ') ' last update (coriolis COUF software (V ' g_couf_ncUpdateArgoFormatVersion '))'];
      netcdf.reDef(fCdfOut);
      netcdf.putAtt(fCdfOut, netcdf.getConstant('NC_GLOBAL'), 'history', globalHistoryText);
      netcdf.endDef(fCdfOut);

      % update the update date
      netcdf.putVar(fCdfOut, netcdf.inqVarID(fCdfOut, 'DATE_UPDATE'), historyDate);

      % update HISTORY information (if any)
      if (var_is_present_dec_argo(fCdfOut, 'HISTORY_INSTITUTION'))

         histoSize = size(netcdf.getVar(fCdfOut, netcdf.inqVarID(fCdfOut, 'HISTORY_INSTITUTION')));
         if (length(histoSize) == 2)
            [present, dimValue] = dim_is_present_dec_argo(fCdfOut, 'N_PROF');
            if (present)
               histoSize = [histoSize(1) dimValue histoSize(2)];
            end
         end
         nHistory = histoSize(end);

         if (length(histoSize) == 2)

            netcdf.putVar(fCdfOut, netcdf.inqVarID(fCdfOut, 'HISTORY_INSTITUTION'), ...
               fliplr([nHistory-1 0]), fliplr([1 length(historyInstitution)]), historyInstitution');
            netcdf.putVar(fCdfOut, netcdf.inqVarID(fCdfOut, 'HISTORY_SOFTWARE'), ...
               fliplr([nHistory-1 0]), fliplr([1 length(historySoftware)]), historySoftware');
            netcdf.putVar(fCdfOut, netcdf.inqVarID(fCdfOut, 'HISTORY_SOFTWARE_RELEASE'), ...
               fliplr([nHistory-1 0]), fliplr([1 length(historySoftwareRelease)]), historySoftwareRelease');
            netcdf.putVar(fCdfOut, netcdf.inqVarID(fCdfOut, 'HISTORY_DATE'), ...
               fliplr([nHistory-1 0]), fliplr([1 length(historyDate)]), historyDate');

         elseif (length(histoSize) == 3)

            nProf = histoSize(2);
            for idP = 1:nProf
               netcdf.putVar(fCdfOut, netcdf.inqVarID(fCdfOut, 'HISTORY_INSTITUTION'), ...
                  fliplr([nHistory idP-1 0]), ...
                  fliplr([1 1 length(historyInstitution)]), historyInstitution');
               netcdf.putVar(fCdfOut, netcdf.inqVarID(fCdfOut, 'HISTORY_SOFTWARE'), ...
                  fliplr([nHistory idP-1 0]), ...
                  fliplr([1 1 length(historySoftware)]), historySoftware');
               netcdf.putVar(fCdfOut, netcdf.inqVarID(fCdfOut, 'HISTORY_SOFTWARE_RELEASE'), ...
                  fliplr([nHistory idP-1 0]), ...
                  fliplr([1 1 length(historySoftwareRelease)]), historySoftwareRelease');
               netcdf.putVar(fCdfOut, netcdf.inqVarID(fCdfOut, 'HISTORY_DATE'), ...
                  fliplr([nHistory idP-1 0]), ...
                  fliplr([1 1 length(historyDate)]), historyDate');
            end

         else
            fprintf('ERROR: Unexpected size for HISTORY_INSTITUTION in input file: %s\n', a_ncPathFileName);
            return
         end
      end

      netcdf.close(fCdfOut);

      ellapsedTime = toc;

      % store the information for the XML report
      g_couf_reportData.float = [g_couf_reportData.float g_couf_floatNum];
      g_couf_reportData.fileType = [g_couf_reportData.fileType {a_fileType}];
      [~, name, ext] = fileparts(a_ncPathFileName);
      g_couf_reportData.file = [g_couf_reportData.file {[name ext]}];
      g_couf_reportData.duration = [g_couf_reportData.duration ellapsedTime];
      ncFile = dir(a_ncPathFileName);
      g_couf_reportData.sizeBefore = [g_couf_reportData.sizeBefore ncFile.bytes];
      ncFile = dir(outputFilePathName);
      g_couf_reportData.sizeAfter = [g_couf_reportData.sizeAfter ncFile.bytes];

   catch MException
      netcdf.close(fCdfOut);

      fprintf('ERROR:\n');
      fprintf('%s\n', regexprep(MException.message, newline, ': '));
      for idS = 1:size(MException.stack, 1)
         fprintf('Line: %3d File: %s (func: %s)\n', ...
            MException.stack(idS). line, ...
            MException.stack(idS). file, ...
            MException.stack(idS). name);
      end

      rethrow(MException)
   end

   netcdf.close(fCdfIn);

catch MException
   netcdf.close(fCdfIn);
   rethrow(MException)
end

o_ok = 1;

% end

return

% ------------------------------------------------------------------------------
% Estimate the default chunk size used by NetCDF on this platform type.
%
% SYNTAX :
%  [o_defaultChunkSize] = estimate_default_chunk_size(a_tmpDir)
%
% INPUT PARAMETERS :
%   a_tmpDir : available temporary directory
%
% OUTPUT PARAMETERS :
%   o_defaultChunkSize : estimated default chunk size (in Mb)
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   10/26/2026 - RNU - creation
% ------------------------------------------------------------------------------
function [o_defaultChunkSize] = estimate_default_chunk_size(a_tmpDir)

o_defaultChunkSize = nan;


tmpFilePathName = [a_tmpDir '/estimate_default_chunk_size.nc'];
mode = netcdf.getConstant('NC_CLOBBER');
mode = bitor(mode, netcdf.getConstant('NETCDF4'));
mode = bitor(mode, netcdf.getConstant('CLASSIC_MODEL'));
fCdf = netcdf.create(tmpFilePathName, mode);
if (isempty(fCdf))
   fprintf('ERROR: Unable to open NetCDF output file: %s\n', tmpFilePathName);
   return
end

try

   [chunkCacheSize, ~, ~] = netcdf.getChunkCache();
   dimId = netcdf.defDim(fCdf, 'DIM', chunkCacheSize/8);
   varId = netcdf.defVar(fCdf, 'VAR', 'NC_DOUBLE', [dimId dimId]);
   netcdf.defVarDeflate(fCdf, varId, true, true, 1);
   [~, chunkSizes] = netcdf.inqVarChunking(fCdf, varId);

   netcdf.close(fCdf);

catch MException
   netcdf.close(fCdfOut);

   fprintf('ERROR:\n');
   fprintf('%s\n', regexprep(MException.message, newline, ': '));
   for idS = 1:size(MException.stack, 1)
      fprintf('Line: %3d File: %s (func: %s)\n', ...
         MException.stack(idS). line, ...
         MException.stack(idS). file, ...
         MException.stack(idS). name);
   end

   rethrow(MException)
end

o_defaultChunkSize = ceil(prod(chunkSizes)/(1024*1024));

return

% ------------------------------------------------------------------------------
% Check if a given dimension is present in a NetCDF file.
%
% SYNTAX :
%  [o_present, o_dimValue] = dim_is_present_dec_argo(a_ncId, a_dimName)
%
% INPUT PARAMETERS :
%   a_ncId    : NetCDF file Id
%   a_dimName : dimension name
%
% OUTPUT PARAMETERS :
%   o_present  : 1 if the variable is present (0 otherwise)
%   o_dimValue : value of the dimension
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   10/26/2026 - RNU - creation
% ------------------------------------------------------------------------------
function [o_present, o_dimValue] = dim_is_present_dec_argo(a_ncId, a_dimName)

o_present = 0;
o_dimValue = -1;

[nbDims, nbVars, nbGAtts, unlimId] = netcdf.inq(a_ncId);

for idDim = 0:nbDims-1
   [dimName, dimLen] = netcdf.inqDim(a_ncId, idDim);
   if (strcmp(dimName, a_dimName))
      o_present = 1;
      o_dimValue = dimLen;
      break
   end
end

return

% ------------------------------------------------------------------------------
% Modify the value of a dimension in a NetCDF schema.
%
% SYNTAX :
%  [o_outputSchema] = update_dim_in_nc_schema(a_inputSchema, ...
%    a_dimName, a_dimValOffset)
%
% INPUT PARAMETERS :
%   a_inputSchema  : input NetCDF schema
%   a_dimName      : dimension name
%   a_dimValOffset : offset to add to the dimension value
%
% OUTPUT PARAMETERS :
%   o_outputSchema  : output NetCDF schema
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   10/26/2026 - RNU - creation
% ------------------------------------------------------------------------------
function [o_outputSchema] = update_dim_in_nc_schema(a_inputSchema, ...
   a_dimName, a_dimValOffset)

% output parameters initialization
o_outputSchema = [];

% update the dimension
idDim = find(strcmp(a_dimName, {a_inputSchema.Dimensions.Name}), 1);

if (~isempty(idDim))
   dimVal = a_inputSchema.Dimensions(idDim).Length + a_dimValOffset;
   a_inputSchema.Dimensions(idDim).Length = dimVal;

   % update the dimensions of the variables
   for idVar = 1:length(a_inputSchema.Variables)
      var = a_inputSchema.Variables(idVar);
      idDims = find(strcmp(a_dimName, {var.Dimensions.Name}) == 1);
      a_inputSchema.Variables(idVar).Size(idDims) = dimVal;
      for idDim = 1:length(idDims)
         a_inputSchema.Variables(idVar).Dimensions(idDims(idDim)).Length = dimVal;
      end
   end
else
   % fprintf('ERROR: %s is not a dimension of the input schema\n', a_dimName);
end

o_outputSchema = a_inputSchema;

return

% ------------------------------------------------------------------------------
% Initialize XML report.
%
% SYNTAX :
%  init_xml_report(a_time)
%
% INPUT PARAMETERS :
%   a_time : start date of the run ('yyyymmddTHHMMSS' format)
%
% OUTPUT PARAMETERS :
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   10/26/2026 - RNU - creation
% ------------------------------------------------------------------------------
function init_xml_report(a_time)

% DOM node of XML report
global g_couf_xmlReportDOMNode;

% decoder version
global g_couf_ncUpdateArgoFormatVersion;


% initialize XML report
docNode = com.mathworks.xml.XMLUtils.createDocument('coriolis_function_report');
docRootNode = docNode.getDocumentElement;

newChild = docNode.createElement('function');
newChild.appendChild(docNode.createTextNode('co041405'));
docRootNode.appendChild(newChild);

newChild = docNode.createElement('comment');
newChild.appendChild(docNode.createTextNode('Argo Coriolis update format tool (nc_update_argo_format_convert_to_nc4_14aa)'));
docRootNode.appendChild(newChild);

newChild = docNode.createElement('tool_version');
newChild.appendChild(docNode.createTextNode(g_couf_ncUpdateArgoFormatVersion));
docRootNode.appendChild(newChild);

newChild = docNode.createElement('date');
newChild.appendChild(docNode.createTextNode(datestr(datenum(a_time, 'yyyymmddTHHMMSSZ'), 'dd/mm/yyyy HH:MM:SS')));
docRootNode.appendChild(newChild);

g_couf_xmlReportDOMNode = docNode;

return

% ------------------------------------------------------------------------------
% Finalize the XML report.
%
% SYNTAX :
%  [o_status] = finalize_xml_report(a_ticStartTime, a_logFileName, a_error)
%
% INPUT PARAMETERS :
%   a_ticStartTime : identifier for the "tic" command
%   a_logFileName  : log file path name of the run
%   a_error        : Matlab error
%
% OUTPUT PARAMETERS :
%   o_status : final status of the run
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   10/26/2026 - RNU - creation
% ------------------------------------------------------------------------------
function [o_status] = finalize_xml_report(a_ticStartTime, a_logFileName, a_error)

% DOM node of XML report
global g_couf_xmlReportDOMNode;

% report information structure
global g_couf_reportData;


% initalize final status
o_status = 'ok';

% finalize the report
docNode = g_couf_xmlReportDOMNode;
docRootNode = docNode.getDocumentElement;

newChild = docNode.createElement('updates');

newChildBis = docNode.createElement('updated_float_WMO_list');
if (isfield(g_couf_reportData, 'float'))
   wmoList = sort(unique(g_couf_reportData.float));
   newChildBis.appendChild(docNode.createTextNode(sprintf('%d ', wmoList)));
else
   newChildBis.appendChild(docNode.createTextNode(''));
end
newChild.appendChild(newChildBis);

% list of updated files
if (isfield(g_couf_reportData, 'file'))
   for idFile = 1:length(g_couf_reportData.file)
      newChildBis = docNode.createElement('updated_file');
      textNode = g_couf_reportData.file{idFile};
      newChildBis.appendChild(docNode.createTextNode(textNode));
      newChild.appendChild(newChildBis);
   end
end

docRootNode.appendChild(newChild);

% retrieve information from the log file
[infoMsg, warningMsg, errorMsg] = parse_log_file(a_logFileName);

if (~isempty(infoMsg))

   for idMsg = 1:length(infoMsg)
      newChild = docNode.createElement('info');
      textNode = infoMsg{idMsg};
      newChild.appendChild(docNode.createTextNode(textNode));
      docRootNode.appendChild(newChild);
   end
end

if (~isempty(warningMsg))

   for idMsg = 1:length(warningMsg)
      newChild = docNode.createElement('warning');
      textNode = warningMsg{idMsg};
      newChild.appendChild(docNode.createTextNode(textNode));
      docRootNode.appendChild(newChild);
   end
end

if (~isempty(errorMsg))

   for idMsg = 1:length(errorMsg)
      newChild = docNode.createElement('error');
      textNode = errorMsg{idMsg};
      newChild.appendChild(docNode.createTextNode(textNode));
      docRootNode.appendChild(newChild);
   end
   o_status = 'nok';
end

% add matlab error
if (~isempty(a_error))
   o_status = 'nok';

   newChild = docNode.createElement('matlab_error');

   newChildBis = docNode.createElement('error_message');
   textNode = regexprep(a_error.message, newline, ': ');
   newChildBis.appendChild(docNode.createTextNode(textNode));
   newChild.appendChild(newChildBis);

   for idS = 1:size(a_error.stack, 1)
      newChildBis = docNode.createElement('stack_line');
      textNode = sprintf('Line: %3d File: %s (func: %s)', ...
         a_error.stack(idS). line, ...
         a_error.stack(idS). file, ...
         a_error.stack(idS). name);
      newChildBis.appendChild(docNode.createTextNode(textNode));
      newChild.appendChild(newChildBis);
   end

   docRootNode.appendChild(newChild);
end

newChild = docNode.createElement('duration');
newChild.appendChild(docNode.createTextNode(format_time(toc(a_ticStartTime)/3600)));
docRootNode.appendChild(newChild);

newChild = docNode.createElement('status');
newChild.appendChild(docNode.createTextNode(o_status));
docRootNode.appendChild(newChild);

return

% ------------------------------------------------------------------------------
% Retrieve INFO, WARNING and ERROR messages from the log file.
%
% SYNTAX :
%  [o_decInfoMsg, o_decWarningMsg, o_decErrorMsg, ...
%    o_rtQcInfoMsg, o_rtQcWarningMsg, o_rtQcErrorMsg, ...
%    o_rtAdjInfoMsg, o_rtAdjWarningMsg, o_rtAdjErrorMsg] = parse_log_file(a_logFileName)
%
% INPUT PARAMETERS :
%   a_logFileName  : log file path name of the run
%
% OUTPUT PARAMETERS :
%   o_decInfoMsg      : DECODER INFO messages
%   o_decWarningMsg   : DECODER WARNING messages
%   o_decErrorMsg     : DECODER ERROR messages
%   o_rtQcInfoMsg     : RTQC INFO messages
%   o_rtQcWarningMsg  : RTQC WARNING messages
%   o_rtQcErrorMsg    : RTQC ERROR messages
%   o_rtAdjInfoMsg    : RTADJ INFO messages
%   o_rtAdjWarningMsg : RTADJ WARNING messages
%   o_rtAdjErrorMsg   : RTADJ ERROR messages
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   10/26/2026 - RNU - creation
% ------------------------------------------------------------------------------
function [o_decInfoMsg, o_decWarningMsg, o_decErrorMsg, ...
   o_rtQcInfoMsg, o_rtQcWarningMsg, o_rtQcErrorMsg, ...
   o_rtAdjInfoMsg, o_rtAdjWarningMsg, o_rtAdjErrorMsg] = parse_log_file(a_logFileName)

% output parameters initialization
o_decInfoMsg = [];
o_decWarningMsg = [];
o_decErrorMsg = [];
o_rtQcInfoMsg = [];
o_rtQcWarningMsg = [];
o_rtQcErrorMsg = [];
o_rtAdjInfoMsg = [];
o_rtAdjWarningMsg = [];
o_rtAdjErrorMsg = [];

if (~isempty(a_logFileName))
   % read log file
   fId = fopen(a_logFileName, 'r');
   if (fId == -1)
      errorLine = sprintf('ERROR: Unable to open file: %s\n', a_logFileName);
      o_errorMsg = [o_errorMsg {errorLine}];
      return
   end
   fileContents = textscan(fId, '%s', 'delimiter', '\n');
   fclose(fId);

   if (~isempty(fileContents))
      % retrieve wanted messages
      fileContents = fileContents{:};
      if (~isempty(fileContents))
         idLine = 1;
         while (1)
            line = fileContents{idLine};
            if (strncmpi(line, 'INFO:', length('INFO:')))
               o_decInfoMsg = [o_decInfoMsg {strtrim(line(length('INFO:')+1:end))}];
            elseif (strncmpi(line, 'WARNING:', length('WARNING:')))
               o_decWarningMsg = [o_decWarningMsg {strtrim(line(length('WARNING:')+1:end))}];
            elseif (strncmpi(line, 'ERROR:', length('ERROR:')))
               o_decErrorMsg = [o_decErrorMsg {strtrim(line(length('ERROR:')+1:end))}];
            end
            idLine = idLine + 1;
            if (idLine > length(fileContents))
               break
            end
         end
      end
   end
end

return

% ------------------------------------------------------------------------------
% Duration format.
%
% SYNTAX :
%   [o_time] = format_time(a_time)
%
% INPUT PARAMETERS :
%   a_time : hour (in float)
%
% OUTPUT PARAMETERS :
%   o_time : formated duration
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   10/26/2026 - RNU - creation
% ------------------------------------------------------------------------------
function [o_time] = format_time(a_time)

% output parameters initialization
o_time = [];

if (a_time >= 0)
   sign = '';
else
   sign = '-';
end
a_time = abs(a_time);
h = fix(a_time);
m = fix((a_time-h)*60);
s = round(((a_time-h)*60-m)*60);
if (s == 60)
   s = 0;
   m = m + 1;
   if (m == 60)
      m = 0;
      h = h + 1;
   end
end
if (isempty(sign))
   o_time = sprintf('%02d:%02d:%02d', h, m, s);
else
   o_time = sprintf('%c %02d:%02d:%02d', sign, h, m, s);
end

return
