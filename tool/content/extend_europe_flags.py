"""Add five symbol-reading prompts to the visible European flags pack."""
from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
TARGET = ROOT / "quizzes/Preparation/GeographyRegions/prep_flags_europe.json"

ROWS = [
    ("flags-europe-feature-01", "Какой знак является главным элементом этого флага?", ["Скандинавский крест", "Пятиконечная звезда", "Кленовый лист", "Полумесяц"], 0, "На флаге Швеции изображён жёлтый скандинавский крест, смещённый к древку. Такой крест объединяет ряд североевропейских флагов, но цвета у стран различаются."),
    ("flags-europe-feature-02", "Какая деталь отличает крест на этом флаге от простого белого креста Дании?", ["Синяя внутренняя полоса", "Зелёная звезда", "Золотой герб", "Чёрный треугольник"], 0, "У Норвегии синий крест обрамлён белым на красном поле. У Дании остаётся только белый крест на красном поле."),
    ("flags-europe-feature-03", "Какое сочетание поля и креста показано на этом флаге?", ["Белое поле и тёмно-синий крест", "Синее поле и жёлтый крест", "Красное поле и белый крест", "Зелёное поле и белая звезда"], 0, "Флаг Финляндии — белое полотнище с тёмно-синим скандинавским крестом. Это помогает отличать его от других северных флагов."),
    ("flags-europe-feature-04", "Какого цвета крест на этом красном флаге?", ["Белого", "Синего с белой окантовкой", "Жёлтого", "Зелёного"], 0, "У Дании на красном поле расположен белый скандинавский крест. У норвежского флага внутри белого креста есть синяя полоса."),
    ("flags-europe-feature-05", "Какая цветовая последовательность образует крест на этом синем поле?", ["Белая окантовка с красной внутренней полосой", "Жёлтая полоса без окантовки", "Белый крест без другого цвета", "Чёрный крест с золотой рамкой"], 0, "На флаге Исландии красная внутренняя полоса проходит внутри белого скандинавского креста на синем поле. По цветам он отличается от Норвегии и Финляндии."),
]

def write_json(path: Path, value: object) -> None:
    with path.open("w", encoding="utf-8", newline="\n") as output:
        output.write(json.dumps(value, ensure_ascii=False, indent=2) + "\n")

def main() -> None:
    data = json.loads(TARGET.read_text(encoding="utf-8"))
    originals = [q for q in data["questions"] if not q["id"].startswith("flags-europe-feature-")]
    known = {q["id"] for q in data["questions"]}
    for index, (qid, text, options, correct, explanation) in enumerate(ROWS):
        if qid not in known:
            data["questions"].append({"id": qid, "type": "choice", "difficulty": 3 + index % 2, "text": text, "options": options, "correct_answer": correct, "explanation": explanation, "media": originals[index]["media"]})
    assert len(data["questions"]) == 50, len(data["questions"])
    data["description"] = "Региональная тренировка флагов: узнавание страны и чтение важных символов."
    write_json(TARGET, data)

if __name__ == "__main__":
    main()
