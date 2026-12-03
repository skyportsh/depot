# Profile: MongoDB (mongodb). EXPECT = major version
profile_main() {
	common_identity_checks
	common_entrypoint_checks

	check_out "mongod is version $EXPECT" "db version v${EXPECT}\\." run_sh bash 'mongod --version'
	check_out "the entrypoint prints the MongoDB version" "db version v${EXPECT}\\." run_startup 'true'
	check_tools "server and shell are present" bash mongod mongosh nc tini

	local name="depot-mongodb-$$"
	start_bg "$name" -e 'STARTUP=mongod --dbpath /home/container/mongodb --bind_ip 127.0.0.1 --port 27017' \
		--entrypoint bash "$IMG" -c 'mkdir -p /home/container/mongodb && exec /usr/bin/tini -g -- bash /entrypoint.sh'
	if wait_log "$name" 'Waiting for connections' 90; then
		pass "the server starts from the entrypoint"
	else
		fail "the server starts from the entrypoint" "$(docker logs "$name" 2>&1)"
	fi
	check_out "the server runs as the non-root container user" '^container$' \
		docker exec "$name" bash -c 'for p in /proc/[0-9]*; do [ "$(cat "$p/comm" 2>/dev/null)" = mongod ] && stat -c %U "$p"; done | head -n 1'
	check_out "the server answers a query" '^42$' \
		docker exec "$name" mongosh --quiet --port 27017 --eval 'print(40 + 2)'
	cleanup_containers
}
