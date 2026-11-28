% ------------------------------------------------------------------------------
% Generate JSON meta-data file of a float.
%
% SYNTAX :
%  [o_ok] = generate_json_file(a_outputFileName, a_metaStruct)
%
% INPUT PARAMETERS :
%   a_outputFileName : JSON file name to be generated
%   a_metaStruct     : float meta-data to be stored in the file
%
% OUTPUT PARAMETERS :
%   o_ok : operation report flag (1 if ok, 0 otherwise)
%
% EXAMPLES :
%
% SEE ALSO :
% AUTHOR : Jean-Philippe Rannou (Capgemini) (jean.philippe.rannou@partenaire-exterieur.ifremer.fr)
% ------------------------------------------------------------------------------
% RELEASES :
%   10/15/2014 - RNU - creation
%   09/01/2017 - RNU - RT version added
% ------------------------------------------------------------------------------
function [o_ok] = generate_json_file(a_outputFileName, a_metaStruct)

% output parameters initialization
o_ok = 1;


% create file
fidOut = fopen(a_outputFileName, 'wt');
if (fidOut == -1)
   fprintf('ERROR: Unable to create json output file: %s\n', a_outputFileName);
   o_ok = 0;
   return
end

% fill file
fprintf(fidOut, '{\n');

metaStruct = a_metaStruct;
metaStructNames = fieldnames(metaStruct);
for idBSN = 1:length(metaStructNames)
   fprintf(fidOut, '   "%s" : ', char(metaStructNames(idBSN)));
   fieldVal = metaStruct.(metaStructNames{idBSN});
   if (strcmp(metaStructNames{idBSN}, 'CALIBRATION_COEFFICIENT'))
      if (isempty(fieldVal) || (isa(fieldVal, 'struct')))
         fprintf(fidOut, '[ \n');
         if (~isempty(fieldVal))
            fprintf(fidOut, '      {\n');
            fieldSubVal = fieldnames(fieldVal);
            for idDim1 = 1:size(fieldSubVal, 1)
               fprintf(fidOut, '      "%s" :\n', ...
                  fieldSubVal{idDim1});
               fprintf(fidOut, '         {\n');
               fieldSubVal2 = fieldnames(fieldVal.(fieldSubVal{idDim1}));
               for idDim2 = 1:size(fieldSubVal2, 1)
                  if (~ismember(fieldSubVal{idDim1}, [{'RAMSES'} {'RAMSES_ARC'} {'CTD'}]))
                     fprintf(fidOut, '            "%s" : %s', ...
                        fieldSubVal2{idDim2}, ...
                        fieldVal.(fieldSubVal{idDim1}).(fieldSubVal2{idDim2}));
                  else
                     % use char to manage nan values
                     fprintf(fidOut, '            "%s" : "%s"', ...
                        fieldSubVal2{idDim2}, ...
                        fieldVal.(fieldSubVal{idDim1}).(fieldSubVal2{idDim2}));
                  end
                  if (idDim2 < size(fieldSubVal2, 1))
                     fprintf(fidOut, ',\n');
                  else
                     fprintf(fidOut, '\n');
                  end
               end
               if (idDim1 < size(fieldSubVal, 1))
                  fprintf(fidOut, '         },\n');
               else
                  fprintf(fidOut, '         }\n');
               end
            end
            fprintf(fidOut, '      }\n');
         end
         if (idBSN < length(metaStructNames))
            fprintf(fidOut, '   ],\n');
         else
            fprintf(fidOut, '   ]\n');
         end
      end
   elseif (strcmp(metaStructNames{idBSN}, 'RT_OFFSET'))
      if (isempty(fieldVal) || (isa(fieldVal, 'struct')))
         fprintf(fidOut, '[ \n');
         if (~isempty(fieldVal))
            fprintf(fidOut, '      {\n');
            fieldSubVal = fieldnames(fieldVal);
            for idDim1 = 1:size(fieldSubVal, 1)
               fprintf(fidOut, '      "%s" :\n', ...
                  fieldSubVal{idDim1});
               fprintf(fidOut, '         {\n');
               fieldSubVal2 = fieldnames(fieldVal.(fieldSubVal{idDim1}));
               for idDim2 = 1:size(fieldSubVal2, 1)
                  fprintf(fidOut, '            "%s" : "%s"', ...
                     fieldSubVal2{idDim2}, ...
                     fieldVal.(fieldSubVal{idDim1}).(fieldSubVal2{idDim2}));
                  if (idDim2 < size(fieldSubVal2, 1))
                     fprintf(fidOut, ',\n');
                  else
                     fprintf(fidOut, '\n');
                  end
               end
               if (idDim1 < size(fieldSubVal, 1))
                  fprintf(fidOut, '         },\n');
               else
                  fprintf(fidOut, '         }\n');
               end
            end
            fprintf(fidOut, '      }\n');
         end
         if (idBSN < length(metaStructNames))
            fprintf(fidOut, '   ],\n');
         else
            fprintf(fidOut, '   ]\n');
         end
      end
   elseif (strcmp(metaStructNames{idBSN}, 'META_AUX_UVP_CONFIG'))
      fprintf(fidOut, '[\n');
      fprintf(fidOut, '      {\n');
      fieldNames = fields(metaStruct.(metaStructNames{idBSN}));
      for idF = 1:length(fieldNames)
         if (isfield(metaStruct.(metaStructNames{idBSN}).(fieldNames{idF}), 'frame'))
            fprintf(fidOut, '      "%s" : "%s"', ...
               upper(fieldNames{idF}), metaStruct.(metaStructNames{idBSN}).(fieldNames{idF}).frame);
         else
            fprintf(fidOut, '      "%s" : "%s"', ...
               upper(fieldNames{idF}), metaStruct.(metaStructNames{idBSN}).(fieldNames{idF}));
         end
         if (idF < length(fieldNames))
            fprintf(fidOut, ',\n');
         else
            fprintf(fidOut, '\n');
         end
      end
      fprintf(fidOut, '      }\n');
      if (idBSN < length(metaStructNames))
         fprintf(fidOut, '   ],\n');
      else
         fprintf(fidOut, '   ]\n');
      end
   elseif (strcmp(metaStructNames{idBSN}, 'TAXO_CATEGORY_ID') || ...
         strcmp(metaStructNames{idBSN}, 'TAXO_CATEGORY_NAME'))
      fprintf(fidOut, '[ \n');
      fprintf(fidOut, '      {\n');
      for idDim = 1:size(fieldVal, 2)
         if (strcmp(metaStructNames{idBSN}, 'TAXO_CATEGORY_ID'))
            fprintf(fidOut, '      "%s_%d" : %d', ...
               char(metaStructNames(idBSN)), ...
               idDim, ...
               fieldVal{idDim});
         elseif (strcmp(metaStructNames{idBSN}, 'TAXO_CATEGORY_NAME'))
            fprintf(fidOut, '      "%s_%d" : "%s"', ...
               char(metaStructNames(idBSN)), ...
               idDim, ...
               fieldVal{idDim});
         end
         if (idDim < size(fieldVal, 2))
            fprintf(fidOut, ',\n');
         else
            fprintf(fidOut, '\n');
         end
      end
      fprintf(fidOut, '      }\n');
      if (idBSN < length(metaStructNames))
         fprintf(fidOut, '   ],\n');
      else
         fprintf(fidOut, '   ]\n');
      end
   else
      if (isa(fieldVal, 'char'))
         if (idBSN < length(metaStructNames))
            fprintf(fidOut, '"%s", \n', char(fieldVal));
         else
            fprintf(fidOut, '"%s" \n', char(fieldVal));
         end
      else
         if (isempty(fieldVal) || (isa(fieldVal, 'cell')))
            fprintf(fidOut, '[ \n');
            for idDim2 = 1:size(fieldVal, 2)
               fprintf(fidOut, '      {\n');
               for idDim1 = 1:size(fieldVal, 1)
                  fieldSubVal = char(fieldVal{idDim1, idDim2});
                  if (size(fieldVal, 2) == 1)
                     fprintf(fidOut, '      "%s_%d" : "%s"', ...
                        char(metaStructNames(idBSN)), ...
                        idDim1, ...
                        fieldSubVal);
                  else
                     fprintf(fidOut, '      "%s_%d_%d" : "%s"', ...
                        char(metaStructNames(idBSN)), ...
                        idDim1, ...
                        idDim2, ...
                        fieldSubVal);
                  end
                  if (idDim1 < size(fieldVal, 1))
                     fprintf(fidOut, ',\n');
                  else
                     fprintf(fidOut, '\n');
                  end
               end
               if (idDim2 < size(fieldVal, 2))
                  fprintf(fidOut, '      },\n');
               else
                  fprintf(fidOut, '      }\n');
               end
            end
            if (idBSN < length(metaStructNames))
               fprintf(fidOut, '   ],\n');
            else
               fprintf(fidOut, '   ]\n');
            end
         else
            fprintf('ERROR\n');
         end
      end
   end
end

fprintf(fidOut, '}\n');

fclose(fidOut);

return
