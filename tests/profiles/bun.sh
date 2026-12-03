# Profile: Bun runtime. EXPECT = major version
profile_main() {
	common_identity_checks
	common_entrypoint_checks

	check_out "bun is version $EXPECT" "^${EXPECT}\\." run_sh sh 'bun --version'
	check_out "the entrypoint prints the Bun version" "(^|[[:space:]])${EXPECT}\\." run_startup 'true'
	check_tools "tools are present" sh bun git curl ffmpeg sqlite3 python3 gcc make tar
	check_out "bun runs code" '^bun-ok$' run_sh sh 'cd /tmp && bun -e "console.log(\"bun-ok\")"'
	check "root CA certificates are installed" run_sh sh 'test -s /etc/ssl/certs/ca-certificates.crt'
	network_check "bun installs a package from the registry and loads it" \
		run_sh sh 'mkdir -p /home/container/b && cd /home/container/b && bun add is-number@7.0.0 >/dev/null && bun -e "if (require(\"is-number\")(5)) console.log(\"bun-add-ok\")" | grep -q bun-add-ok'
}
