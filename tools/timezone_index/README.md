# Offline timezone search index

Together bundles a filtered GeoNames location index and reviewed IANA timezone
identifiers. The runtime app performs no network access and stores the IANA ID,
not the display name or a fixed UTC offset.

## Sources and licenses

- GeoNames `cities15000.zip`: <https://download.geonames.org/export/dump/cities15000.zip>
- GeoNames `countryInfo.txt`: <https://download.geonames.org/export/dump/countryInfo.txt>
- GeoNames `admin1CodesASCII.txt`: <https://download.geonames.org/export/dump/admin1CodesASCII.txt>
- GeoNames data is licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).
  The generated index is an adapted and filtered version of GeoNames data.
- IANA TZDB: <https://data.iana.org/time-zones/tzdata-latest.tar.gz>.
  The applicable [IANA TZDB license](https://data.iana.org/time-zones/tzdb/LICENSE)
  places the timezone code/data in the public domain unless a file states an
  exception. The checked source is TZDB 2026f.

The cities15000 alternate-name field includes Persian-script city names as well
as transliterations and other aliases. The generated index retains only city,
ASCII city name, alternate names, country, administrative region, country code,
and the reviewed canonical timezone. Coordinates, population, elevation and
unrelated GeoNames fields are not bundled. TZDB contributes supported zone IDs
and reviewed Link aliases; aliases resolve to an IANA target before selection.
GeoNames static offsets are not used.

## Reproducible snapshot

Source snapshot: 2026-12-26. Download the four files above into a temporary
directory named `sources`, then run:

```sh
python3 tools/timezone_index/generate.py \
  --source-dir /path/to/sources \
  --output apps/mobile/assets/data/timezones/timezone_locations.json.gz
```

The generator verifies these SHA-256 values before processing:

| Source | SHA-256 |
| --- | --- |
| `cities15000.zip` | `1fc54d0179faf83f29f344ff4ec863e2285c899ea65e7ff4525a84faaeccd070` |
| `countryInfo.txt` | `79f8f59ea01cbb40438bf1856d6c2ff201f03f8fc72d0530b2646aaf603ef04` |
| `admin1CodesASCII.txt` | `f8f097f17c62ce2d751a235be3cae5ca5d099c5794d8eab3afb0385f08f05813` |
| `tzdata-latest.tar.gz` | `01b4a91cec5167ed48c11e8ab78f2048cead78ce94b0cafcad0ae8c5a3044d3d` |

For this snapshot the generated asset has 34,313 location rows and 600
supported IDs/aliases. Unsupported GeoNames timezone mappings are reported by
the generator and omitted; this snapshot has none. The compressed asset is
2,621,988 bytes (SHA-256
`6d411a8c01cfa676057883f43dbd9daca72bd2847a3dedca83968ef6861b25db`).

The complete `alternateNamesV2.zip` archive was not bundled. A development-time
download attempt was reset by the source host; city Persian aliases are supplied
by the cities15000 records. Consequently this index does not claim complete
language-tagged country-name coverage. New source snapshots must be reviewed,
checksum-pinned and regenerated deliberately.
