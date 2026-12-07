echo '____________________
PastVu';
cat 'SQL/PastVu/Старые фото.sql' | psql || exit 10;

echo '____________________
Wikidata';
cat 'SQL/ВикиДанные/Wikidata.sql' | psql || exit 10;

echo '____________________
Wikicommons';
cat 'SQL/ВикиСклад/Фото.sql' | psql || exit 10;
