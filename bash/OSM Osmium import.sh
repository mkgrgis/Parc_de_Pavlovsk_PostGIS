#!/bin/bash
# $1 - bbox области скачки, формат OSM Overpass API
# $2 - название схемы, хранящей загруженные данные
# $3 - название основного материализованого представления, хранящего фильтрованные данные
# $4 - URL точки OSM Overpass API

# Обновление данных в PostGIS по блоку скачиваемых данных
[ ! -f 'postgres.url' ] && [ -z "$PGPASSWORD" ] && echo "✘ postgres.url" && exit;
[ -f 'postgres.url' ] && pgurl=$(cat 'postgres.url');
r=$(echo "select '+';" | psql -A -t -q "$pgurl");
[ "$r" != "+" ] && echo "$r" && echo "✘ PostgreSQL URL ??? $pgurl" && exit 100;


bbox="$1";
s=$(date '+%s');
f="$2 $s";

if [ -z "$4" ]; then # Без точки доступа к OSM OverpassAPI пробуем закачку с адреса основного загрузчика
  IFS=',' read -r minLat minLon maxLat maxLon <<< "$bbox";
  bbox2="$minLon,$minLat,$maxLon,$maxLat";
  wget "https://www.openstreetmap.org/api/0.6/map?bbox=$bbox2" -O "$f.osm";
else
  wget "$4[out:xml];(++node($bbox);<;);(._;>;);out+meta;" -O "$f.osm";
fi

pref=$(dirname "$0");
"$pref/import_osm_xml.sh" "$f.osm" "$2" "$3";
