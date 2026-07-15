#!/usr/bin/env bash
#
# Script to generate zip test files
# Requires Linux with dd and mke2fs

source ./shared_linux.sh

assert_availability_binary dd
assert_availability_binary fallocate
assert_availability_binary mke2fs
assert_availability_binary mknod
assert_availability_binary setfattr
assert_availability_binary truncate
assert_availability_binary zip

VERSION=$( zip --version | head -n2 | tail -n1 | sed s'/This is Zip //;s/ .*$//' )

SPECIMENS_PATH="specimens/zip-${VERSION}"

if test -d ${SPECIMENS_PATH}
then
	echo "Specimens directory: ${SPECIMENS_PATH} already exists."

	exit ${EXIT_FAILURE}
fi

mkdir -p ${SPECIMENS_PATH}

set -e

USERNAME=$( whoami )

MOUNT_POINT="/mnt/ext"

sudo mkdir -p ${MOUNT_POINT}

IMAGE_SIZE=$(( 4096 * 1024 ))
SECTOR_SIZE=512

echo "Creating: ext4"
create_test_image_file_with_file_entries "ext4.raw" ${IMAGE_SIZE} ${SECTOR_SIZE} "-L ext4_test" "-O ^has_journal" "-t ext4"

sudo mount -o loop,rw "ext4.raw" ${MOUNT_POINT}

set +e

# defaults: --compression-method deflate --paths
echo "Creating: zip"
zip -r ${SPECIMENS_PATH}/ext4.zip ${MOUNT_POINT}

echo "Creating: zip; compression: store"
zip --compression-method store -r ${SPECIMENS_PATH}/ext4_compression_store.zip ${MOUNT_POINT}

echo "Creating: zip; compression: bzip"
zip --compression-method bzip2 -r ${SPECIMENS_PATH}/ext4_compression_bzip2.zip ${MOUNT_POINT}

echo "Creating: zip; option: junk paths"
zip --junk-paths -r ${SPECIMENS_PATH}/ext4_junk_paths.zip ${MOUNT_POINT}/testdir1

echo "Creating: zip; option: no directory entries"
zip --no-dir-entries -r ${SPECIMENS_PATH}/ext4_no_dir_entries.zip ${MOUNT_POINT}

# echo "Creating: zip; option: DOS names"
# zip --DOS-names -r ${SPECIMENS_PATH}/ext4_dos_names.zip ${MOUNT_POINT}/*

# minimum split size is 64 KB
# zip --split-size 65536 -r ${SPECIMENS_PATH}/ext4_dos_names.zip ${MOUNT_POINT}

# TODO: --notes
# TODO: --password

set -e

sudo umount ${MOUNT_POINT}

rm -f ext4.raw

exit ${EXIT_SUCCESS}
