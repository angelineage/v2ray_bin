#!/bin/sh

. /koolshare/scripts/base.sh
main_url="https://raw.githubusercontent.com/angelineage/v2ray_bin/main/380_armv5_packge"

fetch() {
	if [ "$via_proxy" = 1 ]; then
		set -- --socks5-hostname 127.0.0.1:23456 "$@"
	fi
	curl --fail --silent --show-error --connect-timeout 8 --max-time 180 "$@"
}

update_ss() {
	via_proxy=0
	if [ "$(dbus get ss_basic_online_links_goss)" = 1 ] && netstat -nlp | grep -w 23456 | grep -q xray; then
		via_proxy=1
	fi
	version=$(fetch "$main_url/latest.txt") || return 1
	version=$(printf '%s\n' "$version" | tr -d '\r' | awk 'NR == 1 { print $1 }')
	case "$version" in
		''|*[!0-9A-Za-z._-]*) echo "在线版本信息无效。"; return 1 ;;
	esac
	dbus set ss_basic_version_web="$version"
	local_version=$(dbus get ss_basic_version_local)
	if [ "${local_version%-xray-only}" = "${version%-xray-only}" ]; then
		echo "已安装此版本：$version"
		return 0
	fi

	expected=$(fetch "$main_url/latest/md5sum.txt") || return 1
	expected=$(printf '%s\n' "$expected" | tr -d '\r' | awk 'NR == 1 { print tolower($1) }')
	case "$expected" in
		''|*[!0-9a-f]*) echo "更新包校验信息无效。"; return 1 ;;
	esac
	case ${#expected} in
		32) checksum=md5sum ;;
		64) checksum=sha256sum ;;
		*) echo "更新包校验格式不支持。"; return 1 ;;
	esac
	command -v "$checksum" >/dev/null 2>&1 || { echo "缺少校验工具：$checksum"; return 1; }
	workdir=$(mktemp -d /tmp/ss-update.XXXXXX) || return 1
	trap 'rm -rf "$workdir"' 0
	fetch -o "$workdir/package.tar.gz" "$main_url/latest/shadowsocks.tar.gz" || return 1
	actual=$("$checksum" "$workdir/package.tar.gz" | awk 'NR == 1 { print $1 }')
	if [ "$actual" != "$expected" ]; then
		echo "更新包校验不一致，已停止安装。"
		return 1
	fi
	tar -xzf "$workdir/package.tar.gz" -C "$workdir" || return 1
	[ -f "$workdir/shadowsocks/install.sh" ] || return 1
	# The firmware's offline installer expects /tmp/shadowsocks.
	if ! mkdir /tmp/shadowsocks; then
		echo "已有待安装目录，未覆盖。"
		return 1
	fi
	if ! cp -R "$workdir/shadowsocks/." /tmp/shadowsocks/; then
		rm -rf /tmp/shadowsocks
		return 1
	fi
	echo "更新包校验通过，开始安装。"
	if ! sh /tmp/shadowsocks/install.sh; then
		rm -rf /tmp/shadowsocks
		return 1
	fi
}

if ! update_ss; then
	echo "在线更新未完成，可通过软件中心使用离线包安装。"
	exit 1
fi
