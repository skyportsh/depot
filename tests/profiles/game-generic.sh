# Profile: simple game images with the shared entrypoint (games/altv, minetest, mohaa, mta, samp).
# EXPECT = comma-separated dpkg packages the game needs (checked with dpkg -s).
profile_main() {
	common_identity_checks
	common_entrypoint_checks

	check "required packages are installed (${EXPECT})" \
		run_sh bash "dpkg -s ${EXPECT//,/ } >/dev/null"
	check_tools "tools are present" bash curl tar ip
	check "the apt cache is removed" \
		run_sh bash '[ -z "$(ls -A /var/lib/apt/lists 2>/dev/null | grep -v lock | grep -v partial)" ]'
	check "root CA certificates are installed" run_sh bash 'test -s /etc/ssl/certs/ca-certificates.crt'
}
