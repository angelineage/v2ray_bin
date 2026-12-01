#! /bin/sh

# shadowsocks script for AM380 merlin firmware
# by sadog (sadoneli@gmail.com) from koolshare.cn

sh /koolshare/ss/ssconfig.sh stop
sh /koolshare/scripts/ss_conf_remove.sh
sleep 1

# 如果dnsmasq是mounted状态，先恢复
MOUNTED=`mount|grep -o dnsmasq`
if [ -n "$MOUNTED" ];then
	echo "恢复原版 dnsmasq"
	killall dnsmasq >/dev/null 2>&1
	umount /usr/sbin/dnsmasq
	service restart_dnsmasq >/dev/null 2>&1
fi
TARGET_BIN="base64_encode cdns chinadns chinadns1 chinadns-ng dns2socks dnsmasq httping https_dns_proxy jq koolbox resolveip xray"

rm -rf /koolshare/ss/*
rm -rf /koolshare/scripts/ss_*
rm -rf /koolshare/webs/Main_Ss*
cd /koolshare/bin && rm -f $TARGET_BIN && cd /tmp
for name in base64 shuf netstat base64_decode; do
	link="/koolshare/bin/$name"
	[ -L "$link" ] || continue
	case "$name:$(readlink "$link")" in
		base64:/koolshare/bin/koolbox|shuf:/koolshare/bin/koolbox|netstat:/koolshare/bin/koolbox|base64_decode:/koolshare/bin/base64_encode)
			rm -f "$link" ;;
	esac
done
RES_FILES="all.png chn.png game.png gameV2.png gfw.png icon-shadowsocks.png shadowsocks.css ss-menu.js"
cd /koolshare/res && rm -rf $RES_FILES layer && cd /tmp
rm -rf /koolshare/res/ss_proc_status.htm
rm -rf /koolshare/res/gfwlist.png
find /koolshare/init.d/ -name "*socks5.sh" 2>/dev/null | xargs rm -rf

# remove start up command
sed -i '/ssconfig.sh/d' /koolshare/scripts/wan-start >/dev/null 2>&1
sed -i '/ssconfig.sh/d' /koolshare/scripts/nat-start >/dev/null 2>&1

dbus remove softcenter_module_shadowsocks_home_url
dbus remove softcenter_module_shadowsocks_install
dbus remove softcenter_module_shadowsocks_title
dbus remove softcenter_module_shadowsocks_description
dbus remove softcenter_module_shadowsocks_md5
dbus remove softcenter_module_shadowsocks_version

dbus remove ss_basic_enable
dbus remove ss_basic_version_local
dbus remove ss_basic_version_web
