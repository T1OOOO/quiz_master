"""Extend three visible catalog topics from maintained, source-linked data.

History prompts use the map's curated event records and their source URLs.
Painting prompts use the existing museum-linked artTest bank.  The raw sources
keep explanations, so the classic reveal remains a compact learning card.
"""
from __future__ import annotations

import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
FLAGS = ROOT / "quizzes/Preparation/GeographyRegions/prep_flags_americas.json"
HISTORY = ROOT / "quizzes/Preparation/prep_history_events.json"
PAINTINGS = ROOT / "quizzes/Preparation/prep_wave20_paintings.json"
EVENTS = ROOT / "next/apps/quiz_app/assets/quizipedia/map_v2/history_events.json"
ART_TESTS = ROOT / "next/apps/quiz_app/assets/quizipedia/culture_tests.json"

FLAG_ROWS = [
    ("Кленовый лист", ["Кленовый лист", "Солнце с лицом", "Чёрный трезубец", "Белая звезда"], 0),
    ("Жёлтый ромб с синим кругом", ["Жёлтый ромб с синим кругом", "Белый крест", "Красный кленовый лист", "Чёрный треугольник"], 0),
    ("Жёлтое солнце над синим и белым", ["Жёлтое солнце над синим и белым", "Белый кленовый лист", "Синий скандинавский крест", "Зелёный кедр"], 0),
    ("Золотое солнце на светло-голубой и белой полосах", ["Золотое солнце на светло-голубой и белой полосах", "Белая звезда в синем квадрате", "Чёрный трезубец", "Попугай в круге"], 0),
    ("Чёрный трезубец", ["Чёрный трезубец", "Белый кленовый лист", "Золотая птица", "Синий крест"], 0),
    ("Герб в жёлтой полосе красно-жёлто-зелёного флага", ["Герб в жёлтой полосе красно-жёлто-зелёного флага", "Белая звезда в красном треугольнике", "Кленовый лист", "Солнце с лицом"], 0),
    ("Чёрный треугольник у древка", ["Чёрный треугольник у древка", "Красный крест", "Синий круг", "Жёлтый ромб"], 0),
    ("Белый круглый герб на синем поле", ["Белый круглый герб на синем поле", "Жёлтый трезубец", "Красный кленовый лист", "Зелёный кедр"], 0),
    ("Белая звезда в синем квадрате", ["Белая звезда в синем квадрате", "Белый крест на красном", "Солнце с лицом", "Чёрный трезубец"], 0),
    ("Широкая жёлтая верхняя полоса", ["Широкая жёлтая верхняя полоса", "Широкая красная средняя полоса", "Белая диагональ", "Чёрный клин"], 0),
    ("Широкая красная средняя полоса", ["Широкая красная средняя полоса", "Жёлтый ромб", "Синий скандинавский крест", "Зелёный круг"], 0),
    ("Красный треугольник с белой звездой", ["Красный треугольник с белой звездой", "Чёрный трезубец", "Белый кленовый лист", "Золотое солнце"], 0),
    ("Попугай в красном круге", ["Попугай в красном круге", "Белая звезда в синем квадрате", "Кленовый лист", "Жёлтый ромб"], 0),
    ("Белый крест, разделяющий синие и красные четверти", ["Белый крест, разделяющий синие и красные четверти", "Жёлтый крест на синем", "Чёрный клин", "Зелёный кедр"], 0),
    ("Герб в центре жёлто-сине-красных полос", ["Герб в центре жёлто-сине-красных полос", "Чёрный трезубец", "Белая звезда", "Солнце с лицом"], 0),
]


def write_json(path: Path, value: object) -> None:
    with path.open("w", encoding="utf-8", newline="\n") as output:
        output.write(json.dumps(value, ensure_ascii=False, indent=2) + "\n")


def rotate(options: list[str], index: int) -> tuple[list[str], int]:
    shift = index % len(options)
    rotated = options[-shift:] + options[:-shift] if shift else options
    return rotated, rotated.index(options[0])


def extend_flags() -> None:
    data = json.loads(FLAGS.read_text(encoding="utf-8"))
    originals = [row for row in data["questions"] if not row["id"].startswith("flags-americas-feature-")]
    known = {row["id"] for row in data["questions"]}
    for index, (feature, options, _) in enumerate(FLAG_ROWS):
        question_id = f"flags-americas-feature-{index + 1:02d}"
        if question_id in known:
            continue
        choices, correct = rotate(options, index + 1)
        country = originals[index]["options"][originals[index]["correct_answer"]]
        data["questions"].append({"id": question_id, "type": "choice", "difficulty": 3 + index % 2, "text": "Какой отличительный признак виден на этом флаге?", "options": choices, "correct_answer": correct, "explanation": f"Это флаг страны «{country}»: его легко узнать по признаку «{feature.lower()}». Так тренировка учит видеть символ, а не только запоминать ответ по силуэту.", "media": originals[index]["media"]})
    assert len(data["questions"]) == 50
    data["description"] = "Региональная тренировка флагов: узнавание стран и чтение заметных символов."
    write_json(FLAGS, data)


def extend_history() -> None:
    data = json.loads(HISTORY.read_text(encoding="utf-8"))
    original = [row for row in data["questions"] if not row["id"].startswith("history-map-")]
    data["questions"] = original
    used_years = {int(value) for row in original for value in re.findall(r"(?<!\d)(\d{4})(?!\d)", row["text"] + row.get("explanation", ""))}
    records = json.loads(EVENTS.read_text(encoding="utf-8"))["records"]
    allowed = ("unesco.org", "un.org", "nasa.gov", "loc.gov", "archives.gov", "si.edu", "metmuseum.org")
    chosen = []
    for record in records:
        year = record.get("start")
        source = record.get("source_url", "")
        if record.get("kind") != "event" or year != record.get("end") or not (1500 <= year <= 2020):
            continue
        if year in used_years or not source or not any(domain in source for domain in allowed):
            continue
        if any(item["start"] == year for item in chosen):
            continue
        chosen.append(record)
        if len(chosen) == 30:
            break
    assert len(chosen) == 30, len(chosen)
    known = {row["id"] for row in data["questions"]}
    years = [record["start"] for record in chosen]
    for index, record in enumerate(chosen):
        question_id = f"history-map-{index + 1:02d}"
        if question_id in known:
            continue
        values = [record["start"], years[(index + 7) % 30], years[(index + 14) % 30], years[(index + 21) % 30]]
        options, correct = rotate([str(value) for value in values], index + 1)
        place = record.get("place_ru")
        location = f" в «{place}»" if place else ""
        source = record["source_url"]
        data["questions"].append({"id": question_id, "type": "choice", "difficulty": 4 + index % 3, "text": f"В каком году произошло событие «{record['title_ru']}»{location}?", "options": options, "correct_answer": correct, "explanation": f"{record['summary_ru']} Источник для проверки: {source}"})
    assert len(data["questions"]) == 50
    data["description"] = "Пятьдесят датированных событий из истории, науки и общественной жизни с первичными и музейными источниками."
    write_json(HISTORY, data)


def extend_paintings() -> None:
    data = json.loads(PAINTINGS.read_text(encoding="utf-8"))
    original = [row for row in data["questions"] if not row["id"].startswith("paintings-arttest-")]
    data["questions"] = original
    bank = json.loads(ART_TESTS.read_text(encoding="utf-8"))["artTest"]
    known_stems = {row["text"] for row in original}
    chosen = [row for row in bank if row[0] not in known_stems][:30]
    assert len(chosen) == 30, len(chosen)
    known = {row["id"] for row in data["questions"]}
    for index, (stem, options, explanation, source) in enumerate(chosen, start=1):
        question_id = f"paintings-arttest-{index:02d}"
        if question_id in known:
            continue
        choices, correct = rotate(list(options), index)
        data["questions"].append({"id": question_id, "type": "choice", "difficulty": 3 + index % 4, "text": stem, "options": choices, "correct_answer": correct, "explanation": f"{explanation} Источник музея: {source}"})
    assert len(data["questions"]) == 50
    data["description"] = "Пятьдесят вопросов о знаменитых полотнах, деталях композиции, техниках и музейном контексте."
    write_json(PAINTINGS, data)


if __name__ == "__main__":
    extend_flags()
    extend_history()
    extend_paintings()
