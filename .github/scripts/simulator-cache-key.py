"""Cache native simulator installations by compiler, libraries and runner image."""
import hashlib
import json
import os
from pathlib import Path
import subprocess

def output(*args):
    return subprocess.check_output(args, text=True).strip()
inputs = {k: os.environ[k] for k in ('ImageOS', 'ImageVersion', 'RUNNER_ARCH')}
inputs['prefix'] = str(Path('_ci').resolve())
inputs['compiler'] = output('gcc', '--version')
if os.environ.get('MSYSTEM') == 'UCRT64':
    inputs['packages'] = output('pacman', '-Q', 'make', 'flex', 'bison',
        *('mingw-w64-ucrt-x86_64-'+p for p in ('gcc','binutils','crt','headers','libgcc','libwinpthread')))
else:
    inputs['packages'] = output('dpkg-query', '-W', 'gcc', 'g++', 'binutils', 'libc6-dev',
        'cmake', 'ninja-build', 'flex', 'bison', 'libfl-dev',
        'libblas-dev', 'liblapack-dev', 'libsuitesparse-dev', 'libfftw3-dev')
digest = hashlib.sha256(json.dumps(inputs, sort_keys=True).encode()).hexdigest()
with open(os.environ['GITHUB_OUTPUT'], 'a') as f:
    print('key='+digest, file=f)
