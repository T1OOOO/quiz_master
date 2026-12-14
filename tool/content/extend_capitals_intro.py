"""Broaden the visible introductory capitals pack from the reviewed world bank.

The pack keeps its useful contrast between capitals and famous non-capitals,
while adding country-capital pairs that are absent from the original 20.
"""
from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
TARGET = ROOT / "quizzes/Preparation/prep_capitals_1.json"
WORLD = ROOT / "quizzes/Preparation/prep_capitals_world.json"


def write_json(path: Path, value: object) -> None:
    with path.open("w", encoding="utf-8", newline="\n") as output:
        output.write(json.dumps(value, ensure_ascii=False, indent=2) + "\n")


def main() -> None:
    target = json.loads(TARGET.read_text(encoding="utf-8"))
    world = json.loads(WORLD.read_text(encoding="utf-8"))
    original = [row for row in target["questions"] if not row["id"].startswith("capitals-intro-world-")]
    used_answers = {row["options"][row["correct_answer"]] for row in original}
    additions = []
    for row in world["questions"]:
        answer = row["options"][row["correct_answer"]]
        if answer in used_answers:
            continue
        clone = {key: value for key, value in row.items()}
        clone["id"] = f"capitals-intro-world-{len(additions) + 1:02d}"
        clone["difficulty"] = 3 if len(additions) < 12 else 4
        additions.append(clone)
        used_answers.add(answer)
        if len(additions) == 30:
            break
    assert len(additions) == 30
    target["questions"] = original + additions
    target["description"] = "Пятьдесят столичных пар: узнаваемые города, столицы и частые путаницы."
    assert len(target["questions"]) == 50
    write_json(TARGET, target)


if __name__ == "__main__":
    main()
