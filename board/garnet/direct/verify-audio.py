"""Check the QEMU WAV backend recorded the tone sent by the native client."""
import array
import io
import math
from pathlib import Path
import struct
import sys
import wave

capture = bytearray(Path(sys.argv[1]).read_bytes())
# Some QEMU versions leave both RIFF size fields at zero on guest power-off.
# Accept that exact PCM layout and derive the sizes from the saved capture.
if (capture[:24] == b"RIFF\0\0\0\0WAVEfmt \x10\0\0\0\x01\0\x02\0"
        and capture[36:44] == b"data\0\0\0\0" and (len(capture) - 44) % 4 == 0):
    struct.pack_into("<I", capture, 4, len(capture) - 8)
    struct.pack_into("<I", capture, 40, len(capture) - 44)

with wave.open(io.BytesIO(capture), "rb") as recording:
    if recording.getsampwidth() != 2:
        raise SystemExit("Expected signed 16-bit capture")
    channels = recording.getnchannels()
    rate = recording.getframerate()
    block = rate // 10
    strongest = 0.0
    for frames in iter(lambda: recording.readframes(block), b""):
        samples = array.array("h", frames)[::channels]
        if sys.byteorder != "little":
            samples.byteswap()
        if len(samples) != block:
            continue
        # Correlate with the 440 Hz signal sent by the guest.
        angle = 2 * math.pi * 440 / rate
        real = sum(sample * math.cos(angle * i) for i, sample in enumerate(samples))
        imag = sum(sample * math.sin(angle * i) for i, sample in enumerate(samples))
        strongest = max(strongest, 2 * math.hypot(real, imag) / block)
    if strongest < 100:
        raise SystemExit(f"440 Hz tone absent (peak amplitude {strongest:.1f})")
    print(f"440 Hz tone recorded through QEMU HDA (peak amplitude {strongest:.1f})")
