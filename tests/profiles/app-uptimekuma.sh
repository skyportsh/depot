# Profile: Uptime Kuma (apps/uptimekuma, Alpine). EXPECT = Node.js major version
profile_main() {
	common_identity_checks
	common_entrypoint_checks

	check_out "node is version $EXPECT" "^v${EXPECT}\\." run_sh sh 'node -v'
	check_tools "tools are present" sh node npm git curl chromium sqlite3 apprise cloudflared tini
	check_out "cloudflared runs" 'cloudflared version' run_sh sh 'cloudflared --version'
	check_out "apprise is usable by the container user" '[Aa]pprise v' run_sh sh 'apprise --version'
	check_out "the entrypoint prints the versions" 'NodeJS Version' run_startup 'true'
}
