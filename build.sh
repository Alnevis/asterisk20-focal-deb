#!/usr/bin/env bash
# Build Asterisk 20 LTS from upstream source and package as .deb via checkinstall.
# Result: asterisk-custom_<version>-1_amd64.deb in the source directory (/usr/src/asterisk-20*/).
#
# Target: Ubuntu 20.04 (focal) amd64, root required.
# Time:   ~45–60 min on 1 vCPU / 1 GB RAM VPS.
# Space:  ~2 GB peak in /usr/src during build.
#
# This script is idempotent — re-running over an existing build dir just re-compiles.

set -euo pipefail

# Refuse to run as non-root
if [ "$EUID" -ne 0 ]; then
    echo "must run as root: sudo bash build.sh"
    exit 1
fi

ASTERISK_MAJOR=20
ASTERISK_VERSION=${ASTERISK_VERSION:-20.19.0}      # override with env if desired
SRC_DIR=/usr/src
TARBALL="${SRC_DIR}/asterisk-${ASTERISK_MAJOR}.tar.gz"
EXTRACT="${SRC_DIR}/asterisk-${ASTERISK_VERSION}"

echo "=== 1/6 Install build dependencies ==="
apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y \
    build-essential wget pkg-config autoconf automake libtool \
    libjansson-dev libxml2-dev libsqlite3-dev uuid-dev libssl-dev \
    libedit-dev libsrtp2-dev libcurl4-openssl-dev libnewt-dev \
    libncurses5-dev checkinstall

echo "=== 2/6 Download tarball (if missing) ==="
cd "${SRC_DIR}"
if [ ! -f "${TARBALL}" ] && [ ! -d "${EXTRACT}" ]; then
    wget -q -O "${TARBALL}" \
        "https://downloads.asterisk.org/pub/telephony/asterisk/asterisk-${ASTERISK_MAJOR}-current.tar.gz"
fi
if [ ! -d "${EXTRACT}" ]; then
    tar xzf "${TARBALL}"
    # tar extracts as asterisk-20.X.Y, may not match our EXTRACT var exactly;
    # resolve actual directory
    EXTRACT=$(ls -d "${SRC_DIR}/asterisk-${ASTERISK_MAJOR}"* | head -1)
fi
cd "${EXTRACT}"

echo "=== 3/6 Asterisk-specific prereqs (contrib/scripts/install_prereq) ==="
DEBIAN_FRONTEND=noninteractive contrib/scripts/install_prereq install 2>&1 | tail -15

echo "=== 4/6 ./configure ==="
./configure --with-jansson-bundled --with-pjproject-bundled

echo "=== 5/6 make menuselect (defaults) + make -j1 ==="
make menuselect.makeopts
nice -n 19 make -j1    # ~30-50 minutes on 1 vCPU

echo "=== 6/6 Package via checkinstall ==="
VERSION_STR=$(basename "${EXTRACT}" | sed 's/asterisk-//')
# checkinstall creates asterisk-custom_<version>-1_amd64.deb AND installs it.
echo | checkinstall --install=yes --fstrans=no \
    --pkgname=asterisk-custom \
    --pkgversion="${VERSION_STR}" \
    --pkgrelease=1 \
    --pkgsource=downloads.asterisk.org \
    --pkglicense="GPL2" \
    --maintainer=root@localhost \
    --nodoc --default \
    make install 2>&1 | tail -20

# Sample configs + systemd unit (checkinstall doesn't do these)
make samples 2>&1 | tail -5
make config  2>&1 | tail -5

# Ensure asterisk user exists (checkinstall doesn't create it)
id asterisk &>/dev/null || useradd -r -d /var/lib/asterisk -s /sbin/nologin asterisk
chown -R asterisk:asterisk /var/lib/asterisk /var/log/asterisk /var/spool/asterisk 2>/dev/null || true

systemctl daemon-reload
systemctl enable asterisk || true
echo ""
echo "=== DONE ==="
echo ".deb package: $(ls -1 ${EXTRACT}/asterisk-custom*.deb 2>/dev/null | head -1)"
echo "Start with: systemctl start asterisk"
echo "Verify:     asterisk -rx 'core show version'"
