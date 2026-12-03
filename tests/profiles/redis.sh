# Profile: Redis (redis). EXPECT = major version
profile_main() {
	common_identity_checks
	common_entrypoint_checks

	check_out "redis-server is version $EXPECT" "v=${EXPECT}\\." run_sh bash 'redis-server --version'
	check_out "the entrypoint prints the Redis version" "v=${EXPECT}\\." run_startup 'true'
	check_tools "server and client are present" bash redis-server redis-cli tini

	local name="depot-redis-$$"
	# Redis 6.2+ refuses to start on arm64 kernels it believes have the COW bug; QEMU's emulated
	# kernel version trips that check in CI, so only the tests silence it there.
	local extra=""
	if [ "$PLATFORM" = "linux/arm64" ] && [ "${EXPECT%%.*}" -ge 6 ]; then
		extra=" --ignore-warnings ARM64-COW-BUG"
	fi
	start_bg "$name" -e "STARTUP=redis-server --port 6379 --bind 127.0.0.1 --dir /home/container${extra}" "$IMG"
	if wait_log "$name" 'Ready to accept connections' 60; then
		pass "the server starts from the entrypoint"
	else
		fail "the server starts from the entrypoint" "$(docker logs "$name" 2>&1)"
	fi
	check_out "the server runs as the non-root container user" '^container$' \
		docker exec "$name" bash -c 'for p in /proc/[0-9]*; do [ "$(cat "$p/comm" 2>/dev/null)" = redis-server ] && stat -c %U "$p"; done | head -n 1'
	check_out "the server answers commands" '^depot-ok$' \
		docker exec "$name" bash -c 'redis-cli -p 6379 SET depot depot-ok >/dev/null && redis-cli -p 6379 GET depot'
	cleanup_containers
}
