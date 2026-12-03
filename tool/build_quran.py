import hashlib
import json
import os
import sys

SRC = 'assets/quran/source/quran-uthmani.txt'
OUT_DIR = 'assets/quran/hafs'
REF_HASH = '32cc746d817cad9fd4366c7597bfceb177e7649233616c0a80309074b2eb99ee'

if not os.path.exists(SRC):
    sys.exit('لم يُعثر على الملف المصدر: ' + SRC)

raw = open(SRC, 'rb').read()
file_hash = hashlib.sha256(raw).hexdigest()
print('بصمة الملف المصدر:', file_hash)

if file_hash != REF_HASH:
    print('البصمة المحسوبة:', file_hash)
    print('البصمة المرجعية:', REF_HASH)
    sys.exit(
        'خطأ: ملف القرآن لا يطابق النسخة المرجعية. '
        'أُوقف التحويل لحماية النص من أي تغيير.'
    )

ayahs = []
for line in raw.decode('utf-8-sig').splitlines():
    line = line.strip()
    if not line or line.startswith('#'):
        continue
    parts = line.split('|')
    if len(parts) < 3:
        continue
    ayahs.append({
        'surah': int(parts[0]),
        'ayah': int(parts[1]),
        'text': '|'.join(parts[2:]).strip(),
    })

surahs = sorted({a['surah'] for a in ayahs})

if len(ayahs) != 6236:
    sys.exit('خطأ: عدد الآيات %d والمطلوب 6236' % len(ayahs))
if len(surahs) != 114:
    sys.exit('خطأ: عدد السور %d والمطلوب 114' % len(surahs))

checksums = {'source_file_sha256': file_hash, 'total': file_hash}
for s in surahs:
    joined = '|'.join(a['text'] for a in ayahs if a['surah'] == s)
    checksums[str(s)] = hashlib.sha256(joined.encode('utf-8')).hexdigest()

os.makedirs(OUT_DIR, exist_ok=True)

with open(os.path.join(OUT_DIR, 'ayahs.json'), 'w', encoding='utf-8') as f:
    json.dump(ayahs, f, ensure_ascii=False, separators=(',', ':'))

with open(os.path.join(OUT_DIR, 'checksums.json'), 'w', encoding='utf-8') as f:
    json.dump(checksums, f, ensure_ascii=False, indent=1)

print('تم التحويل بنجاح')
print('عدد الآيات:', len(ayahs))
print('عدد السور:', len(surahs))
