#!/usr/bin/env bash
set -euo pipefail

VM_NAME="$1"
RAM="$2"
CPUS="$3"
DISK_GB="$4"
MEDIA_PATH="$5"
HOSTONLY_NET="$6"
DISK_PATH="${HOME}/VirtualBox VMs/${VM_NAME}/${VM_NAME}.vdi"

echo "Creating VM: ${VM_NAME}"
VBoxManage createvm --name "${VM_NAME}" --register
VBoxManage modifyvm "${VM_NAME}" --ostype Ubuntu_64 --memory "${RAM}" --cpus "${CPUS}" \
  --nic1 hostonly --hostonlyadapter1 "${HOSTONLY_NET}" --audio none --vram 16 --usb off

mkdir -p "${HOME}/VirtualBox VMs/${VM_NAME}"

if [[ "${MEDIA_PATH}" == *.vdi ]]; then
  VBoxManage storagectl "${VM_NAME}" --name "SATA Controller" --add sata --controller IntelAhci
  VBoxManage clonemedium disk "${MEDIA_PATH}" "${DISK_PATH}" --format VDI
  VBoxManage storageattach "${VM_NAME}" --storagectl "SATA Controller" --port 0 --device 0 \
    --type hdd --medium "${DISK_PATH}"
else
  VBoxManage createmedium disk --filename "${DISK_PATH}" --size $((DISK_GB * 1024))
  VBoxManage storagectl "${VM_NAME}" --name "SATA Controller" --add sata --controller IntelAhci
  VBoxManage storageattach "${VM_NAME}" --storagectl "SATA Controller" --port 0 --device 0 \
    --type hdd --medium "${DISK_PATH}"

  VBoxManage storagectl "${VM_NAME}" --name "IDE Controller" --add ide
  VBoxManage storageattach "${VM_NAME}" --storagectl "IDE Controller" --port 0 --device 0 \
    --type dvddrive --medium "${MEDIA_PATH}"
fi

VBoxManage modifyvm "${VM_NAME}" --boot1 dvd --boot2 disk --rtcuseutc on
VBoxManage modifyvm "${VM_NAME}" --nic2 nat
VBoxManage startvm "${VM_NAME}" --type headless
echo "✅ VM ${VM_NAME} created and started."

