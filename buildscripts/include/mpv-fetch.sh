# Shared helper to fetch and patch mpv for download-deps.sh and ci.sh
fetch_mpv_source() {
	local mpv_dir="$1"
	local patch_dir
	patch_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/../patches" && pwd)"

	if [ ! -d "$mpv_dir" ]; then
		mkdir -p "$mpv_dir"
		(
			cd "$mpv_dir"
			git init
			git remote add origin https://github.com/FongMi/mpv.git
			git fetch --depth 1 origin "$v_mpv"
			git checkout FETCH_HEAD
			git apply -3 "$patch_dir/mpv_video_shaders.patch"
			git apply "$patch_dir/0001-command-add-estimated-frame-number-to-MPV_EVENT_TICK.patch"
			git apply "$patch_dir/mpv_android_fdsan_fork.patch"
			git apply "$patch_dir/mpv_fongmi_ffmpeg9_compat.patch"
		)
	fi
}
