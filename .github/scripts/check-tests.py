"""Verify all four Tcltest groups, including errors outside test bodies."""
from pathlib import Path
import re
import sys
text = Path(sys.argv[1]).read_text(encoding='utf-8-sig')
summaries = re.findall(r'^all\.tcl:\s+Total\s+(\d+)\s+Passed\s+(\d+)\s+Skipped\s+(\d+)\s+Failed\s+(\d+)\s*$', text, re.M)
if len(summaries) != 4:
    raise SystemExit(f'Expected four Tcltest summaries, received {len(summaries)}')
for summary in summaries:
    total, passed, skipped, failed = map(int, summary)
    if not passed or failed or total != passed+skipped:
        raise SystemExit(f'Invalid or failing test group: {summary}')
# Only GNU-make infrastructure tests may be skipped in native MSVC testing.
constraints = re.findall(r'^\s+(\d+)\s+(\S+)\s*$', text, re.M)
allowed = sum(int(n) for n, name in constraints if name == 'buildTools')
if sum(int(s[2]) for s in summaries) != allowed:
    raise SystemExit('Unexpected skipped tests')
if re.search(r'Test file error:|^.* FAILED|Test files exiting with errors:', text, re.M):
    raise SystemExit('Test file errors were reported')
print('Verified all four test groups:', sum(int(s[1]) for s in summaries), 'passed')
