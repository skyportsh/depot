# Profile: steamcmd games with the shared update logic (games/conan_exiles, source_bookworm, valheim).
# EXPECT = comma-separated dpkg packages the game needs (checked with dpkg -s).
profile_main() {
	common_identity_checks
	common_entrypoint_checks

	check "required packages are installed (${EXPECT})" \
		run_sh bash "dpkg -s ${EXPECT//,/ } >/dev/null"
	check_tools "tools are present" bash curl tar ip tini

	check_out "without SRCDS_APPID no update is attempted" 'No appid set' run_startup 'true'
	check_out "without STEAM_USER the anonymous user is used" 'Using anonymous user' run_startup 'true'
	check_out "a defined STEAM_USER is honoured" 'user set to depotuser' run_startup 'true' -e STEAM_USER=depotuser
	check_out "AUTO_UPDATE=0 skips the update" 'Not updating game server' run_startup 'true' -e AUTO_UPDATE=0

	# steamcmd is installed by the panel install script: simulate it.
	check_out "AUTO_UPDATE=1 + SRCDS_APPID calls steamcmd with the right arguments, then starts the game" \
		'STEAMCMD-STUB.*\+login anonymous.*\+app_update 4242.*validate' \
		run_sh bash 'mkdir -p /home/container/steamcmd && printf "#!/bin/bash\necho STEAMCMD-STUB \"\$*\"\n" > /home/container/steamcmd/steamcmd.sh && chmod +x /home/container/steamcmd/steamcmd.sh && exec bash /entrypoint.sh' \
		-e SRCDS_APPID=4242 -e VALIDATE=1 -e 'STARTUP=echo game-started'
	check_out "the game is started with STARTUP after the update" 'game-[a-z0-9_]+-started' \
		run_startup 'echo game-{{MAP}}-started' -e MAP=de_dust2

	if docker inspect -f '{{range .Config.Env}}{{println .}}{{end}}' "$IMG" | grep -q '^NSS_WRAPPER_PASSWD='; then
		# The wrapper files are group-0 writable, so any UID running with GID 0 resolves.
		check_out "an arbitrary UID (GID 0) resolves to a user through the NSS wrapper" '^container$' \
			run_startup 'id -un' --user 12345:0
	fi
}
