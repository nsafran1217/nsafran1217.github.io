# Minecraft for ia64 Linux
*Published: 24-Nov-2026 - Last Updated: 24-Nov-2026*

Minecraft: Java Edition on Itanium, running on my [OpenJDK 25 port](/software/openjdk-ia64.html). It
supports any release from 1.13 on.

This package contains:

* the launcher
* a setup script that downloads the game
* the native libraries Minecraft needs (LWJGL, GLFW and SPIRV-Cross), built for IA-64.

It does **not** contain Minecraft itself: `setup.py` downloads it from Mojang and checks every file's
SHA-1. You need a Minecraft: Java Edition license. The launcher starts the game in offline mode,
without logging in.

## Download

<table>
<tr><th>File</th><th>Size</th></tr>
<tr><td><a href="https://files.nsafran.com/software/ia64-linux/minecraft-ia64-20261102.tar.xz">minecraft-ia64-20261102.tar.xz</a></td><td>3.7 MB</td></tr>
<tr><td><a href="https://files.nsafran.com/software/ia64-linux/minecraft-ia64-20261102.tar.xz.sha256">minecraft-ia64-20261102.tar.xz.sha256</a></td><td></td></tr>
</table>

SHA-256: `0a3c01755878f928ed569b85f487e1822a590f569a44a46a4e5824c072d3051e`

You also need the JDK: install [OpenJDK 25 for ia64](/software/openjdk-ia64.html) first. Its installer
puts it in `/opt/java/openjdk-25-ia64`, which is where the launcher looks. If your JDK is somewhere else,
set `JDK25_HOME`.

### Installing

    tar xJf minecraft-ia64-20261102.tar.xz
    cd minecraft-ia64-20261102
    ./install.sh                          # into /opt/minecraft/ia64 (--prefix DIR)
    ./install.sh --link /usr/local/bin    # ...plus a "minecraft" command

Then, as the user who will play:

    /opt/minecraft/ia64/setup.py 1.20.1          # or no version: the latest
    /opt/minecraft/ia64/launch_minecraft.sh 1.20.1

You can run `setup.py` for several versions. The launcher starts the version you give it, or
`$MC_VERSION`, or else the one you set up last.

Each version gets its own game directory, `~/.minecraft-<version>`, for saves, options and logs.
Libraries and assets are shared under `~/.minecraft`.

The launcher is configured through environment variables, described at the top of
`launch_minecraft.sh`:

<table>
<tr><th>Variable</th><th>What it does</th></tr>
<tr><td>JDK25_HOME</td><td>Where the JDK is</td></tr>
<tr><td>MC_USER</td><td>Player name</td></tr>
<tr><td>MC_HEAP</td><td>Java heap size</td></tr>
<tr><td>MC_GFX</td><td>opengl (default) or vulkan, for 26.2 and newer. Vulkan is untested.</td></tr>
<tr><td>MC_SERVER</td><td>1, or host:port, to join a server at start</td></tr>
<tr><td>MC_DEBUG</td><td>1 for more logging</td></tr>
</table>

To remove the package, delete `/opt/minecraft/ia64`. Also delete `~/.minecraft` and
`~/.minecraft-<version>` if the game data should go too.

### Requirements

Linux on IA-64 with glibc 2.34 or newer, X11, and a GPU with OpenGL (Mesa; tested with radeonsi),
plus [OpenJDK 25 for ia64](/software/openjdk-ia64.html) and its required packages. The package names
are [T2's](https://t2linux.com/packages/):

<table>
<tr><th>Library</th><th>T2 package</th><th>Needed for</th></tr>
<tr><td>libffi.so.8</td><td>develop/libffi</td><td>All versions (LWJGL's core library links it)</td></tr>
<tr><td>libGL.so.1</td><td>x11/mesa</td><td>All versions</td></tr>
<tr><td>libstdc++, libgcc_s</td><td>develop/gcc</td><td>All versions (already on any T2 system)</td></tr>
<tr><td>libX11 and the usual X libraries</td><td>xorg/libx11, ...</td><td>The game window, 1.13 - 26.2 (GLFW)</td></tr>
<tr><td>libopenal.so.1, libasound.so.2</td><td>audio/openal, audio/alsa-lib</td><td>Sound. Without them the game runs silent.</td></tr>
<tr><td>libfreetype.so.6</td><td>x11/freetype</td><td>1.20.5 and newer</td></tr>
<tr><td>libshaderc_shared.so.1</td><td>develop/shaderc</td><td>26.2 and newer</td></tr>
<tr><td>libSDL3.so.0</td><td>graphic/libsdl3</td><td>26.3 and newer</td></tr>
<tr><td>python3</td><td>python/python</td><td>setup.py, which downloads the game</td></tr>
<tr><td>Vulkan loader, Mesa RADV</td><td>develop/vulkan-loader, x11/mesa</td><td>Only with MC_GFX=vulkan (untested)</td></tr>
</table>

`install.sh` checks for all of these except the X libraries, alsa-lib and Vulkan. Without T2's openal package, `build-natives.sh openal` builds OpenAL
Soft, which still needs alsa-lib (or PipeWire) for sound.

The package expects T2's library paths. T2 installs X11 under `/usr/X11R7`, so the launcher adds
`/usr/X11R7/bin` to the `PATH`.

### LWJGL

Minecraft's LWJGL jars are not modified. `setup.py` replaces whichever LWJGL a version ships with the
stock jars from Maven Central, at one of two versions. That way only two sets of IA-64 natives are needed:

<table>
<tr><th>Minecraft</th><th>LWJGL</th></tr>
<tr><td>1.13 - 1.21.x</td><td>3.3.3</td></tr>
<tr><td>26.1 and newer</td><td>3.4.3</td></tr>
</table>

Every LWJGL class, field and method those Minecraft versions use exists in their LWJGL. 
1.12.2 and older use LWJGL 2 and are not currently supported.

What is built for IA-64 is LWJGL's native (JNI) libraries, compiled from LWJGL's own C sources. The
prebuilt libraries are in the package and `install.sh` copies them into place, so you don't need
to build anything.

If you'd rather build the natives yourself, run `build-natives.sh` on the Itanium machine:

* it uses the LWJGL C sources in `src/`, since LWJGL's generator doesn't run on IA-64
* it downloads GLFW, SPIRV-Cross and OpenAL Soft (`build-natives.sh openal` builds only OpenAL, for
  systems without it)
* for LWJGL 3.3.3 it applies three small compile fixes: libffi ABI constants that IA-64 lacks, a
  struct that newer glibc also defines, and a missing `#include <string.h>`. LWJGL 3.4.3 works as is.

### Known limitations

* No JNA native library for IA-64, so system information in crash reports and F3, and the narrator,
  are off.
* netty uses NIO instead of epoll, and jemalloc is not used.
* The garbage collector is Parallel GC; ZGC is not available on IA-64.
* LWJGL prints "Incompatible Java and native library versions detected" once per library. This is
  cosmetic: it compares each library against the official x86-64 build.
* LWJGL 3.3.3 (Minecraft 1.13 - 1.21.x) prints "Unsupported JNI version detected" at start. This is
  harmless.

Tested on T2/Linux:

* an SGI Altix 350 (Itanium 2 Madison, Radeon R7 240): 1.16.5 and 26.3 reach the title screen with
  sound. On 26.3, I get about 20-40 FPS depending on the ares
* an HP Integrity rx2800 i2 (Itanium 9340, Radeon RX 550). I get about 40-70 FPS.

### licenses

* LWJGL: BSD 3-clause.
* VMA and liburing, built into the LWJGL libraries: MIT.
* tinyfiledialogs and GLFW: zlib.
* SPIRV-Cross: Apache 2.0.
* stb: public domain (MIT alternative), as stated in its sources.

The license texts are in `LICENSES/` in the tarball.

Categories: Itanium, Linux, Software
