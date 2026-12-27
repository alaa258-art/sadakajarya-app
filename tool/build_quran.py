import json, hashlib, sys

SRC = 'assets/quran/source/quran-uthmani.txt'
OUT = 'assets/quran/hafs'

ayahs = []
with open(SRC, encoding='utf-8-sig') as f:
    for n, line in enumerate(f, 1):
        line = line.rstrip('\r\n')
        if not line.strip() or line.startswith('#'):
            continue
        parts = line.split('|', 2)
        if len(parts) != 3:
            sys.exit(f'خطأ: سطر غير صالح رقم {n}')
        s, a, t = parts
        ayahs.append({'surah': int(s), 'ayah': int(a), 'text': t})

if len(ayahs) != 6236:
    sys.exit(f'خطأ: عدد الآيات {len(ayahs)} والمطلوب 6236')

surahs = sorted({x['surah'] for x in ayahs})
if surahs != list(range(1, 115)):
    sys.exit('خطأ: عدد السور ليس 114')

for s in surahs:
    nums = [x['ayah'] for x in ayahs if x['surah'] == s]
    if nums != list(range(1, len(nums) + 1)):
        sys.exit(f'خطأ: ترتيب الآيات غير متصل في السورة {s}')

sums = {}
for s in surahs:
    text = '|'.join(x['text'] for x in ayahs if x['surah'] == s)
    sums[str(s)] = hashlib.sha256(text.encode('utf-8')).hexdigest()

total = hashlib.sha256('\n'.join(x['text'] for x in ayahs).encode('utf-8')).hexdigest()
sums['total'] = total

with open(f'{OUT}/ayahs.json', 'w', encoding='utf-8') as f:
    json.dump(ayahs, f, ensure_ascii=False, separators=(',', ':'))
with open(f'{OUT}/checksums.json', 'w', encoding='utf-8') as f:
    json.dump(sums, f, ensure_ascii=False, indent=2)

print('تم التحويل بنجاح')
print('عدد السور:', len(surahs))
print('عدد الآيات:', len(ayahs))
print('البصمة الكاملة:', total)
