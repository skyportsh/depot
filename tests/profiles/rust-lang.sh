# Profile: Rust toolchain (rustup). EXPECT = minor version (e.g. 1.60, or 1 for stable)
profile_main() {
	common_identity_checks
	common_entrypoint_checks

	check_out "cargo is version $EXPECT" "^cargo ${EXPECT//./\\.}\\." run_sh bash 'cargo --version'
	check_out "the entrypoint prints the cargo version" "cargo ${EXPECT//./\\.}\\." run_startup 'true'
	check_tools "tools are present" bash cargo rustc gcc pkg-config git curl ffmpeg
	check_out "cargo builds and runs a program" 'Hello, world!' \
		run_sh bash 'cd /tmp && cargo new --bin h --vcs none >/dev/null 2>&1 && cd h && cargo run -q'
	check "root CA certificates are installed" run_sh bash 'test -s /etc/ssl/certs/ca-certificates.crt'
}
