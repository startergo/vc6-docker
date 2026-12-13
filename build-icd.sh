#!/bin/bash
# build-icd.sh [nmake arguments]: the 3dfx OpenGL ICD (RE-ICD, 3dfxOGL.dll) from a checkout of
# startergo/3dfx_opengl_icd mounted at /prj, with its own build/makefile.vc6 run by NMAKE under Wine, as its
# tools/vc6build.sh does on a Linux host:
#   docker run --rm -v "$(pwd)":/prj vc6-docker bash /opt/vc/build-icd.sh                       # build/out/3dfxogl.dll
#   docker run --rm -v "$(pwd)":/prj -e EXTRA=/DICD_TRACE vc6-docker bash /opt/vc/build-icd.sh  # trace build
#   docker run --rm -v "$(pwd)":/prj vc6-docker bash /opt/vc/build-icd.sh clean
#   docker run --rm -v "$(pwd)":/prj vc6-docker bash /opt/vc/build-icd.sh gltest               # build/out/gltest.exe
# Default target: all. Run clean before switching between the normal and the trace build.
#
# The toolchain its README lists, all from this image; nothing is written into the checkout but build/out:
#   CL, LINK, NMAKE      Visual C++ 6.0 RTM, build 8168 (/opt/vc/BIN), as the original
#   Texus's CL           Visual C++ 4.2, CL 10.20.6166 (/opt/vc42/BIN) with VC 4.2's headers
#   headers              VC6's
#   RC.EXE 4.00          Win32 SDK, August 1996 (/opt/w32sdk/BIN)
#   KERNEL32 USER32 GDI32 ADVAPI32.LIB   Win32 SDK, August 1996 (/opt/w32sdk/LIB)
#   MSVCRT.LIB           Windows 98 DDK, lib/i386/free (/opt/ddk98/lib/i386/free)
#   DDRAW.LIB            VC6's
#   dx60sdk/DXGUID.LIB   DirectX 6.0 SDK (/opt/dx6sdk/LIB)
# The import libraries are gathered in a scratch folder that NMAKE gets as TLIB; VC 4.2's CL.EXE goes in as TXCC.
set -e
export WINEDEBUG=-all
cd /prj/build || { echo "build-icd: mount the 3dfx_opengl_icd checkout at /prj" >&2; exit 2; }
L=/tmp/icd-lib
mkdir -p $L/dx60sdk
cp /opt/w32sdk/LIB/KERNEL32.LIB /opt/w32sdk/LIB/USER32.LIB /opt/w32sdk/LIB/GDI32.LIB /opt/w32sdk/LIB/ADVAPI32.LIB $L/
cp /opt/ddk98/lib/i386/free/MSVCRT.LIB /opt/vc/LIB/DDRAW.LIB $L/
cp /opt/dx6sdk/LIB/DXGUID.LIB $L/dx60sdk/
ARGS="$*"
[ -n "$ARGS" ] || ARGS=all
TOOLS='Z:\opt\vc\BIN;Z:\opt\w32sdk\BIN'
MACROS='TLIB=Z:\tmp\icd-lib TXCC=Z:\opt\vc42\BIN\CL.EXE VC42INC=Z:\opt\vc42\INCLUDE'
ENV="set PATH=$TOOLS;%PATH%&& set INCLUDE=Z:\\opt\\vc\\INCLUDE&& set LIB=Z:\\opt\\vc\\LIB&& set TMP=C:\\windows\\temp&& set TEMP=C:\\windows\\temp"
# LINK.EXE writes its temporary files to %TMP%
mkdir -p "${WINEPREFIX:-$HOME/.wine}/drive_c/windows/temp" out
# gltest: tests/gltest/gltest.c -> build/out/gltest.exe, with the flags of the repository's tools/gltest_build.sh
if [ "$ARGS" = gltest ]; then
  exec wine cmd /c "$ENV&& CL /nologo /W3 /O2 /ML /Feout\\gltest.exe /Foout\\gltest.obj ..\\tests\\gltest\\gltest.c /link /SUBSYSTEM:WINDOWS opengl32.lib gdi32.lib user32.lib"
fi
exec wine cmd /c "$ENV&& NMAKE /nologo -f makefile.vc6 $MACROS EXTRA=$EXTRA $ARGS"
