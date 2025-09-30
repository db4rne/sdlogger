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

if [ -z "$1" ] && [ -z "$MPREMOTE_INTERFACE" ]; then
	echo "usage: $0 </path/to/serial>"
	echo "first argument must be the interface to the micropython board"
	echo "more info can be found here: https://docs.micropython.org/en/latest/reference/mpremote.html#mpremote-command-connect"
	echo "it is also possible to set the variable MPREMOTE_INTERFACE in conf.sh"
	exit 1
elif [ ! -z "$1" ]; then
	MPREMOTE_INTERFACE=$1
fi

# install dependencies
python ${MPREMOTE_PATH} connect ${MPREMOTE_INTERFACE} mip install sdcard
python ${MPREMOTE_PATH} connect ${MPREMOTE_INTERFACE} mip install github:mkomon/uota

# install our own sources
for F in ${MPY_FOLDER}; do
	FILE=$(basename ${F})
	echo "copy file $FILE"
	python ${MPREMOTE_PATH} connect ${MPREMOTE_INTERFACE} fs cp ${FILE} :${FILE}
done

# reset board
python ${MPREMOTE_PATH} connect ${MPREMOTE_INTERFACE} soft-reset

