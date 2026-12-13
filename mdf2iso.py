#!/usr/bin/env python3
"""mdf2iso.py IN.mdf OUT.iso: the 2048-byte user data of each sector of an Alcohol .mdf image. The archive.org VC6
Enterprise disc 1 image keeps raw Mode 1 sectors of 2352 bytes plus 96 bytes of subchannel (2448 a sector)."""
import sys
src, dst = sys.argv[1], sys.argv[2]
size = None
with open(src, 'rb') as f:
    f.seek(0, 2)
    n = f.tell()
    for s in (2448, 2352, 2048):
        if n % s == 0:
            size = s
            break
    if size is None:
        sys.exit('mdf2iso: %d bytes is no whole number of 2448, 2352 or 2048-byte sectors' % n)
    f.seek(0)
    with open(dst, 'wb') as o:
        while True:
            sec = f.read(size)
            if len(sec) < size:
                break
            if size == 2048:
                o.write(sec)
            else:
                if sec[15] != 1:
                    sys.exit('mdf2iso: sector mode %d, not 1' % sec[15])
                o.write(sec[16:16 + 2048])
print('mdf2iso: %d sectors of %d bytes' % (n // size, size))
