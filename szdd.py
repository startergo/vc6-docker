#!/usr/bin/env python3
"""Expand an MS-DOS COMPRESS.EXE (SZDD) file: szdd.py IN OUT"""
import sys

def expand(src):
    if src[:8] != b'SZDD\x88\xf0\x27\x33':
        raise SystemExit('not an SZDD file: %r' % src[:8])
    size = int.from_bytes(src[10:14], 'little')
    win = bytearray(b' ' * 4096); pos = 4096 - 16
    out = bytearray(); i = 14
    while i < len(src) and len(out) < size:
        flags = src[i]; i += 1
        for bit in range(8):
            if i >= len(src) or len(out) >= size: break
            if flags & (1 << bit):
                c = src[i]; i += 1
                out.append(c); win[pos] = c; pos = (pos + 1) & 4095
            else:
                lo, hi = src[i], src[i + 1]; i += 2
                off = lo | ((hi & 0xf0) << 4); n = (hi & 0x0f) + 3
                for k in range(n):
                    c = win[(off + k) & 4095]
                    out.append(c); win[pos] = c; pos = (pos + 1) & 4095
    return bytes(out[:size])

if __name__ == '__main__':
    data = open(sys.argv[1], 'rb').read()
    open(sys.argv[2], 'wb').write(expand(data))
