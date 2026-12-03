# Profile: box64 (x86_64 emulation on arm64)
profile_main() {
	common_identity_checks
	common_entrypoint_checks

	check_out "box64 is installed" '[Bb]ox64' run_sh bash 'box64 --version'
	check_tools "tools are present" bash box64 curl tar unzip cabextract
	check "root CA certificates are installed" run_sh bash 'test -s /etc/ssl/certs/ca-certificates.crt'
}
