echo '____________________
OSM';
#apiadr='';
#apiadr='https://overpass-api.de/api/interpreter?data=';
#apiadr='https://overpass.openstreetmap.fr/api/interpreter?data=';
#apiadr='https://overpass.private.coffee/api/interpreter?data=';
#apiadr='https://overpass.openstreetmap.ru/api/interpreter?data=';
cat 'SQL/OSM/0 Создание базовых структур.sql' | psql && './bash/OSM Павловск.sh' "$apiadr" && cat 'SQL/OSM/1 Водотоки.sql' | psql && cat 'SQL/OSM/2 Другие.sql' | psql  && cat 'SQL/OSM/3 Бассейны' | psql;
