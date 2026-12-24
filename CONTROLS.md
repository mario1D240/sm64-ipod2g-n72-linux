# Controller & Hardware Button Mapping Guide

This guide covers Bluetooth gamepad setup, default **N64 -> PG-9028** button mappings, custom remapping via `sm64config.txt`, and physical iPod touch 2G hardware controls.

---

## 1. Default Button Mapping (PG-9028 Bluetooth Gamepad)

When paired in standard HID Gamepad mode on `n72-linux` (`/dev/input/event9`), SDL2 maps your controller to the Nintendo 64 controls as follows:

| N64 Control | PG-9028 Button | In-Game Action |
| :--- | :--- | :--- |
| **Control Stick** | **Left Analog Stick** | Move Mario / Navigate menus |
| **A Button** | **A (Bottom / South)** | Jump / Swim / Confirm selection |
| **B Button** | **X / B (Left / East)** | Punch / Kick / Dive / Grab / Cancel |
| **Z Trigger** | **L2 / R2 (Trigger)** | Crouch / Ground Pound / Long Jump / Backflip |
| **R Button** | **R1 (Right Bumper)** | Switch Lakitu Camera angle / Zoom in/out |
| **L Button** | **L1 (Left Bumper)** | Secondary trigger / Open Options in Pause Menu |
| **Start** | **Start** | Start game / Pause menu |
| **C-Buttons** | **Right Analog Stick** | Rotate camera (Up/Down/Left/Right) & First-Person Look (`C-Up`) |

---

## 2. Physical iPod touch 2G Controls

| iPod Hardware Button | Input Device | Function |
| :--- | :--- | :--- |
| **Home Button** | `/dev/input/event4` (`KEY_HOMEPAGE = 172`) | **Instant Exit:** Force-closes `sm64_native` and returns cleanly to the `n72-ui` touch launcher |
| **Volume Up / Down** | Hardware audio codec | Adjusts headphone/speaker volume |

---

## 3. How to Remap Buttons

### Method A: In-Game Options Menu (Easiest)
1. Launch **Mario 64** and load a save file.
2. Press **Start** to pause the game.
3. Press **R1** (or **L1**) to open the **Options** menu.
4. Select **Controls**, highlight any N64 button (`A`, `B`, `Z`, `Start`, `C-Up/Down/Left/Right`), press **A**, and press the desired button on your Bluetooth controller.
5. Exit the menu—your changes are automatically saved to `/root/.local/share/sm64ex/sm64config.txt`.

### Method B: Manual Hex Codes (`sm64config.txt`)
You can edit `/root/.local/share/sm64ex/sm64config.txt` directly over SSH. Each line accepts up to three SDL2 key/button hex codes (`1000`–`100f` represent SDL GameController buttons `0`–`15`, and `101a`/`101b` represent Left/Right triggers):

```text
key_a 0026 1000 1103
key_b 0033 1002 1101
key_start 0039 1006 ffff
key_l 002a 1009 1104
key_r 0036 100a 101b
key_z 0025 1007 101a
stick_deadzone 16
```

* **Note on `stick_deadzone`:** If your analog stick drifts slightly when centered, increase `stick_deadzone` from `16` to `24` or `32` in `sm64config.txt`.
