# Profile: MariaDB (mariadb). EXPECT = major.minor (e.g. 11.4)
profile_main() {
	common_identity_checks
	common_entrypoint_checks

	check_out "mariadbd is version $EXPECT" "Ver ${EXPECT//./\\.}\\." run_sh bash 'mariadbd --version'
	check_out "the entrypoint prints the MariaDB version" "Ver ${EXPECT//./\\.}\\." run_startup 'true'
	check_tools "server and client tools are present" bash mariadbd mariadb mariadb-admin mariadb-install-db mariadb-dump tini
	check_out "the default socket lives in the home directory" '^/home/container/run/mysqld/mysqld\.sock$' \
		run_startup 'printenv MYSQL_UNIX_PORT'

	# The install script initialises the data directory; the entrypoint then runs the server in the foreground.
	local name="depot-mariadb-$$"
	start_bg "$name" -e 'STARTUP=mariadbd --datadir=/home/container/mysql --bind-address=127.0.0.1 --port=3306' \
		--entrypoint bash "$IMG" -c 'mariadb-install-db --datadir=/home/container/mysql --user=container --auth-root-authentication-method=socket --auth-root-socket-user=container >/dev/null 2>&1 && exec /usr/bin/tini -g -- bash /entrypoint.sh'
	if wait_log "$name" 'ready for connections' 90; then
		pass "the server starts from the entrypoint"
	else
		fail "the server starts from the entrypoint" "$(docker logs "$name" 2>&1)"
	fi
	check_out "the server runs as the non-root container user" '^container$' \
		docker exec "$name" bash -c 'for p in /proc/[0-9]*; do [ "$(cat "$p/comm" 2>/dev/null)" = mariadbd ] && stat -c %U "$p"; done | head -n 1'
	check_out "the server answers a query over its socket" '^42$' \
		docker exec "$name" mariadb -u container -N -e 'SELECT 40 + 2'
	cleanup_containers
}
