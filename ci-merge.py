#!/usr/bin/env python3
"""ci-merge.py SRC DST: copy the tree SRC over DST, matching directory and file names without regard to case, as
Windows (and Wine) see them: SP5's vc98/bin/cl.exe replaces DST/BIN/CL.EXE instead of landing beside it in bin/."""
import os, shutil, sys
src, dst = sys.argv[1], sys.argv[2]
n = 0
for root, dirs, files in os.walk(src):
    rel = os.path.relpath(root, src)
    target = dst
    if rel != '.':
        for part in rel.split(os.sep):
            names = {e.lower(): e for e in os.listdir(target)} if os.path.isdir(target) else {}
            target = os.path.join(target, names.get(part.lower(), part))
            os.makedirs(target, exist_ok=True)
    existing = {e.lower(): e for e in os.listdir(target)}
    for f in files:
        to = os.path.join(target, existing.get(f.lower(), f))
        shutil.copyfile(os.path.join(root, f), to)
        n += 1
print('ci-merge: %d files from %s into %s' % (n, src, dst))
