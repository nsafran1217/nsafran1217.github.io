# Minecraft for HP-UX
*Published: 28-Nov-2026 - Last Updated: 29-Nov-2026*

Minecraft 1.11.2 on HP-UX 11.11 (PA-RISC), running on HP's Java 6. 1.11.2 is the
newest release that runs on Java 6.

On my c8000 (2x PA-8800, ATI FireGL X3) it runs at about 55 FPS in a world, with sound.

This is untested on Visualize cards and probably will not work.

This package contains:

* the launcher and an install script
* LWJGL 2.9.4, patched and built for HP-UX
* OpenAL Soft 1.17.2 with a new HP-UX `/dev/audio` backend
* `hpuxfix`, a Java agent that fixes Minecraft's big-endian bugs and works around the FireGL driver
* `get-minecraft.sh`, which downloads the game

It does **not** contain Minecraft itself. HP-UX 11.11 can't connect to Mojang's servers, so
`get-minecraft.sh` runs on another computer. It downloads the game from Mojang and 
exports a tarball you can copy to your HP-UX machine.

## Download

<table>
<tr><th>File</th><th>Size</th></tr>
<tr><td><a href="https://files.nsafran.com/software/hpux/minecraft-1.11.2-hpux11.11-hppa-20261128.tar.gz">minecraft-1.11.2-hpux11.11-hppa-20261128.tar.gz</a></td><td>1.9 MB</td></tr>
</table>


You also need HP's Java 6 for PA-RISC (product `Jdk60` or `Jre60`) installed in `/opt/java6`.
[At Tenox's OS Archive jdk6_16022_pa.depot.lz](https://tenox.pdp-11.net/os/hpux/Apps/Java/)

### Installing

On a Linux computer with internet access:

    tar xzf minecraft-1.11.2-hpux11.11-hppa-20261128.tar.gz
    cd minecraft-1.11.2-hpux11.11-hppa-20261128
    ./get-minecraft.sh

This downloads about 150 MB (1211 files) and writes
`minecraft-1.11.2-hpux11.11-hppa-20261128-full.tar` next to the directory.

Copy the `-full.tar` file to the HP-UX machine, then as root:

    tar xf minecraft-1.11.2-hpux11.11-hppa-20261128-full.tar
    cd minecraft-1.11.2-hpux11.11-hppa-20261128
    ./install.sh                          # into /opt/minecraft (--prefix DIR)
    ./install.sh --link /usr/local/bin    # ...plus a "minecraft" command

Then, as the user who will play, from an X session:

    /opt/minecraft/minecraft.sh

If your HP-UX machine has a curl that can do TLS 1.2, you can run `./get-minecraft.sh -n` on it
directly instead. Set `CURL=/path/to/curl`, and `CURL_OPTS="--cacert FILE"` if its CA bundle is
out of date.

Saves, options and logs go in `~/.minecraft-1.11.2`. The launcher is configured through environment
variables, described at the top of `minecraft.sh`:

<table>
<tr><th>Variable</th><th>Description</th></tr>
<tr><td>MC_USER</td><td>Player name (default: your login name)</td></tr>
<tr><td>MC_HEAP</td><td>Java heap size (default 1024m)</td></tr>
<tr><td>MC_SIZE</td><td>Window size (default 854x480)</td></tr>
<tr><td>MC_DIR</td><td>Game directory (default ~/.minecraft-1.11.2)</td></tr>
<tr><td>MC_DEBUG</td><td>1 for LWJGL debug output</td></tr>
<tr><td>MC_JAVA_OPTS</td><td>Extra JVM options</td></tr>
<tr><td>JAVA_HOME</td><td>Where Java 6 is (default /opt/java6)</td></tr>
</table>

To remove it, delete `/opt/minecraft`, and  `~/.minecraft-1.11.2`.

### Requirements

* HP-UX 11.11 on PA-RISC 2.0
* HP's Java 6 for PA-RISC, JDK or JRE, in `/opt/java6`. Tested with 6.0.22.
* HP's OpenGL runtime (`/opt/graphics/OpenGL/lib/libGL.2`)
* A graphics card that does texturing in hardware. Tested with an ATI FireGL X3. VISUALIZE-FX cards
  without the texture accelerator draw textures in software and are far too slow.
* Enough memory for a 1 GB Java heap
* Sound goes to `/dev/audio`, if the machine has a sound device.

Everything else is in the package or is part of HP-UX 11.11.

### What had to be fixed

* **Float arguments to libGL.** LWJGL calls every GL function through a pointer. With GNU as, gcc
  passes the float and double arguments of such calls in general registers only, but HP's libGL
  reads them from floating-point registers. LWJGL and OpenAL are built with `-mno-gas`, which makes
  gcc pass them in both.
* **Texture LOD clamps.** If a texture has `GL_TEXTURE_MIN_LOD` or `GL_TEXTURE_MAX_LOD` set, even
  to a value that changes nothing, the FireGL driver falls back to its software rasterizer, about
  5000 times slower. Minecraft sets both on every texture, so the title screen took 30 seconds per
  frame. The HP-UX LWJGL drops those two parameters.
* **Byte-swapped VBOs.** The FireGL driver byte-swaps the contents of vertex buffer objects as
  32-bit words, which turned grass and leaves purple. Display lists don't have the problem but run
  at 9 FPS instead of 55, so `hpuxfix` pre-swaps the vertex data instead.
* **Minecraft's own big-endian bugs.** On big-endian machines, Minecraft 1.11.2 swaps sky and block
  light (everything is lit like a torch, even at night) and writes vertex colors in the wrong order
  (a red tint). `hpuxfix` patches both as the classes load. The jar itself is not changed.
* **Sound.** OpenAL Soft 1.17.2 got PA-RISC atomics and a `/dev/audio` backend. The Ogg decoder
  Minecraft uses writes little-endian samples, which `hpuxfix` swaps. HP's JVM, like Solaris', lets
  `Thread.interrupt()` abort file reads, which froze the game on the first click; the launcher turns
  that off with `-XX:-UseVMInterruptibleIO`.
* **Missing X extensions.** HP-UX 11.11's X server has no RandR, XF86VidMode or Xcursor, so LWJGL
  uses the current screen size as its only display mode.


The patches, build scripts and `hpuxfix` source are in `src/` in the tarball. The LWJGL and OpenAL Soft
ports are also on GitHub, on the `hpux` branches of forks of
[LWJGL 2](https://github.com/nsafran1217/lwjgl/tree/hpux) and
[OpenAL Soft](https://github.com/nsafran1217/openal-soft/tree/hpux).

### Licenses

* LWJGL: BSD 3-clause.
* OpenAL Soft: GNU LGPL 2. The changes are in `src/openal/`, and the original source is
  [openal-soft-1.17.2](https://github.com/kcat/openal-soft/archive/refs/tags/openal-soft-1.17.2.tar.gz).
* ASM (used by `hpuxfix`): BSD 3-clause.

The license texts are in `LICENSES/` in the tarball.

Categories: HP, UNIX, Software
