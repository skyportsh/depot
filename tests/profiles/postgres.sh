# Profile: PostgreSQL on Alpine (postgres). EXPECT = major version
profile_main() {
	common_identity_checks
	common_entrypoint_checks

	check_out "postgres is version $EXPECT" "PostgreSQL\\) ${EXPECT}\\." run_sh sh 'postgres --version'
	check_out "the entrypoint prints the PostgreSQL version" "PostgreSQL\\) ${EXPECT}\\." run_startup 'true'
	check_tools "server and client tools are present" sh postgres initdb pg_ctl psql pg_dump tini
	check_out "PGDATA points into the home directory" '^/home/container/postgres_db$' \
		run_startup 'printenv PGDATA'

	# The install script creates the cluster; the entrypoint then runs the server in the foreground.
	local name="depot-postgres-$$"
	start_bg "$name" -e 'STARTUP=postgres -D /home/container/postgres_db -p 5432' \
		--entrypoint sh "$IMG" -c 'initdb -D /home/container/postgres_db -U container -A trust >/dev/null && exec /sbin/tini -g -- sh /entrypoint.sh'
	if wait_log "$name" 'ready to accept connections' 90; then
		pass "the server starts from the entrypoint"
	else
		fail "the server starts from the entrypoint" "$(docker logs "$name" 2>&1)"
	fi
	check_out "the server runs as the non-root container user" '^container$' \
		docker exec "$name" sh -c 'for p in /proc/[0-9]*; do [ "$(cat "$p/comm" 2>/dev/null)" = postgres ] && stat -c %U "$p"; done | head -n 1'
	check_out "the server answers a query" '^42$' \
		docker exec "$name" psql -U container -d postgres -tAc 'SELECT 40 + 2'
	cleanup_containers
}
