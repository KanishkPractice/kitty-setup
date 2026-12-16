#!/usr/bin/env python3
"""Format active MPRIS media metadata padded to exact terminal display columns."""

import json
import subprocess
import sys
import unicodedata


def _busctl_json(player: str, iface: str, prop: str):
    out = subprocess.check_output(
        ["busctl", "--user", "--json=short", "get-property", player, "/org/mpris/MediaPlayer2", iface, prop],
        stderr=subprocess.DEVNULL,
        text=True,
    )
    return json.loads(out).get("data")


def _display_width(chars: list[str], idx: int) -> int:
    ch = chars[idx]
    if unicodedata.combining(ch) or unicodedata.category(ch) in ("Cf", "Mn", "Me"):
        return 0
    if idx + 1 < len(chars) and chars[idx + 1] == "\ufe0f":
        return 2
    if unicodedata.east_asian_width(ch) in ("W", "F") or ord(ch) >= 0x1F000:
        return 2
    return 1


def fit(text: str, width: int) -> str:
    chars = list(text.replace("\n", " ").strip())
    out = []
    col = 0
    for i, ch in enumerate(chars):
        w = _display_width(chars, i)
        if col + w > width:
            break
        out.append(ch)
        col += w
    return "".join(out) + " " * (width - col)


def main() -> int:
    compact = "--compact" in sys.argv
    try:
        listing = subprocess.check_output(
            ["busctl", "--user", "list", "--no-legend"],
            stderr=subprocess.DEVNULL,
            text=True,
        )
    except Exception:
        return 1

    players = [line.split()[0] for line in listing.splitlines() if "org.mpris.MediaPlayer2." in line]
    for player in players:
        try:
            meta = _busctl_json(player, "org.mpris.MediaPlayer2.Player", "Metadata") or {}
            title = (meta.get("xesam:title") or {}).get("data") or ""
            if not title:
                continue
            artist_val = (meta.get("xesam:artist") or {}).get("data") or []
            artist = artist_val[0] if isinstance(artist_val, list) and artist_val else str(artist_val or "")
            try:
                identity = str(_busctl_json(player, "org.mpris.MediaPlayer2", "Identity") or "")
            except Exception:
                identity = player.split(".")[3]

            if compact:
                print(f"{fit(title, 32)}  {fit(identity, 20)}\x1b[0m")
            else:
                print(f"{fit(title, 42)}  {fit(artist, 27)}  {fit(identity, 17)}\x1b[0m")
            return 0
        except Exception:
            continue
    return 1


if __name__ == "__main__":
    raise SystemExit(main())
