import os
import signal
import sys
import time

# Must be set before importing board
os.environ["BLINKA_FT232H"] = "1"

import board
import digitalio
from epics import PV


SET_PV_NAME = "TURBO:RUN"
RBV_PV_NAME = "TURBO:RUN_RBV"

PIN_NAME = "D4"

running = True
requested_value = None
last_applied_value = None


def handle_exit(signum, frame):
    global running
    print("\nStopping bridge...")
    running = False


def on_set_change(pvname=None, value=None, **kwargs):
    global requested_value

    if value is None:
        return

    requested_value = int(value)


signal.signal(signal.SIGINT, handle_exit)
signal.signal(signal.SIGTERM, handle_exit)


def main():
    global requested_value
    global last_applied_value

    print("Starting TURBO EPICS FT232H bridge")
    print(f"Watching command PV: {SET_PV_NAME}")
    print(f"Updating readback PV: {RBV_PV_NAME}")
    print(f"Using FT232H pin: {PIN_NAME}")

    set_pv = PV(SET_PV_NAME)
    rbv_pv = PV(RBV_PV_NAME)

    if not set_pv.wait_for_connection(timeout=5):
        print(f"ERROR: could not connect to {SET_PV_NAME}")
        print("Start the IOC first.")
        sys.exit(1)

    if not rbv_pv.wait_for_connection(timeout=5):
        print(f"ERROR: could not connect to {RBV_PV_NAME}")
        print("Start the IOC first.")
        sys.exit(1)

    pin = None

    try:
        pin = digitalio.DigitalInOut(board.D4)
        pin.direction = digitalio.Direction.OUTPUT

        # Safe startup state
        pin.value = False
        rbv_pv.put(0, wait=True)
        set_pv.put(0, wait=True)

        requested_value = 0
        last_applied_value = 0

        set_pv.add_callback(on_set_change)

        print("Bridge is running.")
        print(f"  caput {SET_PV_NAME} START  -> D4 HIGH")
        print(f"  caput {SET_PV_NAME} STOP   -> D4 LOW")
        print("Press Ctrl+C to stop.")

        while running:
            if requested_value is not None and requested_value != last_applied_value:
                value = int(requested_value)

                if value == 1:
                    pin.value = True
                    rbv_pv.put(1, wait=True)
                    print("D4 HIGH / START")
                    last_applied_value = 1

                else:
                    pin.value = False
                    rbv_pv.put(0, wait=True)
                    print("D4 LOW / STOP")
                    last_applied_value = 0

            time.sleep(0.05)

    except Exception as e:
        print(f"ERROR in bridge: {e}")

    finally:
        print("Bridge shutting down.")

        if pin is not None:
            try:
                pin.value = False
                print("D4 forced LOW on shutdown.")
            except Exception as e:
                print(f"WARNING: could not force D4 LOW: {e}")

            try:
                pin.deinit()
            except Exception:
                pass

        try:
            rbv_pv.put(0, wait=True)
        except Exception:
            pass

        print("Bridge stopped.")


if __name__ == "__main__":
    main()
