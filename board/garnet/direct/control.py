import socket
import sys
import time

channel, commands = sys.argv[1], sys.argv[2:]
with socket.socket(socket.AF_UNIX) as connection:
    connection.connect(f"/tmp/quartz-direct-{channel}.sock")
    connection.settimeout(0.35)
    def read():
        while True:
            try:
                packet = connection.recv(65536)
            except TimeoutError:
                return
            if not packet:
                return
            if channel == "shell":
                sys.stdout.buffer.write(packet)
    read()
    if channel == "hmp":
        keys = {" ": "spc", ".": "dot", "-": "minus"}
        commands = [
            expanded
            for command in commands
            for expanded in (
                [f"sendkey {keys.get(char, char)}" for char in command[5:]]
                if command.startswith("type:") else [command]
            )
        ]
    for command in commands:
        if command.startswith("wait:"):
            time.sleep(float(command[5:]))
        else:
            connection.sendall((command + "\n").encode())
        read()
