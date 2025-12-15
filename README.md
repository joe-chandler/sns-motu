# snd-motu (Arch Linux notes)

Unofficial fork from https://github.com/vampirefrog/motu. 
Testing fixing a bug for micro-lite on modern kernels.. 

This directory contains an **out-of-tree Linux kernel module** for certain MOTU MIDI interfaces that do **not** use standard USB-MIDI descriptors.

The driver exposes **ALSA RawMIDI ports**, which work with PipeWire, JACK, and DAWs such as Bitwig.

ClockWorks is **not supported**.

---

## Supported devices (current status)

- **MIDI Express 128** – working (8 in / 8 out)
- **Micro Lite** – working (5 in / 5 out)
- **MIDI Express XT** – MIDI ports only
- **Micro Express** – MIDI ports only

Tested primarily on Linux 6.x. 

---

## Requirements (Arch Linux)

Install dependencies:

sudo pacman -S --needed base-devel linux-headers dkms

Verify the running kernel version:

uname -r

Ensure the installed linux-headers package matches this version.

---

## Build and load manually (one-off test)

Use this if you just want to confirm the driver builds and loads.

make
sudo make modules_install
sudo depmod
sudo modprobe snd-motu

Verify:

dmesg | grep motu
aconnect -l

If ALSA MIDI ports appear, the driver is working.

---

## Using DKMS (recommended on Arch)

DKMS automatically rebuilds the module when the kernel updates.

Register, build, and install:

sudo dkms add snd-motu/0.1
sudo dkms build snd-motu/0.1
sudo dkms install snd-motu/0.1

Load the module:

sudo modprobe snd-motu

Check DKMS status:

dkms status

---

## Unloading and removal

Unload the module:

sudo modprobe -r snd-motu

Remove from DKMS:

sudo dkms remove snd-motu/0.1 --all

---

## Notes on kernel updates

- This driver is not upstream
- Kernel API changes may break the build
- DKMS will surface failures immediately

---

## Debugging

To enable additional kernel logging, edit the Makefile:

ccflags-y += -DCONFIG_SND_DEBUG

Rebuild via DKMS and inspect logs with:

dmesg

---

## How the driver works (high level)

These MOTU devices use a proprietary USB protocol rather than standard USB-MIDI descriptors.

The driver:
- Decodes multiplexed MIDI data per port
- Reconstructs MIDI messages (including running status)
- Exposes ALSA RawMIDI ports to userspace

Protocol details were reverse engineered from USB captures of the Windows driver.

---

## Expectations

This driver:
- Is minimal
- Avoids blocking or sleeping in kernel context
- Prefers dropped MIDI bytes over system instability

This is intentional behavior for a real-time kernel driver.

