#!/usr/bin/env python
"""Extract Lua scripts and XML UI from a Tabletop Simulator JSON save file.

Reads a TTS save JSON and writes each LuaScript/XmlUI into its own file
under src/, along with a manifest.json that maps each file back to its
location in the JSON tree so embed_scripts.py can reassemble it.
"""

import json
import os
import re
import sys

SAVE_PATH = os.path.join(os.path.dirname(__file__), '..', 'MTGDeluxe.json')
SRC_DIR = os.path.join(os.path.dirname(__file__), '..', 'src')
MANIFEST_PATH = os.path.join(SRC_DIR, 'manifest.json')


def sanitize_filename(name: str) -> str:
    """Turn an object name into a safe filename component."""
    # Strip TTS rich-text color tags like [FFCC00] and [-]
    name = re.sub(r'\[[0-9A-Fa-f]{6}\]', '', name)
    name = re.sub(r'\[-\]', '', name)
    # Strip other TTS markup
    name = re.sub(r'\[/?[a-zA-Z]+\]', '', name)
    # Collapse whitespace and newlines
    name = re.sub(r'[\r\n]+', ' ', name)
    name = name.strip()
    # Keep only safe chars
    name = re.sub(r'[^a-zA-Z0-9_\- ]+', '', name)
    name = re.sub(r'\s+', '_', name)
    # Truncate
    return name[:60] or 'unnamed'


def extract_object(obj, json_path: str, manifest: list, seen_files: dict):
    """Recursively extract scripts from a TTS object and its children."""
    if not isinstance(obj, dict):
        return

    name = obj.get('Nickname', '') or obj.get('Name', '') or 'unnamed'
    guid = obj.get('GUID', 'no-guid')
    script = obj.get('LuaScript', '')
    script_state = obj.get('LuaScriptState', '')
    xml_ui = obj.get('XmlUI', '')

    if script.strip():
        safe_name = sanitize_filename(name)
        base = f'{safe_name}.{guid}'

        # Handle duplicate filenames by appending a counter
        if base in seen_files:
            seen_files[base] += 1
            base = f'{safe_name}.{guid}.{seen_files[base]}'
        else:
            seen_files[base] = 0

        lua_rel = f'objects/{base}.lua'
        lua_path = os.path.join(SRC_DIR, lua_rel)
        os.makedirs(os.path.dirname(lua_path), exist_ok=True)
        with open(lua_path, 'w', encoding='utf-8', newline='') as f:
            f.write(script)

        entry = {
            'file': lua_rel,
            'json_path': json_path,
            'guid': guid,
            'name': name,
            'type': 'LuaScript',
        }
        manifest.append(entry)

        # Save script state alongside if present
        if script_state.strip():
            state_rel = f'objects/{base}.state.txt'
            state_path = os.path.join(SRC_DIR, state_rel)
            with open(state_path, 'w', encoding='utf-8', newline='') as f:
                f.write(script_state)
            manifest.append({
                'file': state_rel,
                'json_path': json_path,
                'guid': guid,
                'name': name,
                'type': 'LuaScriptState',
            })

    if xml_ui.strip():
        safe_name = sanitize_filename(name)
        base = f'{safe_name}.{guid}'
        xml_rel = f'objects/{base}.xml'
        xml_path = os.path.join(SRC_DIR, xml_rel)
        os.makedirs(os.path.dirname(xml_path), exist_ok=True)
        with open(xml_path, 'w', encoding='utf-8', newline='') as f:
            f.write(xml_ui)
        manifest.append({
            'file': xml_rel,
            'json_path': json_path,
            'guid': guid,
            'name': name,
            'type': 'XmlUI',
        })

    # Recurse into contained objects
    for i, child in enumerate(obj.get('ContainedObjects', [])):
        extract_object(child, f'{json_path}/ContainedObjects/{i}', manifest, seen_files)

    # Recurse into states (alternate object states)
    for key, child in obj.get('States', {}).items():
        extract_object(child, f'{json_path}/States/{key}', manifest, seen_files)


def main():
    save_path = sys.argv[1] if len(sys.argv) > 1 else SAVE_PATH
    save_path = os.path.abspath(save_path)

    print(f'Reading: {save_path}')
    with open(save_path, 'r', encoding='utf-8') as f:
        data = json.load(f)

    # Clean output directory
    if os.path.exists(SRC_DIR):
        import shutil
        shutil.rmtree(SRC_DIR)
    os.makedirs(os.path.join(SRC_DIR, 'global'), exist_ok=True)
    os.makedirs(os.path.join(SRC_DIR, 'objects'), exist_ok=True)

    manifest = []
    seen_files = {}

    # Extract global script
    global_script = data.get('LuaScript', '')
    if global_script.strip():
        path = os.path.join(SRC_DIR, 'global', 'Global.-1.lua')
        with open(path, 'w', encoding='utf-8', newline='') as f:
            f.write(global_script)
        manifest.append({
            'file': 'global/Global.-1.lua',
            'json_path': '',
            'guid': '-1',
            'name': 'Global',
            'type': 'LuaScript',
        })

    # Extract global script state
    global_state = data.get('LuaScriptState', '')
    if global_state.strip():
        path = os.path.join(SRC_DIR, 'global', 'Global.-1.state.txt')
        with open(path, 'w', encoding='utf-8', newline='') as f:
            f.write(global_state)
        manifest.append({
            'file': 'global/Global.-1.state.txt',
            'json_path': '',
            'guid': '-1',
            'name': 'Global',
            'type': 'LuaScriptState',
        })

    # Extract global XML UI
    global_xml = data.get('XmlUI', '')
    if global_xml.strip():
        path = os.path.join(SRC_DIR, 'global', 'Global.-1.xml')
        with open(path, 'w', encoding='utf-8', newline='') as f:
            f.write(global_xml)
        manifest.append({
            'file': 'global/Global.-1.xml',
            'json_path': '',
            'guid': '-1',
            'name': 'Global',
            'type': 'XmlUI',
        })

    # Extract all object scripts
    for i, obj in enumerate(data.get('ObjectStates', [])):
        extract_object(obj, f'ObjectStates/{i}', manifest, seen_files)

    # Write manifest
    with open(MANIFEST_PATH, 'w', encoding='utf-8', newline='\n') as f:
        json.dump(manifest, f, indent=2, ensure_ascii=False)

    # Summary
    lua_count = sum(1 for e in manifest if e['type'] == 'LuaScript')
    xml_count = sum(1 for e in manifest if e['type'] == 'XmlUI')
    state_count = sum(1 for e in manifest if e['type'] == 'LuaScriptState')
    print(f'Extracted {lua_count} Lua scripts, {xml_count} XML UIs, {state_count} script states')
    print(f'Manifest written to: {MANIFEST_PATH}')


if __name__ == '__main__':
    main()
