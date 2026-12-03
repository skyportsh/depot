# Profile: Erlang/OTP (Alpine). EXPECT = OTP major release (e.g. 26)
profile_main() {
	common_identity_checks
	common_entrypoint_checks

	check_out "OTP release is $EXPECT" "^${EXPECT}\$" \
		run_sh sh "erl -noshell -eval 'io:format(\"~s~n\", [erlang:system_info(otp_release)]), init:stop().'"
	check_out "the entrypoint prints the OTP release" "\"${EXPECT}\"" run_startup 'true'
	check_tools "tools are present" sh erl erlc git curl sqlite3 tar
	check "root CA certificates are installed" run_sh sh 'test -s /etc/ssl/certs/ca-certificates.crt'
}
