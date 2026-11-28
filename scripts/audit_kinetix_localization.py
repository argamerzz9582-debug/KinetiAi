#!/usr/bin/env python3
"""Inventory Han text, including escaped literals, without hiding legacy debt.

This is a source audit, not a language detector or a runtime screenshot test.
Han characters can also be Japanese, user examples, or third-party attribution;
review findings in context rather than mechanically deleting them.
"""
from __future__ import annotations

import argparse
import json
from pathlib import Path
import re
import subprocess

ROOT = Path(__file__).resolve().parents[1]
HAN = re.compile("[\u3400-\u4dbf\u4e00-\u9fff\uf900-\ufaff\U00020000-\U000323af]")
ESCAPED = re.compile(r"\\u\{([0-9a-fA-F]{4,6})\}|\\u([0-9a-fA-F]{4})|\\U([0-9a-fA-F]{8})")
TEXT_SUFFIXES = {'.dart', '.kt', '.java', '.xml', '.arb', '.json', '.svg', '.html', '.css', '.ts', '.tsx', '.js', '.cjs', '.mjs', '.md', '.txt', '.yaml', '.yml', '.kts', '.cpp', '.h', '.sh', '.py'}
RUNTIME_ROOTS = ('ui/lib/', 'ui/assets/', 'app/src/main/', 'baselib/src/main/', 'assists/src/main/', 'uikit/src/main/', 'accessibility/src/main/', 'androidgui/src/main/', 'ReTerminal/core/')
ENGLISH_FILES = {
    'ui/lib/l10n/app_en.arb',
    'ui/lib/l10n/generated/app_localizations_en.dart',
    'app/src/main/res/values/strings.xml',
    'app/src/main/res/values-en/strings.xml',
    'baselib/src/main/res/values/strings.xml',
    'ui/lib/services/gguf_model_library.dart',
    'ui/lib/features/home/pages/models/model_library_page.dart',
    'ui/lib/widgets/kinetix_glass.dart',
}


def decoded_line(line: str) -> str:
    def replace(match: re.Match) -> str:
        value = int(next(group for group in match.groups() if group is not None), 16)
        return chr(value) if value <= 0x10FFFF else match[0]
    return ESCAPED.sub(replace, line)


def audit(paths: list[str]) -> list[dict]:
    findings = []
    for name in sorted(set(paths)):
        path = ROOT / name
        if path.suffix.lower() not in TEXT_SUFFIXES or not path.is_file():
            continue
        try:
            text = path.read_text(encoding='utf-8')
        except (UnicodeDecodeError, OSError):
            continue
        for number, line in enumerate(text.splitlines(), 1):
            matches = HAN.findall(decoded_line(line))
            if matches:
                findings.append({'path': name, 'line': number, 'characters': len(matches), 'preview': line.strip()[:180]})
        if HAN.search(name):
            findings.append({'path': name, 'line': 0, 'characters': len(HAN.findall(name)), 'preview': 'Han characters in filename'})
    return findings


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--scope', choices=['runtime', 'repository', 'english'], default='runtime')
    parser.add_argument('--strict', action='store_true', help='Exit 1 if any findings remain')
    parser.add_argument('--json', action='store_true', help='Print complete machine-readable inventory')
    args = parser.parse_args()
    paths = subprocess.check_output(['git', 'ls-files', '-co', '--exclude-standard', '-z'], cwd=ROOT).decode().split('\0')
    if args.scope == 'runtime':
        paths = [path for path in paths if path.startswith(RUNTIME_ROOTS)]
    elif args.scope == 'english':
        paths = sorted(ENGLISH_FILES)
    findings = audit(paths)
    counts: dict[str, int] = {}
    for finding in findings:
        counts[finding['path']] = counts.get(finding['path'], 0) + 1
    if args.json:
        print(json.dumps({'scope': args.scope, 'files': len(counts), 'lines': len(findings), 'findings': findings}, ensure_ascii=False, indent=2))
    else:
        print(f"{args.scope}: {len(findings)} lines with Han text across {len(counts)} files")
        for path, count in sorted(counts.items(), key=lambda item: (-item[1], item[0]))[:20]:
            print(f'{count:6}  {path}')
        if findings:
            print('Findings are unresolved audit items, not proof of an English-only app. Use --json for details.')
    return int(args.strict and bool(findings))


if __name__ == '__main__':
    raise SystemExit(main())
