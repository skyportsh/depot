# Profile: Mumble voice server (voice/mumble)
profile_main() {
	common_identity_checks
	common_entrypoint_checks

	check_tools "mumble-server is on the PATH" bash mumble-server
	local name="depot-mumble-$$"
	start_bg "$name" --entrypoint bash "$IMG" -c \
		'printf "database=/home/container/murmur.sqlite\nlogfile=\nhost=0.0.0.0\nport=64738\n" > murmur.ini && exec mumble-server -fg -ini murmur.ini'
	check "mumble-server starts as the container user and listens (the panel's startup command)" \
		wait_log "$name" 'Server listening on' 60
	cleanup_containers
}
