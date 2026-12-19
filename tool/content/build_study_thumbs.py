"""Bundle scaled previews so scrolling through the library needs no per-row network fetch."""
from io import BytesIO
import json
from pathlib import Path
import re

from PIL import Image, ImageOps

app = Path(__file__).resolve().parents[2] / 'next/apps/quiz_app'
assets = app / 'assets'
catalog = json.loads((assets / 'study/catalog.json').read_text('utf8'))
paths = sorted({m.group(1) for row in catalog['modules']
                if (m := re.search(r'!\[[^\]]*\]\(resource:(assets/(?:study|quizipedia)/[\w./-]+\.(?:webp|png|jpe?g))\)', row['article_markdown']))})
data = bytearray()
index = {}
for name in paths:
    with Image.open(app / name) as source:
        im = ImageOps.exif_transpose(source)
        im.thumbnail((240, 240))
        stream = BytesIO()
        im.save(stream, 'WEBP', quality=77, method=3)
        raw = stream.getvalue()
    index[name] = [len(data), len(raw)]
    data.extend(raw)
directory = assets / 'quizipedia'
(directory / 'study-thumbs.bin').write_bytes(data)
(directory / 'study-thumbs.json').write_text(json.dumps(index, indent=2)+'\n', 'utf8', newline='\n')
print(len(index), 'images,', len(data), 'bytes')
