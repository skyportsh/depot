#!/bin/bash
#
# Copyright (c) 2024-2026 Matt James, the Matt James Foundation (MJF) and contributors
#
# Permission is hereby granted, free of charge, to any person obtaining a copy
# of this software and associated documentation files (the "Software"), to deal
# in the Software without restriction, including without limitation the rights
# to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
# copies of the Software, and to permit persons to whom the Software is
# furnished to do so, subject to the following conditions:
#
# The above copyright notice and this permission notice shall be included in all
# copies or substantial portions of the Software.
#
# THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
# IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
# FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
# AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
# LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
# OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
# SOFTWARE.
#

# Give everything time to initialize for preventing SteamCMD deadlock
sleep 1

# Default the TZ environment variable to UTC.
TZ=${TZ:-UTC}
export TZ

# Set environment variable that holds the Internal Docker IP
INTERNAL_IP=$(ip route get 1 | awk '{for (i = 1; i < NF; i++) if ($i == "src") { print $(i + 1); exit }}')
export INTERNAL_IP

# Proton image: prepare the compatibility data of the game and a virtual display.
if [ -f "/usr/local/bin/proton" ]; then
	if [ -z "${SRCDS_APPID}" ]; then
		echo "----------------------------------------------------------------------------------"
		echo "WARNING: SRCDS_APPID is missing and must be set when using Proton."
		echo "The server will now terminate."
		echo "----------------------------------------------------------------------------------"
		exit 1
	fi

	mkdir -p "/home/container/.steam/steam/steamapps/compatdata/${SRCDS_APPID}"
	export STEAM_COMPAT_CLIENT_INSTALL_PATH="/home/container/.steam/steam"
	export STEAM_COMPAT_DATA_PATH="/home/container/.steam/steam/steamapps/compatdata/${SRCDS_APPID}"

	if [ "${PROTON_AUTO_XVFB}" == "1" ] && [ -z "${DISPLAY}" ] && command -v Xvfb >/dev/null 2>&1; then
		XVFB_DISPLAY_FILE=$(mktemp)
		Xvfb -displayfd 3 -screen 0 1024x768x24 -nolisten tcp 3>"${XVFB_DISPLAY_FILE}" >/dev/null 2>&1 &
		for _ in $(seq 1 50); do
			[ -s "${XVFB_DISPLAY_FILE}" ] && break
			sleep 0.1
		done
		if [ -s "${XVFB_DISPLAY_FILE}" ]; then
			DISPLAY=":$(head -n 1 "${XVFB_DISPLAY_FILE}")"
			export DISPLAY
		else
			echo "WARNING: failed to start Xvfb, Proton may hang without a display"
		fi
		rm -f "${XVFB_DISPLAY_FILE}"
	fi
fi

# Switch to the container's working directory
cd /home/container || exit 1

# Convert all of the "{{VARIABLE}}" parts of the command into the expected shell
# variable format of "${VARIABLE}" before evaluating the string and automatically
# replacing the values.
PARSED=$(echo "${STARTUP}" | sed -e 's/{{/${/g' -e 's/}}/}/g' | eval echo "$(cat -)")

## just in case someone removed the defaults.
if [ -z "${STEAM_USER}" ] || [ "${STEAM_USER}" == "anonymous" ]; then
	echo "Using anonymous user."
	STEAM_USER=anonymous
	STEAM_PASS=""
	STEAM_AUTH=""
else
	echo "user set to ${STEAM_USER}"
fi

## if auto_update is not set or to 1 update
if [ -z "${AUTO_UPDATE}" ] || [ "${AUTO_UPDATE}" == "1" ]; then
	if [ -n "${SRCDS_APPID}" ]; then
		# Arguments are built as an array: variable values are passed as single words, never re-split.
		STEAMCMD_ARGS=(+force_install_dir /home/container)
		[ "${WINDOWS_INSTALL}" == "1" ] && STEAMCMD_ARGS+=(+@sSteamCmdForcePlatformType windows)
		STEAMCMD_ARGS+=(+login "${STEAM_USER}")
		[ -n "${STEAM_PASS}" ] && STEAMCMD_ARGS+=("${STEAM_PASS}")
		[ -n "${STEAM_AUTH}" ] && STEAMCMD_ARGS+=("${STEAM_AUTH}")
		[ -n "${HLDS_GAME}" ] && STEAMCMD_ARGS+=(+app_set_config 90 mod "${HLDS_GAME}")
		STEAMCMD_ARGS+=(+app_update "${SRCDS_APPID}")
		[ -n "${SRCDS_BETAID}" ] && STEAMCMD_ARGS+=(-beta "${SRCDS_BETAID}")
		[ -n "${SRCDS_BETAPASS}" ] && STEAMCMD_ARGS+=(-betapassword "${SRCDS_BETAPASS}")
		if [ -n "${INSTALL_FLAGS}" ]; then
			# shellcheck disable=SC2206
			STEAMCMD_ARGS+=(${INSTALL_FLAGS})
		fi
		[ "${VALIDATE}" == "1" ] && STEAMCMD_ARGS+=(validate)
		[ "${UPDATE_STEAMWORKS}" == "1" ] && STEAMCMD_ARGS+=(+app_update 1007)
		STEAMCMD_ARGS+=(+quit)

		./steamcmd/steamcmd.sh "${STEAMCMD_ARGS[@]}"
	else
		echo "No appid set. Starting Server"
	fi
else
	echo "Not updating game server as auto update was set to 0. Starting Server"
fi

# Display the command we're running in the output, and then execute it with the env
# from the container itself.
printf "\033[1m\033[33mcontainer@skyport~ \033[0m%s\n" "$PARSED"
# shellcheck disable=SC2086
exec env ${PARSED}
