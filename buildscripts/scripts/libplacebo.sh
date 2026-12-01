#!/bin/bash -e

. ../../include/path.sh

build=_build$ndk_suffix

if [ "$1" == "build" ]; then
	true
elif [ "$1" == "clean" ]; then
	rm -rf $build
	exit 0
else
	exit 255
fi

unset CC CXX
meson setup $build --cross-file "$prefix_dir"/crossfile.txt \
	-Db_lto=true -Db_lto_mode=thin \
	-Dopengl=enabled -Dvulkan=disabled \
	-Dshaderc=disabled -Dglslang=disabled \
	-Dlcms=disabled -Dd3d11=disabled -Dunwind=disabled \
	-Ddemos=false -Dtests=false -Dbench=false -Dfuzz=false

grep -Eq "^#define PL_HAVE_OPENGL 1([[:space:]]|$)" "$build/src/include/libplacebo/config.h" || {
	echo "libplacebo PL_HAVE_OPENGL=1 is missing." >&2
	exit 1
}

ninja -C $build -j$cores
DESTDIR="$prefix_dir" ninja -C $build install

# add missing library for static linking
# this isn't "-lstdc++" due to a meson bug: https://github.com/mesonbuild/meson/issues/11300
${SED:-sed} '/^Libs:/ s|$| -lc++|' "$prefix_dir/lib/pkgconfig/libplacebo.pc" -i
