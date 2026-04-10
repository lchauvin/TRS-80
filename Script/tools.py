#!/usr/bin/env python3
"""
TRS-80 Matrix Screensaver Generator

Generates customisable Level II BASIC programs for the TRS-80 Matrix
"digital rain" screensaver.  Supports both Model I/III (64x16) and
Model 4 (80x24) screen geometries.

Usage examples:

    # Default (Model I/III, 64x16):
    python tools.py

    # Model 4 (80x24):
    python tools.py --model4

    # Custom trail length and speed, written to file:
    python tools.py --trail-min 4 --trail-max 12 --speed 4 -o myrainfall.bas

    # Fewer mutations for faster frame rate on slow machines:
    python tools.py --mutations 4 -o fast.bas
"""

import argparse
import sys


# ── BASIC generation ────────────────────────────────────────────────

def generate_basic(
    columns: int = 64,
    rows: int = 16,
    trail_min: int = 3,
    trail_max: int = 8,
    speed_max: int = 3,
    mutations: int = 8,
    char_low: int = 33,
    char_high: int = 122,
) -> str:
    """Return a complete Level II BASIC listing as a string."""

    char_range = char_high - char_low + 1
    trail_range = trail_max - trail_min + 1
    last_col = columns - 1
    vid_base = 15360
    if columns == 80 and rows == 24:
        vid_base = 15360            # Model 4 in 64-col mode starts here
                                    # too; adjust if using 80-col mode

    # Centre helper
    def centre(text: str, row: int) -> int:
        col = (columns - len(text)) // 2
        return row * columns + col

    title = "*** THE MATRIX ***"
    subtitle = "PRESS ANY KEY..."
    goodbye = "THE MATRIX HAS YOU..."

    title_pos = centre(title, rows // 2 - 1)
    sub_pos = centre(subtitle, rows // 2 + 1)
    bye_pos = centre(goodbye, rows // 2 - 1)

    lines = [
        f'1 REM *** MATRIX DIGITAL RAIN ***',
        f'2 REM *** TRS-80 SCREENSAVER  ***',
        f'3 DEFINT A-Z:RANDOM:CLS',
        f'4 PRINT@{title_pos},"{title}";',
        f'5 PRINT@{sub_pos},"{subtitle}";',
        f'6 IF INKEY$="" THEN 6',
        f'10 CLS:V={vid_base}',
        f'20 DIM H({last_col}),T({last_col}),S({last_col})',
        (
            f'30 FOR I=0 TO {last_col}:'
            f'H(I)=-RND({rows}):'
            f'T(I)=H(I)-RND({trail_range})-{trail_min}:'
            f'S(I)=RND({speed_max}):NEXT'
        ),
        f'100 FOR I=0 TO {last_col}',
        f'110 S(I)=S(I)-1:IF S(I)>0 THEN 160',
        f'120 S(I)=RND({speed_max}):H(I)=H(I)+1:T(I)=T(I)+1',
        (
            f'130 Y=H(I):IF Y>-1 AND Y<{rows}'
            f' THEN POKE V+Y*{columns}+I,RND({char_range})+{char_low}'
        ),
        (
            f'140 Y=T(I):IF Y>-1 AND Y<{rows}'
            f' THEN POKE V+Y*{columns}+I,32'
        ),
        (
            f'150 IF T(I)>{rows - 1}'
            f' THEN H(I)=-RND({rows}):'
            f'T(I)=H(I)-RND({trail_range})-{trail_min}:'
            f'S(I)=RND({speed_max})'
        ),
        f'160 NEXT',
        (
            f'170 FOR J=1 TO {mutations}:'
            f'I=RND({columns})-1:D=H(I)-T(I)'
        ),
        (
            f'180 IF D>1 THEN Y=T(I)+RND(D):'
            f'IF Y>-1 AND Y<{rows}'
            f' THEN POKE V+Y*{columns}+I,RND({char_range})+{char_low}'
        ),
        f'190 NEXT',
        f'200 IF INKEY$="" THEN 100',
        f'210 CLS:PRINT@{bye_pos},"{goodbye}";',
    ]
    return "\n".join(lines)


# ── CLI ─────────────────────────────────────────────────────────────

def main() -> None:
    p = argparse.ArgumentParser(
        description="Generate a TRS-80 BASIC Matrix screensaver listing."
    )

    p.add_argument(
        "--model4", action="store_true",
        help="Target Model 4 (80x24 instead of 64x16)",
    )
    p.add_argument(
        "-c", "--columns", type=int, default=None,
        help="Screen columns (default: 64, or 80 with --model4)",
    )
    p.add_argument(
        "-r", "--rows", type=int, default=None,
        help="Screen rows (default: 16, or 24 with --model4)",
    )
    p.add_argument(
        "--trail-min", type=int, default=3,
        help="Minimum raindrop trail length (default: 3)",
    )
    p.add_argument(
        "--trail-max", type=int, default=8,
        help="Maximum raindrop trail length (default: 8)",
    )
    p.add_argument(
        "--speed", type=int, default=3,
        help="Maximum speed factor 1..N (default: 3)",
    )
    p.add_argument(
        "--mutations", type=int, default=8,
        help="Random character mutations per frame (default: 8)",
    )
    p.add_argument(
        "--char-low", type=int, default=33,
        help="Lowest character code to use (default: 33 = '!')",
    )
    p.add_argument(
        "--char-high", type=int, default=122,
        help="Highest character code to use (default: 122 = 'z')",
    )
    p.add_argument(
        "-o", "--output", type=str, default=None,
        help="Write output to file instead of stdout",
    )

    args = p.parse_args()

    cols = args.columns or (80 if args.model4 else 64)
    rows = args.rows or (24 if args.model4 else 16)

    code = generate_basic(
        columns=cols,
        rows=rows,
        trail_min=args.trail_min,
        trail_max=args.trail_max,
        speed_max=args.speed,
        mutations=args.mutations,
        char_low=args.char_low,
        char_high=args.char_high,
    )

    if args.output:
        with open(args.output, "w", encoding="ascii", newline="\r\n") as f:
            f.write(code + "\n")
        print(f"Wrote {args.output}", file=sys.stderr)
    else:
        print(code)


if __name__ == "__main__":
    main()
