"""Give study questions a licensed picture from the guide photo packs.

question_cards.json maps a question id to a guide card ("slug/English name")
or to a complete picture row: a pack or atlas image with author, licence,
licence URL and source.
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
        now = art['questions'][question]
        # A two-part photo row belongs to a question written around it.
        if now[0] not in ('scene', 'picture') and not (now[0] == 'photo' and len(now) == 6):
            raise ValueError(f'{question} already has its own illustration')
        if isinstance(card, list):
            if card[0] not in ('photo', 'picture') or not (ASSETS.parent / card[1]).is_file():
                raise ValueError(f'{question}: no picture {card[1]}')
            art['questions'][question] = card
            continue
        photo = photos[card]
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
