create schema "Павловский парк: PastVu";

-- Скачка всего в окрестностях
create or replace view "Павловский парк: PastVu"."∀ curl" as

with cr as
( select 30.43094982685065 φ₀,
         59.68304684857807 λ₀,
         30.491298649842776  φ₁,
         59.708228821125516 λ₁
),
c as (
	select jsonb_build_array(
        jsonb_build_array(
            jsonb_build_array(φ₀, λ₀), -- Bottom-Left
            jsonb_build_array(φ₁, λ₀), -- Bottom-Right
            jsonb_build_array(φ₁, λ₁), -- Top-Right
            jsonb_build_array(φ₀, λ₁), -- Top-Left
            jsonb_build_array(φ₀, λ₀)  -- Close the ring (back to Bottom-Left)
        )
    )::text q,
    paint
    from cr
    inner join (select false as paint union all select true as paint)
       on true
),
url as (
	select 'https://api.pastvu.com/api2?method=photo.getByBounds&params=%7B%22z%22:18,%22localWork%22:true,%22isPainting%22:'
			|| c.paint || ',%22geometry%22:%7B%22type%22:%22Polygon%22,%22coordinates%22:'
			|| urlencode(c.q)
			|| '%7D%7D' url
	  from c
),
rq as (
	select http_get(url.url) t,
		   url.url
	  from url
),
res as (
	select ((t).content)::jsonb j
	  from rq
),
json_table as (
	select jsonb_array_elements(res.j->'result'->'photos') "JSON"
	  from res
)
select (a."JSON" ->> 'cid'::text)::integer AS cid,
	   a."JSON" ->> 'dir'::text AS dir,
	   to_date(a."JSON" ->> 'year'::text, 'YYYY'::text) AS "t⇤",
	   to_date(a."JSON" ->> 'year2'::text, 'YYYY'::text) AS "t⇥",
	   st_setsrid(st_point(
			((a."JSON" -> 'geo'::text) ->> 1)::double precision,
			((a."JSON" -> 'geo'::text) ->> 0)::double precision),
			4326
			) AS "φλ₀",
	   a."JSON" ->> 'file'::text "img_suff",
	   'https://img.pastvu.com/a/' || (a."JSON" ->> 'file') "imgURL",
	   a."JSON" ->> 'title'::text AS title,
	   a."JSON" ->> 'source'::text AS source
  from json_table a;

-- Может отвечать долго, хотя обычно в 5 секунд укладывается с запасом
set http.timeout_msec = 20000;

-- Исторические фотографии в границах парка
create materialized view "Павловский парк: PastVu"."PastVu парк ∀"
tablespace pg_default
as
select p.*,
	   st_intersection("ог".geom, p."φλ₀") AS geom,
	   st_geometrytype(st_intersection("ог".geom, p."φλ₀")) AS geom_type
  from "Павловский парк: PastVu"."∀ curl" p
  join "Павловский парк: OSM"."Основная граница" "ог"
	on st_contains("ог".geom, p."φλ₀")
  with data;

-- конец