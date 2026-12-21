#!/bin/bash
clear

# 更新 Feeds
./scripts/feeds update -a
./scripts/feeds install -a

# 移除 SNAPSHOT 标签
sed -i 's,-SNAPSHOT,,g' include/version.mk
sed -i 's,-SNAPSHOT,,g' package/base-files/image-config.in
sed -i '/CONFIG_BUILDBOT/d' include/feeds.mk
sed -i 's/;)\s*\\/; \\/' include/feeds.mk

### lede FW ###
rm -rf ./feeds/luci/applications/luci-app-firewall
cp -rf ../lede_luci/applications/luci-app-firewall ./feeds/luci/applications/luci-app-firewall

### rm luci-app-turboacc ###
#curl -sSL https://raw.githubusercontent.com/mufeng05/turboacc/main/add_turboacc.sh -o add_turboacc.sh && bash add_turboacc.sh
rm -rf ./package/turboacc/luci-app-turboacc
#rm -rf ./package/network/config/firewall4/patches/100-firewall4-hw-offload-ipv4-only-and-vendor-hnat.patch

### Del PKG 部分 ###
rm -rf feeds/packages/net/{xray-core,v2ray-geodata,sing-box,chinadns-ng,dns2socks,hysteria,ipt2socks,microsocks,naiveproxy,shadowsocks-rust,shadowsocksr-libev,simple-obfs,tcping,v2ray-plugin,xray-plugin,geoview,shadow-tls,smartdns}
rm -rf feeds/luci/applications/{luci-app-frps,luci-app-frpc,luci-app-zerotier}

# 更换 golang 版本
rm -rf ./feeds/packages/lang/golang
git clone https://github.com/sbwml/packages_lang_golang -b 27.x feeds/packages/lang/golang

# apk
pushd feeds/luci
wget -qO- https://github.com/sbwml/r4s_build_script/raw/refs/heads/master/openwrt/patch/luci/applications/luci-app-package-manager/0001-luci-app-package-manager-support-installing-uploaded.patch | patch -p1
popd

# Build date and add date prefix
sed -i '/#Dropbear/i\sed -i '\''/BUILD_ID/d'\'' /etc/os-release\necho "BUILD_ID='\''R261221" >> /etc/os-release' package/noodles/A-default-settings/files/zzz-default-settings
sed -i "s|\$(VERSION_DIST_SANITIZED)-|\$(VERSION_DIST_SANITIZED)-HYH252-$(TZ=Asia/Shanghai date +%Y%m%d)-|" include/image.mk

# Modify default IP
sed -i 's/192.168.100.2/192.168.100.251/g' package/base-files/files/bin/config_generate

### 测试修复 openclash 中文显示 ###
#rm -rf package/new/legacy/OpenClash/luci-app-openclash/po/zh_Hans

# 生成默认配置及缓存
rm -rf .config

./scripts/feeds update -i
./scripts/feeds install -a

#exit 0
