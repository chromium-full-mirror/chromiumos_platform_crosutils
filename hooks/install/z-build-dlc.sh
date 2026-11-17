#!/bin/bash
# Copyright 2026 The ChromiumOS Authors
# Use of this source code is governed by a BSD-style license that can be
# found in the LICENSE file.

pack_scaled_dlc() {
  # ${D} is ${PORTAGE_BUILDDIR}/image; exit fast without spawning Python for
  # packages that do not stage scaled DLCs.
  if [[ ! -d "${D:-}/build/rootfs/dlc-scaled" ]]; then
    return 0
  fi

  # Skip in environments like the Bazel Stage 2 container (b/301462588), which
  # omits mksquashfs/unsquashfs/verity and stubs out build_dlc in build-image.
  local tool
  for tool in mksquashfs unsquashfs verity; do
    if ! type -P "${tool}" >/dev/null; then
      return 0
    fi
  done

  local pkg="${CATEGORY:-}/${PF:-}"
  einfo "Packing scaled DLC image for ${pkg} in ${PORTAGE_BUILDDIR:-}"

  # Named z-build-dlc.sh so install_hooks runs it after estrip,
  # gen-package-licenses.sh (writes build-info/license.json), and qa-elf.sh.
  # ${SYSROOT} (e.g. /build/octopus) resolves board overlay licenses.
  if ! /mnt/host/source/chromite/bin/build_dlc \
      --pack-scaled-builddir="${PORTAGE_BUILDDIR}" \
      --sysroot="${SYSROOT:-/}"; then
    die "Failed packing scaled DLC image for ${pkg}"
  fi
}

pack_scaled_dlc
