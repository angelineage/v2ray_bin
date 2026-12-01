# Xray-only 科学上网插件 for koolshare Merlin 380 ARM

基于 fancyss_arm380 精简重构：**仅保留 Xray 内核**，移除 SS / SSR / KoolGame / NaiveProxy / Hysteria2 / AnyTLS / haproxy 负载均衡等全部非 Xray 组件。

## 保留的能力

* **内核**：Xray（唯一内核，v26.6.1）
* **协议**：VLESS、VMess、Trojan、Trojan-Go（均由 Xray 处理）
* **传输**：TCP / WebSocket / HTTP/2 / gRPC / **XHTTP**（含 mode、extra）、XTLS Vision、Reality
* **功能**：Xray 本地聚合（leastPing / roundRobin / random）、多链接订阅、VLESS/VMess/Trojan 订阅导入
* **DNS**：ChinaDNS-NG + DoH（默认）或纯 DoH；保留 dnsmasq 域名分流与可选的 dnsmasq-fastlookup。
* **分流**：gfwlist / chnroute / 大陆白名单 / 全局 / 回国模式、访问控制、DNS 劫持

## 已移除

SS/SSR 原生内核及其插件、Shadowsocks 2022 节点入口、KoolGame 专用通道、KCPTUN / UDPspeeder / UDP2raw、HAProxy 负载均衡页、NaiveProxy / Hysteria2 / AnyTLS / Trojan-Go 独立二进制及历史版本回滚。Xray 本地聚合与游戏模式的 UDP 分流仍保留。

> 旧的国外 DNS 方案会在插件启动时迁移到 ChinaDNS-NG + DoH。

## 安装

离线安装包位于 `380_armv5_packge/latest/shadowsocks.tar.gz`，仅适用于 koolshare 梅林 380（内核 2.6.36.4、armv7）平台。在软件中心选择离线安装即可。

支持机型：RT-AC56U / AC68U / AC66U-B1 / AC1900P / AC87U / AC88U / AC3100 / AC3200 / AC5300；Netgear R6300V2 / R6400 / R6900 / R7000 / R8000 / R8500；Linksys EA6200~EA6900；华为 WS880。
