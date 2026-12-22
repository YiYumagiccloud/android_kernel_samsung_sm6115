### AnyKernel3 Ramdisk Mod Script
## Samsung Galaxy Tab A7 10.4 (2020) gta4l / gta4lwifi (SM-T505 / SM-T500)
## Linux 4.19.325-cip137-st21 + SukiSU-Nova (manual/inline hooks) + SUSFS v2.4.0

### AnyKernel setup
# global properties
properties() { '
kernel.string=LineageOS 4.19.325 + SukiSU-Nova + SUSFS v2.4.0 (gta4l / gta4lwifi)
do.devicecheck=1
do.modules=0
do.systemless=0
do.cleanup=1
do.cleanuponabort=0
device.name1=gta4l
device.name2=gta4lwifi
device.name3=gta4lxx
device.name4=gta4lserial
device.name5=
supported.versions=
supported.patchlevels=
supported.vendorpatchlevels=
'; } # end properties


### AnyKernel install
## boot files attributes
boot_attributes() {
set_perm_recursive 0 0 755 644 $RAMDISK/*;
set_perm_recursive 0 0 750 750 $RAMDISK/init* $RAMDISK/sbin;
} # end attributes

# boot shell variables
BLOCK=/dev/block/bootdevice/by-name/boot;
IS_SLOT_DEVICE=0;
RAMDISK_COMPRESSION=auto;
PATCH_VBMETA_FLAG=1;

# import functions/variables and setup patching - see for reference (DO NOT REMOVE)
. tools/ak3-core.sh;

# boot install: unpack the currently flashed boot image (ramdisk + dtb untouched),
# replace only the kernel Image.gz, repack everything else byte-identical.
dump_boot;

## Kernel modules: the kernel release string (vermagic) changes with this build,
## so the stock /vendor/lib/modules/*.ko will no longer load. Replace them in
## place with the matching modules shipped in modules/vendor/lib/modules/.
MODS="$AKHOME/modules/vendor/lib/modules";
if [ -d "$MODS" ]; then
  ui_print " ";
  ui_print "Installing matching kernel modules into /vendor/lib/modules...";
  if ! mount | grep -q " /vendor "; then
    mount -o ro -t auto /vendor 2>/dev/null || \
      mount -t ext4 -o ro /dev/block/mapper/vendor /vendor 2>/dev/null;
  fi;
  if mount | grep -q " /vendor "; then
    mount -o rw,remount -t auto /vendor 2>/dev/null;
    mkdir -p /vendor/lib/modules;
    cp -f "$MODS"/*.ko /vendor/lib/modules/;
    chown 0:0 /vendor/lib/modules/*.ko 2>/dev/null;
    chmod 644 /vendor/lib/modules/*.ko;
    for f in "$MODS"/*.ko; do
      n=$(basename "$f");
      /system/bin/chcon "u:object_r:vendor_file:s0" "/vendor/lib/modules/$n" 2>/dev/null;
    done;
    sync;
    mount -o ro,remount -t auto /vendor 2>/dev/null;
    ui_print "  Installed $(ls "$MODS"/*.ko | wc -l) modules to /vendor/lib/modules";
  else
    abort "ERROR: /vendor could not be mounted, refusing to flash kernel without matching modules. Mount /vendor in TWRP and flash again.";
  fi;
fi;

write_boot;
## end boot install
