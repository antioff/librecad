#!/bin/sh -eu
# Обновить LibreCAD до новой версии ALT (ветка afalina = тег ALT + наш
# коммит). Общий скрипт ../update-alt-fork.sh, подробности в
# README-AFALINA.md. Свежая версия берётся из Sisyphus: в p11 пакет
# старее, поэтому по умолчанию ключ -s (новейший тег sisyphus).
#   ./update-sources.sh        до новейшего тега sisyphus
#   ./update-sources.sh -t ТЕГ до указанного тега ALT
#   ./update-sources.sh -c     то же + сборка и выкладка (build-gear.sh)
D="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
case " $* " in *" -t "*) exec "$D/../update-alt-fork.sh" -d "$D" -b librecad "$@" ;; esac
exec "$D/../update-alt-fork.sh" -d "$D" -b librecad -s "$@"
