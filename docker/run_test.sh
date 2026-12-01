#!/bin/bash
#==============================================================================
# run_test.sh - Vérification du conteneur decArgo sur un jeu de test (test_decargo)
#
# Lance le décodeur conteneurisé sur une copie du jeu de test, puis compare
# les sorties à la référence fournie dans <jeu>/REF_OUTPUT_TO_CHECK :
#   1. absence de plantage du décodeur et du MATLAB Runtime
#   2. flotteur effectivement traité
#   3. messages ERROR / WARNING identiques à ceux du log de référence
#   4. même liste de fichiers NetCDF
#   5. même contenu NetCDF, hors dates de création, de mise à jour et d'historique
#
# Le jeu de test n'est jamais modifié : le décodeur travaille sur une copie de
# INPUT/ (il y déplace les fichiers Iridium qu'il traite), placée avec ses
# sorties dans <jeu>/CHECK_RESULTS/run/. Le test peut donc être rejoué.
#
# Le dossier du jeu peut porter n'importe quel nom sur la machine hôte : le nom
# attendu dans le conteneur (test_decargo…) est lu dans la configuration.
#
# Usage :
#   ./run_test.sh -d <répertoire du jeu de test> [-i <image>] [-w <WMO>]
#
# Code retour : 0 si toutes les vérifications passent, 1 sinon, 2 si erreur d'usage.
#
# Prérequis sur la machine hôte : docker, ncdump (paquet netcdf-bin), diff, sed, grep.
#==============================================================================

set -u

#------------------------------------------------------------------------------
# Paramètres
#------------------------------------------------------------------------------
IMAGE="ghcr.io/euroargodev/decargo:088a"
WMO="5907190"
TEST_DIR=""
CONF_REL="INPUT/CONFIGURATION_DECODER/_argo_decoder_conf_pfv2_shom.json"
MOUNT_POINT="/data"        # remplace <local_path> dans la configuration

usage() {
  sed -n '2,28p' "$0" | sed 's/^# \{0,1\}//'
  exit 2
}

while getopts "d:i:w:h" opt; do
  case $opt in
    d) TEST_DIR=$(cd "$OPTARG" 2>/dev/null && pwd) ;;
    i) IMAGE="$OPTARG" ;;
    w) WMO="$OPTARG" ;;
    *) usage ;;
  esac
done
[ -n "$TEST_DIR" ] || usage

REF="$TEST_DIR/REF_OUTPUT_TO_CHECK"
WORK="$TEST_DIR/CHECK_RESULTS"
RUN="$WORK/run"            # copie de travail montée dans le conteneur
OUT="$RUN/OUTPUT"
CONF_ORIG="$TEST_DIR/$CONF_REL"

NB_FAIL=0
ok()   { echo "  [OK]    $*"; }
fail() { echo "  [ECHEC] $*"; NB_FAIL=$((NB_FAIL+1)); }
die()  { echo "ERREUR : $*" >&2; exit 2; }

echo "=============================================================="
echo " Vérification du conteneur decArgo"
echo "   image     : $IMAGE"
echo "   jeu       : $TEST_DIR"
echo "   flotteur  : $WMO"
echo "   date      : $(date -u +%Y-%m-%dT%H:%M:%SZ)"
echo "=============================================================="

#------------------------------------------------------------------------------
# 0. Prérequis
#------------------------------------------------------------------------------
echo "[0] Prérequis"
command -v docker >/dev/null || die "docker introuvable"
command -v ncdump >/dev/null || die "ncdump introuvable (installer le paquet netcdf-bin)"
docker image inspect "$IMAGE" >/dev/null 2>&1 || die "image $IMAGE introuvable (docker images)"
[ -d "$TEST_DIR/INPUT" ] || die "entrées introuvables : $TEST_DIR/INPUT"
[ -f "$CONF_ORIG" ]      || die "configuration introuvable : $CONF_ORIG"
[ -d "$REF/NETCDF" ]     || die "référence introuvable : $REF/NETCDF"
[ -d "$REF/LOG" ]        || die "référence introuvable : $REF/LOG"
# Nom du jeu tel que l'attend la configuration : <local_path>/<NOM>/INPUT/...
SET_NAME=$(grep -o '<local_path>/[^/"]*' "$CONF_ORIG" | head -1 | cut -d/ -f2)
[ -n "$SET_NAME" ] || die "aucun chemin <local_path>/<nom du jeu>/ dans $CONF_ORIG"
CTR_DIR="$MOUNT_POINT/$SET_NAME"          # dossier du jeu dans le conteneur
echo "  prérequis présents (jeu monté sous $CTR_DIR)"

#------------------------------------------------------------------------------
# 1. Préparation : copie de travail des entrées, configuration adaptée, sorties vides
#------------------------------------------------------------------------------
echo "[1] Préparation"
rm -rf "$WORK" && mkdir -p "$RUN"
cp -a "$TEST_DIR/INPUT" "$RUN/INPUT" || die "copie de $TEST_DIR/INPUT impossible"
# Configuration de la copie : <local_path> -> /data (le fichier livré n'est pas modifié)
sed "s#<local_path>#$MOUNT_POINT#g" "$CONF_ORIG" > "$RUN/$CONF_REL"
if grep -q '<local_path>' "$RUN/$CONF_REL"; then
  die "<local_path> encore présent dans la configuration préparée"
fi
mkdir -p "$OUT/LOG" "$OUT/XML" "$OUT/NETCDF" "$OUT/TEMPORARY"
echo "  copie de travail : $RUN"
echo "  sorties          : $OUT"

#------------------------------------------------------------------------------
# 2. Exécution du décodeur dans le conteneur
#------------------------------------------------------------------------------
echo "[2] Décodage (peut prendre plusieurs minutes)"
RUN_LOG="$WORK/docker_run.log"
T0=$(date +%s)
docker run --rm \
  --user "$(id -u):$(id -g)" \
  -v "$RUN:$CTR_DIR" \
  "$IMAGE" \
    rsynclog all \
    configfile "$CTR_DIR/$CONF_REL" \
    floatwmo "$WMO" > "$RUN_LOG" 2>&1
RC=$?
echo "  durée : $(( $(date +%s) - T0 )) s, code retour docker : $RC"
echo "  sortie console : $RUN_LOG"
# Remarque : le décodeur renvoie 0 même en cas d'erreur interne ;
# le résultat du test repose donc sur les vérifications ci-dessous.
[ $RC -eq 0 ] || fail "le conteneur a renvoyé le code $RC"

#------------------------------------------------------------------------------
# 3. Vérifications
#------------------------------------------------------------------------------
echo "[3] Vérifications"

# 3.1 Absence de plantage : pile d'appels MATLAB ("Line: ... File: ...")
#     ou erreur de démarrage du MATLAB Runtime
CRASH='^Line: +[0-9]+ File:|Error initializing MATLAB Runtime|cannot open shared object file'
if grep -qE "$CRASH" "$RUN_LOG"; then
  fail "plantage du décodeur ou du Runtime (voir $RUN_LOG) :"
  grep -B3 -m1 -E "$CRASH" "$RUN_LOG" | sed 's/^/          /'
else
  ok "pas de plantage du décodeur"
fi

# 3.2 Flotteur effectivement traité : le décodeur affiche "001/001 <WMO>"
#     au début du traitement ; sans cette ligne, il s'est arrêté sans rien faire
if grep -qE "^[0-9]+/[0-9]+ +$WMO\b" "$RUN_LOG"; then
  ok "flotteur $WMO traité"
else
  fail "le flotteur $WMO n'a pas été traité (voir $RUN_LOG)"
fi

# 3.3 Messages ERROR / WARNING identiques à la référence.
# Les chemins propres à chaque environnement (Windows, /data…) sont normalisés,
# quel que soit le nom du dossier du jeu : …/<jeu>/INPUT/… devient <jeu>/INPUT/…
norm_msgs() {
  grep -hE '(ERROR|WARNING):' "$@" \
    | sed -E 's/^.*((ERROR|WARNING):)/\1/' \
    | sed -E 's#[^ (]*/[^/ ()]+/(INPUT|OUTPUT)/#<jeu>/\1/#g' \
    | sort
}
LOG_OUT=$(ls "$OUT"/LOG/*.log 2>/dev/null | head -1)
LOG_REF=$(ls "$REF"/LOG/*.log 2>/dev/null | head -1)
if [ -z "$LOG_OUT" ]; then
  fail "aucun log produit dans $OUT/LOG"
else
  if diff <(norm_msgs "$LOG_REF") <(norm_msgs "$LOG_OUT") > "$WORK/log_messages.diff"; then
    ok "messages ERROR/WARNING identiques à la référence ($(norm_msgs "$LOG_OUT" | wc -l) messages)"
    rm -f "$WORK/log_messages.diff"
  else
    fail "messages ERROR/WARNING différents (voir $WORK/log_messages.diff)"
  fi
fi

# 3.4 Même liste de fichiers NetCDF
list_nc() { (cd "$1" && find . -name "*.nc" | sort); }
NB_REF=$(list_nc "$REF/NETCDF" | wc -l)
if diff <(list_nc "$REF/NETCDF") <(list_nc "$OUT/NETCDF") > "$WORK/netcdf_list.diff"; then
  ok "liste des fichiers NetCDF identique ($NB_REF fichiers)"
  rm -f "$WORK/netcdf_list.diff"
else
  fail "liste des fichiers NetCDF différente : $(list_nc "$OUT/NETCDF" | wc -l) produits pour $NB_REF attendus (voir $WORK/netcdf_list.diff)"
fi

# 3.5 Contenu NetCDF identique, hors dates (création, mise à jour, historique)
FILTRE='DATE_CREATION|DATE_UPDATE|HISTORY_DATE|:history|"20[0-9]{12}"'
DIFF_DIR="$WORK/netcdf_diff"
mkdir -p "$DIFF_DIR"
nbtot=0; nbdiff=0
while read -r f; do
  [ -f "$REF/NETCDF/$f" ] || continue          # absences déjà signalées en 3.4
  nbtot=$((nbtot+1))
  d="$DIFF_DIR/$(echo "$f" | sed 's#^\./##; s#/#__#g').diff"
  if diff <(ncdump "$REF/NETCDF/$f" | grep -Ev "$FILTRE") \
          <(ncdump "$OUT/NETCDF/$f" | grep -Ev "$FILTRE") > "$d"; then
    rm -f "$d"
  else
    nbdiff=$((nbdiff+1))
  fi
done < <(list_nc "$OUT/NETCDF")
if [ $nbtot -eq 0 ]; then
  fail "aucun fichier NetCDF à comparer"
  rmdir "$DIFF_DIR" 2>/dev/null
elif [ $nbdiff -eq 0 ]; then
  ok "contenu NetCDF identique pour $nbtot fichiers (hors dates)"
  rmdir "$DIFF_DIR" 2>/dev/null
else
  fail "$nbdiff fichier(s) NetCDF sur $nbtot différent(s) (voir $DIFF_DIR)"
  ls "$DIFF_DIR" | head -10 | sed 's/^/          /'
fi

# 3.6 Rapport XML produit
if ls "$OUT"/XML/*.xml >/dev/null 2>&1; then
  ok "rapport XML produit"
else
  fail "aucun rapport XML dans $OUT/XML"
fi

#------------------------------------------------------------------------------
# 4. Bilan
#------------------------------------------------------------------------------
echo "=============================================================="
if [ $NB_FAIL -eq 0 ]; then
  echo " RÉSULTAT : SUCCÈS - sorties conformes à la référence"
  echo "=============================================================="
  exit 0
else
  echo " RÉSULTAT : ÉCHEC - $NB_FAIL vérification(s) en échec"
  echo " Détails : $WORK"
  echo "=============================================================="
  exit 1
fi
