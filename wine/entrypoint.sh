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

stty columns 250 2>/dev/null || true
echo "Running on Debian $(cat /etc/debian_version)"
wine --version

STEAM_USER=${STEAM_USER:-anonymous}
if [ "${STEAM_USER}" == "anonymous" ]; then
    echo "Using anonymous user."
    STEAM_PASS=""
    STEAM_AUTH=""
else
    echo "user set to ${STEAM_USER}"
fi

## If AUTO_UPDATE is not set or is set to 1, run steamcmd to update the server
if [ -z "${AUTO_UPDATE}" ] || [ "${AUTO_UPDATE}" == "1" ]; then
    if [ -n "${SRCDS_APPID}" ]; then
        # shellcheck disable=SC2046,SC2086
        ./steamcmd/steamcmd.sh +force_install_dir /home/container +login "${STEAM_USER}" "${STEAM_PASS}" "${STEAM_AUTH}" $([[ "${WINDOWS_INSTALL}" == "1" ]] && printf %s '+@sSteamCmdForcePlatformType windows') $([[ -z ${HLDS_GAME} ]] || printf %s "+app_set_config 90 mod ${HLDS_GAME}") "+app_update ${SRCDS_APPID} $([[ -z ${SRCDS_BETAID} ]] || printf %s "-beta ${SRCDS_BETAID}") $([[ -z ${SRCDS_BETAPASS} ]] || printf %s "-betapassword ${SRCDS_BETAPASS}") ${INSTALL_FLAGS} $([[ "${VALIDATE}" == "1" ]] && printf %s 'validate')" $([[ "${UPDATE_STEAMWORKS}" == "1" ]] && printf %s '+app_update 1007') +quit
    else
        echo "No appid set. Starting Server"
    fi
else
    echo "Not updating game server as auto update was set to 0. Starting Server"
fi

if [[ "${XVFB}" == "1" ]]; then
    Xvfb :0 -screen 0 "${DISPLAY_WIDTH}x${DISPLAY_HEIGHT}x${DISPLAY_DEPTH}" &
fi

echo "First launch will throw some errors. Ignore them"

mkdir -p "${WINEPREFIX}"

WINE_GECKO_VERSION=${WINE_GECKO_VERSION:-2.47.4}
WINE_MONO_VERSION=${WINE_MONO_VERSION:-9.1.0}

# Gecko and Mono are fetched over HTTPS from WineHQ (no published checksums).
if [[ $WINETRICKS_RUN =~ gecko ]]; then
    echo "Installing Gecko"
    WINETRICKS_RUN=${WINETRICKS_RUN/gecko}
    for arch in x86 x86_64; do
        if [ ! -f "${WINEPREFIX}/gecko_${arch}.msi" ]; then
            curl -fsSL -o "${WINEPREFIX}/gecko_${arch}.msi" "https://dl.winehq.org/wine/wine-gecko/${WINE_GECKO_VERSION}/wine-gecko-${WINE_GECKO_VERSION}-${arch}.msi"
        fi
        wine msiexec /i "${WINEPREFIX}/gecko_${arch}.msi" /qn /quiet /norestart /log "${WINEPREFIX}/gecko_${arch}_install.log"
    done
fi

if [[ $WINETRICKS_RUN =~ mono ]]; then
    echo "Installing mono"
    WINETRICKS_RUN=${WINETRICKS_RUN/mono}
    if [ ! -f "${WINEPREFIX}/mono.msi" ]; then
        curl -fsSL -o "${WINEPREFIX}/mono.msi" "https://dl.winehq.org/wine/wine-mono/${WINE_MONO_VERSION}/wine-mono-${WINE_MONO_VERSION}-x86.msi"
    fi
    wine msiexec /i "${WINEPREFIX}/mono.msi" /qn /quiet /norestart /log "${WINEPREFIX}/mono_install.log"
fi

for trick in $WINETRICKS_RUN; do
    echo "Installing $trick"
    winetricks -q "$trick"
done

# Convert all of the "{{VARIABLE}}" parts of the command into the expected shell
# variable format of "${VARIABLE}" before evaluating the string and automatically
# replacing the values.
PARSED=$(echo "${STARTUP}" | sed -e 's/{{/${/g' -e 's/}}/}/g' | eval echo "$(cat -)")

# Display the command we're running in the output, and then execute it with the env
# from the container itself.
printf "\033[1m\033[33mcontainer@skyport~ \033[0m%s\n" "$PARSED"
# shellcheck disable=SC2086
exec env ${PARSED}
