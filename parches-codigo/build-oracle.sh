#!/bin/bash
# Zandronum fork ARM ptitSeb aarch64, render software, OpenAL, SDL1.2 (Smok)
set -e
cd ~/mise-zandronum
mkdir -p sysroot
for d in debs/*.deb; do dpkg-deb -x "$d" sysroot; done
# pkg-config files for openal/sndfile/mpg123/fluidsynth point to /usr; fix prefix
SYS=$HOME/mise-zandronum/sysroot/usr
sed -i "s|^prefix=/usr|prefix=$SYS|" $SYS/lib/aarch64-linux-gnu/pkgconfig/*.pc
export PATH=$SYS/bin:$PATH
export PKG_CONFIG_PATH=$SYS/lib/aarch64-linux-gnu/pkgconfig:$SYS/share/pkgconfig
# sdl-config from deb
ls $SYS/bin/sdl-config && $SYS/bin/sdl-config --version || true
CMAKE=$HOME/mise-test/openarena/build-tools/bin/cmake
rm -rf build && mkdir build && cd build
$CMAKE ../src \
  -DCMAKE_BUILD_TYPE=Release \
  -DNO_GL=ON -DNO_FMOD=ON -DNO_GTK=ON \
  -DFORCE_INTERNAL_ZLIB=ON -DFORCE_INTERNAL_JPEG=ON -DFORCE_INTERNAL_BZIP2=ON -DFORCE_INTERNAL_GME=ON \
  -DSDL_INCLUDE_DIR=$SYS/include/SDL \
  -DSDL_LIBRARY="$SYS/lib/aarch64-linux-gnu/libSDL-1.2.so.0" \
  -DCMAKE_C_FLAGS="-I$SYS/include -mcpu=cortex-a53 -fcommon -Wno-error" \
  -DCMAKE_CXX_FLAGS="-I$SYS/include -mcpu=cortex-a53 -fcommon -Wno-error -std=gnu++14" \
  -DCMAKE_EXE_LINKER_FLAGS="-L$SYS/lib/aarch64-linux-gnu -Wl,--allow-shlib-undefined" \
  -DRELEASE_WITH_DEBUG_FILE=OFF \
  -DCMAKE_PREFIX_PATH=$SYS \
  2>&1 | tee ../configure.log | tail -40
