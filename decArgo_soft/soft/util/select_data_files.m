% ------------------------------------------------------------------------------
% Selection (déplacement) des répertoires de fichiers traités associés à une
% liste de flotteurs.
%
% SYNTAX :
%   select_data_files ou select_data_files(6900189,7900118)
%
% INPUT PARAMETERS :
%   varargin : éventuellement la liste des numéros de flotteurs à traiter
%
% OUTPUT PARAMETERS :
%
% EXAMPLES :
%
% SEE ALSO : get_config
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   26/05/2008 - RNU - creation
% ------------------------------------------------------------------------------
function select_data_files()

floatListFileName = 'C:\Users\jprannou\_RNU\DecArgo_soft\lists\_tmp.txt';
floatListFileName = 'C:\Users\jprannou\_RNU\Argo\ActionsCoriolis\ANDRO_2_TRAJ-DM\Decomptes_20240621\arvor_in_andro.txt';
floatListFileName = 'C:\Users\jprannou\_RNU\DecArgo_soft\lists\cts5_20240706.txt';
floatListFileName = 'C:\Users\jprannou\_RNU\DecArgo_soft\lists\__CHLA_floats_in_snapshot_20251008.txt';
floatListFileName = 'C:\Users\jprannou\_RNU\DecArgo_soft\lists\___float_eco3__317.txt';

inputDirName = 'C:\Users\jprannou\_DATA\OUT\nc_output_decArgo\';
inputDirName = 'C:\Users\jprannou\_DATA\TRAJ_DM_2024\snapshot-202401_nke_in_andro\';
inputDirName = 'F:\snapshot-202405\incois\';
inputDirName = 'C:\Users\jprannou\_DATA\CTS5_DESC_PROF\';
inputDirName = 'D:\snapshot_20251008\202510-ArgoData\dac\coriolis\';
inputDirName = 'D:\snapshot_20251008\202510-ArgoData\dac\coriolis\';

fprintf('Floats from list: %s\n', floatListFileName);
floatList = load(floatListFileName);

% création du répertoire de destination
outputDirName = [inputDirName '/selected/'];
if (exist(outputDirName, 'dir') == 7)
   fprintf('Le répertoire %s existe déjà, arrêt du programme\n', outputDirName);
   return
else
   mkdir(outputDirName);
end

% déplacement des répertoires de fichiers TXT associés aux flotteurs de la liste
nbFloats = length(floatList);
for idFloat = 1:nbFloats
   floatNum = floatList(idFloat);

   txtDirName = [inputDirName num2str(floatNum) '/'];

   fprintf('%03d/%03d %d', idFloat, nbFloats, floatNum);

   if ~(exist(txtDirName, 'dir') == 7)
      fprintf(': répertoire absent: %s\n', txtDirName);
   else
      move_file(txtDirName, outputDirName);
      fprintf('\n');
   end
end

return
