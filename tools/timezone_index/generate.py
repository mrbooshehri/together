#!/usr/bin/env python3
"""Build Together's offline city/timezone search index from pinned sources.

Inputs are development-time downloads only. The runtime app reads the generated
compressed asset and never accesses the network.
"""

from __future__ import annotations

import argparse
import gzip
import hashlib
import io
import json
import pathlib
import tarfile


PINNED = {
    "cities15000.zip": "1fc54d0179faf83f29f344ff4ec863e2285c899ea65e7ff4525a84faaeccd070",
    "countryInfo.txt": "79f8f59ea01cbb40438bf1856dd6c2ff201f03f8fc72d0530b2646aaf603ef04",
    "admin1CodesASCII.txt": "f8f097f17c62ce2d751a235be3cae5ca5d099c5794d8eab3afb0385f08f05813",
    "tzdata-latest.tar.gz": "01b4a91cec5167ed48c11e8ab78f2048cead78ce94b0cafcad0ae8c5a3044d3d",
}


def sha256(path: pathlib.Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as source:
        for chunk in iter(lambda: source.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def lines_from_zip(path: pathlib.Path, member: str):
    import zipfile

    with zipfile.ZipFile(path) as archive:
        with archive.open(member) as source:
            for raw in io.TextIOWrapper(source, encoding="utf-8"):
                yield raw.rstrip("\r\n").split("\t")


def parse_tzdb(path: pathlib.Path):
    zones: set[str] = set()
    links: dict[str, str] = {}
    with tarfile.open(path, "r:gz") as archive:
        version_file = archive.extractfile("version")
        assert version_file is not None
        version = version_file.read().decode("ascii").strip()
        for member in archive.getmembers():
            if not member.isfile() or "/" in member.name or member.name.startswith("."):
                # Region source files live at archive root, e.g. africa, asia,
                # backward and etcetera.
                continue
            stream = archive.extractfile(member)
            if stream is None:
                continue
            for line in stream:
                text = line.decode("utf-8", errors="replace").split("#", 1)[0].strip()
                if not text:
                    continue
                fields = text.split()
                if fields[0] == "Zone" and len(fields) >= 2:
                    zones.add(fields[1])
                elif fields[0] == "Link" and len(fields) >= 3:
                    links[fields[2]] = fields[1]

        def canonical(identifier: str) -> str:
            seen: set[str] = set()
            value = identifier
            while value in links:
                if value in seen:
                    raise ValueError(f"IANA alias cycle at {identifier}")
                seen.add(value)
                value = links[value]
            return value

        supported = zones | set(links)
        missing_targets = sorted({canonical(item) for item in supported} - zones)
        if missing_targets:
            raise ValueError(f"IANA link targets are not zones: {missing_targets[:8]}")
        return version, sorted(supported), {item: canonical(item) for item in sorted(supported)}


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--source-dir", type=pathlib.Path, required=True)
    parser.add_argument("--output", type=pathlib.Path, required=True)
    args = parser.parse_args()
    for filename, expected in PINNED.items():
        actual = sha256(args.source_dir / filename)
        if actual != expected:
            raise SystemExit(f"Source checksum mismatch for {filename}: {actual}")

    tzdb_version, supported_ids, canonical_by_id = parse_tzdb(
        args.source_dir / "tzdata-latest.tar.gz"
    )
    countries = {}
    with (args.source_dir / "countryInfo.txt").open(encoding="utf-8") as source:
        for line in source:
            if not line or line.startswith("#"):
                continue
            fields = line.rstrip("\r\n").split("\t")
            if len(fields) >= 17:
                countries[fields[0]] = fields[4]
    regions = {}
    with (args.source_dir / "admin1CodesASCII.txt").open(encoding="utf-8") as source:
        for line in source:
            fields = line.rstrip("\r\n").split("\t")
            if len(fields) >= 2:
                regions[fields[0]] = fields[1]

    rows = []
    unsupported: dict[str, int] = {}
    for fields in lines_from_zip(args.source_dir / "cities15000.zip", "cities15000.txt"):
        if len(fields) < 18 or not fields[17] or fields[8] not in countries:
            continue
        identifier = fields[17]
        if identifier not in canonical_by_id:
            unsupported[identifier] = unsupported.get(identifier, 0) + 1
            continue
        admin_key = f"{fields[8]}.{fields[10]}" if fields[10] else ""
        aliases = sorted({name for name in fields[3].split(",") if name and name != fields[2]})
        rows.append(
            [
                fields[1],
                fields[2] if fields[2] != fields[1] else "",
                aliases,
                countries[fields[8]],
                regions.get(admin_key, ""),
                canonical_by_id[identifier],
                fields[8],
            ]
        )

    rows.sort(key=lambda row: (row[0].casefold(), row[3].casefold(), row[4].casefold(), row[5]))
    payload = {
        "format": 1,
        "generatedFrom": {"geonamesCities": "cities15000", "tzdb": tzdb_version},
        "timezoneIds": [[identifier, canonical_by_id[identifier]] for identifier in supported_ids],
        "locations": rows,
        "unsupportedMappings": unsupported,
    }
    args.output.parent.mkdir(parents=True, exist_ok=True)
    encoded = json.dumps(payload, ensure_ascii=False, separators=(",", ":")).encode("utf-8")
    with args.output.open("wb") as raw:
        with gzip.GzipFile(fileobj=raw, mode="wb", mtime=0, compresslevel=9) as target:
            target.write(encoded)
    print(json.dumps({
        "timezone_version": tzdb_version,
        "supported_identifiers": len(supported_ids),
        "city_locations": len(rows),
        "unsupported_mappings": unsupported,
        "uncompressed_bytes": len(encoded),
        "asset_bytes": args.output.stat().st_size,
        "asset_sha256": sha256(args.output),
    }, ensure_ascii=False, sort_keys=True))


if __name__ == "__main__":
    main()
