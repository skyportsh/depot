# Profile: SteamCMD runtime images (steamcmd/*) - amd64, tini, shared entrypoint with auto-update.
# EXPECT = "<os-release ID>-<VERSION_ID prefix>" of the base (debian-12, ubuntu-22.04, steamrt-3...),
# or "proton" for the Proton image (which refuses to start without SRCDS_APPID).
profile_main() {
	common_identity_checks

	if [ "$EXPECT" = "proton" ]; then
		check_rc "without SRCDS_APPID the Proton image refuses to start" 1 run_startup 'true'
		check_out "without SRCDS_APPID the reason is printed" 'SRCDS_APPID is missing' run_startup 'true'
		check_out "with SRCDS_APPID the command runs" '^proton-ok$' \
			run_startup 'echo proton-ok' -e SRCDS_APPID=1 -e AUTO_UPDATE=0 -e PROTON_AUTO_XVFB=0
		check_out "the compatibility data path is exported" 'compatdata/1$' \
			run_startup 'printenv STEAM_COMPAT_DATA_PATH' -e SRCDS_APPID=1 -e AUTO_UPDATE=0 -e PROTON_AUTO_XVFB=0
		check_out "STARTUP: a variable value is never interpreted as shell code" '\$\(echo PWNED\)' \
			run_startup 'echo {{X}}' -e 'X=$(echo PWNED)' -e SRCDS_APPID=1 -e AUTO_UPDATE=0 -e PROTON_AUTO_XVFB=0
		check_tools "Proton tooling is present" bash proton winetricks protontricks Xvfb rcon tini
		check_out "Proton bundles its own wine" '^wine' \
			run_startup 'ls /usr/local/bin/files/bin' -e SRCDS_APPID=1 -e AUTO_UPDATE=0 -e PROTON_AUTO_XVFB=0
	else
		common_entrypoint_checks
		check_out "base system is $EXPECT" "^${EXPECT//./\\.}" \
			run_sh sh '. /etc/os-release && echo "$ID-$VERSION_ID"'
		check "32-bit libraries required by steamcmd are present" \
			run_sh bash 'dpkg -s lib32gcc-s1 lib32stdc++6 lib32z1 >/dev/null'
		check_tools "tools are present" bash curl tar gdb ip rcon tini
	fi

	check_out "tini is the entrypoint" 'tini.*-g' docker inspect -f '{{json .Config.Entrypoint}}' "$IMG"
	check_out "rcon-cli runs" 'rcon' run_sh bash 'rcon --help 2>&1 | head -5'

	local appenv=(-e AUTO_UPDATE=1)
	[ "$EXPECT" = "proton" ] && appenv+=(-e PROTON_AUTO_XVFB=0)
	check_out "without STEAM_USER the anonymous user is used" 'Using anonymous user' \
		run_startup 'true' -e SRCDS_APPID=0 -e AUTO_UPDATE=0 "${appenv[@]:2}"
	check_out "AUTO_UPDATE=0 skips the update" 'Not updating game server' \
		run_startup 'true' -e SRCDS_APPID=0 -e AUTO_UPDATE=0 "${appenv[@]:2}"
	# steamcmd itself is installed by the panel's install script: simulate it.
	check_out "AUTO_UPDATE=1 + SRCDS_APPID calls steamcmd with the right arguments, then starts the game" \
		'STEAMCMD-STUB \+force_install_dir /home/container \+login anonymous \+app_update 232250 -beta pre validate \+quit' \
		run_sh bash 'mkdir -p /home/container/steamcmd && printf "#!/bin/bash\necho STEAMCMD-STUB \"\$*\"\n" > /home/container/steamcmd/steamcmd.sh && chmod +x /home/container/steamcmd/steamcmd.sh && exec bash /entrypoint.sh' \
		-e SRCDS_APPID=232250 -e SRCDS_BETAID=pre -e VALIDATE=1 -e 'STARTUP=echo started' "${appenv[@]}"
	check_out "a STEAM_PASS with spaces stays a single steamcmd argument" 'ARGC=8' \
		run_sh bash 'mkdir -p /home/container/steamcmd && printf "#!/bin/bash\necho ARGC=\$#\n" > /home/container/steamcmd/steamcmd.sh && chmod +x /home/container/steamcmd/steamcmd.sh && exec bash /entrypoint.sh' \
		-e SRCDS_APPID=1 -e STEAM_USER=u -e 'STEAM_PASS=a b' -e 'STARTUP=true' "${appenv[@]}"

	case "$IMG" in
	*steamcmd:dotnet*)
		check_out ".NET 8 and 10 SDKs are installed" '^8\..*10\.' \
			run_sh bash 'dotnet --list-sdks | cut -d" " -f1 | sort -V | tr "\n" " "'
		;;
	esac
}
