% ------------------------------------------------------------------------------
% Process meta-data exported from Coriolis data base and store it in META.json
% file.
%
% SYNTAX :
%  generate_json_float_meta_pfv2_ir_sbd()
%
% INPUT PARAMETERS :
%
% OUTPUT PARAMETERS :
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   09/17/2024 - RNU - creation
% ------------------------------------------------------------------------------
function generate_json_float_meta_pfv2_ir_sbd()

% to switch between Coriolis and JPR configurations
CORIOLIS_CONFIGURATION_FLAG = 0;

if (CORIOLIS_CONFIGURATION_FLAG)

   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   % CORIOLIS CONFIGURATION - START

   % meta-data file exported from Coriolis data base
   FLOAT_META_FILE_NAME = '/home/idmtmp7/vincent/matlab/DB_export/new_iridium_meta.txt';

   % list of sensors mounted on floats
   SENSOR_LIST_FILE_NAME = '/home/coriolis_exp/binlx/co04/co0414/co041404/decArgo_config_floats/argoFloatInfo/float_sensor_list.txt';

   % list of concerned floats
   FLOAT_LIST_FILE_NAME = '/home/idmtmp7/vincent/matlab/list/new_iridium.txt';

   % directory of launch configuration for each float
   CONFIG_DIR_NAME = 'TBD';

   % directory of CTD calibration files
   CTD_CONFIG_DIR_NAME = 'TBD';

   % directory of individual json float meta-data files
   OUTPUT_DIR_NAME = ['/home/idmtmp7/vincent/matlab/generate_json_float_meta_' datestr(now, 'yyyymmddTHHMMSS')];

   % directory to store the log file
   DIR_LOG_FILE = '/home/coriolis_exp/binlx/co04/co0414/co041402/data/log';

   % directory of Iridium email files
   DIR_INPUT_RSYNC_DATA = TBD;

   % temporary directory used to decode received XML settings files
   TMP_DIR_NAME = TBD;

   % CORIOLIS CONFIGURATION - END
   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

else

   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   % JPR CONFIGURATION - START

   % meta-data file exported from Coriolis data base
   FLOAT_META_FILE_NAME = 'C:\Users\jprannou\Desktop\SOS_VB\new_iridium_meta.txt';
   % FLOAT_META_FILE_NAME = 'C:\Users\jprannou\_RNU\DecPrv_info\_configParamNames\DB_Export\3902763_dbexport_Arvor_pfv2_8.03.S.txt';

   % list of sensors mounted on floats
   SENSOR_LIST_FILE_NAME = 'C:\Users\jprannou\Desktop\SOS_VB\float_sensor_list.txt';
   % SENSOR_LIST_FILE_NAME = 'C:\Users\jprannou\_RNU\DecArgo_info\_float_sensor_list\float_sensor_list.txt';

   % list of concerned floats
   % FLOAT_LIST_FILE_NAME = 'C:\Users\jprannou\_RNU\DecArgo_soft\lists\_tmpPfv2_sbd.txt';
   FLOAT_LIST_FILE_NAME = 'C:\Users\jprannou\_RNU\DecArgo_soft\lists\_tmp.txt';

   % directory of launch configuration for each float
   CONFIG_DIR_NAME = 'C:\Users\jprannou\Desktop\SOS_VB\';
   % CONFIG_DIR_NAME = 'C:\Users\jprannou\_RNU\DecPrv_info\ARVOR_PFV2\_ARVOR_PFV2_ConfigAtLaunch\';

   % directory of CTD calibration files
   % CTD_CONFIG_DIR_NAME = 'C:\Users\jprannou\Desktop\SOS_VB\';
   CTD_CONFIG_DIR_NAME = 'TBD';

   % directory of individual json float meta-data files
   OUTPUT_DIR_NAME = ['C:\Users\jprannou\_RNU\DecArgo_soft\work\generate_json_float_meta_' datestr(now, 'yyyymmddTHHMMSS')];

   % directory to store the log file
   DIR_LOG_FILE = 'C:\Users\jprannou\_RNU\DecArgo_soft\work\log\';

   % directory of Iridium email files
   DIR_INPUT_RSYNC_DATA = 'C:\Users\jprannou\_DATA\IN\RSYNC\ARVOR_PFV2_SBD\rsync_data\';

   % temporary directory used to decode received XML settings files
   TMP_DIR_NAME = 'C:\Users\jprannou\_RNU\DecArgo_soft\work\tmp\';

   % JPR CONFIGURATION - END
   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

end

% default values initialization
init_default_values;

% store the start time of the run
currentTime = datestr(now, 'yyyymmddTHHMMSSZ');

% log file creation
logFileName = [DIR_LOG_FILE '/generate_json_float_meta_pfv2_ir_sbd_' currentTime '.log'];
diary(logFileName);

fprintf('Log file: %s\n', logFileName);

% generate JSON meta-data files
rtVersionFlag = 0;
generate_json_float_meta_pfv2_ir_sbd_(...
   FLOAT_META_FILE_NAME, ...
   SENSOR_LIST_FILE_NAME, ...
   FLOAT_LIST_FILE_NAME, ...
   CONFIG_DIR_NAME, ...
   CTD_CONFIG_DIR_NAME, ...
   OUTPUT_DIR_NAME, ...
   DIR_INPUT_RSYNC_DATA, ...
   TMP_DIR_NAME, ...
   currentTime, ...
   rtVersionFlag);

diary off;

return
