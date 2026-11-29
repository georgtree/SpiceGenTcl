"""Download pinned vendor installers; a changed upstream file requires review."""
import hashlib
import json
from pathlib import Path
import sys
from urllib.request import urlopen

name = sys.argv[1]
entry = json.loads(Path('.github/scripts/simulators.json').read_text())[name]
output = Path(sys.argv[2])
output.parent.mkdir(parents=True, exist_ok=True)
with urlopen(entry.get('url', entry.get('windows_url')), timeout=120) as response:
    data = response.read()
if hashlib.sha256(data).hexdigest() != entry['sha256']:
    raise SystemExit(f'{name} installer checksum changed; review and update simulators.json')
output.write_bytes(data)
