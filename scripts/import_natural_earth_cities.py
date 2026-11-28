#!/usr/bin/env python3
"""Build the lazy major-city layer from Natural Earth 5.1.2.

Natural Earth populated places are public domain.  This importer deliberately
keeps only large non-capital settlements so the world view remains readable;
the source's POP_MAX is retained as an approximate (not census) population.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import struct
from pathlib import Path

SOURCE_VERSION = "5.1.2"
SOURCE_URL = "https://naciscdn.org/naturalearth/50m/cultural/ne_50m_populated_places_simple.zip"
SOURCE_HASHES = {
    "dbf": "73ffbcb50c46a7de88c136e928eb1169799d3d0c1ffe8e73d5cbc14f2b20e102",
    "shp": "7905159f310ba6e803ea4a44fe1e279cab517b90ee199a265ad3e1a3ba3751b7",
}

# Only established Russian exonyms/transliterations are included.  All other
# names deliberately fall back to Natural Earth's source spelling.
RU_NAMES = {
    "Bengaluru": "Бангалор", "Kolkata": "Колката", "Mumbai": "Мумбаи",
    "New York City": "Нью-Йорк", "Los Angeles": "Лос-Анджелес",
    "San Francisco": "Сан-Франциско", "Mexico City": "Мехико",
    "Rio de Janeiro": "Рио-де-Жанейро", "Buenos Aires": "Буэнос-Айрес",
    "Sao Paulo": "Сан-Паулу", "São Paulo": "Сан-Паулу",
    "Beijing": "Пекин", "Shanghai": "Шанхай", "Guangzhou": "Гуанчжоу",
    "Shenzhen": "Шэньчжэнь", "Hong Kong": "Гонконг", "Tokyo": "Токио",
    "Osaka": "Осака", "Seoul": "Сеул", "Dubai": "Дубай",
    "Istanbul": "Стамбул", "Rome": "Рим", "Milan": "Милан",
    "Munich": "Мюнхен", "Cologne": "Кёльн", "Vienna": "Вена",
    "Warsaw": "Варшава", "Prague": "Прага", "Budapest": "Будапешт",
    "Amsterdam": "Амстердам", "Brussels": "Брюссель", "Lisbon": "Лиссабон",
    "Athens": "Афины", "Cairo": "Каир", "Johannesburg": "Йоханнесбург",
    "Nairobi": "Найроби", "Sydney": "Сидней", "Melbourne": "Мельбурн",
}


def dbf_rows(path: Path):
    raw = path.read_bytes()
    count = struct.unpack_from("<I", raw, 4)[0]
    header = struct.unpack_from("<H", raw, 8)[0]
    record_size = struct.unpack_from("<H", raw, 10)[0]
    fields = []
    for offset in range(32, header - 1, 32):
        name = raw[offset : offset + 11].split(b"\0", 1)[0].decode("ascii")
        fields.append((name, raw[offset + 11 : offset + 12].decode("ascii"), raw[offset + 16], raw[offset + 17]))
    for row_number in range(count):
        row = raw[header + row_number * record_size : header + (row_number + 1) * record_size]
        if not row or row[:1] == b"*":
            continue
        values, cursor = {}, 1
        for name, _kind, width, _decimals in fields:
            values[name] = row[cursor : cursor + width].decode("utf-8").strip()
            cursor += width
        yield values


def shape_points(path: Path):
    raw = path.read_bytes()
    offset, points = 100, []
    while offset + 8 <= len(raw):
        _record, content_words = struct.unpack_from(">ii", raw, offset)
        offset += 8
        size = content_words * 2
        if size < 20 or offset + size > len(raw):
            break
        shape_type = struct.unpack_from("<i", raw, offset)[0]
        if shape_type == 1:
            points.append(struct.unpack_from("<dd", raw, offset + 4))
        else:
            points.append(None)
        offset += size
    return points


def number(row, key, default=0):
    try:
        return int(float(row.get(key, "")))
    except (TypeError, ValueError):
        return default


def slug(value: str) -> str:
    return "".join(ch.lower() if ch.isalnum() else "-" for ch in value).strip("-")


def build(source_dir: Path, countries_path: Path, capitals_path: Path, minimum_population: int):
    dbf = source_dir / "ne_50m_populated_places_simple.dbf"
    shp = source_dir / "ne_50m_populated_places_simple.shp"
    for path in (dbf, shp):
        if hashlib.sha256(path.read_bytes()).hexdigest() != SOURCE_HASHES[path.suffix[1:]]:
            raise ValueError(f"{path.name} does not match Natural Earth {SOURCE_VERSION}")
    points = shape_points(shp)
    countries = {row["id"] for row in json.loads(countries_path.read_text(encoding="utf-8"))["countries"]}
    capital_names = set()
    for feature in json.loads(capitals_path.read_text(encoding="utf-8"))["features"]:
        p = feature["properties"]
        capital_names.add((p.get("country_id"), (p.get("name_en") or "").casefold()))

    features, seen = [], set()
    for row, point in zip(dbf_rows(dbf), points):
        country_id = row.get("iso_a2", "").upper()
        name = row.get("nameascii") or row.get("name")
        if point is None or not name or country_id not in countries:
            continue
        population = number(row, "pop_max")
        world_city = number(row, "worldcity") == 1
        megacity = number(row, "megacity") == 1
        if number(row, "adm0cap") == 1 or (country_id, name.casefold()) in capital_names:
            continue
        if population < minimum_population and not (world_city or megacity):
            continue
        key = (country_id, name.casefold())
        if key in seen:
            continue
        seen.add(key)
        # Lower ranks are more important in Natural Earth's point hierarchy.
        rank = min(number(row, "rank_max", 10), number(row, "scalerank", 10), 10)
        props = {
            "id": f"city-{country_id}-{slug(name)}",
            "country_id": country_id,
            "name_en": name,
            "name_ru": RU_NAMES.get(name, name),
            "population_approx": population or None,
            "rank": rank,
            "world_city": world_city,
            "megacity": megacity,
            "source": "Natural Earth 5.1.2 populated places (POP_MAX)",
        }
        features.append({"type": "Feature", "id": props["id"], "properties": props, "geometry": {"type": "Point", "coordinates": [point[0], point[1]]}})
    features.sort(key=lambda f: (f["properties"]["country_id"], f["properties"]["rank"], f["properties"]["name_en"]))
    return {"type": "FeatureCollection", "source": {"name": "Natural Earth", "version": SOURCE_VERSION, "url": SOURCE_URL, "license": "Public domain"}, "features": features}


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--source-dir", type=Path, required=True)
    parser.add_argument("--countries", type=Path, required=True)
    parser.add_argument("--capitals", type=Path, required=True)
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--minimum-population", type=int, default=250_000)
    args = parser.parse_args()
    data = build(args.source_dir, args.countries, args.capitals, args.minimum_population)
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(
        json.dumps(data, ensure_ascii=False, separators=(",", ":")) + "\n",
        encoding="utf-8",
        newline="\n",
    )
    print(f"wrote {len(data['features'])} major non-capital cities to {args.output}")


if __name__ == "__main__":
    main()
