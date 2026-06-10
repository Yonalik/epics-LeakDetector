import os
import sys
import time

os.environ["BLINKA_FT232H"] = "1"

import board
import digitalio


def main():
    if len(sys.argv) < 2:
        print("Usage:")
        print("  python3 ft232h_control.py on")
        print("  python3 ft232h_control.py off")
        print("  python3 ft232h_control.py pulse 2")
        sys.exit(1)

    cmd = sys.argv[1].lower()

    pin = digitalio.DigitalInOut(board.D4)
    pin.direction = digitalio.Direction.OUTPUT

    try:
        if cmd == "on":
            pin.value = True
            print("D4 HIGH / ON")

        elif cmd == "off":
            pin.value = False
            print("D4 LOW / OFF")

        elif cmd == "pulse":
            seconds = float(sys.argv[2]) if len(sys.argv) > 2 else 1.0
            print(f"D4 HIGH for {seconds} seconds")
            pin.value = True
            time.sleep(seconds)
            pin.value = False
            print("D4 LOW / OFF")

        else:
            print(f"Unknown command: {cmd}")
            sys.exit(1)

    finally:
        if cmd in ["off", "pulse"]:
            pin.value = False
            pin.deinit()


if __name__ == "__main__":
    main()
