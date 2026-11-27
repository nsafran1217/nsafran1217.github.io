# OpenJDK 25 for ia64 Linux
*Published: 24-Nov-2026 - Last Updated: 24-Nov-2026*

A modern Java for Itanium. This was created with an LLM (Claude Opus 5.5). I wanted to run 
modern Minecraft on my Altix computers.  
The last JDK released for IA-64 was Java 6u45, from 2013. This is OpenJDK 25
with a new IA-64 port of HotSpot: the template interpreter and both JIT compilers (C1 and C2, tiered),
the same setup as a normal server JVM on x86. It is a full JDK, with javac, jshell, jlink and the jmods.

It runs Minecraft too: see [Minecraft for ia64 Linux](/software/minecraft-ia64.html).

On benchmarks the C2 compiler generates code at or above the level of Sun's own IA-64 C2 in Java 6u45 on most tests.

## Download

<table>
<tr><th>File</th><th>Size</th></tr>
<tr><td><a href="https://files.nsafran.com/software/ia64-linux/openjdk-25-linux-ia64-server-75e6e7a60c7.tar.xz">openjdk-25-linux-ia64-server-75e6e7a60c7.tar.xz</a></td><td>170 MB</td></tr>
<tr><td><a href="https://files.nsafran.com/software/ia64-linux/openjdk-25-linux-ia64-server-75e6e7a60c7.tar.xz.sha256">openjdk-25-linux-ia64-server-75e6e7a60c7.tar.xz.sha256</a></td><td></td></tr>
</table>

SHA-256: `ab5ff7998dd9496fd810f549e071a44208ce70baf7799518dc8979cbd524c198`

Source: [github.com/nsafran1217/jdk](https://github.com/nsafran1217/jdk), branch `ia64-core`, commit `75e6e7a60c7`.

### Installing

    tar xJf openjdk-25-linux-ia64-server-75e6e7a60c7.tar.xz
    cd openjdk-25-linux-ia64-server-75e6e7a60c7
    ./install.sh                         # into /opt/java/openjdk-25-ia64
    ./install.sh --link /usr/local/bin   # ...and put java, javac etc. on the PATH
    ./install.sh --help                  # all options (--prefix, --profile, --uninstall)

The installer checks the machine (architecture, glibc version, shared libraries), copies the JDK into
place and runs a short test program whose result is checked against one computed on x86. You don't
need the installer, though: the `jdk/` directory is a complete JDK and runs from wherever you copy it.

To remove it: `./install.sh --uninstall` (add `--prefix DIR` if you installed elsewhere).

### Requirements

Linux on IA-64 with glibc 2.34 or newer. The JDK links the C++ runtime statically, so it needs only
these system libraries. The package names are [T2's](https://t2linux.com/packages/):

<table>
<tr><th>Library</th><th>T2 package</th><th>Needed for</th></tr>
<tr><td>libc, libm (glibc 2.34+)</td><td>base/glibc</td><td>Everything</td></tr>
<tr><td>libz.so.1</td><td>archiver/zlib</td><td>Everything (the java launcher links it)</td></tr>
<tr><td>libffi.so.8 (libffi 3.x)</td><td>develop/libffi</td><td>java.lang.foreign only</td></tr>
<tr><td>libfreetype.so.6</td><td>x11/freetype</td><td>Font rendering only (also used headless)</td></tr>
<tr><td>libasound.so.2</td><td>audio/alsa-lib</td><td>javax.sound only</td></tr>
</table>

Only glibc and zlib are needed for Java to start. The others are loaded when a program uses that
feature. Minecraft needs libffi.


This build was tested on an HP Integrity rx2800 i2 (Itanium 9340). Earlier builds of the port also ran on
an rx2660 (Itanium 9020) and an SGI Altix 350 (Itanium 2 Madison). All of these run T2/Linux with an
out-of-tree 7.x kernel and 16 KiB pages. Other distributions and page sizes are untested.

### Limitations

* Garbage collectors: Serial, Parallel and Epsilon only. G1, ZGC and Shenandoah are not supported.
* Headless only: no AWT/Swing windows.
* `java.lang.foreign` goes through the libffi fallback linker.
* No Serviceability Agent (`jhsdb`), no JVMCI and no default CDS archive.
* IA-64 thread stacks are split between the memory stack and the register backing store, so `-Xss`
  values need to be larger than on x86 for the same recursion depth.
* Floating-point software-assist messages in the kernel log are expected while Java runs. Java 6u45
  produces them too.
* `java -version` reports `25-internal`: this is a build of the port, not an official OpenJDK release.

Debug symbols are not included, to keep the download small.



Categories: Itanium, Linux, Software
