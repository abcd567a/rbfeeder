#!/bin/sh

echo -e "\e[32mUpdating\e[39m"
apt update

set -e
trap 'echo "[ERROR] Error in line $LINENO when executing: $BASH_COMMAND"' ERR

INSTALL_DIRECTORY=${PWD}/rb24-builder
if [[ -d ${INSTALL_DIRECTORY} ]];
then
echo -e "\e[1;32mRenaming existing folder \"rb24-builder\" by adding prefix \"old\" \e[0;39m"
mv ${INSTALL_DIRECTORY} ${INSTALL_DIRECTORY}-old-$RANDOM
mkdir ${INSTALL_DIRECTORY}
fi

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

cd  ${INSTALL_DIRECTORY}
echo " "
echo -e "\e[1;32mCloning rbfeeder source code \e[0;39m"
echo " "
sleep 3
git clone --depth 1 https://github.com/abcd567a/rbfeeder.git
cd  ${INSTALL_DIRECTORY}/rbfeeder
echo " "
echo -e "\e[32mBuilding rbfeeder package \e[39m"
echo " "
sleep 3
dpkg-buildpackage -b
cd ../
echo " "
echo -e "\e[32mInstalling rbfeeder package \e[39m"
echo " "
sleep 3
dpkg -i rbfeeder_1.0.20_*.deb
usermod -aG plugdev rbfeeder
wget -O /etc/udev/rules.d/rtl-sdr.rules https://github.com/abcd567a/temp/raw/main/rtl-sdr.rules
echo " "
echo -e "\e[32mInstallation of rbfeeder completed \e[39m"
echo " "
sleep 3
echo " "
echo -e "\e[1;31mREBOOT COMPUTER \e[0;39m"
echo -e "\e[1;31mREBOOT COMPUTER \e[0;39m"
echo -e "\e[1;31mREBOOT COMPUTER \e[0;39m"
echo " "
