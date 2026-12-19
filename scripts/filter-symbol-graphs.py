#!/usr/bin/env python3
# Copyright (c) 2026.
# valo.media GmbH
# All rights reserved.

"""Select handwritten app APIs and reject missing documentation before DocC runs."""

import json
from pathlib import Path
import sys
from urllib.parse import unquote, urlparse


def source_path(symbol):
    """Return the compiler's source path, or None for symbols without a location."""
    uri = symbol.get("location", {}).get("uri")
    return Path(unquote(urlparse(uri).path)).resolve() if uri else None


def is_handwritten(symbol, source_root):
    """Exclude generated code and preview-only support from the app's symbols."""
    path = source_path(symbol)
    # Memberwise/default initializers have the type's location, not an `init` token.
    # The compiler's skip-synthesized-members flag does not remove these constructors.
    if path is not None and path.is_relative_to(source_root) and symbol["kind"]["identifier"] == "swift.init":
        position = symbol["location"]["position"]
        line = path.read_bytes().splitlines()[position["line"]]
        if not line[position["character"]:].startswith(b"init"):
            return False
    return (
        path is not None
        and path.is_relative_to(source_root)
        and not path.name.endswith("+Generated.swift")
        and not path.name.startswith("PreviewProvider+")
        and path.name != "SampleData.swift"
        and symbol.get("accessLevel") not in {"private", "fileprivate"}
        and not symbol.get("isVirtual", False)
        # Projected property-wrapper values are synthesized, not handwritten members.
        and not any(part.startswith("$") for part in symbol.get("pathComponents", []))
        and tuple(symbol.get("pathComponents", [])) not in {
            ("PersistenceController", "preview"),
            ("ChronosEnvironment", "preview"),
            ("EntryTimer", "preview"),
        }
    )


def main():
    """Filter Chronos graphs, checking every retained declaration except extension containers."""
    input_dir, output_dir = map(Path, sys.argv[1:])
    paths = [input_dir / "Chronos.symbols.json", *sorted(input_dir.glob("Chronos@*.symbols.json"))]
    if not paths[0].is_file():
        sys.exit("error: The build did not produce Chronos.symbols.json.")
    graphs = [(path, json.loads(path.read_text())) for path in paths]
    symbols = {
        symbol["identifier"]["precise"]: symbol
        for _, graph in graphs
        for symbol in graph["symbols"]
    }
    relationships = [edge for _, graph in graphs for edge in graph["relationships"]]
    excluded = {
        identifier
        for identifier, symbol in symbols.items()
        if not is_handwritten(symbol, Path.cwd() / "Chronos")
    }
    for edge in relationships:
        if edge["kind"] in {"overrides", "defaultImplementationOf"} or edge.get("sourceOrigin"):
            excluded.add(edge["source"])
        if edge["kind"] in {"conformsTo", "extensionTo"} and edge.get("targetFallback") == "SwiftUI.PreviewProvider":
            excluded.add(edge["source"])

    # Remove descendants too, including nested helpers of preview providers.
    while True:
        descendants = {
            edge["source"]
            for edge in relationships
            if edge["kind"] in {"memberOf", "requirementOf", "optionalRequirementOf", "extensionTo"}
            and edge["target"] in excluded
        }
        if descendants <= excluded:
            break
        excluded.update(descendants)

    missing = []
    for identifier, symbol in symbols.items():
        if identifier in excluded or symbol["kind"]["identifier"] == "swift.extension":
            continue
        comment = "\n".join(line["text"] for line in symbol.get("docComment", {}).get("lines", [])).strip()
        if not comment or comment.lower().rstrip(".") == "undocumented":
            location = symbol["location"]
            missing.append(
                f'{source_path(symbol)}:{location["position"]["line"] + 1}: error: '
                f'Missing documentation for {".".join(symbol["pathComponents"])}'
            )
    if missing:
        sys.exit("\n".join(sorted(missing)))
    if not symbols.keys() - excluded:
        sys.exit("error: No handwritten API symbols remain after filtering.")

    output_dir.mkdir(parents=True, exist_ok=True)
    for path, graph in graphs:
        graph["symbols"] = [symbol for symbol in graph["symbols"] if symbol["identifier"]["precise"] not in excluded]
        graph["relationships"] = [
            edge for edge in graph["relationships"]
            if edge["source"] not in excluded and edge["target"] not in excluded
        ]
        (output_dir / path.name).write_text(json.dumps(graph))


if __name__ == "__main__":
    main()
