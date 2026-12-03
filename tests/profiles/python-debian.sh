# Profile: Python runtime on Debian (python_debian). EXPECT = minor version (e.g. 3.12, 2.7)
profile_main() {
	common_identity_checks
	common_entrypoint_checks

	check_out "python is version $EXPECT" "^Python ${EXPECT//./\\.}\\." run_sh bash 'python --version 2>&1'
	check_out "the entrypoint prints the Python version" "Python ${EXPECT//./\\.}\\." run_startup 'true'
	check "pip works" run_sh bash 'pip --version'
	check_tools "build toolchain and utilities are present" bash \
		python pip gcc g++ make cmake git curl ffmpeg sqlite3 tar tini
	check "critical standard modules are available (ssl, sqlite3, zlib, ctypes)" \
		run_sh bash 'python -c "import ssl, sqlite3, zlib, ctypes"'
	if [ "${EXPECT%%.*}" = "3" ]; then
		check "a virtual environment can be created" \
			run_sh bash 'python -m venv /tmp/v && /tmp/v/bin/python -c "print(1)"'
	fi
	check "gcc compiles a C program (libc headers present)" \
		run_sh bash 'cd /tmp && printf "#include <stdio.h>\nint main(){puts(\"c-ok\");return 0;}\n" > t.c && gcc t.c -o t && ./t | grep -q c-ok'
	check "root CA certificates are installed" run_sh bash 'test -s /etc/ssl/certs/ca-certificates.crt'
	check "the apt cache is removed" \
		run_sh bash '[ -z "$(ls -A /var/lib/apt/lists 2>/dev/null | grep -v lock | grep -v partial)" ]'
	network_check "pip installs a package from PyPI and python imports it" \
		run_sh bash 'cd /home/container && pip install --no-cache-dir --disable-pip-version-check --target /home/container/pkgs six==1.16.0 >/dev/null && PYTHONPATH=/home/container/pkgs python -c "import six; print(\"pip-ok\")" | grep -q pip-ok'
}
