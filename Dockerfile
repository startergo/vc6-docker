FROM ubuntu:jammy

RUN dpkg --add-architecture i386 && apt update && apt install -y wine wine32 wget p7zip-full python3

# Visual C++ 6.0 Enterprise Edition, Disc 1 (English), RTM: the optimizing compiler (CL 12.00.8168).
# archive.org item X04-68511; Disc 2 (X04-64243) holds the Enterprise tools, not the compiler, and is not needed.
ARG VC6_URL=https://archive.org/download/X04-68511/1999-02_X04-68511_X04-68511_VCE600ENU1.7z
ARG VC6_MD5=934618b1c37c03334d0adca30b556a95
# The archive holds an Alcohol .mdf image of raw sectors (2448 bytes: Mode 1 + subchannel): mdf2iso.py keeps the
# 2048-byte user data of each.
COPY mdf2iso.py /opt/vc/mdf2iso.py
RUN mkdir -p /opt/vc/setup /opt/vc/disc && cd /opt/vc/disc && \
  wget -q -O vc.7z "$VC6_URL" && \
  echo "$VC6_MD5  vc.7z" | md5sum -c - && \
  7z x -y vc.7z >/dev/null && \
  python3 /opt/vc/mdf2iso.py "$(find . -iname '*.mdf' | head -1)" disc.iso && \
  cd /opt/vc/setup && 7z x -y /opt/vc/disc/disc.iso >/dev/null && \
  test -f SETUP/VC98ENT.STF && \
  mv VC98/* .. && \
  cp -r COMMON/MSDEV98/BIN/* ../BIN && \
  rm -rf /opt/vc/disc

RUN \
  { mv /opt/vc/CRT/SRC/ALGRITHM /opt/vc/CRT/SRC/ALGORITHM 2>/dev/null || true; } && \
  { mv /opt/vc/CRT/SRC/FCTIONAL /opt/vc/CRT/SRC/FUNCTIONAL 2>/dev/null || true; } && \
  { mv /opt/vc/CRT/SRC/MAKEFILE /opt/vc/CRT/SRC/EXT_MKF 2>/dev/null || true; } && \
  { mv /opt/vc/CRT/SRC/MAKEFILE.INC /opt/vc/CRT/SRC/EXT_MKF.INC 2>/dev/null || true; } && \
  { mv /opt/vc/CRT/SRC/MAKEFILE.SUB /opt/vc/CRT/SRC/EXT_MKF.SUB 2>/dev/null || true; } && \
  { mv /opt/vc/CRT/SRC/STDXCEPT /opt/vc/CRT/SRC/STDEXCEPT 2>/dev/null || true; } && \
  { mv /opt/vc/CRT/SRC/STREAMBF /opt/vc/CRT/SRC/STREAMBUF 2>/dev/null || true; } && \
  { mv /opt/vc/CRT/SRC/STRSTREM /opt/vc/CRT/SRC/STRSTREAM 2>/dev/null || true; } && \
  { mv /opt/vc/CRT/SRC/XCEPTION /opt/vc/CRT/SRC/EXCEPTION 2>/dev/null || true; } && \
  { mv /opt/vc/INCLUDE/ALGRITHM /opt/vc/INCLUDE/ALGORITHM 2>/dev/null || true; } && \
  { mv /opt/vc/INCLUDE/FCTIONAL /opt/vc/INCLUDE/FUNCTIONAL 2>/dev/null || true; } && \
  { mv /opt/vc/INCLUDE/STDXCEPT /opt/vc/INCLUDE/STDEXCEPT 2>/dev/null || true; } && \
  { mv /opt/vc/INCLUDE/STREAMBF /opt/vc/INCLUDE/STREAMBUF 2>/dev/null || true; } && \
  { mv /opt/vc/INCLUDE/STRSTREM /opt/vc/INCLUDE/STRSTREAM 2>/dev/null || true; } && \
  { mv /opt/vc/INCLUDE/XCEPTION /opt/vc/INCLUDE/EXCEPTION 2>/dev/null || true; } && \
  { mv /opt/vc/INCLUDE/EVNCPTSI.C /opt/vc/INCLUDE/EVENTCPTS_I.C 2>/dev/null || true; } && \
  { mv /opt/vc/INCLUDE/EVNTCPTS.H /opt/vc/INCLUDE/EVENTCPTS.H 2>/dev/null || true; } && \
  { mv /opt/vc/INCLUDE/MTSEVNTS.H /opt/vc/INCLUDE/MTSEVENTS.H 2>/dev/null || true; } && \
  { mv /opt/vc/INCLUDE/MTSEVT_I.C /opt/vc/INCLUDE/MTSEVENTS_I.C 2>/dev/null || true; } && \
  { mv /opt/vc/INCLUDE/MTXADM_I.C /opt/vc/INCLUDE/MTXADMIN_I.C 2>/dev/null || true; } && \
  { mv /opt/vc/INCLUDE/OLEDBSPC.HH /opt/vc/INCLUDE/OLEDB11SPEC.HH 2>/dev/null || true; } && \
  { mv /opt/vc/INCLUDE/SDKPRBLD.MAK /opt/vc/INCLUDE/SDKPROPBLD.MAK 2>/dev/null || true; } && \
  { mv /opt/vc/INCLUDE/SCRDDT_I.C /opt/vc/INCLUDE/SCARDDAT_I.C 2>/dev/null || true; } && \
  { mv /opt/vc/INCLUDE/SCRMGR_I.C /opt/vc/INCLUDE/SCARDMGR_I.C 2>/dev/null || true; } && \
  { mv /opt/vc/INCLUDE/SCRSRV_I.C /opt/vc/INCLUDE/SCARDSRV_I.C 2>/dev/null || true; } && \
  { mv /opt/vc/INCLUDE/SSPSDL_I.C /opt/vc/INCLUDE/SSPSID_I.C 2>/dev/null || true; }

# ----------------------------------------------------------------------------------------------------------------
# The rest of the toolchain for 3dfx Glide 3 (startergo/3dfx_glide_sourceforge) and the 3dfx OpenGL RE-ICD
# (startergo/3dfx_opengl_icd). /opt/vc above stays VC6 Enterprise RTM, untouched (the RE-ICD wants exactly that).
COPY ci-merge.py /opt/vc/ci-merge.py

# /opt/vc-pp: VC6 + Service Pack 5 + Processor Pack (cl 12.00.8804, the SSE/SSE2 inline assembler and intrinsics:
# Glide's minihwc and cpuid use pminsw). SP5's cabinets add bin/lib/include; the Processor Pack adds c2.dll and ml.exe
# and its headers, as its vcpp.inf copies them. archive.org item vcpp5.
ARG SP5_URL=https://archive.org/download/vcpp5/vs6sp5.exe
ARG SP5_MD5=971e5b1791ee90e6f397ec7fae520ba9
ARG PP_URL=https://archive.org/download/vcpp5/vcpp5.exe
ARG PP_MD5=574e04a0bc863e8e1e8e28606da9d12f
RUN mkdir -p /tmp/sp5 /tmp/pp && cd /tmp/sp5 && \
  wget -q -O sp5.exe "$SP5_URL" && echo "$SP5_MD5  sp5.exe" | md5sum -c - && \
  7z x -y sp5.exe 'VS6sp5*.cab' >/dev/null && \
  for f in VS6sp5*.cab; do ln -s "$f" "Vs${f#VS}"; done && \
  7z x -y VS6sp51.cab 'vc98/*' >/dev/null && \
  cp -r /opt/vc /opt/vc-pp && python3 /opt/vc/ci-merge.py vc98 /opt/vc-pp && \
  cd /tmp/pp && wget -q -O pp.exe "$PP_URL" && echo "$PP_MD5  pp.exe" | md5sum -c - && 7z x -y pp.exe >/dev/null && \
  cp c2.dll ml.exe ml.err /opt/vc-pp/BIN/ && \
  cp dvec.h fvec.h ivec.h malloc.h mm3dnow.h mmintrin.h /opt/vc-pp/INCLUDE/ && \
  cp emmint_1.h /opt/vc-pp/INCLUDE/emmintrin.h && cp xmmint_1.h /opt/vc-pp/INCLUDE/xmmintrin.h && \
  printf 'set PATH=Z:\\opt\\vc-pp\\BIN;%%PATH%%\r\nset INCLUDE=Z:\\opt\\vc-pp\\INCLUDE\r\nset LIB=Z:\\opt\\vc-pp\\LIB\r\n' \
    > /opt/vc-pp/setup.bat && \
  rm -rf /tmp/sp5 /tmp/pp

# /opt/ddk98: the Windows 98 SE DDK's headers (inc\win98: vmm.h, minivdd.h, configmg.h ...) and lib\i386\free\MSVCRT.LIB
# (the RE-ICD links it). Its cabinets keep them flat as INC_WIN98_<NAME> and LIB_I386_FREE_<NAME>.
# archive.org item win98se_ddk.exe.
ARG DDK_URL=https://archive.org/download/win98se_ddk.exe/win98se_ddk.exe
ARG DDK_MD5=acbd703d59d240601c21422386fbf70e
ARG DDK_MSVCRT_MD5=65e0963c944749993d1a0afeb61409a7
RUN mkdir -p /tmp/ddk /opt/ddk98/inc/win98 /opt/ddk98/lib/i386/free && cd /tmp/ddk && \
  wget -q -O ddk.exe "$DDK_URL" && echo "$DDK_MD5  ddk.exe" | md5sum -c - && \
  7z x -y ddk.exe INCS_DDK.CAB LIBS_DDK.CAB >/dev/null && \
  7z x -y LIBS_DDK.CAB LIB_I386_FREE_MSVCRT.LIB >/dev/null && \
  echo "$DDK_MSVCRT_MD5  LIB_I386_FREE_MSVCRT.LIB" | md5sum -c - && \
  cp LIB_I386_FREE_MSVCRT.LIB /opt/ddk98/lib/i386/free/MSVCRT.LIB && \
  mkdir x && cd x && 7z x -y ../INCS_DDK.CAB >/dev/null && \
  mkdir -p /opt/ddk98/inc/win98/inc16 && \
  for f in INC_WIN98_INC16_*; do cp "$f" "/opt/ddk98/inc/win98/inc16/$(echo "${f#INC_WIN98_INC16_}" | tr A-Z a-z)"; done && \
  for f in INC_WIN98_*; do case $f in INC_WIN98_INC16_*) continue;; esac; \
    cp "$f" "/opt/ddk98/inc/win98/$(echo "${f#INC_WIN98_}" | tr A-Z a-z)"; done && \
  test -f /opt/ddk98/inc/win98/minivdd.h && rm -rf /tmp/ddk

# /opt/dx9sdk: DirectX 9.0 SDK headers and libraries (ddraw.h, dxguid.lib ...). archive.org item dx9sdk.
ARG DX9_URL=https://archive.org/download/dx9sdk/dx9sdk.exe
ARG DX9_MD5=ca95dc68b0b97439ba74767d3fa34201
RUN mkdir -p /tmp/dx9 /opt/dx9sdk && cd /tmp/dx9 && \
  wget -q -O dx9.exe "$DX9_URL" && echo "$DX9_MD5  dx9.exe" | md5sum -c - && \
  7z x -y dx9.exe 'Include/*' 'Lib/*' >/dev/null && mv Include Lib /opt/dx9sdk/ && rm -rf /tmp/dx9

# /opt/dx6sdk/LIB/DXGUID.LIB: the RE-ICD links the DirectX 6.0 one (6.1 and 7 hold other GUID sets). archive.org
# serves the one file out of the SDK's ISO (item dx-6-sdk).
ARG DX6_GUID_URL=https://archive.org/download/dx-6-sdk/Dx6SDK.iso/LIB%2FDXGUID.LIB
ARG DX6_GUID_MD5=b2ece0612ebc56c3dba83c169c5a033d
RUN mkdir -p /opt/dx6sdk/LIB && cd /opt/dx6sdk/LIB && \
  wget -q -O DXGUID.LIB "$DX6_GUID_URL" && echo "$DX6_GUID_MD5  DXGUID.LIB" | md5sum -c -

# /opt/vc42: Visual C++ 4.2's BIN and INCLUDE (CL 10.20.6166); the RE-ICD compiles Texus with it, as 3dfx did.
# archive.org item compiler-microsoft-visual-c-cl-4.2-win32 (a copy of github.com/itsmattkc/MSVC420).
ARG VC42_URL=https://archive.org/download/compiler-microsoft-visual-c-cl-4.2-win32/df2c13aad74c094988c6c7e784234c2e778a0e91.zip
ARG VC42_MD5=7533688e3d198d65cc2959ea1b73d2ce
RUN mkdir -p /tmp/vc42 /opt/vc42 && cd /tmp/vc42 && \
  wget -q -O vc42.zip "$VC42_URL" && echo "$VC42_MD5  vc42.zip" | md5sum -c - && \
  7z x -y vc42.zip >/dev/null && mv MSVC420-*/bin /opt/vc42/BIN && mv MSVC420-*/include /opt/vc42/INCLUDE && \
  test -f /opt/vc42/BIN/CL.EXE && rm -rf /tmp/vc42

# /opt/w32sdk: from the Win32 SDK of August 1996 (MSDN Disc 9, 0896 Part No. 92908; archive.org item
# msdn-disc9-august-1996-0896-partno-92908), which archive.org serves file by file out of the ISO: RC.EXE 4.00 and
# the x86 KERNEL32/USER32/GDI32/ADVAPI32.LIB the RE-ICD links (stored COMPRESS.EXE-packed as .LI_; szdd.py expands).
ARG W32SDK_URL=https://archive.org/download/msdn-disc9-august-1996-0896-partno-92908/1_WIN32SDK.iso
COPY szdd.py /opt/vc/szdd.py
RUN mkdir -p /opt/w32sdk/BIN /opt/w32sdk/LIB && cd /opt/w32sdk && \
  for f in RC.EXE RCDLL.DLL; do wget -q -O BIN/$f "$W32SDK_URL/MSTOOLS%2FBIN%2FI386%2F$f"; done && \
  for n in KERNEL32 USER32 GDI32 ADVAPI32; do wget -q -O LIB/$n.LI_ "$W32SDK_URL/MSTOOLS%2FLIB%2FI386%2F$n.LI_" && \
    python3 /opt/vc/szdd.py LIB/$n.LI_ LIB/$n.LIB && rm LIB/$n.LI_; done && \
  printf '%s\n' '8f90ed2ae5c2d9e2ddedc227ddd7a685  BIN/RC.EXE' '69f38e8e3e63c011188d5b157d59b558  BIN/RCDLL.DLL' \
    '69bbe33eaf86c6dacd1980eb24b8de24  LIB/KERNEL32.LIB' '074936d2da4d0cc00e064ad864418552  LIB/USER32.LIB' \
    '8666d4e171b9919342190a8c11a55311  LIB/GDI32.LIB' 'f0fc7363bf2a09bfec5a9ebea5503de4  LIB/ADVAPI32.LIB' | md5sum -c -

# /opt/nasm: NASM 0.98.38 for Win32 (Glide's README: nasm 0.98.38, Sep 12 2003), as nasm.exe.
# /opt/make: GnuWin32 GNU make 3.81 and its DLLs. Glide's Makefile.win32 runs the tools it builds (fxgasm.exe ...),
# so make runs under Wine as well.
ARG NASM_URL=https://downloads.sourceforge.net/project/nasm/Win32%20binaries/0.98.38/nasm-0.98.38-win32.zip
ARG NASM_MD5=ca357adaeaf90ea8f4b174ec1964b74e
ARG MAKE_URL=https://downloads.sourceforge.net/project/gnuwin32/make/3.81/make-3.81-bin.zip
ARG MAKE_MD5=3521948bc27a31d1ade0dcb23be16d49
ARG MAKEDEP_URL=https://downloads.sourceforge.net/project/gnuwin32/make/3.81/make-3.81-dep.zip
ARG MAKEDEP_MD5=2edb5b27ab0818b727fb43494dc40a5f
RUN mkdir -p /tmp/t /opt/nasm /opt/make && cd /tmp/t && \
  wget -q -O nasm.zip "$NASM_URL" && echo "$NASM_MD5  nasm.zip" | md5sum -c - && \
  wget -q -O make.zip "$MAKE_URL" && echo "$MAKE_MD5  make.zip" | md5sum -c - && \
  wget -q -O makedep.zip "$MAKEDEP_URL" && echo "$MAKEDEP_MD5  makedep.zip" | md5sum -c - && \
  7z x -y nasm.zip >/dev/null && cp nasmw.exe /opt/nasm/nasm.exe && cp ndisasmw.exe /opt/nasm/ndisasm.exe && \
  7z x -y make.zip >/dev/null && 7z x -y makedep.zip >/dev/null && \
  cp bin/make.exe bin/libiconv2.dll bin/libintl3.dll /opt/make/ && rm -rf /tmp/t

COPY build-glide.sh /opt/vc/build-glide.sh
COPY build-icd.sh /opt/vc/build-icd.sh

RUN wine winver

COPY setup.bat /opt/vc/setup.bat
COPY copy_includes.sh /opt/vc/copy_includes.sh
WORKDIR /opt/vc
CMD wine cmd /k setup.bat
