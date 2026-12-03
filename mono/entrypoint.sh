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

# Default the TZ environment variable to UTC.
TZ=${TZ:-UTC}
export TZ

# Set environment variable that holds the Internal Docker IP
INTERNAL_IP=$(ip route get 1 | awk '{for (i = 1; i < NF; i++) if ($i == "src") { print $(i + 1); exit }}')
export INTERNAL_IP

# Switch to the container's working directory
cd /home/container || exit 1

# Print the Mono version
printf "\033[1m\033[33mcontainer@skyport~ \033[0mmono --version | head -n 1\n"
mono --version | head -n 1

# End-of-life marker: the image sets YOLK_EOL_NAG_WARNING when its runtime no longer
# receives upstream security fixes. YOLK_EOL_NAG_DELAY (seconds, default 10) controls the pause.
if [ "${YOLK_EOL_NAG_WARNING+x}" ]; then
	echo "======================================================================"
	echo "DEPRECATION WARNING:"
	echo "This version of the Mono image has been marked as end-of-life."
	echo "Please migrate to a supported version as soon as possible to ensure"
	echo "continued security updates and support."
	echo "This image will be removed/disabled in the near future."
	echo "======================================================================"

	echo "Execution will continue in ${YOLK_EOL_NAG_DELAY:-10} seconds..."
	sleep "${YOLK_EOL_NAG_DELAY:-10}"
fi

# Optional SteamCMD update of a game installed in /home/container (Unturned and other Mono servers).
# Set SRCDS_APPID to enable it, AUTO_UPDATE=0 to skip it.
if [ -n "${SRCDS_APPID}" ] && { [ -z "${AUTO_UPDATE}" ] || [ "${AUTO_UPDATE}" = "1" ]; }; then
	if [ -x ./steamcmd/steamcmd.sh ]; then
		if [ -z "${STEAM_USER}" ]; then
			echo "Steam user is not set, using the anonymous user."
			STEAM_USER=anonymous
			STEAM_PASS=""
			STEAM_AUTH=""
		fi
		steam_args=(+force_install_dir /home/container +login "${STEAM_USER}")
		if [ "${STEAM_USER}" != "anonymous" ]; then
			steam_args+=("${STEAM_PASS}")
			[ -n "${STEAM_AUTH}" ] && steam_args+=("${STEAM_AUTH}")
		fi
		[ "${WINDOWS_INSTALL}" = "1" ] && steam_args+=(+@sSteamCmdForcePlatformType windows)
		[ -n "${HLDS_GAME}" ] && steam_args+=(+app_set_config 90 mod "${HLDS_GAME}")
		steam_args+=(+app_update 1007 +app_update "${SRCDS_APPID}")
		[ -n "${SRCDS_BETAID}" ] && steam_args+=(-beta "${SRCDS_BETAID}")
		[ -n "${SRCDS_BETAPASS}" ] && steam_args+=(-betapassword "${SRCDS_BETAPASS}")
		[ -n "${VALIDATE}" ] && steam_args+=(validate)
		steam_args+=(+quit)
		./steamcmd/steamcmd.sh "${steam_args[@]}" || echo "SteamCMD update failed; starting the installed version."
	else
		echo "SRCDS_APPID is set but ./steamcmd/steamcmd.sh is missing; skipping the update."
	fi
fi

# Convert all of the "{{VARIABLE}}" parts of the command into the expected shell
# variable format of "${VARIABLE}" before evaluating the string and automatically
# replacing the values.
PARSED=$(echo "${STARTUP}" | sed -e 's/{{/${/g' -e 's/}}/}/g' | eval echo "$(cat -)")

# Display the command we're running in the output, and then execute it with the env
# from the container itself.
printf "\033[1m\033[33mcontainer@skyport~ \033[0m%s\n" "$PARSED"
# shellcheck disable=SC2086
exec env ${PARSED}
