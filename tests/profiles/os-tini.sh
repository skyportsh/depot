# Profile: base OS images with tini as PID 1 (oses/alpine_tini, oses/debian_bookworm, oses/ubuntu_24.04).
# EXPECT = "<os-release ID>-<VERSION_ID prefix>", e.g. alpine-3, debian-12, ubuntu-24.04
profile_main() {
	common_identity_checks
	common_entrypoint_checks

	check_out "base system is $EXPECT" "^${EXPECT//./\\.}" \
		run_sh sh '. /etc/os-release && echo "$ID-$VERSION_ID"'
	check_out "tini is the entrypoint (signals reach the whole process group)" 'tini.*-g' \
		docker inspect -f '{{json .Config.Entrypoint}}' "$IMG"
	check_out "SIGINT is the stop signal" '^SIGINT$' \
		docker inspect -f '{{.Config.StopSignal}}' "$IMG"
	check "tzdata is installed" run_sh sh 'test -e /usr/share/zoneinfo/Europe/Paris'
	check "root CA certificates are installed" run_sh sh 'test -s /etc/ssl/certs/ca-certificates.crt'
	check "the apt cache is empty (no stale package lists)" \
		run_sh sh '[ ! -d /var/lib/apt/lists ] || [ -z "$(ls -A /var/lib/apt/lists 2>/dev/null | grep -v lock | grep -v partial)" ]'

	case "$EXPECT" in
	alpine-*) ;;
	*)
		check_tools "build and runtime tooling is present" bash gcc g++ gdb git curl wget tar zip unzip sqlite3 ffmpeg ip
		check_out "en_US.UTF-8 locale is generated" 'en_US\.utf8' run_sh bash 'locale -a'
		check "a C++ program builds and runs" \
			run_sh bash 'cd /tmp && printf "#include <iostream>\nint main(){std::cout<<\"cpp-ok\";}\n" > t.cpp && g++ t.cpp -o t && ./t | grep -q cpp-ok'
		network_check "curl validates TLS (https://github.com)" run_sh bash 'curl -fsSI https://github.com >/dev/null'
		;;
	esac
}
