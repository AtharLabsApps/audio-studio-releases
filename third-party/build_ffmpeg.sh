#!/usr/bin/env bash
# Builds a static arm64 ffmpeg executable for Android (no network support).
# It ships as lib/arm64-v8a/libffmpeg.so so Android extracts it as an executable.
set -euo pipefail
ROOT=$(pwd)
WORK=$ROOT/build-ffmpeg
P=$WORK/prefix
OUT=$ROOT/app/src/main/jniLibs/arm64-v8a
TC=${ANDROID_NDK_LATEST_HOME:?}/toolchains/llvm/prebuilt/linux-x86_64/bin
export CC=$TC/aarch64-linux-android33-clang AR=$TC/llvm-ar RANLIB=$TC/llvm-ranlib STRIP=$TC/llvm-strip NM=$TC/llvm-nm
export CFLAGS="-O3 -fPIC"
mkdir -p "$WORK" "$P" "$OUT"
cd "$WORK"

fetch() { curl -fsSL --retry 3 -o "$2" "$1"; echo "$3  $2" | sha256sum -c -; mkdir -p "${2%.tar.gz}"; tar xzf "$2" -C "${2%.tar.gz}" --strip-components=1; }
fetch https://downloads.xiph.org/releases/ogg/libogg-1.3.5.tar.gz ogg.tar.gz 0eb4b4b9420a0f51db142ba3f9c64b333f826532dc0f48c6410ae51f4799b664
fetch https://downloads.xiph.org/releases/vorbis/libvorbis-1.3.7.tar.gz vorbis.tar.gz 0e982409a9c3fc82ee06e08205b1355e5c6aa4c36bca58146ef399621b0ce5ab
fetch https://downloads.xiph.org/releases/opus/opus-1.5.2.tar.gz opus.tar.gz 65c1d2f78b9f2fb20082c38cbe47c951ad5839345876e46941612ee87f9a7ce1
fetch https://downloads.sourceforge.net/project/lame/lame/3.100/lame-3.100.tar.gz lame.tar.gz ddfe36cab873794038ae2c1210557ad34857a4b6bdc515785d1da9e175b1da1e
fetch https://github.com/FFmpeg/FFmpeg/archive/refs/tags/n8.1.3.tar.gz ffmpeg.tar.gz 09f990289327d3ebfedf4fc15cae3f884a65dab7a5aac7bbb5b01ff83900efd9

export PKG_CONFIG_LIBDIR=$P/lib/pkgconfig
autobuild() { (cd "$1"; shift; ./configure --host=aarch64-linux-android --prefix="$P" --disable-shared --enable-static "$@" >/dev/null; make -j"$(nproc)" >/dev/null; make install >/dev/null); }
autobuild ogg
autobuild vorbis --with-ogg="$P" --disable-oggtest
autobuild opus --disable-doc --disable-extra-programs
autobuild lame --disable-frontend

cd ffmpeg
# Audio only: keeps the app small. Video files are still opened to extract their sound.
DECODERS=$(sed -n '/audio codecs/,/subtitles/p' libavcodec/allcodecs.c | grep -oE 'ff_[a-z0-9_]+_decoder' | sed 's/^ff_//; s/_decoder$//' | paste -sd,)
FILTERS=$(grep -oE 'ff_(af|asrc|asink)_[a-z0-9_]+' libavfilter/allfilters.c | sed -E 's/^ff_(af|asrc|asink)_//' | paste -sd,),concat
./configure --prefix="$P" --target-os=android --arch=aarch64 --enable-cross-compile \
  --cc="$CC" --ar="$AR" --ranlib="$RANLIB" --strip="$STRIP" --nm="$NM" \
  --pkg-config=pkg-config --pkg-config-flags=--static \
  --extra-cflags="-I$P/include -ffunction-sections -fdata-sections" --extra-ldflags="-L$P/lib -static -Wl,--gc-sections -Wl,-z,max-page-size=16384" --extra-libs=-lm \
  --enable-static --disable-shared --disable-autodetect --disable-network --disable-doc --disable-debug \
  --disable-ffplay --disable-ffprobe --disable-indevs --enable-indev=lavfi --disable-outdevs \
  --enable-libmp3lame --enable-libvorbis --enable-libopus \
  --disable-swscale --disable-hwaccels \
  --disable-decoders --enable-decoder="$DECODERS" \
  --disable-filters --enable-filter="$FILTERS" \
  --disable-encoders --enable-encoder=libmp3lame,libvorbis,libopus,aac,flac,wmav2,pcm_s16le,pcm_s24le,pcm_s32le,pcm_f32le,pcm_s16be,pcm_s24be \
  --disable-muxers --enable-muxer=aiff,mp3,wav,flac,ipod,mp4,ogg,opus,adts,asf,null,segment,pcm_s16le
make -j"$(nproc)" >/dev/null
"$STRIP" -o "$OUT/libffmpeg.so" ffmpeg
