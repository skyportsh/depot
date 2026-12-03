# Profile: Node.js runtime on Debian (nodejs_debian). EXPECT = major version
profile_main() {
	common_identity_checks
	common_entrypoint_checks

	check_out "node is version $EXPECT" "^v${EXPECT}\\." run_sh bash 'node -v'
	check_out "the entrypoint prints the Node version" "^v${EXPECT}\\." run_startup 'true'
	check "npm works" run_sh bash 'npm -v'
	check_tools "tools are present" bash node npm npx tsc ts-node git curl ffmpeg openssl sqlite3 tar zip tini
	check_tools "native module toolchain is present (node-gyp)" bash gcc g++ make python3
	check_out "node runs code (crypto, fs, zlib, https)" '^node-ok$' \
		run_sh bash 'cd /tmp && node -e "const c=require(\"crypto\"),f=require(\"fs\"),z=require(\"zlib\");require(\"https\");f.writeFileSync(\"x\",z.gzipSync(c.createHash(\"sha256\").update(\"a\").digest(\"hex\")));if(f.statSync(\"x\").size>0)console.log(\"node-ok\")"'
	check_out "TypeScript compiles" '^ts-ok$' \
		run_sh bash 'cd /tmp && printf "const m: string = \"ts-ok\";\nconsole.log(m);\n" > t.ts && tsc t.ts && node t.js'
	check "npm init works in the home directory" \
		run_sh bash 'cd /home/container && npm init -y >/dev/null && rm package.json'
	check "root CA certificates are installed" run_sh bash 'test -s /etc/ssl/certs/ca-certificates.crt'
	check "the apt cache is removed" \
		run_sh bash '[ -z "$(ls -A /var/lib/apt/lists 2>/dev/null | grep -v lock | grep -v partial)" ]'
	network_check "npm installs a package from the registry and node loads it" \
		run_sh bash 'cd /home/container && npm install --no-audit --no-fund --loglevel=error is-number@7.0.0 && node -e "if (require(\"is-number\")(5)) console.log(\"npm-ok\")" | grep -q npm-ok'
}
