"""Reply once to the Android Wi-Fi test app."""

import socket
from ipaddress import IPv4Address

PORT = 42123


def main():
    try:
        address = IPv4Address(input("Laptop Wi-Fi IPv4 address: ").strip())
        if address.is_unspecified or address.is_multicast or int(address) == 0xFFFFFFFF:
            raise ValueError("Enter the address assigned to your Wi-Fi adapter.")
        # Listen on the chosen adapter and stop after one connection.
        with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as listener:
            listener.bind((str(address), PORT))
            listener.listen(1)
            listener.settimeout(120)
            print(f"Waiting on TCP port {PORT} for up to 2 minutes.", flush=True)
            connection, remote = listener.accept()
            with connection:
                connection.settimeout(3)
                connection.sendall(b"N")
            print(f"Sent the test reply to {remote[0]}.")
    except (OSError, ValueError, EOFError) as error:
        print(f"Listener stopped: {error}")
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
