# Profile: Discord/TeamSpeak bot images (bot/*). EXPECT = comma-separated tools that must be in the PATH.
profile_main() {
	common_identity_checks

	local tools
	IFS=',' read -r -a tools <<< "$EXPECT"
	check_tools "tools are present (${EXPECT})" bash "${tools[@]}"
	check "root CA certificates are installed" run_sh bash 'test -s /etc/ssl/certs/ca-certificates.crt'

	if [[ "$EXPECT" == *mongod* ]]; then
		# Bastion: the entrypoint starts MongoDB, runs the bot, then stops MongoDB cleanly.
		check_out "MongoDB starts and the bot command runs" 'bot-started' \
			run_startup 'echo bot-{{WHAT}}' -e WHAT=started
		check_rc "the bot exit code is propagated" 1 run_startup 'false'
		check "MongoDB is reachable from the bot command" run_startup 'nc -z 127.0.0.1 27017'
	else
		common_entrypoint_checks
	fi
}
