# Shared helper to fetch and patch mpv for download-deps.sh and ci.sh
MPV_PATCH_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../patches" && pwd)"

fetch_mpv_source() {
	local mpv_dir="$1"

	if [ ! -d "$mpv_dir" ]; then
		mkdir -p "$mpv_dir"
		(
			cd "$mpv_dir"
			git init
			git remote add origin https://github.com/FongMi/mpv.git
			git fetch --depth 1 origin "$v_mpv"
			git checkout FETCH_HEAD
			git apply -3 "$MPV_PATCH_DIR/mpv_video_shaders.patch"
			git apply "$MPV_PATCH_DIR/0001-command-add-estimated-frame-number-to-MPV_EVENT_TICK.patch"
			git apply "$MPV_PATCH_DIR/mpv_android_fdsan_fork.patch"
			git apply "$MPV_PATCH_DIR/mpv_fongmi_ffmpeg9_compat.patch"
			git apply "$MPV_PATCH_DIR/mpv_ndk27_dataspace_compat.patch"
			git apply "$MPV_PATCH_DIR/mpv_vo_gpu_aimagereader_highfps.patch"
			git apply "$MPV_PATCH_DIR/mpv_prefetch_per_file_options.patch"
		)
	fi
}
