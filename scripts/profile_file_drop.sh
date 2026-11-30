#!/usr/bin/env bash
set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$PROJECT_ROOT"
source oni/odin_collections.sh

mkdir -p build/file_drop_profile
python3 -c 'from pathlib import Path; import struct; w=h=64; pixels=bytes([60,140,220,255])*(w*h); Path("build/file_drop_profile/preview.bmp").write_bytes(struct.pack("<2sIHHI",b"BM",54+len(pixels),0,0,54)+struct.pack("<IIIHHIIIIII",40,w,h,1,32,0,len(pixels),2835,2835,0,0)+pixels)'

odin build tools/file_drop_profile -vet -strict-style -o:speed \
	"${ODIN_COLLECTION_FLAGS[@]}" \
	-extra-linker-flags:"${ONI_SDL3_LINKER_FLAGS}-lfreetype -lharfbuzz" \
	-out:build/file_drop_profile/profile

# A visible X11 window avoids background throttling under Wayland compositors.
if [[ -z "${SDL_VIDEO_DRIVER:-}" && -n "${DISPLAY:-}" && "$(uname -s)" == Linux ]]; then
	env SDL_VIDEO_DRIVER=x11 ./build/file_drop_profile/profile
else
	./build/file_drop_profile/profile
fi
