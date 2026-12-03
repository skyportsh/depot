# Profile: Debian/Ubuntu installers (installers/debian_bookworm, installers/ubuntu) - no user, no entrypoint.
# EXPECT = "<os-release ID>-<VERSION_ID>", e.g. debian-12, ubuntu-22.04
profile_main() {
	check_out "image is labelled (OCI source)" 'github.com/skyportsh/depot' \
		docker inspect -f '{{index .Config.Labels "org.opencontainers.image.source"}}' "$IMG"
	check_out "base system is $EXPECT" "^${EXPECT//./\\.}" \
		run_sh sh '. /etc/os-release && echo "$ID-$VERSION_ID"'
	check_tools "installation tools are present" bash curl git wget tar jq zip unzip apt-get
	check_out "jq works" '^2$' run_sh sh 'echo "{\"a\":2}" | jq .a'
	if [ "$PLATFORM" = "linux/amd64" ] && [ "${EXPECT%%-*}" = "debian" ]; then
		check "steamcmd libraries are installed on amd64 (lib32gcc-s1, libsdl2:i386)" \
			run_sh bash 'dpkg -s lib32gcc-s1 libsdl2-2.0-0:i386 >/dev/null'
	fi
	check "root CA certificates are installed" run_sh sh 'test -s /etc/ssl/certs/ca-certificates.crt'
	check "the apt cache is empty (lean image)" \
		run_sh bash '[ -z "$(ls -A /var/lib/apt/lists 2>/dev/null | grep -v lock | grep -v partial)" ]'
	network_check "curl validates TLS (https://github.com)" run_sh bash 'curl -fsSI https://github.com >/dev/null'
}
