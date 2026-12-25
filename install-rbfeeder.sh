#!/bin/bash

echo " "
echo -e "\e[1;32mUpdating ... \e[0;39m"
echo " "
sleep 3
apt update
apt install -y lsb-release
set -e
trap 'echo "[ERROR] Error in line $LINENO when executing: $BASH_COMMAND"' ERR

## Detect OS
OS_ID=`lsb_release -si`
OS_RELEASE=`lsb_release -sr`
OS_VERSION=`lsb_release -sc`

echo " "
echo -e "\e[1;95mDETECTED OS VERSION: \e[1;92m${OS_ID} ${OS_RELEASE} ${OS_VERSION} \e[0;39m"
echo " "
sleep 5

INSTALL_DIRECTORY="/usr/local/adsb"
mkdir -p "${INSTALL_DIRECTORY}"

BUILD_DIRECTORY="${INSTALL_DIRECTORY}/rb24-builder"
if [[ -d "${BUILD_DIRECTORY}" ]]; then
  echo -e "\e[1;32mRenaming existing folder \"rb24-builder\" by adding prefix \"old\" \e[0;39m"
  mv "${BUILD_DIRECTORY}" "${BUILD_DIRECTORY}-old-$RANDOM"
fi

mkdir -p "${BUILD_DIRECTORY}"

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
sleep 2
git clone --depth 1 https://github.com/abcd567a/rbfeeder.git

cd  ${BUILD_DIRECTORY}/rbfeeder
echo " "
ARCH=$(dpkg --print-architecture)
if [[ "${ARCH}" != "armhf" && "${ARCH}" != "arm64" ]]; then
echo -e "\e[1;32mApplying patch... \e[0;39m"
RAND_HEX=$(hexdump -n 4 -e '1/4 "%08x"' /dev/urandom)
sed -i 's/ClientType getClientType(void) {/ClientType getClientType(void) { return CLIENT_TYPE__RPI;/' airnav_utils.c
sed -i "s/static long long unsigned serial = 0;/static long long unsigned serial = 0; return 0x10000000${RAND_HEX}ULL;/" airnav_utils.c
sed -i 's/int res = uname(buf);/int res = uname(buf); if (res == 0) strcpy(buf->machine, "aarch64");/' airnav_net.c
fi

echo " "
echo -e "\e[1;32mBuilding rbfeeder package \e[0;39m"
echo " "
sleep 2
dpkg-buildpackage -b
cd ../
echo " "
echo -e "\e[1;32mInstalling rbfeeder package \e[0;39m"
echo " "
sleep 2
dpkg -i rbfeeder_1.0.20_*.deb
usermod -aG plugdev rbfeeder
wget -O /etc/udev/rules.d/rtl-sdr.rules https://github.com/abcd567a/temp/raw/master/rtl-sdr.rules

if [[ -d /run/systemd/system ]]; then
  systemctl restart rbfeeder
else
  echo -e "\e[1;32mCreating SysVinit Service file \"/etc/init.d/rbfeeder\"... \e[0;39m"
  SERVICE_FILE=/etc/init.d/rbfeeder
  cat <<'EOM' >${SERVICE_FILE}
#!/bin/bash
### BEGIN INIT INFO
# Provides:          rbfeeder
# Required-Start:    $network $remote_fs $syslog
# Required-Stop:     $network $remote_fs $syslog
# Default-Start:     2 3 4 5
# Default-Stop:      0 1 6
# Short-Description: AirNav RadarBox Feeder
### END INIT INFO

DAEMON=/usr/bin/rbfeeder
NAME=rbfeeder
PIDFILE=/var/run/$NAME.pid

test -x $DAEMON || exit 0

case "$1" in
  start)
    echo "Starting $NAME..."
    start-stop-daemon --start --quiet --background --make-pidfile --pidfile $PIDFILE --exec $DAEMON
    ;;
  stop)
    echo "Stopping $NAME..."
    start-stop-daemon --stop --quiet --pidfile $PIDFILE --retry 5
    rm -f $PIDFILE
    ;;
  restart)
    $0 stop
    sleep 1
    $0 start
    ;;
  status)
    if [ -f $PIDFILE ] && kill -0 $(cat $PIDFILE) 2>/dev/null; then
      echo "$NAME is running."
      exit 0
    else
      echo "$NAME is not running."
      exit 1
    fi
    ;;
  *)
    echo "Usage: /etc/init.d/$NAME {start|stop|restart|status}"
    exit 1
    ;;
esac

exit 0
EOM

  chmod 755 ${SERVICE_FILE}
  update-rc.d rbfeeder defaults
  service rbfeeder restart
fi

echo " "
echo -e "\e[1;32mInstallation of rbfeeder completed \e[0;39m"
echo " "
echo -e "\e[1;32m (1) Your receiver's valid key is saved in following file:\e[1;39m"
echo -e "\e[1;39m        /etc/rbfeeder.ini  \e[0;39m"
echo " "
echo -e "\e[1;32m (2) To claim your receiver go to following site:  \e[0;39m"
echo -e "\e[1;39m        https://www.airnavradar.com/sharing-data/claim  \e[0;39m"
echo -e "\e[1;32m     login to your Radarbox24 account, and follow instructions. \e[0;39m"
echo " "
echo -e "\e[1;32mSource code and compiled .deb package are saved in:\e[0;39m"
echo -e "\e[1;33m    ${BUILD_DIRECTORY} \e[0;39m"
echo ""
echo ""

