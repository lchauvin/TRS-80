# TRS-80 Matrix Digital Rain Screensaver

A "Matrix"-style falling-characters screensaver for the TRS-80, developed
on a modern PC and deployed to real hardware via a TRS-IO / FreHD card.

Two implementations are included:

| File | Language | Speed | Difficulty |
|------|----------|-------|------------|
| `matrix.bas` | Level II BASIC | ~1 FPS (interpreted) | Easy -- type it in directly |
| `matrix.c` | C (z88dk cross-compiler) | ~15-20 FPS (compiled Z80) | Medium -- requires z88dk toolchain |

Both target the **Model I / Model III** (64 columns x 16 rows, monochrome).
The Python generator (`tools.py`) can also produce listings for the
**Model 4** (80 x 24).

---

## Part 1 -- Connecting to the TRS-IO from Your PC

### 1.1 Initial WiFi Setup (first time only)

When the TRS-IO has no WiFi credentials stored it starts its own access
point.

1. Power on the TRS-80 with the TRS-IO card installed.
2. On your Windows PC, open **Settings > Network & Internet > Wi-Fi** and
   look for a network named **TRS-IO** (or similar -- check the
   documentation that came with your card).
3. Connect to that access point.
4. Open a browser and go to **http://192.168.4.1** -- the TRS-IO
   configuration portal will appear.
5. Enter your home WiFi SSID and password.
6. Click **Save** and reboot the TRS-IO. It will now join your home
   network on every subsequent power-on.

### 1.2 Finding the TRS-IO IP Address

Once the card is on your home network you need its IP address.

| Method | How |
|--------|-----|
| **Router admin page** | Log in to your router (usually `192.168.1.1` or `192.168.0.1`) and look for a device called *TRS-IO* or *ESP32* in the DHCP client list. |
| **TRS-80 boot screen** | The TRS-IO may display its IP address on the TRS-80 screen during startup. |
| **Network scanner** | Run [Advanced IP Scanner](https://www.advanced-ip-scanner.com/) (free) on your PC and scan the local subnet. |

### 1.3 Accessing the Web Interface

1. Open a browser on your PC.
2. Navigate to `http://<trs-io-ip>` (for example `http://192.168.1.42`).
3. The TRS-IO dashboard lets you:
   - Upload disk images and individual files to the FreHD virtual hard
     drive.
   - Browse and install software from **RetroStore**.
   - Configure WiFi and other settings.

### 1.4 Transferring Files to the TRS-80

| Method | Steps |
|--------|-------|
| **Web interface** | Use the upload form in the TRS-IO dashboard to send `.BAS` or `.CMD` files to the FreHD virtual disk. |
| **SD card** | Remove the micro-SD card from the TRS-IO, mount it on your PC, copy files into the FreHD directory structure, and reinsert. |
| **RetroStore** | If you publish your program to RetroStore, it can be installed directly from the TRS-80. |

---

## Part 2 -- Running the BASIC Version

### Quick start (type it in)

The program is short enough to type directly into the TRS-80:

1. Power on the TRS-80 and get to the `READY` prompt.
2. Type each line of `matrix.bas` exactly as shown (line numbers first).
3. Type `RUN` and press Enter.
4. Press any key to exit the screensaver.

### Loading from disk

If you transferred `matrix.bas` to the FreHD:

```
LOAD "MATRIX/BAS"
RUN
```

### How it works

```
Screen memory layout (Model I / III)
-------------------------------------
Address 15360 (0x3C00) = row 0, col 0
Address 15361            = row 0, col 1
...
Address 15423            = row 0, col 63
Address 15424            = row 1, col 0
...
Address 16383 (0x3FFF)  = row 15, col 63
```

The program maintains three arrays across all 64 columns:

- `H(I)` -- the **head** row of column I (the leading edge of the rain)
- `T(I)` -- the **tail** row (the trailing eraser)
- `S(I)` -- a **speed counter** (columns move at different speeds)

Each frame:

1. For every column whose speed counter has reached zero, advance head and
   tail by one row.
2. `POKE` a random printable character at the head position.
3. `POKE` a space (32) at the tail position to erase the trail.
4. When the tail passes the bottom of the screen, reinitialise the column
   with a new random starting offset and trail length.
5. Mutate 8 random characters inside existing trails to create the
   "flickering" effect from the film.

`DEFINT A-Z` forces all variables to 16-bit integers, which is
significantly faster than the default floating-point mode.
Direct `POKE` to video RAM (starting at 15360) is much faster than
`PRINT` or `PRINT @`.

---

## Part 3 -- Building the C Version (z88dk)

The compiled version runs dramatically faster than BASIC because z88dk
produces native Z80 machine code.

### 3.1 Install z88dk

Download and install z88dk from <https://github.com/z88dk/z88dk>.

On Windows the easiest route is the pre-built nightly package.  Make sure
`zcc` is in your PATH.

### 3.2 Compile

```bash
zcc +trs80 -subtype=disk -create-app -o matrix matrix.c
```

This produces `MATRIX.CMD` -- a TRSDOS/LDOS executable.

### 3.3 Transfer and run

1. Copy `MATRIX.CMD` to the TRS-IO SD card (FreHD directory) or upload
   via the web interface.
2. On the TRS-80, at the TRSDOS/LDOS prompt:

```
MATRIX
```

### 3.4 Extra features in the C version

- **Bright head** -- the leading character of each raindrop is drawn as a
  full TRS-80 block graphic (character 191), making it stand out from the
  random-character trail.
- **More mutations** -- 16 trail characters are randomised per frame
  (vs. 8 in the BASIC version).
- **Adjustable frame delay** -- change the `FRAME_DELAY` constant in
  `matrix.c` and recompile.  Larger values slow the animation down.

---

## Part 4 -- The Python Generator

`tools.py` generates customised BASIC listings.  It requires Python 3.6+.

### Default listing (Model I / III, 64 x 16)

```bash
python tools.py
```

### Model 4 listing (80 x 24)

```bash
python tools.py --model4
```

### Customised listing saved to a file

```bash
python tools.py --trail-min 4 --trail-max 12 --speed 4 --mutations 4 -o custom.bas
```

### All options

| Flag | Default | Description |
|------|---------|-------------|
| `--model4` | off | Target Model 4 (80 x 24) |
| `-c`, `--columns` | 64 | Screen width |
| `-r`, `--rows` | 16 | Screen height |
| `--trail-min` | 3 | Shortest raindrop trail |
| `--trail-max` | 8 | Longest raindrop trail |
| `--speed` | 3 | Max speed factor (1 = fastest, N = slowest possible) |
| `--mutations` | 8 | Character mutations per frame (lower = faster) |
| `--char-low` | 33 | Lowest ASCII code used in the rain |
| `--char-high` | 122 | Highest ASCII code used in the rain |
| `-o`, `--output` | stdout | Write listing to a file |

---

## TRS-80 Quick Reference

| Topic | Detail |
|-------|--------|
| CPU | Zilog Z80A @ 1.774 MHz (Model I) / 2.03 MHz (Model III) |
| Video RAM | 0x3C00 -- 0x3FFF (1024 bytes, 64 x 16 characters) |
| Character set | 32--127 printable ASCII; 128--191 block graphics (2 x 3 pixels each) |
| Display | Monochrome (green or white phosphor depending on monitor) |
| Keyboard RAM | 0x3801 -- 0x3880 (memory-mapped matrix, active-high) |

---

## License

Public domain.  Do what you like with it.
