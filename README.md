### RadarBox24 Feeder packages for:</br>- Single Board Computers (SBC) - arm64 and armhf </br>- PC & Laptop amd64, x86_64, and i386 

RBFeeder is a ADS-B client software used by [AirNav](https://www.radarbox.com/) 
to decode Mode S messages and send to our processing servers.
You can find more information about usage in [RadarBox](https://www.radarbox.com/) website.
This software is based on open-source softwares provided by 
Oliver Jowett (mutability) [dump1090-mutability](https://github.com/mutability/dump1090)
 and [FlightAware dump1090-fa](https://github.com/flightaware/dump1090)
It is designed to build as a Debian package, but should also be buildable on
many other Linux or Unix-like systems.

### (A) Building under bullseye
```bash
$ git clone https://github.com/abcd567a/rbfeeder.git
$ cd rbfeeder
$ sudo apt-get install build-essential fakeroot debhelper librtlsdr-dev pkg-config dh-systemd libncurses5-dev protobuf-c-compiler libjansson-dev libglib2.0-dev libprotobuf-c-dev libcurl4-openssl-dev dh-sysuser devscripts librtlsdr-dev
$ dpkg-buildpackage -b --no-sign
```


### (B) Building under:<br/> (1) Debian (bookworm, trixie, and forky)<br/> (2) Ubuntu (jammy, noble, resolute, and tenacious)<br/> (3) LinuxMint (20.x, 22.x, LMDE6, and LMDE7)<br/> (4) MX Linux (23.x, and 25.x)

### (B.1) Automated build-and-install script: 
**Copy-paste following command in Terminal / SSH console and press Enter key. The script will build & install rbfeeder.**
```
sudo bash -c "$(wget -O - https://github.com/abcd567a/rbfeeder/raw/master/install-rbfeeder.sh)"
```

### (B.2) Manual Build & Install
 
```bash
$ sudo apt update 
$ sudo apt install git build-essential debhelper \
  dh-sysuser protobuf-c-compiler libncurses-dev \
  libjansson-dev libprotobuf-c-dev libcurl4-openssl-dev \
  librtlsdr-dev pkg-config libglib2.0-dev

$ git clone --depth 1 https://github.com/abcd567a/rbfeeder.git
$ cd rbfeeder
$ sudo dpkg-buildpackage -b
$ cd ../
$ sudo dpkg -i rbfeeder_1.0.20_*.deb
$ sudo usermod -aG plugdev rbfeeder
$ sudo wget -O /etc/udev/rules.d/rtl-sdr.rules https://github.com/abcd567a/temp/raw/main/rtl-sdr.rules
$ sudo reboot 
```
<br/>
<br/>
<br/>
<br/>



