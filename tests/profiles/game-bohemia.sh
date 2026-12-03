# Profile: Bohemia Interactive servers (games/arma3, games/dayz) - amd64.
# Their entrypoint manages Workshop mods and logs, and refuses to start without the server binary.
# EXPECT = comma-separated dpkg packages the game needs.
profile_main() {
	common_identity_checks

	check "required packages are installed (${EXPECT})" \
		run_sh bash "dpkg -s ${EXPECT//,/ } >/dev/null"
	check_tools "tools are present" bash curl envsubst ip tini
	check "the NSS wrapper library is installed" \
		run_sh bash 'test -f /usr/lib/x86_64-linux-gnu/libnss_wrapper.so'
	check "the passwd template is present" run_sh bash 'grep -q "USER_ID" /passwd.template'
	check "the NSS wrapper files are writable by the container user" \
		run_sh bash 'test -w "$NSS_WRAPPER_PASSWD" && test -w "$NSS_WRAPPER_GROUP"'

	check_out "a missing server binary is reported" 'server binary could not be found' \
		run_startup 'true' -e VALIDATE_SERVER=0 -e UPDATE_SERVER=0 -e SERVER_BINARY=depot_missing_server
	check_rc "a missing server binary fails the start" 1 \
		run_startup 'true' -e VALIDATE_SERVER=0 -e UPDATE_SERVER=0 -e SERVER_BINARY=depot_missing_server
	check_out "the server is started with STARTUP when the binary exists" 'bohemia-started' \
		run_sh bash 'printf "#!/bin/bash\n" > /home/container/depot_server && chmod +x /home/container/depot_server && touch basic.cfg && exec bash /entrypoint.sh' \
		-e VALIDATE_SERVER=0 -e UPDATE_SERVER=0 -e SERVER_BINARY=depot_server -e 'STARTUP=echo bohemia-started' -e STARTUP_PARAMS=-noLogs
	check_not_out "Steam credentials are not passed to the server process" 'secret-pass' \
		run_sh bash 'printf "#!/bin/bash\n" > /home/container/depot_server && chmod +x /home/container/depot_server && touch basic.cfg && exec bash /entrypoint.sh' \
		-e VALIDATE_SERVER=0 -e UPDATE_SERVER=0 -e SERVER_BINARY=depot_server -e 'STARTUP=printenv STEAM_PASS' -e STEAM_PASS=secret-pass -e STARTUP_PARAMS=-noLogs
}
