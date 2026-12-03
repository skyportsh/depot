# Profile: Mono. EXPECT = major version
profile_main() {
	common_identity_checks
	common_entrypoint_checks

	check_out "mono is version $EXPECT" "Mono JIT compiler version ${EXPECT}\\." run_sh bash 'mono --version'
	check_out "the entrypoint prints the Mono version" "Mono JIT compiler version ${EXPECT}\\." run_startup 'true'
	check_out "mcs compiles and mono runs a C# program" '^mono-ok$' \
		run_sh bash 'cd /tmp && printf "class P { static void Main() { System.Console.WriteLine(\"mono-ok\"); } }\n" > p.cs && mcs p.cs -out:p.exe >/dev/null && mono p.exe'
	check_out "the SteamCMD update is skipped without SRCDS_APPID" '^plain-start$' run_startup 'echo plain-start'
	check_out "a missing steamcmd is reported, not fatal" 'steamcmd\.sh is missing' \
		run_startup 'true' -e SRCDS_APPID=1
}
