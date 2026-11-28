% ------------------------------------------------------------------------------
% Generate a KML file of GEBCO points where PHYSIO_RATIO values are missing.
%
% SYNTAX :
%   ge_generate_plot_physio_ratio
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
%   03/28/2026 - RNU - creation
% ------------------------------------------------------------------------------
function ge_generate_check_physio_ratio(varargin)

CHLA_COR_FACT_FILE = 'C:\Users\jprannou\_RNU\_ressources\CHLA_COR_FACT\fluo_to_chl_physiological_ratio_LUT_2025_newSOCALIGHT3.nc';

GEBCO_FILE = 'C:\Users\jprannou\_RNU\_ressources\GEBCO_2024\GEBCO_2024.nc';

% CHLA correction factor file path name
global g_decArgo_chlaCorFactFile;
g_decArgo_chlaCorFactFile = CHLA_COR_FACT_FILE;

% répertoire de production des fichier KML
DIR_OUTPUT_KML_FILES = 'C:\Users\jprannou\_RNU\DecArgo_soft\work\';

% default values initialization
init_default_values;


wantedVars = [ ...
   {'lon'} ...
   {'lat'} ...
   {'elevation'} ...
   ];
gebcoData = get_data_from_nc_file(GEBCO_FILE, wantedVars);

gebcoLon = get_data_from_name('lon', gebcoData);
gebcoLat = get_data_from_name('lat', gebcoData);
gebcoElev = get_data_from_name('elevation', gebcoData);

% retrieve data from CHLA_COR_FACT_FILE_NAME file
wantedVars = [ ...
   {'longitude'} ...
   {'latitude'} ...
   {'fluorescence_chlorophyll_ratio'} ...
   ];
physioRatioData = get_data_from_nc_file(CHLA_COR_FACT_FILE, wantedVars);

physioRatioLon = get_data_from_name('longitude', physioRatioData);
physioRatioLat = get_data_from_name('latitude', physioRatioData);
physioRatioVal = get_data_from_name('fluorescence_chlorophyll_ratio', physioRatioData);

% retrieve information from CHLA_COR_FACT_FILE_NAME file
wantedVarAtts = [ ...
   {'fluorescence_chlorophyll_ratio'} {'_FillValue'} ...
   ];
physioRatioDataAtt = get_att_from_nc_file(CHLA_COR_FACT_FILE, wantedVarAtts);

physioRatioFillValue = get_att_from_name('fluorescence_chlorophyll_ratio', '_FillValue', physioRatioDataAtt);

ident = datestr(now, 'yyyymmddTHHMMSS');

cpt = 1;
percPrev = 0;
tabPos = [];
for idLat = 1:length(gebcoLat)

   if (gebcoLat(idLat) >= 75.5)
      break
   end

   % for idLon = 1:length(gebcoLon)

   gebcoVals = gebcoElev(:, idLat);
   idF = find(gebcoVals <= 0);

   if (~isempty(idF))

      gebLon = gebcoLon(idF);
      gebLat = gebcoLat(idLat);

      [~, lonId] = min(abs(gebLon - double(physioRatioLon)'), [], 2);
      [~, latId] = min(abs(gebLat - double(physioRatioLat)'), [], 2);

      for id = 1:length(lonId)

         physioRatio = physioRatioVal(lonId(id), latId);

         if (physioRatio == physioRatioFillValue)

            if (size(tabPos, 1) < cpt)
               tabPos = cat(1, tabPos, nan(100000, 2));
               fprintf('size(tabPos, 1): %d\n', size(tabPos, 1));
            end

            tabPos(cpt, 1) = gebLon(id);
            tabPos(cpt, 2) = gebLat;

            cpt = cpt + 1;

         end
      end
   end

   perc = 10*fix(idLat*100/length(gebcoLat));
   if (perc > percPrev)
      fprintf('%.1f%%\n', perc/10);
      percPrev = perc;
   end
end
tabPos(cpt:end, :) = [];

matName = [DIR_OUTPUT_KML_FILES 'ge_generate_check_physio_ratio_' ident '.mat'];
info = whos('tabPos');
if (info.bytes/1024/1024/1024 < 2)
   save(matName, 'tabPos');
else
   fprintf('WARNING: ''%s'' file larger than 2GB (%.4f GB), saving with ''-v7.3'' option\n', matName, info.bytes/1024/1024/1024);
   save(matName, 'tabPos', '-v7.3');
end

if (0)

   data = load(matName);
   tabPos = data.tabPos;

   posType = '#CUR_ARGOS_POS_1';
   argosPosDescription = '';
   for idLoop = 1:4
      if (idLoop == 1)
         zone = 'SE';
         idFLat = find((tabPos(:, 1) >= 90) & (tabPos(:, 2) < 0));
      elseif (idLoop == 2)
         zone = 'SW';
         idFLat = find((tabPos(:, 1) < 90) & (tabPos(:, 2) < 0));
      elseif (idLoop == 3)
         zone = 'NW';
         idFLat = find((tabPos(:, 1) >= 90) & (tabPos(:, 2) >= 0));
      elseif (idLoop == 4)
         zone = 'NE';
         idFLat = find((tabPos(:, 1) < 90) & (tabPos(:, 2) >= 0));
      end
      if (~isempty(idFLat))

         kmlFileName = ['ge_generate_check_physio_ratio_' zone '_' ident '.kml'];
         kmzFileName = [kmlFileName(1:end-4) '.kmz'];
         outputFileName = [DIR_OUTPUT_KML_FILES kmlFileName];

         fidOut = fopen(outputFileName, 'wt');
         if (fidOut == -1)
            fprintf('Impossible de créer le fichier %s\n', outputFileName);
            return
         end

         % écriture de l'entête du fichier kml
         description = 'Trajectory generated with traj.nc files contents';
         ge_put_header1(fidOut, description, kmlFileName);

         kmlStrLoc = [];
         kmlStrLoc = [kmlStrLoc, ...
            9, '<Folder>', 10, ...
            9, 9, '<name>', 'physio_ratio_missing', '</name>', 10, ...
            ];

         idS = find(abs(diff(tabPos(idFLat, 1)) - 1/240) > 1e-10);
         idStart = idFLat(1);
         for id = 1:length(idS)
            idStop = idFLat(idS(id));

            kmlStrLoc = [kmlStrLoc, ge_create_pos( ...
               tabPos(idStart, 1), tabPos(idStart, 2), ...
               argosPosDescription, ...
               '', ...
               posType, ...
               '', '')];
            kmlStrLoc = [kmlStrLoc, ge_create_pos( ...
               tabPos(idStop, 1), tabPos(idStop, 2), ...
               argosPosDescription, ...
               '', ...
               posType, ...
               '', '')];

            if (idStop - idStart > 1)
               kmlStrLoc = [kmlStrLoc, ge_create_line( ...
                  [tabPos(idStart, 1) tabPos(idStop, 1)], [tabPos(idStart, 2) tabPos(idStop, 2)], ...
                  '', ...
                  '', ...
                  posType, ...
                  '', '')];
            end

            idStart = idFLat(idS(id)+1);
         end
         idStop = idFLat(end);

         kmlStrLoc = [kmlStrLoc, ge_create_pos( ...
            tabPos(idStart, 1), tabPos(idStart, 2), ...
            argosPosDescription, ...
            '', ...
            posType, ...
            '', '')];
         kmlStrLoc = [kmlStrLoc, ge_create_pos( ...
            tabPos(idStop, 1), tabPos(idStop, 2), ...
            argosPosDescription, ...
            '', ...
            posType, ...
            '', '')];

         if (idStop - idStart > 1)
            kmlStrLoc = [kmlStrLoc, ge_create_line( ...
               [tabPos(idStart, 1) tabPos(idStop, 1)], [tabPos(idStart, 2) tabPos(idStop, 2)], ...
               '', ...
               '', ...
               posType, ...
               '', '')];
         end

         kmlStrLoc = [kmlStrLoc, ...
            9, '</Folder>', 10, ...
            ];

         fprintf(fidOut, '%s', kmlStrLoc);

         % finalisation du fichier kml
         footer = [ ...
            '</Document>', 10, ...
            '</kml>', 10];

         fprintf(fidOut,'%s',footer);
         fclose(fidOut);

         % création du fichier kmz
         zip([DIR_OUTPUT_KML_FILES kmzFileName], [DIR_OUTPUT_KML_FILES kmlFileName]);
         delete([DIR_OUTPUT_KML_FILES kmlFileName]);
         move_file([DIR_OUTPUT_KML_FILES kmzFileName '.zip '], [DIR_OUTPUT_KML_FILES kmzFileName]);

      end
   end
end

return
