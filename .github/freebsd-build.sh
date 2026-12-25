#!/bin/sh
# Runs build.sh in a FreeBSD VM and copies the package back to work/pkg.
# For Linux with qemu-system-x86, qemu-utils, genisoimage, curl, xz and ssh.
set -e

# Images of old releases disappear, so raise this from time to time. Checksum:
# https://download.freebsd.org/releases/VM-IMAGES/<version>/amd64/Latest/CHECKSUM.SHA256
VERSION=15.2-RELEASE
SHA256=e07479cac65f61f44623b3251aeae53223887e0fc2347d84ed190f01e9d1425b
IMAGE=FreeBSD-${VERSION}-amd64-BASIC-CLOUDINIT-ufs.qcow2

cd "$(dirname "$0")/.."
REPO=$(pwd)
VM=$(mktemp -d)
trap 'kill $(cat "${VM}/pid" 2>/dev/null) 2>/dev/null || true; rm -rf "${VM}"' EXIT
cd "${VM}"

echo ">>> Downloading FreeBSD ${VERSION}"
curl -fsSL --retry 3 -o "${IMAGE}.xz" \
    "https://download.freebsd.org/releases/VM-IMAGES/${VERSION}/amd64/Latest/${IMAGE}.xz"
echo "${SHA256}  ${IMAGE}.xz" | sha256sum -c -
xz -d -T0 "${IMAGE}.xz"
qemu-img resize -q "${IMAGE}" 12G

# Settings for the first boot: root may log in with a key made for this run.
ssh-keygen -q -t ed25519 -N '' -C build -f key
echo 'instance-id: build' > meta-data
cat > user-data <<EOF
#cloud-config
users:
  - name: root
    ssh_authorized_keys:
      - $(cat key.pub)
write_files:
  - path: /etc/ssh/sshd_config
    append: true
    content: |
      PermitRootLogin prohibit-password
EOF
genisoimage -quiet -output seed.iso -volid cidata -joliet -rock user-data meta-data

echo ">>> Starting the VM"
qemu-system-x86_64 -accel kvm -accel tcg -cpu max -smp 2 -m 4096 \
    -display none -serial file:console.log -daemonize -pidfile pid \
    -drive "file=${IMAGE},if=virtio,cache=unsafe" -cdrom seed.iso \
    -netdev user,id=net,hostfwd=tcp:127.0.0.1:2222-:22 \
    -device virtio-net-pci,netdev=net

vm() {
	ssh -q -i key -p 2222 -o ConnectTimeout=5 -o StrictHostKeyChecking=no \
	    -o UserKnownHostsFile=/dev/null root@127.0.0.1 "$@"
}

TRIES=60
until vm true; do
	TRIES=$((TRIES - 1))
	if [ "${TRIES}" -eq 0 ]; then
		echo "The VM doesn't answer. Its console:"
		tail -n 50 console.log
		exit 1
	fi
	sleep 3
done

echo ">>> Building"
tar -C "${REPO}" --exclude=./work -cf - . | vm 'mkdir /root/plugin && tar -C /root/plugin -xf -'
vm 'env ASSUME_ALWAYS_YES=yes pkg install -qy -r FreeBSD-ports git-tiny libxml2 php85'
vm 'cd /root/plugin && .github/build.sh'
mkdir -p "${REPO}/work"
vm 'tar -C /root/plugin/work -cf - pkg' | tar -C "${REPO}/work" -xf -
ls -l "${REPO}/work/pkg"
