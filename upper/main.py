import threading

from pynput import keyboard, mouse

mouse_controller = mouse.Controller()
clicking = threading.Event()
stop_program = threading.Event()


def ask_interval():
    while True:
        try:
            value = float(input("Seconds between clicks (e.g. 0.5): "))
            if 0.01 <= value < float("inf"):
                return value
            print("Please enter a number that is at least 0.01.")
        except ValueError:
            print("That's not a number, try again.")


def click_loop(interval):
    while not stop_program.is_set():
        if clicking.wait(timeout=0.1):
            mouse_controller.click(mouse.Button.left)  # clicks at the cursor
            stop_program.wait(interval)


def on_press(key):
    if key == keyboard.Key.f1:
        if clicking.is_set():
            clicking.clear()
            print("Stopped.")
        else:
            clicking.set()
            print("Clicking...")
    elif key == keyboard.Key.esc:
        clicking.clear()
        stop_program.set()
        return False  # stops the keyboard listener


def main():
    interval = ask_interval()
    print("F1 = start/stop, Esc = quit")
    threading.Thread(target=click_loop, args=(interval,), daemon=True).start()
    with keyboard.Listener(on_press=on_press) as listener:
        listener.join()


if __name__ == "__main__":
    main()