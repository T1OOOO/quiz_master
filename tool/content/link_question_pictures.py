"""Give study questions a licensed picture from the guide photo packs.

question_cards.json maps a question id to a guide card ("slug/English name").
Run after the guide packs change: offsets are copied into question-art.json.
"""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
ASSETS = ROOT / 'next/apps/quiz_app/assets'


def main():
    cards = json.loads((Path(__file__).parent / 'question_cards.json').read_text('utf8'))
    photos = json.loads((ASSETS / 'quizipedia/guide-photos.json').read_text('utf8'))
    path = ASSETS / 'study/question-art.json'
    art = json.loads(path.read_text('utf8'))
    for question, card in cards.items():
        photo = photos[card]
        if art['questions'][question][0] not in ('scene', 'picture'):
            raise ValueError(f'{question} already has its own illustration')
        if photo.get('ai') and not photo.get('drawn'):
            raise ValueError(f'{card}: an AI picture needs a label')
        row = ['picture', photo['asset'], str(photo['offset']), str(photo['size'])]
        if 'source' in photo:
            row += [photo['author'], photo['license'], photo['licenseUrl'], photo['source']]
        art['questions'][question] = row
    path.write_text(json.dumps(art, ensure_ascii=False, indent=1) + '\n', 'utf8')
    print(f'{len(cards)} questions linked')


if __name__ == '__main__':
    main()
