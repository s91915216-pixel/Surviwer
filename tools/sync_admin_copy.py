"""Keep Laravel's served admin copy identical to the maintained static admin."""
from pathlib import Path
from shutil import copyfile

root = Path(__file__).resolve().parents[1]
files = [f'{page}.html' for page in ('index', 'login', 'fleet', 'surveyors', 'surveys', 'stability')]
files += [f'js/{name}.js' for name in ('auth', 'admin-data', 'admin-shell', 'admin-ui', 'admin-utils')]
files += ['css/admin-review.css']
for relative in files:
    source = root / 'web_admin' / relative
    target = root / 'backend/public/admin' / relative
    target.parent.mkdir(parents=True, exist_ok=True)
    copyfile(source, target)
    if source.read_bytes() != target.read_bytes():
        raise RuntimeError(f'Admin copy mismatch: {relative}')
print(f'Synchronized and verified {len(files)} admin files.')
