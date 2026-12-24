# Super Mario 64 (Native OpenGL ES 1.1) for iPod touch 2G (`n72-linux`)

A native ARMv6 hardware-accelerated port of **Super Mario 64 (`sm64ex`)** running directly on **OpenGL ES 1.1 (`libGLESv1_CM.so`)** without any `gl4es` translation wrapper overhead, tailored for the **2008 iPod touch 2nd Generation (`n72`)** running **`n72-linux` (Alpine Linux armhf)**.

> **Legal Note:** This repository contains **only open-source code patches, launcher scripts, and documentation**. No copyrighted Nintendo 64 ROM data or precompiled game binaries are included. You must supply your own legally dumped `baserom.us.z64` to compile the game.

---

## Gameplay Demo Video

[![Sm64 Native iPod touch 2 Linux Port](https://youtube.com)](https://youtu.be/WKOuKXFQeOw)

> Watch on YouTube: **[Sm64 Native iPod touch 2 Linux Port](https://youtu.be/WKOuKXFQeOw)**

---

## Target Hardware & Software Environment

* **Device:** Apple iPod touch 2G (`n72`)
* **CPU:** Samsung S5L8720 (ARM1176JZF-S @ 533 MHz, ARMv6zk + VFPv2 hardware float)
* **GPU:** PowerVR MBX Lite (Fixed-function **OpenGL ES 1.1** via `n72-gles` / KMSDRM)
* **RAM:** 128 MB LPDDR
* **OS:** `n72-linux` (Alpine Linux `armhf` with `n72-ui` touch launcher)
* **Controls:** Bluetooth Gamepad (tested with **PG-9028**) + Physical Home Button exit (`KEY_HOMEPAGE = 172`) — see [CONTROLS.md](CONTROLS.md)

---

## Key Technical Modifications (`ipod2g-gles1.patch`)

1. **Pure Native OpenGL ES 1.1 Backend (`gfx_opengl_legacy.c`):**
   * Replaced desktop OpenGL headers with `<GLES/gl.h>` and linked directly against `-lGLESv1_CM -lSDL2`, eliminating `gl4es` wrapper overhead on the 533 MHz ARM11 CPU.
   * Bypassed the desktop `OpenGL 2.1+` / `!is_es` startup check so `n72-gles` (`ES 1.1`) initializes natively.
   * Converted `glColor3f` calls to `glColor4f` and standardized vertex color arrays to 4 components (`RGBA`, `vlen = 4`) as required by OpenGL ES 1.1.
   * Added `glPixelStorei(GL_UNPACK_ALIGNMENT, 1)` to prevent row-stride skew on single-channel textures.
2. **90° Landscape Rotation & 4:3 Viewport (`gfx_opengl_legacy.c` & `gfx_sdl2.c`):**
   * Rotated the `GL_PROJECTION` matrix by `90.0f` degrees for sideways landscape play on the portrait `320x480` physical display.
   * Centered a true 4:3 N64 viewport (`glViewport(0, 27, 320, 426)`) with clean black sidebars and reported `426x320` dimensions to `sm64ex` so 3D models and HUD elements retain proper proportions.
3. **Software `2x2` `G_TX_MIRROR` & Transition Shader Fix (`gfx_pc.c` & `gfx_opengl_legacy.c`):**
   * PowerVR MBX Lite (`OpenGL ES 1.1`) lacks hardware `GL_MIRRORED_REPEAT`. Added pre-mirrored `2W x 2H` texture generation for `G_IM_FMT_IA` / `G_IM_FMT_I` alpha masks (fixing Mario's round shadow, tree shadows, and star/circle room transitions).
   * Fixed the screen transition shader (`0x01A00045`) under 4-component `RGBA` vertex colors so star and circle cutouts render cleanly instead of solid black boxes.
4. **`n72-ui` Launcher & Physical Home Button Exit (`sm64`, `sm64-run`, `sm64.desktop`):**
   * Integrated into the `n72-ui` touch home screen via `/usr/share/applications/sm64.desktop`.
   * Detached execution via `setsid` so `n72-ui` cleanly releases DRM/KMS while playing and restarts automatically upon exit.
   * Added a zero-buffer `/dev/input/event4` listener (`dd bs=16 count=1`) that exits the game and returns to `n72-ui` when the physical **Home button (`EV_KEY`, code `172` `KEY_HOMEPAGE`)** is pressed.

---

## Repository Contents

* `ipod2g-gles1.patch` — Complete `git diff` against `sm64ex` (`nightly` / `us` version) for native OpenGL ES 1.1.
* `sm64` & `sm64-run` — Detached DRM/KMS launcher scripts with framebuffer clearing and Home-button exit listener.
* `sm64.desktop` — `n72-ui` home screen launcher entry.
* `install.sh` — One-step installer script for `n72-linux`.
* `CONTROLS.md` — Bluetooth gamepad mapping & remapping guide.

---

## Step 1: Building from Source (Alpine Linux `armhf` Chroot)

Because the iPod touch 2G has 128 MB of RAM, cross-compiling inside an **Alpine Linux `armhf` chroot** (e.g., on x86_64 Linux or WSL2 with `qemu-arm-static`) is recommended:

1. Install build dependencies inside your Alpine `armhf` chroot:
   ```sh
   apk add build-base git python3 sdl2-dev mesa-dev
   ```
2. Clone `sm64ex` (`nightly` branch), place your legally dumped `baserom.us.z64` in the root folder, and apply `ipod2g-gles1.patch`:
   ```sh
   git clone --recursive https://github.com -b nightly
   cd sm64ex
   cp /path/to/baserom.us.z64 .
   git apply /path/to/ipod2g-gles1.patch
   ```
3. Compile for ARMv6zk + VFPv2 linked directly against native OpenGL ES 1.1 (`-lGLESv1_CM`):
   ```sh
   make -j$(nproc) VERSION=us RENDER_API=GL_LEGACY BETTERCAMERA=1 NODRAWINGDISTANCE=0 \
     OPT_FLAGS="-O2 -march=armv6zk -mfpu=vfp -mfloat-abi=hard" \
     LDFLAGS="-lGLESv1_CM -lSDL2 -lm -lpthread -ldl"
   ```
4. Rename the compiled binary (`build/us_pc/sm64.us.f3dex2e`) to **`sm64_native`**.

---

## Step 2: Installing on iPod touch 2G (`n72-linux`)

1. Copy your compiled `sm64_native` binary along with `install.sh`, `sm64`, `sm64-run`, and `sm64.desktop` into a folder on your iPod touch (e.g., `/root/sm64-install` via `scp` or SSH).
2. Run the installer via SSH:
   ```sh
   cd /root/sm64-install
   chmod +x install.sh
   ./install.sh
   ```
3. Tap the red **Mario 64** icon on your `n72-ui` home screen to launch.
4. Press the **physical Home button** on your iPod touch at any time to close the game and return to `n72-ui`.

---

## Step 3: Recommended Configuration (`sm64config.txt`)

For maximum framerate and crisp textures on PowerVR MBX Lite, run the game once to generate `/root/.local/share/sm64ex/sm64config.txt`, then set:
```text
vsync false
texture_filtering 0
bettercam_enable false
```

See [CONTROLS.md](CONTROLS.md) for Bluetooth gamepad button mappings and remapping instructions.

---

## Known Hardware Limitations

* **Affine / Diagonal Texture Warping on Large Close-Up Slopes:** The 2008 PowerVR MBX Lite GPU uses fixed-function OpenGL ES 1.1 hardware without per-pixel fragment shaders for full `w`-perspective division across large nearby polygons (such as castle lobby walls and entrance doors). Keeping `texture_filtering 0` (Nearest) minimizes visual seams while maintaining full native speed.
