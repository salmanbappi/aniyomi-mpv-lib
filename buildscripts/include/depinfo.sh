#!/bin/bash -e

## Dependency versions
# Make sure to keep v_ndk and v_ndk_n in sync, both are listed on the NDK download page

v_sdk=11076708_latest
v_ndk=r27d
v_ndk_n=27.3.13750724
v_sdk_platform=36
v_sdk_build_tools=36.0.0

v_lua=5.2.4
v_lua=5.2.4
v_unibreak=8.0
v_harfbuzz=14.6.0
v_fribidi=1.0.17
v_freetype=2.15.0
v_nghttp2=1.70.0
v_mbedtls=3.6.7
v_ffmpeg=n9.0.2
v_libxml2=2.15.4
v_fontconfig=2.18.3
v_curl=8.23.0
v_libplacebo=cf47c47f0e097399911cd571b90dbcb47b7250f7
v_mpv=8cf49d001d5ea881eca09751dc14572d3bddd443


## Dependency tree
# I would've used a dict but putting arrays in a dict is not a thing

dep_mbedtls=()
dep_dav1d=()
dep_libxml2=()
dep_ffmpeg=(mbedtls dav1d libxml2)
dep_freetype2=()
dep_fontconfig=(libxml2 freetype2)
dep_fribidi=()
dep_harfbuzz=()
dep_unibreak=()
dep_libass=(freetype2 fontconfig fribidi harfbuzz unibreak)
dep_lua=()
dep_libplacebo=()
dep_nghttp2=()
dep_curl=(mbedtls nghttp2)
dep_mpv=(ffmpeg libass lua libplacebo curl)
dep_mpv_android=(mpv)


## for CI workflow

# pinned ffmpeg revision
v_ci_ffmpeg=n9.0.2

# filename used to uniquely identify a build prefix
ci_tarball="prefix-n${v_ndk}-l${v_lua}-u${v_unibreak}-h${v_harfbuzz}-fr${v_fribidi}-ft${v_freetype}-x${v_libxml2}-fo${v_fontconfig}-m${v_mbedtls}-c${v_curl}-ff${v_ci_ffmpeg}-pl${v_libplacebo:0:8}-lto.tgz"
