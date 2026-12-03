# Profile: Dart SDK. EXPECT = version prefix (e.g. 2.17, or 3 for stable)
profile_main() {
	common_identity_checks
	common_entrypoint_checks

	check_out "dart is version $EXPECT" "Dart SDK version: ${EXPECT//./\\.}\\." run_sh sh 'dart --version'
	check_out "the entrypoint prints the Dart version" "Dart SDK version: ${EXPECT//./\\.}\\." run_startup 'true'
	check_tools "tools are present" sh dart git curl tar
	check_out "dart runs a program" '^dart-ok$' \
		run_sh sh 'printf "void main() { print(\"dart-ok\"); }\n" > /tmp/m.dart && dart /tmp/m.dart'
	check "root CA certificates are installed" run_sh sh 'test -s /etc/ssl/certs/ca-certificates.crt'
	network_check "dart pub fetches a package from pub.dev" \
		run_sh sh 'mkdir -p /home/container/p && cd /home/container/p && printf "name: p\nenvironment:\n  sdk: \">=2.17.0 <4.0.0\"\ndependencies:\n  path: ^1.8.0\n" > pubspec.yaml && dart pub get >/dev/null'
}
