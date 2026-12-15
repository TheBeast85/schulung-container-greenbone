#!/usr/bin/env python3
"""Fasst die Schulungsunterlagen zu EINER Markdown-Datei für den Confluence-Import zusammen.

Aufruf (im Repo-Wurzelverzeichnis):
    python3 tools/build_confluence_md.py            # schreibt confluence/Schulung-Container-Greenbone.md
    python3 tools/build_confluence_md.py --check    # Exit 1, wenn die Datei veraltet ist (CI)

Was angepasst wird, damit der Import in Confluence sauber aussieht:
  * Links auf andere Kapitel-Dateien  -> Kapitelname in Anführungszeichen
  * Dateinamen der Kapitel im Text     -> Kapitelname
  * Verweise auf material/...          -> Link ins GitHub-Repository
  * Checkbox-Listen "- [ ]"            -> "- ☐" (Confluence macht sonst Aufgaben daraus)
  * Code-Sprachen ohne Confluence-Entsprechung (ini, leer) -> "text"
  * Kapitel-Überschriften als H1, Unterabschnitte unverändert (H2–H4)
  * Material-Dateien (Compose, Dockerfile, Skripte, Manifeste) als Anhang in Code-Blöcken
Es wird kein HTML erzeugt – nur CommonMark/GFM (Überschriften, Tabellen, Code-Blöcke, Zitate).
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "confluence" / "Schulung-Container-Greenbone.md"
REPO_URL = "https://github.com/TheBeast85/schulung-container-greenbone"

CHAPTERS = [
    ("README.md", "Überblick"),
    ("00-laborumgebung.md", None),
    ("tag-1-linux-grundlagen.md", None),
    ("tag-2-docker-grundlagen.md", None),
    ("tag-3-kubernetes.md", None),
    ("tag-4-greenbone-docker-netzwerk.md", None),
    ("tag-5-podman.md", None),
    ("tag-6-greenbone-podman.md", None),
    ("tag-7-scan-und-abschluss.md", None),
    ("cheatsheet.md", None),
    ("eselsbruecken.md", None),
    ("loesungen.md", None),
]

MATERIAL = [
    ("material/README.md", None),
    ("material/ziel/compose.yaml", "yaml"),
    ("material/ziel/compose.patch.yaml", "yaml"),
    ("material/ziel/web/Dockerfile", "text"),
    ("material/ziel/web/index.html", "xml"),
    ("material/compose-demo/compose.yaml", "yaml"),
    ("material/skalieren/compose.yaml", "yaml"),
    ("material/skalieren/nginx.conf", "text"),
    ("material/k8s/01-pod.yaml", "yaml"),
    ("material/k8s/02-pod-zwei-container.yaml", "yaml"),
    ("material/k8s/03-deployment.yaml", "yaml"),
    ("material/k8s/04-service.yaml", "yaml"),
    ("material/k8s/05-configmap-secret.yaml", "yaml"),
    ("material/k8s/06-kaputt.yaml", "yaml"),
    ("material/podman/kursweb.container", "text"),
    ("material/greenbone/feed-update.sh", "bash"),
    ("material/greenbone/gb-status.sh", "bash"),
    ("material/greenbone/greenbone-feed-update.service", "text"),
    ("material/greenbone/greenbone-feed-update.timer", "text"),
    ("material/greenbone/compose.scanner2.yaml", "yaml"),
    ("material/greenbone/compose.instanz2.yaml", "yaml"),
    ("material/ansible/inventory.ini", "text"),
    ("material/ansible/ansible.cfg", "text"),
    ("material/ansible/greenbone-podman.yml", "yaml"),
    ("material/ansible/templates/compose.tls-pq.yaml.j2", "yaml"),
    ("material/ansible/templates/greenbone-compose.service.j2", "text"),
    ("material/scripts/container-uebersicht.sh", "bash"),
]

CODE_LANG_MAP = {"ini": "text", "": "text"}
GITHUB_ONLY_MARKER = "\n## Repository und Confluence-Import"


def first_heading(text: str) -> str:
    m = re.search(r"^# (.+)$", text, re.M)
    return m.group(1).strip() if m else "?"


def chapter_titles() -> dict[str, str]:
    titles = {}
    for name, override in CHAPTERS:
        titles[name] = override or first_heading((ROOT / name).read_text(encoding="utf-8"))
    return titles


def transform(text: str, titles: dict[str, str], own_title: str | None) -> str:
    out, in_code = [], False
    for line in text.splitlines():
        fence = re.match(r"^(\s*)```(\S*)\s*$", line)
        if fence:
            if not in_code:
                lang = CODE_LANG_MAP.get(fence.group(2), fence.group(2))
                line = f"{fence.group(1)}```{lang}"
            in_code = not in_code
            out.append(line)
            continue
        if in_code:
            out.append(line)
            continue

        # Kapitel-Überschrift ersetzen (nur README bekommt einen neuen Namen)
        if own_title and re.match(r"^# ", line):
            line = f"# {own_title}"
            own_title = None

        # [text](kapitel.md) -> „Kapitel“
        def repl_link(m: re.Match) -> str:
            target = m.group(2).split("#")[0]
            if target in titles:
                return f"„{titles[target]}“"
            if target.startswith("material"):
                return f"[{m.group(1)}]({REPO_URL}/tree/main/{target.rstrip('/')})"
            return m.group(0)

        line = re.sub(r"\[([^\]]+)\]\((?!https?://)([^)]+)\)", repl_link, line)

        # `kapitel.md` im Fließtext -> „Kapitel“
        for fname, title in titles.items():
            line = line.replace(f"`{fname}`", f"„{title}“")

        # Checkboxen
        line = re.sub(r"^(\s*)- \[ \] ", r"\1- ☐ ", line)
        line = re.sub(r"^(\s*)- \[x\] ", r"\1- ☑ ", line)
        out.append(line)
    return "\n".join(out).strip() + "\n"


def build() -> str:
    titles = chapter_titles()
    parts = [
        "> **Hinweis zum Dokument:** Diese Seite wird automatisch aus dem Git-Repository erzeugt: "
        f"{REPO_URL} – Änderungen bitte dort vornehmen und die Datei "
        "`confluence/Schulung-Container-Greenbone.md` neu importieren. "
        "Alle Dateien aus dem Ordner `material/` liegen im Repository und stehen zusätzlich im Anhang.",
        "",
        "**Inhalt**",
        "",
    ]
    parts += [f"{i}. {titles[n]}" for i, (n, _) in enumerate(CHAPTERS, 1)]
    parts.append(f"{len(CHAPTERS) + 1}. Anhang: Begleitmaterial")
    parts.append("")

    for name, override in CHAPTERS:
        text = (ROOT / name).read_text(encoding="utf-8")
        text = text.split(GITHUB_ONLY_MARKER)[0]
        parts.append(transform(text, titles, override))

    parts.append("# Anhang: Begleitmaterial\n")
    parts.append(
        f"Alle Dateien gibt es auch als Download im Repository: {REPO_URL}/tree/main/material\n"
    )
    for rel, lang in MATERIAL:
        content = (ROOT / rel).read_text(encoding="utf-8").rstrip("\n")
        if lang is None:  # Markdown-Datei: eingebettet, Überschriften eine Ebene tiefer
            content = re.sub(r"^# .*$", "", content, count=1, flags=re.M).strip()
            parts.append("## Übersicht der Dateien\n")
            parts.append(transform(content, titles, None))
            continue
        parts.append(f"## {rel}\n")
        parts.append(f"```{lang}\n{content}\n```\n")

    doc = "\n".join(parts)
    doc = re.sub(r"\n{3,}", "\n\n", doc)
    return doc


def main() -> int:
    doc = build()
    if "--check" in sys.argv:
        current = OUT.read_text(encoding="utf-8") if OUT.exists() else ""
        if current != doc:
            print(f"{OUT.relative_to(ROOT)} ist veraltet – bitte 'python3 tools/build_confluence_md.py' ausführen.")
            return 1
        print("Confluence-Datei ist aktuell.")
        return 0
    OUT.parent.mkdir(exist_ok=True)
    OUT.write_text(doc, encoding="utf-8")
    print(f"geschrieben: {OUT.relative_to(ROOT)} ({len(doc.splitlines())} Zeilen)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
