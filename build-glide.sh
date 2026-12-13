#!/bin/bash
# build-glide.sh [make arguments]: 3dfx Glide 3 from a checkout of startergo/3dfx_glide_sourceforge mounted at /prj,
# with its own Makefile.win32 run by GNU make under Wine, the way its README builds it on Windows:
#   docker run --rm -v "$(pwd)":/prj vc6-docker bash /opt/vc/build-glide.sh
# Default: Napalm (h5, Voodoo4/5) with the x86, 3DNow!, MMX, SSE and SSE2 paths and Texus 2, i.e.
#   make -f Makefile.win32 FX_GLIDE_HW=h5 USE_X86=1 USE_3DNOW=1 USE_MMX=1 USE_SSE=1 USE_SSE2=1 TEXUS2=1
# Other arguments replace these (e.g. realclean, or FX_GLIDE_HW=h3 ...). Output: glide3x/h5/lib/glide3x.dll.
# Compiler: VC6 + SP5 + Processor Pack (/opt/vc-pp): the SSE/SSE2 inline assembly needs it. Headers: DirectX 9 SDK
# first, then VC6's, then the Windows 98 DDK's (minihwc: vmm.h, minivdd.h, configmg.h).
set -e
export WINEDEBUG=-all
cd /prj/glide3x || { echo "build-glide: mount the 3dfx_glide_sourceforge checkout at /prj" >&2; exit 2; }
ARGS="$*"
[ -n "$ARGS" ] || ARGS="FX_GLIDE_HW=h5 USE_X86=1 USE_3DNOW=1 USE_MMX=1 USE_SSE=1 USE_SSE2=1 TEXUS2=1"
INC='Z:\opt\dx9sdk\Include;Z:\opt\vc-pp\INCLUDE;Z:\opt\vc-pp\MFC\INCLUDE;Z:\opt\vc-pp\ATL\INCLUDE;Z:\opt\ddk98\inc\win98'
LIB='Z:\opt\dx9sdk\Lib;Z:\opt\vc-pp\LIB;Z:\opt\vc-pp\MFC\LIB'
TOOLS='Z:\opt\make;Z:\opt\nasm;Z:\opt\vc-pp\BIN'
# LINK.EXE writes its temporary files to %TMP% (LNK1104 "TEMPFILE" without one)
mkdir -p "${WINEPREFIX:-$HOME/.wine}/drive_c/windows/temp"
exec wine cmd /c "set PATH=$TOOLS;%PATH%&& set INCLUDE=$INC&& set LIB=$LIB&& set TMP=C:\\windows\\temp&& set TEMP=C:\\windows\\temp&& make -f Makefile.win32 $ARGS"
