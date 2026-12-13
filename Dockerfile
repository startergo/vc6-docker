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

RUN wine winver

COPY setup.bat /opt/vc/setup.bat
COPY copy_includes.sh /opt/vc/copy_includes.sh
WORKDIR /opt/vc
CMD wine cmd /k setup.bat
