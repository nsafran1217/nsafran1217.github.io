# Installing T2 Linux on SGI Altix, with GPU
*Last Updated: 21-Nov-2026*
Categories: Altix, Linux

Below are instructions for installing T2 Linux on an SGI Altix. Support for the Prism and PCI-E 
GPUs have been merged upstream into [linux-ia64](https://github.com/linux-ia64/linux-ia64).

When the next release of T2 is posted, it should boot on Altix and Prism machines. Until that happens, 
I have an ISO with the necessary modifications available for download:

[**Download Link**](https://files.nsafran.com/altix/t2/t2-ia64-desktop-r101611-sn2-20261126.iso)


### Booting the Installer

Boot the DVD as you would any other disk on an Altix. If your DVD drive is marginal, I recommend writing 
the ISO to a hard drive with `dd`.  
At the EFI menu, select "Boot option Maintenance menu" -> "Boot From a file" -> Whatever boot device you have.  
If its the IDE DVD drive, it will say "Ata(Primary, Master)/CD" or something similar. 
Then select "Treat like Removable Media Boot"

I prefer to complete the installation via the L1 console, so I recommend editing the 
Linux command line at the GRUB boot menu and adding: `console=ttySG0`  

<img src="/img/altix/grub-console.png" class="fullwidth"></img>

GRUB should load and boot T2 Live.
  
The boot will take a while... Be patient.  It will likely get stuck at some points when starting services.  
It will hang on `ldconfig.service/start` for a few minutes.   
Don't panic if you see a stack trace or two.  
If you get a kernel panic, reboot and try again. It appears unstable, but that might be my flaky DVD drive.

If you have a Prism or an Altix with a PCI-E graphics card, you should end up at the KDE desktop.

If after booting you don't have a GUI, you will need to reboot and add the following option to the kernel command line in GRUB: 
`console=ttySG0`

### Installation

**If GUI**: Open the T2 installer on the desktop. The password is `password`.  
**If L1 console**: login with username=`root`, password=`password`  
Run `stone install` to start the T2 installer.

**In stone:**  

* Select `Edit partition table of` whatever disk you want  
* Select `Classic Partitions`
* Erasing all data  
* Choose how big to make `/`. The rest will be swap.  
I use ext4 for my root filesystem, but XFS may be a good choice for compatibility with SLES.

After this, you should see the partitions are mounted. Double check that both `/` and `/boot/efi` are mounted.  
If they aren't mounted, you need to get them mounted. The partitions should be mounted at `/mnt` for `/` and `/mnt/boot/efi` for `/boot/efi`.
If it won't partition the disk, try to write a new GPT label to it with `fdisk` and reboot and try again.

Picture of mounted partitions on /dev/sdb, my target disk for installation:
<img src="/img/altix/mounted-disks.png" class="fullwidth"></img>

* Arrow down below the disks to `9 Install the system` and select it
* Arrow down to `5 Start Package Manager` and  select it

This will install all the packages. It will take a while, especially from a DVD  
It needs to copy ~11 GB. My DVD gets 2-3 MB/s, so it takes about an hour

---

* Press continue to make the fstab
* Create a user and password
* Select your timezone
* Select a locale (C or English)
* Yes configure grub
* Continue
* select Continue
* select Create a ssh host keypair
* select Continue
* select Quit 
* Reboot the system.  

If you ever want the setup menu again, just run `stone`


### Using T2

* Run `t2 up`  
* Now you can install applications with `t2 inst`.

for example:

    t2 inst btop
    t2 inst fastfetch

Package list is here: [https://t2linux.com/packages/](https://t2linux.com/packages/)

* Enable SSH: `systemctl enable --now sshd`

* Disable GUI on bootup: 
I usually like to manually start a GUI. Add this to your Linux command line in GRUB  
(edit `/boot/grub/grub.cfg`)   
`systemd.unit=multi-user.target`

## GPU Setup

See [this post](/blog/009-sn2-gpu.html) for tested GPUs and PCI-e bridges.

The GPU **MUST** be installed in the top PCI slot. There must not be any card installed in the slot directly below it. 
(Meaning it must be the only card on the PCI bus. There are 2 PCI Busses on an altix 350 PCI riser.)

* run `stone`
* select x11 config.  
* select Run XcfgT2 (the T2 LiveCD auto configuration)

*For me it selected the wrong driver, and I had to manually change it.*  
Edit `/etc/X11/xorg.conf` and confirm the correct driver, either `radeon` or `amdgpu`, is listed in `Section "Device"`

And launch X: `startx`

This will load TWM. Confirm that you have 3D acceleration:  
`glxinfo | grep render`

You should see `Direct rendering: Yes` and your GPU driver as the renderer.




    startx /usr/bin/startplasma-x11

## Known Issues

The GPU driver sometimes crashes or locks up under very heavy load.  
If you continue to have issues with this, add the following command to your kernel in GRUB:  
`sn2_gpu_no_prefetch`  
This will cause a 15-20% decrease in graphics performance, but should resolve the GPU lockup issues.  
[More info about the prefetch issue](https://github.com/nsafran1217/sn2-kernel-tools/blob/main/docs/sn2-gpu-pic-prefetch-hang.md)

