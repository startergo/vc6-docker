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

### Getting the includes

When working with your editor of choice (like VS Code) you may need to configure the include path for the
suggestions. Since the files are inside the container, this copies them into `vc6/` in the current folder:

```bash
docker run --rm -it -v "$(pwd)":/prj vc6-docker bash /opt/vc/copy_includes.sh
```
