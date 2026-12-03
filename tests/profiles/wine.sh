# Profile: Wine images (wine/latest, devel, staging) - amd64. EXPECT = wine branch (stable, devel, staging)
profile_main() {
	common_identity_checks
	common_entrypoint_checks

	check_out "wine runs and reports its version" '^wine-[0-9]+' run_sh bash 'wine --version'
	check_out "the WineHQ ${EXPECT} package is installed" "winehq-${EXPECT}" \
		run_sh bash "dpkg -l 'winehq-*' | awk '/^ii/ {print \$2}'"
	check_tools "tools are present" bash Xvfb xauth winetricks rcon cabextract curl numactl
	check "32-bit libraries are present" run_sh bash 'dpkg -s libsdl2-2.0-0:i386 libncurses6:i386 >/dev/null'
	check_out "the entrypoint prints the wine version" '^wine-[0-9]+' run_startup 'true' -e XVFB=0
	check_out "Xvfb starts when XVFB=1" 'xvfb-ok' \
		run_sh bash 'STARTUP="sleep 15" XVFB=1 bash /entrypoint.sh >/dev/null 2>&1 & for i in $(seq 1 12); do [ -e /tmp/.X11-unix/X0 ] && echo xvfb-ok && exit 0; sleep 1; done; exit 1'
	check_out "without SRCDS_APPID no update is attempted" 'No appid set' run_startup 'true' -e XVFB=0
}
