#!/bin/bash -e

. ./include/depinfo.sh
. ./include/mpv-fetch.sh

[ -z "$IN_CI" ] && IN_CI=0
[ -z "$WGET" ] && WGET=wget

fetch_tarball () {
	local url="$1"
	local dest="$2"
	local tar_flags="$3"
	local tmp_archive="${dest}.tar.tmp"
	local attempt=1
	local max_attempts=5

	[ -d "$dest" ] && return 0

	while true; do
		rm -f "$tmp_archive"
		# Download to a temp file so retries re-request the origin URL (fresh redirects/JWTs)
		# instead of piping a truncated or expired response into tar.
		if $WGET "$url" -O "$tmp_archive"; then
			mkdir -p "$dest"
			if tar "${tar_flags}f" "$tmp_archive" -C "$dest" --strip-components=1; then
				rm -f "$tmp_archive"
				return 0
			fi
		fi
		rm -rf "$dest" "$tmp_archive"
		if [ "$attempt" -ge "$max_attempts" ]; then
			echo "Failed to fetch $url after $max_attempts attempts" >&2
			return 1
		fi
		sleep $((attempt * 2))
		attempt=$((attempt + 1))
	done
}

mkdir -p deps && cd deps

# mbedtls
fetch_tarball "https://github.com/Mbed-TLS/mbedtls/releases/download/mbedtls-$v_mbedtls/mbedtls-$v_mbedtls.tar.bz2" mbedtls -xj

# dav1d
[ ! -d dav1d ] && git clone --depth 1 https://github.com/videolan/dav1d

# ffmpeg
if [ ! -d ffmpeg ]; then
    git clone --branch $v_ffmpeg --depth 1 https://github.com/FFmpeg/FFmpeg ffmpeg
    #cd ffmpeg
    #git apply ../../patches/ffmpeg_force_mpegts.patch
    #cd ..
fi

# freetype2
[ ! -d freetype2 ] && git clone --depth 1 --recurse-submodules https://gitlab.freedesktop.org/freetype/freetype.git freetype2 -b VER-${v_freetype//./-}

# fribidi
fetch_tarball "https://github.com/fribidi/fribidi/releases/download/v$v_fribidi/fribidi-$v_fribidi.tar.xz" fribidi -xJ

# harfbuzz
fetch_tarball "https://github.com/harfbuzz/harfbuzz/releases/download/$v_harfbuzz/harfbuzz-$v_harfbuzz.tar.xz" harfbuzz -xJ

# unibreak
fetch_tarball "https://github.com/adah1972/libunibreak/releases/download/libunibreak_${v_unibreak//./_}/libunibreak-${v_unibreak}.tar.gz" unibreak -xz

# libxml2
fetch_tarball "https://gitlab.gnome.org/GNOME/libxml2/-/archive/v${v_libxml2}/libxml2-v${v_libxml2}.tar.gz" libxml2 -xz

# fontconfig
fetch_tarball "https://gitlab.freedesktop.org/fontconfig/fontconfig/-/archive/${v_fontconfig}/fontconfig-${v_fontconfig}.tar.gz" fontconfig -xz

# libass
[ ! -d libass ] && git clone --depth 1 https://github.com/libass/libass

# lua
fetch_tarball "https://www.lua.org/ftp/lua-$v_lua.tar.gz" lua -xz

# libplacebo
if [ ! -d libplacebo ]; then
	mkdir libplacebo
	(
		cd libplacebo
		git init
		git remote add origin https://github.com/FongMi/libplacebo.git
		git fetch --depth 1 origin "$v_libplacebo"
		git checkout FETCH_HEAD
		git submodule update --init --recursive --depth 1
	)
fi


# nghttp2 (HTTP/2 support for curl)
fetch_tarball "https://github.com/nghttp2/nghttp2/releases/download/v$v_nghttp2/nghttp2-$v_nghttp2.tar.xz" nghttp2 -xJ

# curl
fetch_tarball "https://curl.se/download/curl-$v_curl.tar.gz" curl -xz

# mpv
fetch_mpv_source mpv

cd ..
