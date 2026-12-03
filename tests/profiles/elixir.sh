# Profile: Elixir. EXPECT = version prefix (e.g. 1.15, or 1 for latest)
profile_main() {
	common_identity_checks
	common_entrypoint_checks

	check_out "elixir is version $EXPECT" "Elixir ${EXPECT//./\\.}\\." run_sh sh 'elixir --version'
	check_out "the entrypoint prints the Elixir version" "Elixir ${EXPECT//./\\.}\\." run_startup 'true'
	check_tools "tools are present" sh elixir mix erl git curl ffmpeg
	check_out "elixir runs code" '^elixir-ok$' run_sh sh 'cd /tmp && elixir -e "IO.puts(\"elixir-ok\")"'
	check "root CA certificates are installed" run_sh sh 'test -s /etc/ssl/certs/ca-certificates.crt'
}
