"""Run from the repository root. Prints a key-free report on the playable bank."""
import collections
import json
from pathlib import Path
import re
import subprocess


def read(path):
    return json.loads(Path(path).read_text(encoding="utf-8-sig"))


def normalized(text):
    return re.sub(r"[^\w]+", " ", text.casefold().replace("ё", "е")).strip()


def inspect(question):
    stem, options = question["text"], question["options"]
    key = question["correct_answer"]
    if type(key) is not int or not 0 <= key < len(options):
        yield "key_out_of_bounds"
    if len({normalized(o) for o in options}) != len(options):
        yield "duplicate_options"
    if any(not o.strip() for o in options):
        yield "empty_option"
    if not re.search("[а-яё]", stem, re.I) and len(re.findall("[a-z]", stem, re.I)) >= 10:
        yield "check_language"
    if re.search(r"[а-яё][a-z]|[a-z][а-яё]", " ".join([stem, *options]), re.I):
        yield "mixed_alphabets"
    if re.search("пропорц|соотношен", stem, re.I) and all(o.strip().isdigit() for o in options):
        yield "ratio_as_number"
    if any(re.search("обманка|дистрактор|неправильный вариант|верный вариант|заглушка", o, re.I) for o in options):
        yield "editorial_note_in_option"
    if any(len(o) > 5 and re.search(r"(?<!\w)" + re.escape(o) + r"(?!\w)", stem, re.I) for o in options):
        yield "option_in_stem"


def main():
    corpus = json.loads(subprocess.check_output([
        "go", "run", "./next/server/cmd/quizctl", "audit",
        "--in", "quizzes", "--taxonomy", "metadata/tags.v1.json",
    ]))
    catalog = read("next/apps/quiz_app/assets/catalog.json")
    expected = {p["quiz_id"]: p["questions_count"] for p in catalog}
    seen = set()
    packs = set()
    sizes = collections.Counter()
    flags = collections.defaultdict(list)
    for pack in corpus["packs"]:
        pid = pack.get("canonical_id")
        if pid not in expected:
            continue
        questions = read(pack["path"])["questions"]
        if pid in packs or len(questions) != expected[pid]:
            raise ValueError(f"Catalog mismatch in {pid}")
        packs.add(pid)
        for q in questions:
            ref = f"{pid}/{q['id']}"
            if ref in seen:
                raise ValueError(f"Repeated question id {ref}")
            seen.add(ref)
            sizes[len(q["options"])] += 1
            for reason in inspect(q):
                flags[reason].append(ref)
    if packs != set(expected) or len(catalog) != len(expected):
        raise ValueError("Incomplete catalog")
    print(json.dumps(dict(packs=len(packs), questions=len(seen), choices=sizes,
                          review=flags), indent=2, ensure_ascii=True))


if __name__ == "__main__":
    main()
