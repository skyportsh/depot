# Profile: .NET SDK. EXPECT = channel (e.g. 8.0)
profile_main() {
	common_identity_checks
	common_entrypoint_checks

	check_out "the SDK is from the $EXPECT channel" "^${EXPECT//./\\.}\\." run_sh bash 'dotnet --version'
	check_out "the entrypoint prints the .NET version" "(^|[[:space:]])${EXPECT//./\\.}\\." run_startup 'true'
	check_out "a runtime of the channel is installed" "Microsoft\\.NETCore\\.App ${EXPECT//./\\.}\\." \
		run_sh bash 'dotnet --list-runtimes'
	check_out "DOTNET_ROOT points at the install" '^/usr/share/dotnet$' run_sh bash 'printenv DOTNET_ROOT'
	check_tools "tools are present" bash dotnet curl tar
	check "root CA certificates are installed" run_sh bash 'test -s /etc/ssl/certs/ca-certificates.crt'
}
