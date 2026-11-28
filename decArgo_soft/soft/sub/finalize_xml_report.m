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
%   05/12/2013 - RNU - creation
% ------------------------------------------------------------------------------
function [o_status] = finalize_xml_report(a_ticStartTime, a_logFileName, a_error)

% DOM node of XML report
global g_decArgo_xmlReportDOMNode;

% report information structure
global g_decArgo_reportData;

% current float WMO number
global g_decArgo_floatNum;


% initalize final status
o_status = 'ok';

% finalize the report
docNode = g_decArgo_xmlReportDOMNode;
docRootNode = getDocumentElement(docNode);

% list of processings done
for idFloat = 1:length(g_decArgo_reportData)
   
   reportStruct = g_decArgo_reportData(idFloat);
      
   newChild = createElement(docNode, 'float_wmo');
   textNode = num2str(reportStruct.floatNum);
   appendChild(newChild, createTextNode(docNode, textNode));
   appendChild(docRootNode, newChild);

   reportStruct.cycleList = sort(unique(reportStruct.cycleList));
   newChild = createElement(docNode, 'nb_cycles');
   textNode = num2str(length(reportStruct.cycleList));
   appendChild(newChild, createTextNode(docNode, textNode));
   appendChild(docRootNode, newChild);

   newChild = createElement(docNode, 'cycle_list');
   textNode = sprintf('%d ', reportStruct.cycleList);
   appendChild(newChild, createTextNode(docNode, textNode));
   appendChild(docRootNode, newChild);
      
   for idFile = 1:length(reportStruct.inputFiles)
      newChild = createElement(docNode, 'input_file');
      textNode = reportStruct.inputFiles{idFile};
      appendChild(newChild, createTextNode(docNode, textNode));
      appendChild(docRootNode, newChild);
   end
   
   for idFile = 1:length(reportStruct.outputMetaFiles)
      newChild = createElement(docNode, 'output_meta_file');
      textNode = reportStruct.outputMetaFiles{idFile};
      appendChild(newChild, createTextNode(docNode, textNode));
      appendChild(docRootNode, newChild);
   end
   
   for idFile = 1:length(reportStruct.outputMetaAuxFiles)
      newChild = createElement(docNode, 'output_meta_aux_file');
      textNode = reportStruct.outputMetaAuxFiles{idFile};
      appendChild(newChild, createTextNode(docNode, textNode));
      appendChild(docRootNode, newChild);
   end
   
   fileList = reportStruct.outputMonoProfFiles;
   while (~isempty(fileList))
      filePathName = fileList{1};

      newChild = createElement(docNode, 'output_mono-profile_file');
      textNode = fileList{1};
      appendChild(newChild, createTextNode(docNode, textNode));
      appendChild(docRootNode, newChild);

      fileList(1) = [];
      [filePath, fileName, fileExt] = fileparts(filePathName);
      idF = find(strcmp([filePath '/' 'B' fileName fileExt], fileList) == 1, 1);
      if (~isempty(idF))

         newChild = createElement(docNode, 'output_mono-profile_file');
         textNode = fileList{idF};
         appendChild(newChild, createTextNode(docNode, textNode));
         appendChild(docRootNode, newChild);

         fileList(idF) = [];
      end
   end

   for idFile = 1:length(reportStruct.outputMonoProfAuxFiles)
      newChild = createElement(docNode, 'output_mono-profile_aux_file');
      textNode = reportStruct.outputMonoProfAuxFiles{idFile};
      appendChild(newChild, createTextNode(docNode, textNode));
      appendChild(docRootNode, newChild);
   end

   for idFile = 1:length(reportStruct.outputMultiProfFiles)
      newChild = createElement(docNode, 'output_multi-profile_file');
      textNode = reportStruct.outputMultiProfFiles{idFile};
      appendChild(newChild, createTextNode(docNode, textNode));
      appendChild(docRootNode, newChild);
   end

   for idFile = 1:length(reportStruct.outputTrajFiles)
      newChild = createElement(docNode, 'output_trajectory_file');
      textNode = reportStruct.outputTrajFiles{idFile};
      appendChild(newChild, createTextNode(docNode, textNode));
      appendChild(docRootNode, newChild);
   end

   for idFile = 1:length(reportStruct.outputTrajAuxFiles)
      newChild = createElement(docNode, 'output_trajectory_aux_file');
      textNode = reportStruct.outputTrajAuxFiles{idFile};
      appendChild(newChild, createTextNode(docNode, textNode));
      appendChild(docRootNode, newChild);
   end

   for idFile = 1:length(reportStruct.outputTechFiles)
      newChild = createElement(docNode, 'output_technical_file');
      textNode = reportStruct.outputTechFiles{idFile};
      appendChild(newChild, createTextNode(docNode, textNode));
      appendChild(docRootNode, newChild);
   end

   for idFile = 1:length(reportStruct.outputTechAuxFiles)
      newChild = createElement(docNode, 'output_technical_aux_file');
      textNode = reportStruct.outputTechAuxFiles{idFile};
      appendChild(newChild, createTextNode(docNode, textNode));
      appendChild(docRootNode, newChild);
   end

   for idFile = 1:length(reportStruct.outputFloatriderAuxFiles)
      newChild = createElement(docNode, 'output_misc_aux_file');
      textNode = reportStruct.outputFloatriderAuxFiles{idFile};
      appendChild(newChild, createTextNode(docNode, textNode));
      appendChild(docRootNode, newChild);
   end
end

% retrieve information from the log file
[decInfoMsg, decWarningMsg, decErrorMsg, ...
   rtQcInfoMsg, rtQcWarningMsg, rtQcErrorMsg, ...
   rtAdjInfoMsg, rtAdjWarningMsg, rtAdjErrorMsg] = parse_log_file(a_logFileName);

if (~isempty(decInfoMsg))
   for idMsg = 1:length(decInfoMsg)
      newChild = createElement(docNode, 'decoding_info');
      textNode = decInfoMsg{idMsg};
      appendChild(newChild, createTextNode(docNode, textNode));
      appendChild(docRootNode, newChild);
   end
end
if (~isempty(decWarningMsg))
   for idMsg = 1:length(decWarningMsg)
      newChild = createElement(docNode, 'decoding_warning');
      textNode = decWarningMsg{idMsg};
      appendChild(newChild, createTextNode(docNode, textNode));
      appendChild(docRootNode, newChild);
   end
end
if (~isempty(decErrorMsg))
   for idMsg = 1:length(decErrorMsg)
      newChild = createElement(docNode, 'decoding_error');
      textNode = decErrorMsg{idMsg};
      appendChild(newChild, createTextNode(docNode, textNode));
      appendChild(docRootNode, newChild);
   end  
   o_status = 'nok';
end

if (~isempty(rtQcInfoMsg))
   for idMsg = 1:length(rtQcInfoMsg)
      newChild = createElement(docNode, 'rt_qc_info');
      textNode = rtQcInfoMsg{idMsg};
      appendChild(newChild, createTextNode(docNode, textNode));
      appendChild(docRootNode, newChild);
   end
end
if (~isempty(rtQcWarningMsg))
   for idMsg = 1:length(rtQcWarningMsg)
      newChild = createElement(docNode, 'rt_qc_warning');
      textNode = rtQcWarningMsg{idMsg};
      appendChild(newChild, createTextNode(docNode, textNode));
      appendChild(docRootNode, newChild);
   end
end
if (~isempty(rtQcErrorMsg))
   for idMsg = 1:length(rtQcErrorMsg)
      newChild = createElement(docNode, 'rt_qc_error');
      textNode = rtQcErrorMsg{idMsg};
      appendChild(newChild, createTextNode(docNode, textNode));
      appendChild(docRootNode, newChild);
   end  
   o_status = 'nok';
end

if (~isempty(rtAdjInfoMsg))
   for idMsg = 1:length(rtAdjInfoMsg)
      newChild = createElement(docNode, 'rt_adj_info');
      textNode = rtAdjInfoMsg{idMsg};
      appendChild(newChild, createTextNode(docNode, textNode));
      appendChild(docRootNode, newChild);
   end
end
if (~isempty(rtAdjWarningMsg))
   for idMsg = 1:length(rtAdjWarningMsg)
      newChild = createElement(docNode, 'rt_adj_warning');
      textNode = rtAdjWarningMsg{idMsg};
      appendChild(newChild, createTextNode(docNode, textNode));
      appendChild(docRootNode, newChild);
   end
end
if (~isempty(rtAdjErrorMsg))
   for idMsg = 1:length(rtAdjErrorMsg)
      newChild = createElement(docNode, 'rt_adj_error');
      textNode = rtAdjErrorMsg{idMsg};
      appendChild(newChild, createTextNode(docNode, textNode));
      appendChild(docRootNode, newChild);
   end  
   o_status = 'nok';
end

% add matlab error
if (~isempty(a_error))
   o_status = 'nok';

   newChild = createElement(docNode, 'matlab_error');

   if (~isempty(g_decArgo_floatNum))
      newChildBis = createElement(docNode, 'float_wmo');
      textNode = num2str(g_decArgo_floatNum);
      appendChild(newChildBis, createTextNode(docNode, textNode));
      appendChild(newChild, newChildBis);
   end

   newChildBis = createElement(docNode, 'error_message');
   textNode = regexprep(a_error.message, newline, ': ');
   appendChild(newChildBis, createTextNode(docNode, textNode));
   appendChild(newChild, newChildBis);

   for idS = 1:size(a_error.stack, 1)
      newChildBis = createElement(docNode, 'stack_line');
      textNode = sprintf('Line: %3d File: %s (func: %s)', ...
         a_error.stack(idS). line, ...
         a_error.stack(idS). file, ...
         a_error.stack(idS). name);
      appendChild(newChildBis, createTextNode(docNode, textNode));
      appendChild(newChild, newChildBis);
   end

   appendChild(docRootNode, newChild);
end

newChild = createElement(docNode, 'duration');
textNode = format_time_dec_argo(toc(a_ticStartTime)/3600);
appendChild(newChild, createTextNode(docNode, textNode));
appendChild(docRootNode, newChild);

newChild = createElement(docNode, 'status');
textNode = o_status;
appendChild(newChild, createTextNode(docNode, textNode));
appendChild(docRootNode, newChild);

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
%   05/12/2013 - RNU - creation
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
      o_decErrorMsg = [o_decErrorMsg {errorLine}];
      return
   end
   fileContents = textscan(fId, '%s', 'delimiter', '\n');
   fclose(fId);
   
   if (~isempty(fileContents))
      % retrieve wanted messages
      fileContents = fileContents{:};
      idLine = 1;
      while (1)
         line = fileContents{idLine};
         if (strncmpi(line, 'INFO:', length('INFO:')))
            o_decInfoMsg = [o_decInfoMsg {strtrim(line(length('INFO:')+1:end))}];
         elseif (strncmpi(line, 'WARNING:', length('WARNING:')))
            o_decWarningMsg = [o_decWarningMsg {strtrim(line(length('WARNING:')+1:end))}];
         elseif (strncmpi(line, 'ERROR:', length('ERROR:')))
            o_decErrorMsg = [o_decErrorMsg {strtrim(line(length('ERROR:')+1:end))}];
         elseif (strncmpi(line, 'RTQC_INFO:', length('RTQC_INFO:')))
            o_rtQcInfoMsg = [o_rtQcInfoMsg {strtrim(line(length('RTQC_INFO:')+1:end))}];
         elseif (strncmpi(line, 'RTQC_WARNING:', length('RTQC_WARNING:')))
            o_rtQcWarningMsg = [o_rtQcWarningMsg {strtrim(line(length('RTQC_WARNING:')+1:end))}];
         elseif (strncmpi(line, 'RTQC_ERROR:', length('RTQC_ERROR:')))
            o_rtQcErrorMsg = [o_rtQcErrorMsg {strtrim(line(length('RTQC_ERROR:')+1:end))}];
         elseif (strncmpi(line, 'RTADJ_INFO:', length('RTADJ_INFO:')))
            o_rtAdjInfoMsg = [o_rtAdjInfoMsg {strtrim(line(length('RTADJ_INFO:')+1:end))}];
         elseif (strncmpi(line, 'RTADJ_WARNING:', length('RTADJ_WARNING:')))
            o_rtAdjWarningMsg = [o_rtAdjWarningMsg {strtrim(line(length('RTADJ_WARNING:')+1:end))}];
         elseif (strncmpi(line, 'RTADJ_ERROR:', length('RTADJ_ERROR:')))
            o_rtAdjErrorMsg = [o_rtAdjErrorMsg {strtrim(line(length('RTADJ_ERROR:')+1:end))}];
         end
         idLine = idLine + 1;
         if (idLine > length(fileContents))
            break
         end
      end
   end
end

return
