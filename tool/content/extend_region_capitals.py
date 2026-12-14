"""Add reverse capital-country challenges to the visible regional geography packs.

The first form asks for a capital from a country.  The second form asks for the
country from the capital, which tests the same verified regional data from the
opposite direction without adding invented countries or unsafe map claims.
"""
from __future__ import annotations

import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
FILES = {
    "americas": (ROOT / "quizzes/Preparation/GeographyRegions/prep_capitals_americas.json", 15),
    "europe": (ROOT / "quizzes/Preparation/GeographyRegions/prep_capitals_europe.json", 5),
}

COUNTRY = re.compile(r"государства «([^»]+)»")
SPECIAL_COUNTRIES = {
    "capitals-americas-capw-99654c5ca385": "Боливия",
    "capitals-europe-capw-bd7de16c1e75": "Швейцария",
    "capitals-europe-capw-e63b5ada2649": "Нидерланды",
    "capitals-europe-capw-2da190108433": "Святой Престол",
}


def write_json(path: Path, value: object) -> None:
    with path.open("w", encoding="utf-8", newline="\n") as output:
        output.write(json.dumps(value, ensure_ascii=False, indent=2) + "\n")


def main() -> None:
    for region, (path, additions) in FILES.items():
        data = json.loads(path.read_text(encoding="utf-8"))
        original = [row for row in data["questions"] if "-reverse-" not in row["id"]]
        countries = []
        for row in original:
            match = COUNTRY.search(row["text"])
            country = match.group(1) if match else SPECIAL_COUNTRIES.get(row["id"])
            assert country, row["id"]
            countries.append(country)
        assert len(countries) == len(original), region
        known = {row["id"] for row in data["questions"]}
        for index, row in enumerate(original[:additions], start=1):
            match = COUNTRY.search(row["text"])
            country = match.group(1) if match else SPECIAL_COUNTRIES.get(row["id"])
            assert country
            capital = row["options"][row["correct_answer"]]
            question_id = f"capitals-{region}-reverse-{index:02d}"
            if question_id in known:
                continue
            wrong = []
            for offset in range(1, len(countries) + 1):
                candidate = countries[(index + offset) % len(countries)]
                if candidate != country and candidate not in wrong:
                    wrong.append(candidate)
                if len(wrong) == 3:
                    break
            options = [country, *wrong]
            # Rotate answer positions so the new items do not teach position.
            shift = index % 4
            options = options[-shift:] + options[:-shift] if shift else options
            correct = options.index(country)
            data["questions"].append(
                {
                    "id": question_id,
                    "type": "choice",
                    "difficulty": 5,
                    "text": f"Столицей какого государства является «{capital}»?",
                    "options": options,
                    "correct_answer": correct,
                    "explanation": f"«{capital}» — столица государства «{country}». В этой тренировке полезно узнавать пару и от страны к столице, и в обратном направлении.",
                }
            )
        assert len(data["questions"]) == 50, (region, len(data["questions"]))
        data["description"] = "Региональная тренировка столиц с вопросами в обоих направлениях: страна → столица и столица → страна."
        write_json(path, data)


if __name__ == "__main__":
    main()
