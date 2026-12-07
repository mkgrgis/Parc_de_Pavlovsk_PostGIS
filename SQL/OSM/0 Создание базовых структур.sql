-- Все объекты будут размещены в специальной схеме
CREATE SCHEMA "Павловский парк: OSM";

CREATE TABLE "Павловский парк: OSM"."∀ osmium" (
	geom geometry NULL,
	osm_type varchar(8) NULL,
	osm_id int8 NULL,
	"version" int4 NULL,
	changeset int4 NULL,
	uid int4 NULL,
	"user" varchar(256) NULL,
	"timestamp" timestamptz(0) NULL,
	way_nodes _int8 NULL,
	tags jsonb NULL
);
COMMENT ON TABLE "Павловский парк: OSM"."∀ osmium" IS 'Таблица для Osmium импорта данных, покрывающих Павловский парк. Данные впоследствии фильтруюется по границам парка.';

CREATE OR REPLACE VIEW "Павловский парк: OSM"."Основная граница"
AS SELECT "oпп".tags ->> 'name'::text AS "Название",
    "oпп".tags ->> 'operator'::text AS "Оператор",
    "oпп".osm_id,
    "oпп".geom
   FROM "Павловский парк: OSM"."∀ osmium" "oпп"
  WHERE ("oпп".tags ->> 'leisure'::text) = 'park'::text AND ("oпп".tags ->> 'name'::text) = 'Павловский парк'::text AND ("oпп".tags ->> 'heritage'::text) = '2'::text AND ("oпп".tags ->> 'protection_title'::text) = 'Государственный музей-заповедник'::text;

COMMENT ON VIEW "Павловский парк: OSM"."Основная граница" IS 'Фильтр, выделяющий из данных, содержащих Павловский парк его границу.';


CREATE MATERIALIZED VIEW "Павловский парк: OSM"."∀"
TABLESPACE pg_default
AS SELECT "oпп".osm_id,
    "oпп".osm_type,
    "oпп".tags,
    st_intersection("ог".geom, "oпп".geom) AS geom,
    st_geometrytype(st_intersection("ог".geom, "oпп".geom)) geom_type
   FROM "Павловский парк: OSM"."∀ osmium" "oпп"
     JOIN "Павловский парк: OSM"."Основная граница" "ог" ON st_intersects("ог".geom, "oпп".geom)
WITH DATA;

COMMENT ON MATERIALIZED VIEW "Павловский парк: OSM"."∀" IS 'Все данные, относящиеся к Павловскому парку включая данные на его границах.';

CREATE OR REPLACE VIEW "Павловский парк: OSM"."Районы"
AS SELECT "∀".osm_id,
    "∀".osm_type,
    "∀".tags ->> 'name'::text AS name,
    "∀".tags ->> 'ref'::text AS ref,
    "∀".tags ->> 'int_name'::text AS int_name,
    "∀".geom,
    "∀".tags ->> 'wikidata'::text AS wikidata,
    "∀".tags ->> 'name:fr'::text AS "name:fr",
    "∀".tags ->> 'alt_name:fr'::text AS "alt_name:fr",
    "∀".tags ->> 'name:hy'::text AS "name:hy",
    "∀".tags ->> 'name:az'::text AS "name:az",
    "∀".tags ->> 'name:uk'::text AS "name:uk",
    "∀".tags ->> 'name:zh'::text AS "name:zh",
    "∀".tags - 'ref'::text - 'place'::text - 'name'::text - 'name:fr'::text - 'name:hy'::text - 'name:az'::text - 'name:uk'::text - 'name:zh'::text - 'int_name'::text - 'boundary'::text - 'wikidata'::text - 'alt_name:fr'::text AS tags
   FROM "Павловский парк: OSM"."∀" "∀"
  WHERE "∀".osm_type::text = 'relation'::text AND ("∀".tags ->> 'boundary'::text) = 'protected_area'::text AND ("∀".tags ->> 'ref'::text) IS NOT NULL;

COMMENT ON VIEW "Павловский парк: OSM"."Районы" IS 'Традиционно выделяемые парковые районы. Общая граница исключена из выборки.';
