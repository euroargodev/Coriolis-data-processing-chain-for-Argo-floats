% ------------------------------------------------------------------------------
% Generate a KML file of PHYSIO_RATIO available values.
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
function ge_generate_plot_physio_ratio

% PHYSIO_RATIO file
CHLA_COR_FACT_FILE = 'C:\Users\jprannou\_RNU\_ressources\CHLA_COR_FACT\fluo_to_chl_physiological_ratio_LUT_2025_newSOCALIGHT3.nc';

% output KML file directoryL
DIR_OUTPUT_KML_FILES = 'C:\Users\jprannou\_RNU\DecArgo_soft\work\';

% default values initialization
init_default_values;


% retrieve data from CHLA_COR_FACT_FILE file
wantedVars = [ ...
   {'longitude'} ...
   {'latitude'} ...
   {'fluorescence_chlorophyll_ratio'} ...
   ];
physioRatioData = get_data_from_nc_file(CHLA_COR_FACT_FILE, wantedVars);

physioRatioLon = get_data_from_name('longitude', physioRatioData);
physioRatioLat = get_data_from_name('latitude', physioRatioData);
physioRatioVal = get_data_from_name('fluorescence_chlorophyll_ratio', physioRatioData);

wantedVarAtts = [ ...
   {'fluorescence_chlorophyll_ratio'} {'_FillValue'} ...
   ];
physioRatioDataAtt = get_att_from_nc_file(CHLA_COR_FACT_FILE, wantedVarAtts);

physioRatioFillValue = get_att_from_name('fluorescence_chlorophyll_ratio', '_FillValue', physioRatioDataAtt);

ident = datestr(now, 'yyyymmddTHHMMSS');

for idLoop = 1:4
   if (idLoop == 1)
      zone = 'SW';
      lonId = 1:length(physioRatioLon)/2;
      latId = 1:length(physioRatioLat)/2;
   elseif (idLoop == 2)
      zone = 'SE';
      lonId = length(physioRatioLon)/2+1:length(physioRatioLon);
      latId = 1:length(physioRatioLat)/2;
   elseif (idLoop == 3)
      zone = 'NW';
      lonId = 1:length(physioRatioLon)/2;
      latId = length(physioRatioLat)/2+1:length(physioRatioLat);
   elseif (idLoop == 4)
      zone = 'NE';
      lonId = length(physioRatioLon)/2+1:length(physioRatioLon);
      latId = length(physioRatioLat)/2+1:length(physioRatioLat);
   end

   kmlFileName = ['ge_generate_plot_physio_ratio_' zone '_' ident '.kml'];
   kmzFileName = [kmlFileName(1:end-4) '.kmz'];
   outputFileName = [DIR_OUTPUT_KML_FILES kmlFileName];

   fidOut = fopen(outputFileName, 'wt');
   if (fidOut == -1)
      fprintf('Impossible de créer le fichier %s\n', outputFileName);
      return
   end

   description = 'Trajectory generated with traj.nc files contents';
   ge_put_header1(fidOut, description, kmlFileName);

   kmlStrLoc1 = [];
   kmlStrLoc1 = [kmlStrLoc1, ...
      9, '<Folder>', 10, ...
      9, 9, '<name>', 'physio_ratio_fill_value', '</name>', 10, ...
      ];

   kmlStrLoc2 = [];
   kmlStrLoc2 = [kmlStrLoc2, ...
      9, '<Folder>', 10, ...
      9, 9, '<name>', 'physio_ratio_equal_2', '</name>', 10, ...
      ];

   kmlStrLoc3 = [];
   kmlStrLoc3 = [kmlStrLoc3, ...
      9, '<Folder>', 10, ...
      9, 9, '<name>', 'physio_ratio_others', '</name>', 10, ...
      ];

   for idLat = latId
      for idLon = lonId

         dataVal = physioRatioVal(idLon, idLat);

         if (dataVal == physioRatioFillValue)
            posType = '#CUR_ARGOS_POS_1';
            kmlStrLoc1 = [kmlStrLoc1, ge_create_pos( ...
               physioRatioLon(idLon), physioRatioLat(idLat), ...
               '', ...
               '', ...
               posType, ...
               '', '')];
         elseif (dataVal == 2)
            posType = '#CUR_ARGOS_POS_2';
            kmlStrLoc2 = [kmlStrLoc2, ge_create_pos( ...
               physioRatioLon(idLon), physioRatioLat(idLat), ...
               '', ...
               '', ...
               posType, ...
               '', '')];
         else
            posType = '#CUR_ARGOS_POS_3';
            kmlStrLoc3 = [kmlStrLoc3, ge_create_pos( ...
               physioRatioLon(idLon), physioRatioLat(idLat), ...
               '', ...
               '', ...
               posType, ...
               '', '')];
         end
      end
   end

   kmlStrLoc1 = [kmlStrLoc1, ...
      9, '</Folder>', 10, ...
      ];

   kmlStrLoc2 = [kmlStrLoc2, ...
      9, '</Folder>', 10, ...
      ];

   kmlStrLoc3 = [kmlStrLoc3, ...
      9, '</Folder>', 10, ...
      ];

   fprintf(fidOut, '%s', kmlStrLoc1);
   fprintf(fidOut, '%s', kmlStrLoc2);
   fprintf(fidOut, '%s', kmlStrLoc3);

   footer = [ ...
      '</Document>', 10, ...
      '</kml>', 10];

   fprintf(fidOut,'%s',footer);
   fclose(fidOut);

   zip([DIR_OUTPUT_KML_FILES kmzFileName], [DIR_OUTPUT_KML_FILES kmlFileName]);
   delete([DIR_OUTPUT_KML_FILES kmlFileName]);
   move_file([DIR_OUTPUT_KML_FILES kmzFileName '.zip '], [DIR_OUTPUT_KML_FILES kmzFileName]);

end

return
