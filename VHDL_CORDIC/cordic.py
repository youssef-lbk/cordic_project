import serial
import time
import random
import sys

# =========================
# CONFIG
# =========================

PORT = "COM9"
BAUD = 921600

EPOCHS_DEFAULT = 8000

# Temps pour laisser le réseau FPGA calculer après changement de sample
SETTLE_TIME = 0.08      # 50 ms

# Pause après une vraie update d'apprentissage
TRAIN_GAP = 0.02        # 10 ms

# Inférence lente pour observer l'affichage
TEST_TIME = 1.0

SHUFFLE_TRAIN = False

dataset = [
    (0, 0),
    (0, 1),
    (1, 0),
    (1, 1),
]


# =========================
# UART
# =========================

def make_byte(a, b, train):
    y = a ^ b

    byte = 0
    byte |= (a & 1) << 0      # bit 0 = A
    byte |= (b & 1) << 1      # bit 1 = B
    byte |= (y & 1) << 2      # bit 2 = Y = A xor B
    byte |= (train & 1) << 3  # bit 3 = mode train

    return byte


def send_byte(ser, a, b, train, verbose=False):
    y = a ^ b
    byte = make_byte(a, b, train)

    ser.write(bytes([byte]))
    ser.flush()

    if verbose:
        mode = "TRAIN" if train else "SETTLE/TEST"
        print(f"{mode} | A={a} B={b} Y={y} | byte=0b{byte:08b} 0x{byte:02X}")


# =========================
# ANTI-DÉCALAGE
# =========================

def train_sample_safe(ser, a, b):
    """
    Étape 1 : envoyer le sample en train=0.
    Le FPGA change sample_a/sample_b/sample_y, mais ne met PAS à jour les poids.
    On attend que le réseau calcule la bonne sortie pour CE sample.

    Étape 2 : renvoyer exactement le même sample en train=1.
    Cette fois, l'update utilise normalement une sortie déjà stabilisée.
    """

    # 1) placer le sample sans apprentissage
    send_byte(ser, a, b, train=0, verbose=False)
    time.sleep(SETTLE_TIME)

    # 2) faire l'update avec le même sample
    send_byte(ser, a, b, train=1, verbose=False)
    time.sleep(TRAIN_GAP)


def inference_sample_safe(ser, a, b):
    """
    Inférence fiable :
    on envoie le sample, on attend que le réseau se stabilise,
    puis on laisse l'affichage visible.
    """

    send_byte(ser, a, b, train=0, verbose=True)
    time.sleep(SETTLE_TIME)

    # On renvoie le même sample en mode test pour rafraîchir proprement les signaux
    send_byte(ser, a, b, train=0, verbose=False)
    time.sleep(TEST_TIME)


# =========================
# MODES
# =========================

def train(ser, epochs):
    print("\n=== APPRENTISSAGE ANTI-DÉCALAGE ===")
    print(f"epochs      = {epochs}")
    print(f"SETTLE_TIME = {SETTLE_TIME} s")
    print(f"TRAIN_GAP   = {TRAIN_GAP} s")

    for epoch in range(epochs):
        data = dataset.copy()

        if SHUFFLE_TRAIN:
            random.shuffle(data)

        for a, b in data:
            train_sample_safe(ser, a, b)

        if epoch % 100 == 0:
            print(f"epoch {epoch}/{epochs}")

    print("=== APPRENTISSAGE TERMINÉ ===")

    # Sortie propre du mode train
    for _ in range(20):
        send_byte(ser, 0, 0, train=0, verbose=False)
        time.sleep(0.02)

    print("Mode test forcé.")
    time.sleep(2)


def inference_once(ser):
    print("\n=== INFÉRENCE XOR ===")
    print("Attendu :")
    print("0 xor 0 = 0")
    print("0 xor 1 = 1")
    print("1 xor 0 = 1")
    print("1 xor 1 = 0")
    print()

    for a, b in dataset:
        inference_sample_safe(ser, a, b)
        print("---")


def debug_uart(ser):
    print("\n=== DEBUG UART TRÈS LENT ===")
    print("Regarde sur FPGA si A, B, Y, train sont corrects.")
    print("Ctrl+C pour arrêter.")

    try:
        while True:
            for train_mode in [0, 1]:
                print(f"\nMODE train={train_mode}")
                for a, b in dataset:
                    send_byte(ser, a, b, train=train_mode, verbose=True)
                    time.sleep(2)
    except KeyboardInterrupt:
        print("\nStop debug.")


def train_then_inference(ser):
    txt = input(f"Epochs [{EPOCHS_DEFAULT}] : ").strip()
    epochs = int(txt) if txt else EPOCHS_DEFAULT

    train(ser, epochs)
    inference_once(ser)


# =========================
# MAIN
# =========================

def open_serial():
    try:
        ser = serial.Serial(
            port=PORT,
            baudrate=BAUD,
            bytesize=serial.EIGHTBITS,
            parity=serial.PARITY_NONE,
            stopbits=serial.STOPBITS_ONE,
            timeout=1,
            write_timeout=1,
            xonxoff=False,
            rtscts=False,
            dsrdtr=False,
        )
    except serial.SerialException as e:
        print(f"Erreur ouverture port série : {e}")
        sys.exit(1)

    ser.reset_input_buffer()
    ser.reset_output_buffer()

    print(f"Port {PORT} ouvert à {BAUD} bauds.")
    print("Attente reset/stabilisation FPGA...")
    time.sleep(2)

    return ser


def main():
    ser = open_serial()

    try:
        while True:
            print("\n==============================")
            print("MENU")
            print("==============================")
            print("1 - Apprentissage")
            print("2 - Inférence une fois")
            print("3 - Apprentissage puis inférence")
            print("4 - Debug UART lent")
            print("q - Quitter")

            choice = input("Commande : ").strip().lower()

            if choice == "1":
                txt = input(f"Epochs [{EPOCHS_DEFAULT}] : ").strip()
                epochs = int(txt) if txt else EPOCHS_DEFAULT
                train(ser, epochs)

            elif choice == "2":
                inference_once(ser)

            elif choice == "3":
                train_then_inference(ser)

            elif choice == "4":
                debug_uart(ser)

            elif choice == "q":
                break

            else:
                print("Commande inconnue.")

    finally:
        ser.close()
        print("Port fermé.")


if __name__ == "__main__":
    main()