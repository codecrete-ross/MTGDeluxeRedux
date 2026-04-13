#!/usr/bin/env python
"""Re-embed extracted Lua scripts and XML UI back into a TTS JSON save file.

Reads manifest.json and the individual script files under src/, then patches
them back into the save JSON. Outputs to a specified path (or stdout).
"""

import json
import os
import sys

SAVE_PATH = os.path.join(os.path.dirname(__file__), '..', 'MTGDeluxe.json')
SRC_DIR = os.path.join(os.path.dirname(__file__), '..', 'src')
MANIFEST_PATH = os.path.join(SRC_DIR, 'manifest.json')

# Map manifest type names to JSON field names
TYPE_TO_FIELD = {
    'LuaScript': 'LuaScript',
    'LuaScriptState': 'LuaScriptState',
    'XmlUI': 'XmlUI',
}


def navigate_path(data, json_path: str):
    """Walk into a nested dict/list following a slash-separated path.

    Path segments are like: ObjectStates/5/ContainedObjects/0/States/2
    Numeric segments index into lists, string segments index into dicts.
    """
    if not json_path:
        return data
    parts = json_path.split('/')
    node = data
    for part in parts:
        if isinstance(node, list):
            node = node[int(part)]
        elif isinstance(node, dict):
            if part.isdigit():
                # Shouldn't happen, but handle gracefully
                node = node[int(part)]
            else:
                node = node[part]
        else:
            raise ValueError(f'Cannot navigate into {type(node)} at path segment "{part}"')
    return node


def main():
    save_path = sys.argv[1] if len(sys.argv) > 1 else SAVE_PATH
    output_path = sys.argv[2] if len(sys.argv) > 2 else None
    save_path = os.path.abspath(save_path)

    print(f'Reading save: {save_path}')
    with open(save_path, 'r', encoding='utf-8') as f:
        data = json.load(f)

    print(f'Reading manifest: {MANIFEST_PATH}')
    with open(MANIFEST_PATH, 'r', encoding='utf-8') as f:
        manifest = json.load(f)

    patched = 0
    for entry in manifest:
        file_rel = entry['file']
        json_path = entry['json_path']
        field = TYPE_TO_FIELD[entry['type']]

        file_path = os.path.join(SRC_DIR, file_rel)
        if not os.path.exists(file_path):
            print(f'  WARNING: missing file {file_rel}, skipping')
            continue

        with open(file_path, 'r', encoding='utf-8', newline='') as f:
            content = f.read()

        target = navigate_path(data, json_path)
        target[field] = content
        patched += 1

    print(f'Patched {patched}/{len(manifest)} entries')

    if output_path:
        output_path = os.path.abspath(output_path)
        print(f'Writing to: {output_path}')
        with open(output_path, 'w', encoding='utf-8', newline='\n') as f:
            json.dump(data, f, ensure_ascii=False)
    else:
        # Write to stdout
        sys.stdout.reconfigure(encoding='utf-8')
        json.dump(data, sys.stdout, ensure_ascii=False)

    print(f'Done.', file=sys.stderr if not output_path else sys.stdout)


if __name__ == '__main__':
    main()
