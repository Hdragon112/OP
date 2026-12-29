#!/bin/bash
clear

# 更新 Feeds
echo 'src-git noodles8 https://github.com/HDragon8/OpenWrt-Add;OP25' >>feeds.conf.default

./scripts/feeds update -a
./scripts/feeds install -a

# 移除 SNAPSHOT 标签
#sed -i 's,-SNAPSHOT,,g' include/version.mk
#sed -i 's,-SNAPSHOT,,g' package/base-files/image-config.in
#sed -i '/CONFIG_BUILDBOT/d' include/feeds.mk
#sed -i 's/;)\s*\\/; \\/' include/feeds.mk

## 更换noodles files ##
cp -rf ../PATCH/noodles/banner ./package/base-files/files/etc/
mkdir -p ./package/base-files/files/etc/profile.d
cp -rf ../PATCH/noodles/30-sysinfo.sh ./package/base-files/files/etc/profile.d/
cp -rf ../A-default-settings ./package/A-default-settings

rm -rf ./feeds/noodles8/legacy/openwrt_passwall/shadowsocks-rust
cp -rf ../impkgs/net/shadowsocks-rust ./package/shadowsocks-rust
sed -i 's/27ab5b2afac5dbd037e08767efada6ca38a6a64e72ce05358f7ca7fe9e4ca895/542396b6facd6af130920fe792a57df2c6d8be08e5eadcf5e87806ee4d6c30f9/g' package/shadowsocks-rust/Makefile


### Add luci-app-turboacc ###
curl -sSL https://raw.githubusercontent.com/Hdragon112/turboacc/main/add_turboacc.sh -o add_turboacc.sh && bash add_turboacc.sh

### Del PKG 部分 ###
rm -rf feeds/packages/net/{xray-core,v2ray-geodata,sing-box,chinadns-ng,dns2socks,hysteria,ipt2socks,microsocks,naiveproxy,shadowsocks-rust,shadowsocksr-libev,simple-obfs,tcping,v2ray-plugin,xray-plugin,geoview,shadow-tls,smartdns}
rm -rf feeds/luci/applications/{luci-app-frps,luci-app-frpc,luci-app-zerotier}

# 更换 golang 版本
#rm -rf ./feeds/packages/lang/golang
#git clone https://github.com/sbwml/packages_lang_golang -b 27.x feeds/packages/lang/golang

# apk
pushd feeds/luci
wget -qO- https://github.com/sbwml/r4s_build_script/raw/refs/heads/master/openwrt/patch/luci/applications/luci-app-package-manager/0001-luci-app-package-manager-support-installing-uploaded.patch | patch -p1
popd

# Build date and add date prefix
sed -i '/#Dropbear/i\sed -i '\''/BUILD_ID/d'\'' /etc/os-release\necho "BUILD_ID='\''R261229" >> /etc/os-release' package/A-default-settings/files/zzz-default-settings
sed -i "s|\$(VERSION_DIST_SANITIZED)-|\$(VERSION_DIST_SANITIZED)-$(TZ=Asia/Shanghai date +%Y%m%d)-|" include/image.mk

# Modify default IP
sed -i 's/192.168.1.1/192.168.100.252/g' package/base-files/files/bin/config_generate

### 测试修复 openclash 中文显示 ###
#rm -rf package/new/legacy/OpenClash/luci-app-openclash/po/zh_Hans

# 生成默认配置及缓存
rm -rf .config

./scripts/feeds update -i
./scripts/feeds install -a

#exit 0
