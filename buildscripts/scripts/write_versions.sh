# Credit goes to jmir1
# get versions from source code
MPV_VERSION=$(cat buildscripts/deps/mpv/_build$1/common/version.h | grep "#define VERSION" | cut -d '"' -f 2)
LIBPLACEBO_VERSION=$(cat buildscripts/deps/libplacebo/_build$1/src/version.h | grep "#define BUILD_VERSION" | cut -d '"' -f 2)
FFMPEG_VERSION=$(echo $(cd buildscripts/deps/ffmpeg/ && git rev-parse --short HEAD))
# get build date from compiled object file (fall back to UTC date under LTO bitcode)
OBJ="buildscripts/deps/mpv/_build$1/libmpv.so.p/common_version.c.o"
if readelf -h "$OBJ" >/dev/null 2>&1; then
	START_RODATA=0x$(readelf "$OBJ" -S | grep .rodata | cut -d ' ' -f 27)
	START=0x$(readelf "$OBJ" -s | grep mpv_builddate | cut -d ' ' -f 7)
	SIZE=$(readelf "$OBJ" -s | grep mpv_builddate | cut -d ' ' -f 11)
	SKIP=$(($START_RODATA + $START - 1))
	dd if="$OBJ" of=date.txt bs=1 skip=$SKIP count=$SIZE
	DATE=$(cat date.txt)
	rm date.txt
else
	DATE=$(date -u '+%b %e %Y %T')
fi
# write versions to Utils.kt
sed -i "s/%MPV_VERSION%/$MPV_VERSION/g" lib/src/main/java/is/xyz/mpv/Utils.kt
sed -i "s/%LIBPLACEBO_VERSION%/$LIBPLACEBO_VERSION/g" lib/src/main/java/is/xyz/mpv/Utils.kt
sed -i "s/%FFMPEG_VERSION%/$FFMPEG_VERSION/g" lib/src/main/java/is/xyz/mpv/Utils.kt
sed -i "s/%DATE%/$DATE/g" lib/src/main/java/is/xyz/mpv/Utils.kt