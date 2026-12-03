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

BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${BLUE}-------------------------------------------------${NC}"
echo -e "${YELLOW}MongoDB Version:${NC}" && mongod --version | head -n 1
echo -e "${YELLOW}NodeJS Version:${NC} $(node -v)"
echo -e "${YELLOW}Python Version:${NC} $(python3 --version)"
echo -e "${BLUE}-------------------------------------------------${NC}"

# Convert all of the "{{VARIABLE}}" parts of the command into the expected shell
# variable format of "${VARIABLE}" before evaluating the string and automatically
# replacing the values.
PARSED=$(echo "${STARTUP}" | sed -e 's/{{/${/g' -e 's/}}/}/g' | eval echo "$(cat -)")

mkdir -p /home/container/mongodb
echo -e "${YELLOW}starting MongoDB...${NC}"
mongod --fork --dbpath /home/container/mongodb/ --bind_ip 127.0.0.1 --port 27017 --logpath /home/container/mongod.log --logRotate reopen --logappend
until nc -z -w5 127.0.0.1 27017; do echo 'Waiting for mongodb connection...'; sleep 5; done

printf "\033[1m\033[33mcontainer@skyport~ \033[0m%s\n" "$PARSED"
# The bot is not exec'd: MongoDB runs as a forked daemon and must be shut down cleanly
# once the bot exits, so this script waits for the bot and then stops it.
# shellcheck disable=SC2086
env ${PARSED}
exitCode=$?
mongod --dbpath /home/container/mongodb/ --shutdown
exit "${exitCode}"
