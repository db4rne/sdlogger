#!/bin/sh

if [ -d "tools" ]; then
	# we are in the root directory
	echo "executing from project root directory"
elif [ -d "../tools" ]; then
	# we are in the tools directory
	echo "switching to project root directory"
	cd ..
else
	echo "ERROR: you must call this script from the tools directory or the root directory of the project"
	exit 1
fi

# source config variables
. tools/conf.sh

# make sure the directory for the firmware update exists
mkdir -p firmware_update/

# pack the tar archive
cd ${MPY_FOLDER}
tar -czf ../firmware_update/firmware.tar.gz *
cd ..

# create the version file for uota
CHECKSUM=$(sha256sum firmware_update/firmware.tar.gz | cut -d ' ' -f 1)
VER=$(tr -d '\r' < ${MPY_FOLDER}/version)

# write version file for uota
# only one line with the latest version is allowed
# example line:
# 2.0.1;firmware.tar.gz;0;8870f8b3bd8b54437f0a7f721cd3f3fe208e60638dcf36a9f4efe31dab58c548
echo "${VER};firmware.tar.gz;0;${CHECKSUM}" > firmware_update/latest

# print the version file for uota
echo "new latest file:"
cat firmware_update/latest


