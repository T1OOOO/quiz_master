"""Build source-linked painter dossiers for the painting study cards.

The generated JSON deliberately keeps source facts separate from prose.  It
stores an attributed encyclopaedia summary, a remote Commons thumbnail and
the works already present in Quiz Master.  Review every generated profile
before shipping a regenerated file.
"""

from __future__ import annotations

import json
import time
import urllib.request
from collections import defaultdict
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
PAINTINGS = ROOT / "assets/quizipedia/picture_paintings.json"
OUTPUT = ROOT / "assets/quizipedia/painter_profiles.json"
USER_AGENT = "QuizMasterContent/1.0 (educational media verification)"
# PageImages can choose one of an artist's paintings instead of a likeness.
# Keep a portrait only after its Commons filename identifies it as the artist.
VERIFIED_PORTRAIT_MARKERS = {
    "Titian": "Self-portrait",
    "Thomas Cole": "Thomas_Cole_1845",
    "William Merritt Chase": "William_Merritt_Chase.jpg",
}


def request_json(url: str) -> dict:
    request = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
    with urllib.request.urlopen(request, timeout=40) as response:
        return json.load(response)


def summary(name: str, locale: str) -> dict:
    """Return an attributed lead summary and lead image from MediaWiki.

    The Action API is used instead of the REST endpoint because it is more
    suitable for a finite content build and returns an explicit page title.
    """
    params = urllib.parse.urlencode(
        {
            "action": "query",
            "prop": "extracts|pageimages",
            "exintro": 1,
            "explaintext": 1,
            "pithumbsize": 480,
            "titles": name,
            "format": "json",
            "origin": "*",
        }
    )
    # The mobile endpoint has its own modest build quota; pause between calls
    # so the generator remains a polite one-off content tool.
    data = request_json(f"https://{locale}.m.wikipedia.org/w/api.php?{params}")
    pages = data.get("query", {}).get("pages", {})
    return next(iter(pages.values()), {})


def complete_sentences(text: str, limit: int = 560) -> str:
    """Never ship a clipped fragment as a biography excerpt."""
    compact = " ".join(text.split())
    if len(compact) <= limit:
        return compact
    cut = compact.rfind(". ", 0, limit)
    return compact[: cut + 1] if cut > 80 else compact


def main() -> None:
    paintings = json.loads(PAINTINGS.read_text(encoding="utf-8"))
    existing = (
        {
            row.get("artist_en", ""): row
            for row in json.loads(OUTPUT.read_text(encoding="utf-8"))
        }
        if OUTPUT.exists()
        else {}
    )
    grouped: dict[tuple[str, str], list[dict]] = defaultdict(list)
    for painting in paintings:
        artist_en = painting["artist_en"]
        # Copies and anonymous attributions are useful artworks, but are not
        # reliable artist identities for an automatic person profile.
        if artist_en.lower().startswith(("after ", "follower of ")):
            continue
        grouped[(painting["artist"], artist_en)].append(painting)

    profiles = []
    for (artist_ru, artist_en), works in sorted(grouped.items()):
        try:
            english = summary(artist_en, "en")
            time.sleep(0.35)
            russian = summary(artist_ru, "ru")
            time.sleep(0.35)
        except Exception as error:  # A missing profile still has the museum card.
            print(f"skipped {artist_en}: {error}")
            if artist_en in existing:
                profiles.append(existing[artist_en])
            continue
        if english.get("missing") or not english.get("extract"):
            print(f"skipped {artist_en}: no English biographical page")
            if artist_en in existing:
                profiles.append(existing[artist_en])
            continue
        title = english["title"].replace(" ", "_")
        page = f"https://en.wikipedia.org/wiki/{urllib.parse.quote(title)}"
        candidate_portrait = english.get("thumbnail", {}).get("source", "")
        marker = VERIFIED_PORTRAIT_MARKERS.get(artist_en, "")
        profiles.append(
            {
                "artist_ru": artist_ru,
                "artist_en": artist_en,
                "name_ru": russian.get("title", artist_ru),
                "name_en": english.get("title", artist_en),
                "bio_ru": complete_sentences(russian.get("extract", "")),
                "bio_en": complete_sentences(english["extract"]),
                "portrait_url": candidate_portrait
                if marker and marker in candidate_portrait
                else "",
                "source": page,
                "source_label": "Wikipedia (CC BY-SA 4.0)",
                "works": [
                    {
                        "title_ru": work["name"],
                        "title_en": work["name_en"],
                        "date": work["date"],
                        "source": work["source"],
                        "asset": work["asset"],
                    }
                    for work in works
                ],
            }
        )
    OUTPUT.write_text(
        json.dumps(profiles, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )
    print(f"wrote {len(profiles)} profiles")


if __name__ == "__main__":
    main()
