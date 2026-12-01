#!/bin/bash
#==============================================================================
# compile_decargo.sh - Compilation du décodeur Argo temps réel avec MATLAB Compiler
#
# Produit dans build/, à côté de ce script et du Dockerfile, l'exécutable
# decode_argo_2_nc_rt et son lanceur run_decode_argo_2_nc_rt.sh.
#
# Usage :
#   ./compile_decargo.sh [-e <répertoire de travail>] [-m <répertoire bin de MATLAB>]
#
#   -e : répertoire contenant decArgo_soft/
#        (défaut : répertoire du script s'il contient decArgo_soft/, sinon son parent)
#   -m : répertoire bin de MATLAB R2026a avec MATLAB Compiler
#        (défaut : /export/home/logiciels/matlab/R2026a/bin)
#
# Code retour : 0 si la compilation réussit, 1 sinon.
#==============================================================================

set -u

SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)
if [ -d "$SCRIPT_DIR/decArgo_soft" ]; then EXE="$SCRIPT_DIR"; else EXE=$(dirname "$SCRIPT_DIR"); fi
MAT=/export/home/logiciels/matlab/R2026a/bin

while getopts "e:m:h" opt; do
  case $opt in
    e) EXE=$(cd "$OPTARG" 2>/dev/null && pwd) || { echo "ERREUR : répertoire introuvable : $OPTARG" >&2; exit 1; } ;;
    m) MAT="$OPTARG" ;;
    *) sed -n '2,17p' "$0" | sed 's/^# \{0,1\}//'; exit 1 ;;
  esac
done

SOFT="$EXE/decArgo_soft/soft"
BUILD="$SCRIPT_DIR/build"

[ -x "$MAT/mcc" ] || { echo "ERREUR : mcc introuvable dans $MAT" >&2; exit 1; }
[ -f "$SOFT/decode_argo_2_nc_rt.m" ] || { echo "ERREUR : sources introuvables : $SOFT" >&2; exit 1; }

echo "Compilation de decode_argo_2_nc_rt"
echo "  sources : $SOFT"
echo "  sortie  : $BUILD"

mkdir -p "$BUILD"
cd "$SOFT" || exit 1

# -a ./sub -a ./util                 : embarque ces dossiers en entier
# -I ./sub_foreign                   : n'embarque que le code appelé (le dossier contient
#                                      des fichiers invalides, ex. phcalcTestPoint.m)
# -a ../config/_techParamNames ...   : tables _tech_param_name_<id>.json et
#                                      _config_param_name_<id>.json, cherchées par nom
# -a ./sub_foreign/gsw_data_v3_0.mat : données TEOS-10 chargées par gsw_SAAR via which()
# -a ./sub_foreign/gsw_gibbs.p       : fonction P-code appelée par gsw_CT_from_pt / gsw_pt_from_t
"$MAT/mcc" -m decode_argo_2_nc_rt.m \
    -a ./sub -a ./util -I ./sub_foreign \
    -a ../config/_techParamNames -a ../config/_configParamNames \
    -a ./sub_foreign/gsw_data_v3_0.mat -a ./sub_foreign/gsw_gibbs.p \
    -d "$BUILD"
RC=$?
[ $RC -eq 0 ] || { echo "ERREUR : mcc a échoué (code $RC)" >&2; exit 1; }

# Contrôles
[ -x "$BUILD/decode_argo_2_nc_rt" ] || { echo "ERREUR : exécutable non produit" >&2; exit 1; }
if [ "$(wc -l < "$BUILD/unresolvedSymbols.txt" 2>/dev/null || echo 0)" -gt 1 ]; then
  echo "ATTENTION : symboles non résolus (voir $BUILD/unresolvedSymbols.txt)"
fi
echo "Composants du Runtime requis : $(cat "$BUILD/requiredMCRProducts.txt" 2>/dev/null)"
echo "Compilation terminée : $(ls -l --time-style=+%Y-%m-%dT%H:%M "$BUILD/decode_argo_2_nc_rt" | awk '{print $5" octets, "$6}')"
