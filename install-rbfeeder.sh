#!/bin/sh

echo -e "\e[32mUpdating\e[39m"
apt update

set -e
trap 'echo "[ERROR] Error in line $LINENO when executing: $BASH_COMMAND"' ERR

BUILD_DIRECTORY=${PWD}/rb24-builder
if [[ -d ${BUILD_DIRECTORY} ]]; then
echo -e "\e[1;32mRenaming existing folder \"rb24-builder\" by adding prefix \"old\" \e[0;39m"
mv ${BUILD_DIRECTORY} ${BUILD_DIRECTORY}-old-$RANDOM
fi

mkdir ${BUILD_DIRECTORY}

apt install -y lsb-release

## Detect OS
OS_ID=`lsb_release -si`
OS_RELEASE=`lsb_release -sr`
OS_VERSION=`lsb_release -sc`

echo " "
echo -e "\e[1;35mDETECTED OS VERSION" ${OS_ID} ${OS_RELEASE} ${OS_VERSION}  "\e[0;39m"
echo " "
echo -e "\e[1;32mInstalling dependencies \e[0;39m"
echo " "
sleep 3

apt install -y \
  git build-essential \
  debhelper \
  dh-sysuser \
  protobuf-c-compiler \
  libncurses-dev \
  libjansson-dev \
  libprotobuf-c-dev \
  libcurl4-openssl-dev \
  librtlsdr-dev \
  pkg-config \
  libglib2.0-dev

cd  ${BUILD_DIRECTORY}
echo " "
echo -e "\e[1;32mCloning rbfeeder source code \e[0;39m"
echo " "
sleep 3
git clone --depth 1 https://github.com/abcd567a/rbfeeder.git

cd  ${BUILD_DIRECTORY}/rbfeeder
echo " "
ARCH=$(dpkg --print-architecture)
if [[ "${ARCH}" != "armhf" && "${ARCH}" != "arm64" ]]; then
echo -e "\e[1;32mApplying patch to get a valid key... \e[0;39m"
sleep 3
RAND_HEX=$(hexdump -n 4 -e '1/4 "%08x"' /dev/urandom)
sed -i 's/ClientType getClientType(void) {/ClientType getClientType(void) { return CLIENT_TYPE__RPI;/' airnav_utils.c
sed -i "s/static long long unsigned serial = 0;/static long long unsigned serial = 0; return 0x10000000${RAND_HEX}ULL;/" airnav_utils.c
sed -i 's/int res = uname(buf);/int res = uname(buf); if (res == 0) strcpy(buf->machine, "aarch64");/' airnav_net.c
fi

echo " "
echo -e "\e[1;32mBuilding rbfeeder package \e[0;39m"
echo " "
sleep 3
dpkg-buildpackage -b
cd ../
echo " "
echo -e "\e[1;32mInstalling rbfeeder package \e[0;39m"
echo " "
sleep 3
dpkg -i rbfeeder_1.0.20_*.deb
usermod -aG plugdev rbfeeder
wget -O /etc/udev/rules.d/rtl-sdr.rules https://github.com/abcd567a/temp/raw/master/rtl-sdr.rules
echo " "
echo -e "\e[1;32mInstallation of rbfeeder completed \e[9;39m"
echo " "
sleep 3
echo " "
echo -e "\e[1;31mREBOOT COMPUTER \e[0;39m"
echo -e "\e[1;31mREBOOT COMPUTER \e[0;39m"
echo -e "\e[1;31mREBOOT COMPUTER \e[0;39m"
echo " "
