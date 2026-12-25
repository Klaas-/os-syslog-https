#!/bin/sh
# Checks and builds the package into work/pkg. Runs as root on plain FreeBSD
# with git-tiny, libxml2 and php; needs no OPNsense, only its build framework.
set -e

# Raise with each major OPNsense version.
BRANCH=stable/26.7

for TREE in plugins core; do
	if [ ! -d "/usr/${TREE}" ]; then
		git clone -q --depth 1 --branch "${BRANCH}" \
		    "https://github.com/opnsense/${TREE}.git" "/usr/${TREE}"
	fi
done

# The files belong to another user here, which git refuses by default.
git config --global --add safe.directory "$(pwd)"

make lint
make package
