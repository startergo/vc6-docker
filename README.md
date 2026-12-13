# Visual C++ 6.0 over Docker

Visual C++ 6.0 **Enterprise Edition** (RTM, the optimizing compiler: `CL.EXE` 12.00.8168) under Wine in a Docker
container, for building code for Windows 95/98/NT the way it was built in 1998.

Fork of [giulioz/vc6-docker](https://github.com/giulioz/vc6-docker). The original installs the Standard Edition,
whose compiler has no optimizer: it calls itself the "Standard Compiler" and gives the same code for `/O2` as for
`/Od`. This fork installs Enterprise Edition Disc 1 instead.

![Thumbnail](./thumb.jpg)

## Building it

The image is not on Docker Hub; build it locally. The build downloads Visual C++ 6.0 Enterprise Edition Disc 1
(English) from archive.org ([X04-68511](https://archive.org/details/X04-68511), 244 MB) and checks its MD5. The disc
there is an Alcohol `.mdf` image of raw CD sectors; `mdf2iso.py` turns it into an ISO during the build. Disc 2
([X04-64243](https://archive.org/details/X04-64243)) holds the other Enterprise tools, not the compiler, and is not
used.

```bash
docker build . --tag vc6-docker
```

On an Apple Silicon Mac the image is amd64, run through Docker's x86 emulation:

```bash
docker buildx build --platform linux/amd64 --load . --tag vc6-docker
```

(and add `--platform linux/amd64` to the `docker run` commands below).

## Using it

The toolchain is in `/opt/vc` in the container, which Wine sees as `Z:\opt\vc`: the compiler and linker in
`Z:\opt\vc\BIN`, headers in `Z:\opt\vc\INCLUDE`, libraries in `Z:\opt\vc\LIB`, MFC/ATL in `Z:\opt\vc\MFC` and
`Z:\opt\vc\ATL`. Mount your project at `/prj`; in Wine it is `Z:\prj`.

Interactively:

```bash
# Starts a Windows CMD with the compiler on PATH
docker run --rm -it -v "$(pwd)":/prj vc6-docker

# Inside the CMD...
cd z:\prj\example
cl test.cpp /IZ:\opt\vc\include /GX /O2 /link /LIBPATH:Z:\opt\vc\LIB
test
REM Hello world!
```

With a Makefile:

```bash
# While in the example folder...
nmake
test
```

From a script, without an interactive prompt (`setup.bat` puts `Z:\opt\vc\BIN` on PATH):

```bash
docker run --rm -v "$(pwd)":/prj vc6-docker \
  wine cmd /c 'Z:\opt\vc\setup.bat && cd /d Z:\prj\example && nmake'
```

Check that you have the optimizing compiler: the first line `cl` prints is
`Microsoft (R) 32-bit C/C++ Optimizing Compiler Version 12.00.8168 for 80x86`.

## The other tools in the image

Beside `/opt/vc` (Enterprise RTM, untouched), for building 3dfx Glide 3 and the 3dfx OpenGL ICD:

| Path | What | From (archive.org item unless noted; all MD5-checked) |
|---|---|---|
| `/opt/vc-pp` | VC6 + Service Pack 5 + Processor Pack: `cl` 12.00.8804, the SSE/SSE2 inline assembler and intrinsics (`xmmintrin.h`, `emmintrin.h`); `setup.bat` sets PATH/INCLUDE/LIB to it | `vcpp5` (`vs6sp5.exe`, `vcpp5.exe`) |
| `/opt/ddk98/inc/win98` | Windows 98 SE DDK headers (`vmm.h`, `minivdd.h`, `configmg.h` ...) | `win98se_ddk.exe` |
| `/opt/ddk98/lib/i386/free/MSVCRT.LIB` | Windows 98 SE DDK's `MSVCRT.LIB` | `win98se_ddk.exe` |
| `/opt/dx9sdk` | DirectX 9.0 SDK `Include` and `Lib` | `dx9sdk` |
| `/opt/dx6sdk/LIB/DXGUID.LIB` | DirectX 6.0 SDK's `DXGUID.LIB` (6.1 and 7 hold other GUID sets) | `dx-6-sdk` |
| `/opt/vc42` | Visual C++ 4.2 `BIN` (`cl` 10.20.6166) and `INCLUDE` | `compiler-microsoft-visual-c-cl-4.2-win32` |
| `/opt/w32sdk` | Win32 SDK, August 1996: `BIN/RC.EXE` 4.00 and the x86 `KERNEL32`, `USER32`, `GDI32`, `ADVAPI32.LIB` (expanded from the CD's `.LI_` files by `szdd.py`) | `msdn-disc9-august-1996-0896-partno-92908` (single files out of the ISO) |
| `/opt/nasm` | NASM 0.98.38 for Win32, as `nasm.exe` | sourceforge.net/projects/nasm |
| `/opt/make` | GnuWin32 GNU make 3.81 | sourceforge.net/projects/gnuwin32 |

`ci-merge.py` lays Service Pack 5's files over the VC6 tree matching names without regard to case, as Windows does.

### Building Glide 3

From a checkout of [startergo/3dfx_glide_sourceforge](https://github.com/startergo/3dfx_glide_sourceforge):

```bash
docker run --rm -v "$(pwd)":/prj vc6-docker bash /opt/vc/build-glide.sh
# -> glide3x/h5/lib/glide3x.dll (Napalm: Voodoo4/5)
```

`build-glide.sh` runs the repository's own `Makefile.win32` with GNU make under Wine (the build runs the tools it
compiles, `fxgasm.exe` and the like) with the Processor Pack compiler, NASM, the DirectX 9 SDK, VC6's and the
Windows 98 DDK's headers. Without arguments it builds what the repository's README builds:
`FX_GLIDE_HW=h5 USE_X86=1 USE_3DNOW=1 USE_MMX=1 USE_SSE=1 USE_SSE2=1 TEXUS2=1`; arguments replace these (e.g.
`realclean`). The result is version 3.10.00.40409 with the same 114 exports as the Glide in 3dfx Wide driver v1.6.

### Building the 3dfx OpenGL ICD

From a checkout of [startergo/3dfx_opengl_icd](https://github.com/startergo/3dfx_opengl_icd):

```bash
docker run --rm -v "$(pwd)":/prj vc6-docker bash /opt/vc/build-icd.sh                        # -> build/out/3dfxogl.dll
docker run --rm -v "$(pwd)":/prj -e EXTRA=/DICD_TRACE vc6-docker bash /opt/vc/build-icd.sh   # trace build
docker run --rm -v "$(pwd)":/prj vc6-docker bash /opt/vc/build-icd.sh clean
docker run --rm -v "$(pwd)":/prj vc6-docker bash /opt/vc/build-icd.sh gltest                 # -> build/out/gltest.exe
```

`build-icd.sh` runs the repository's `build/makefile.vc6` with NMAKE and the toolchain its README names: VC6 RTM
(`/opt/vc`) for the ICD, VC 4.2 for Texus, VC6's headers, RC 4.00 and the import libraries from the Win32 SDK of
August 1996, `MSVCRT.LIB` from the Windows 98 DDK, `DDRAW.LIB` from VC6 and `DXGUID.LIB` from the DirectX 6.0 SDK.
It hands NMAKE the libraries and the VC 4.2 compiler as `TLIB`, `TXCC` and `VC42INC`, so nothing goes into the
checkout but `build/out`. Built from the commit of the 3dfx Wide driver v1.6 release, the DLL has the release's size,
sections and imports (hints included); 33 bytes differ: time stamps, checksum, the Rich header's key, and the order
of two loads in one function.

### Getting the includes

When working with your editor of choice (like VS Code) you may need to configure the include path for the
suggestions. Since the files are inside the container, this copies them into `vc6/` in the current folder:

```bash
docker run --rm -it -v "$(pwd)":/prj vc6-docker bash /opt/vc/copy_includes.sh
```
