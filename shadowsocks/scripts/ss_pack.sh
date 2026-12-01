#!/bin/sh

# Include only distributable plugin files, not device settings or custom hooks.
set -e
root=/koolshare
workdir=$(mktemp -d /tmp/ss-pack.XXXXXX)
trap 'rm -rf "$workdir"' 0
stage="$workdir/shadowsocks"

copy_group() {
	group=$1
	shift
	mkdir -p "$stage/$group"
	for file do
		cp "$root/$group/$file" "$stage/$group/$file" || return 1
	done
}

echo "开始打包…"
mkdir -p "$stage"
cp "$root/scripts/ss_install.sh" "$stage/install.sh"
cp "$root/scripts/uninstall_shadowsocks.sh" "$stage/uninstall.sh"
copy_group bin base64_encode chinadns-ng dnsmasq httping https_dns_proxy jq koolbox resolveip xray
copy_group scripts ss_conf_remove.sh ss_conf_restore.sh ss_config.sh ss_online_update.sh ss_pack.sh ss_proc_status.sh ss_reboot_job.sh ss_rule_update.sh ss_update.sh ss_v2ray_xray.sh ss_webtest.sh
copy_group webs Main_Ss_Content.asp Main_SsXray_Aggregate.asp
copy_group res all.png chn.png game.png gameV2.png gfw.png icon-shadowsocks.png shadowsocks.css ss-menu.js
copy_group res/layer layer.js
copy_group ss ssconfig.sh version
copy_group ss/cru china.sh foreign.sh
copy_group ss/rules cdn.txt chnroute.txt dnsmasq.postconf gfwlist.conf version

tar -czf "$workdir/shadowsocks.tar.gz" -C "$workdir" shadowsocks
mv -f "$workdir/shadowsocks.tar.gz" /tmp/shadowsocks.tar.gz
echo "打包完毕：/tmp/shadowsocks.tar.gz"
