#!/usr/bin/env python3
"""Render S1B Neon 1920x1080 cheatsheets from JSON sheets."""
from __future__ import annotations

import html
import json
import shutil
import subprocess
import sys
from pathlib import Path

ACCENTS = {
    "cyan": "c-cyan",
    "pink": "c-pink",
    "magenta": "c-pink",
    "violet": "c-violet",
    "green": "c-green",
    "amber": "c-amber",
    "ice": "c-ice",
}

CSS = r"""
  * { box-sizing: border-box; margin: 0; padding: 0; }
  html, body {
    width: 1920px;
    height: 1080px;
    overflow: hidden;
    background:
      radial-gradient(circle at 12% 10%, rgba(208, 77, 255, 0.16), transparent 38%),
      radial-gradient(circle at 88% 15%, rgba(0, 212, 255, 0.14), transparent 36%),
      radial-gradient(circle at 50% 95%, rgba(255, 45, 120, 0.12), transparent 42%),
      #0d0a12;
    color: #eef0f8;
    font-family: 'Fira Sans', 'DejaVu Sans', sans-serif;
  }
  .wrap {
    width: 100%;
    height: 100%;
    padding: 36px 48px 32px;
    display: flex;
    flex-direction: column;
    gap: 18px;
  }
  header {
    display: flex;
    align-items: flex-end;
    justify-content: space-between;
    border-bottom: 1px solid rgba(208, 77, 255, 0.28);
    padding-bottom: 14px;
    gap: 24px;
  }
  .title-block h1 {
    font-family: 'Fira Code', monospace;
    font-size: 34px;
    font-weight: 700;
    letter-spacing: 0.5px;
    color: #ffffff;
  }
  .title-block h1 span { color: #d04dff; }
  .subtitle {
    margin-top: 6px;
    font-size: 16px;
    color: #a9a4bd;
    letter-spacing: 0.3px;
  }
  .starter-pill {
    display: flex;
    align-items: center;
    gap: 8px;
    background: rgba(0, 255, 65, 0.08);
    border: 1px solid rgba(0, 255, 65, 0.38);
    border-radius: 12px;
    padding: 10px 16px;
    font-size: 15px;
    color: #d9ffe2;
    flex-shrink: 0;
    max-width: 820px;
    flex-wrap: wrap;
  }
  .starter-pill strong {
    color: #00ff41;
    font-family: 'Fira Code', monospace;
    font-size: 13px;
    text-transform: uppercase;
    letter-spacing: 0.8px;
  }
  .grid {
    flex: 1;
    display: grid;
    grid-template-columns: repeat(3, 1fr);
    grid-template-rows: 1fr 1fr;
    gap: 18px;
    min-height: 0;
  }
  .card {
    background: rgba(21, 16, 32, 0.88);
    border: 1px solid rgba(255, 255, 255, 0.09);
    border-radius: 16px;
    padding: 16px 20px 12px;
    display: flex;
    flex-direction: column;
    position: relative;
    box-shadow: 0 10px 28px rgba(0, 0, 0, 0.42);
    min-height: 0;
    overflow: hidden;
  }
  .card::before {
    content: "";
    position: absolute;
    top: 0; left: 20px; right: 20px;
    height: 3px;
    border-radius: 0 0 4px 4px;
    background: var(--accent);
    box-shadow: 0 0 14px var(--accent);
  }
  .c-cyan   { --accent: #00d4ff; }
  .c-pink   { --accent: #ff2d78; }
  .c-violet { --accent: #d04dff; }
  .c-green  { --accent: #00ff41; }
  .c-amber  { --accent: #ffb84d; }
  .c-ice    { --accent: #7aa2f7; }
  .card h2 {
    font-family: 'Fira Code', monospace;
    font-size: 16px;
    font-weight: 700;
    letter-spacing: 1px;
    text-transform: uppercase;
    color: var(--accent);
    margin-bottom: 8px;
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 10px;
  }
  .card h2 .tag {
    font-size: 12px;
    font-weight: 500;
    color: #9e98b8;
    letter-spacing: 0.4px;
    text-transform: none;
  }
  .rows {
    display: flex;
    flex-direction: column;
    gap: 2px;
    flex: 1;
    justify-content: space-evenly;
    min-height: 0;
  }
  .row {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 12px;
    padding: 3px 0;
    border-bottom: 1px dashed rgba(255, 255, 255, 0.06);
    min-width: 0;
  }
  .row:last-child { border-bottom: none; }
  .desc {
    font-size: 15.5px;
    color: #e6e4f2;
    line-height: 1.2;
    min-width: 0;
  }
  .keys {
    display: flex;
    align-items: center;
    gap: 5px;
    flex-shrink: 0;
  }
  kbd {
    font-family: 'Fira Code', monospace;
    font-size: 13.5px;
    font-weight: 700;
    color: #ffffff;
    background: linear-gradient(180deg, #27203a 0%, #191326 100%);
    border: 1px solid rgba(255, 255, 255, 0.22);
    border-bottom: 3px solid rgba(0, 0, 0, 0.65);
    border-radius: 7px;
    padding: 3px 8px;
    min-width: 28px;
    text-align: center;
    box-shadow: inset 0 1px 0 rgba(255,255,255,0.12);
    white-space: nowrap;
  }
  kbd.hot {
    border-color: var(--accent);
    color: var(--accent);
    box-shadow: 0 0 10px rgba(0,0,0,0.4), inset 0 0 8px rgba(255,255,255,0.06);
  }
  .sep {
    color: #777092;
    font-family: 'Fira Code', monospace;
    font-size: 13px;
  }
  footer {
    background: rgba(21, 16, 32, 0.92);
    border: 1px solid rgba(208, 77, 255, 0.32);
    border-radius: 14px;
    padding: 12px 22px;
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 18px;
    font-size: 15px;
    color: #cfcbe0;
  }
  footer .left {
    display: flex;
    align-items: center;
    gap: 12px;
    flex-wrap: wrap;
  }
  footer .badge {
    font-family: 'Fira Code', monospace;
    font-weight: 700;
    font-size: 13px;
    color: #0d0a12;
    background: #d04dff;
    padding: 4px 10px;
    border-radius: 6px;
    letter-spacing: 0.6px;
  }
  footer code {
    font-family: 'Fira Code', monospace;
    color: #00d4ff;
    background: rgba(0, 212, 255, 0.1);
    padding: 2px 7px;
    border-radius: 5px;
    font-size: 14px;
  }
  footer .right {
    font-family: 'Fira Code', monospace;
    font-size: 13.5px;
    color: #9e98b8;
    text-align: right;
  }
  .dense .desc { font-size: 14.5px; }
  .dense kbd { font-size: 12.5px; padding: 2px 7px; }
  .dense .row { padding: 2px 0; }
"""

SEPS = {"/", "+", "·", "→"}


def esc(s: object) -> str:
    return html.escape(str(s), quote=True)


def render_keys(keys, hot) -> str:
    hotset = set(hot or [])
    parts = []
    for token in keys:
        if token in SEPS:
            parts.append(f'<span class="sep">{esc(token)}</span>')
        else:
            cls = "hot" if token in hotset or hot is True else ""
            parts.append(f'<kbd class="{cls}">{esc(token)}</kbd>' if cls else f"<kbd>{esc(token)}</kbd>")
    return '<span class="keys">' + "".join(parts) + "</span>"


def render_starter(starter) -> str:
    if not starter:
        return ""
    label = starter.get("label", "Empieza con estas:")
    bits = [f"<strong>{esc(label)}</strong>"]
    for token in starter.get("keys", []):
        if token in SEPS:
            bits.append(f'<span class="sep">{esc(token)}</span>')
        else:
            bits.append(f"<kbd>{esc(token)}</kbd>")
    return '<div class="starter-pill">' + " ".join(bits) + "</div>"


def sheet_html(sheet: dict) -> str:
    cards = []
    dense = any(len(c.get("rows", [])) >= 8 for c in sheet.get("cards", []))
    for card in sheet.get("cards", []):
        accent = ACCENTS.get(card.get("accent", "cyan"), "c-cyan")
        rows = []
        for row in card.get("rows", []):
            rows.append(
                '<div class="row"><span class="desc">'
                + esc(row["desc"])
                + "</span>"
                + render_keys(row.get("keys", []), row.get("hot"))
                + "</div>"
            )
        cards.append(
            f'<section class="card {accent}">'
            f'<h2>{esc(card["title"])} <span class="tag">{esc(card.get("tag", ""))}</span></h2>'
            f'<div class="rows">{"".join(rows)}</div></section>'
        )
    footer = sheet.get("footer", {})
    left = footer.get("left_html") or esc(footer.get("left", ""))
    right = footer.get("right", "")
    badge = footer.get("badge", "")
    badge_html = f'<span class="badge">{esc(badge)}</span>' if badge else ""
    body_cls = "dense" if dense else ""
    return f"""<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="utf-8" />
<style>{CSS}</style>
</head>
<body class="{body_cls}">
  <div class="wrap">
    <header>
      <div class="title-block">
        <h1>{esc(sheet.get("title", sheet["id"].upper()))} <span>//</span> {esc(sheet.get("title_tail", "CHEATSHEET"))}</h1>
        <div class="subtitle">{esc(sheet.get("subtitle", ""))}</div>
      </div>
      {render_starter(sheet.get("starter"))}
    </header>
    <div class="grid">
      {"".join(cards)}
    </div>
    <footer>
      <div class="left">{badge_html}{left}</div>
      <div class="right">{esc(right)}</div>
    </footer>
  </div>
</body>
</html>
"""


def chrome() -> str:
    for name in ("/usr/bin/google-chrome", "google-chrome", "chromium", "chromium-browser"):
        path = name if name.startswith("/") and Path(name).exists() else shutil.which(name)
        if path:
            return path
    raise SystemExit("no chrome/chromium found")


def render_one(sheet_path: Path, html_dir: Path, image_dir: Path) -> Path:
    sheet = json.loads(sheet_path.read_text(encoding="utf-8"))
    sid = sheet["id"]
    html_dir.mkdir(parents=True, exist_ok=True)
    image_dir.mkdir(parents=True, exist_ok=True)
    html_path = html_dir / f"{sid}.html"
    png_path = image_dir / f"{sid}.png"
    html_path.write_text(sheet_html(sheet), encoding="utf-8")
    cmd = [
        chrome(),
        "--headless=new",
        "--disable-gpu",
        "--no-sandbox",
        "--hide-scrollbars",
        "--window-size=1920,1080",
        f"--screenshot={png_path}",
        html_path.resolve().as_uri(),
    ]
    subprocess.run(cmd, check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    return png_path


def main(argv: list[str]) -> int:
    root = Path(argv[1]) if len(argv) > 1 else Path(__file__).resolve().parent
    sheets = root / "sheets"
    html_dir = root / "html"
    image_dir = root / "images"
    only = set(argv[2:])
    paths = sorted(sheets.glob("*.json"))
    if not paths:
        print(f"no sheets in {sheets}", file=sys.stderr)
        return 1
    for path in paths:
        if only and path.stem not in only:
            continue
        out = render_one(path, html_dir, image_dir)
        print(out)
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv))
