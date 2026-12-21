# Contains functions that should work on all POSIX-compliant systems
function create_db_dir {
	mkdir -p $1
	chown electrumx-grs:electrumx-grs $1
}

function check_rocksdb {
	$python -B -c "import rocksdb"
}

function pip_install {
	local _break=""
	if $python -m pip install --help 2>/dev/null | grep -q -- '--break-system-packages'; then
		_break="--break-system-packages"
	fi
	$python -m pip install $_break "$@"
}

function pip_uninstall {
	local _break=""
	if $python -m pip uninstall --help 2>/dev/null | grep -q -- '--break-system-packages'; then
		_break="--break-system-packages"
	fi
	$python -m pip uninstall $_break "$@"
}

function install_electrumx {
	_DIR=$(pwd)
	rm -rf "/tmp/electrumx-grs/"
	git clone $ELECTRUMX_GIT_URL /tmp/electrumx-grs || _error "Unable to clone electrumx-grs" 7
	cd /tmp/electrumx-grs
	if [ -n "$ELECTRUMX_GIT_BRANCH" ]; then
		git checkout "$ELECTRUMX_GIT_BRANCH" || _error "Unable to check out $ELECTRUMX_GIT_BRANCH" 7
	else
		git checkout $(git describe --tags)
	fi
	# ElectrumX 1.20.1 still depends on plyvel by default. When using RocksDB,
	# remove it so libleveldb-dev isn't needed unless LevelDB is selected.
	if [ $USE_ROCKSDB == 1 ]; then
		sed -i '/^[[:space:]]*"plyvel",/d' pyproject.toml
	fi
	if [ "$python" != "python3" ]; then
		sed -i "s:usr/bin/env python3:usr/bin/env $python:" electrumx_rpc
		sed -i "s:usr/bin/env python3:usr/bin/env $python:" electrumx_server
	fi
	if [ $USE_ROCKSDB == 1 ]; then
		_pip_extras="rocksdb"
	else
		_pip_extras="leveldb"
	fi
	if ! pip_install --upgrade ".[$_pip_extras]"; then
		_error "Unable to install electrumx-grs" 7
	fi
	cd "$_DIR"
}

function install_pip {
	wget https://bootstrap.pypa.io/get-pip.py -O /tmp/get-pip.py || _error "Could not download get-pip.py" 1
	if ! $python /tmp/get-pip.py > /dev/null 2>&1; then
		$python /tmp/get-pip.py --break-system-packages || _error "Unable to install pip" 1
	fi
	rm -f /tmp/get-pip.py
	if $python -m pip > /dev/null 2>&1; then
		_info "Installed pip to $python"
	else
		_error "Unable to install pip"
	fi
}

function update_pip_tools {
	if ! $python -m pip > /dev/null 2>&1; then
		_progress_total=$(( $_progress_total + 1 ))
		_status "Installing pip"
		install_pip
	fi

	_progress_total=$(( $_progress_total + 1 ))
	_status "Updating pip, setuptools and wheel"
	# --ignore-installed is needed because Debian/Ubuntu's pip, setuptools and
	# wheel have no RECORD file and therefore cannot be uninstalled by pip.
	pip_install --ignore-installed --upgrade pip setuptools wheel || _error "Unable to update pip, setuptools and wheel" 1
}

function install_rocksdb_bindings {
	pip_install "Cython>=0.20"
	pip_install "rocksdb-ng" || _error "Could not install rocksdb-ng" 1
}

function install_groestlcoin_hash {
	# groestlcoin-hash only ships old source releases for Linux. Build it with
	# a current setuptools; the system setuptools on Ubuntu can fail on Python 3.14.
	pip_install --ignore-installed --upgrade "setuptools>=75" wheel || _error "Could not update build tools" 1
	if ! pip_install --no-build-isolation "groestlcoin-hash"; then
		_error "Could not install groestlcoin_hash" 1
	fi
}

function add_user {
	useradd electrumx-grs
	id -u electrumx-grs || _error "Could not add user account" 1
}

function create_config {
	if [ -f /etc/electrumx-grs.conf ]; then
		_info "Keeping existing /etc/electrumx-grs.conf"
		return 0
	fi
	local db_engine="leveldb"
	if [ $USE_ROCKSDB == 1 ]; then
		db_engine="rocksdb"
	fi
	cat > /etc/electrumx-grs.conf <<EOF
# default /etc/electrumx-grs.conf for systemd

# REQUIRED
COIN = Groestlcoin
DB_DIRECTORY = ${DB_DIR}
# Groestlcoin Node RPC Credentials
DAEMON_URL = http://username:password@hostname:port/

# Listen for Electrum-GRS clients.
SERVICES=tcp://:50001,ssl://:50002,wss://:50004,rpc://
REPORT_SERVICES=tcp://electrumx.groestlcoin.org:50001,ssl://electrumx.groestlcoin.org:50002

DB_ENGINE=${db_engine}
SSL_CERTFILE=/etc/electrumx-grs/server.crt
SSL_KEYFILE=/etc/electrumx-grs/server.key
EOF
}

function generate_cert {
	if [ -e /etc/electrumx-grs/server.crt ] || [ -e /etc/electrumx-grs/server.key ]; then
		_info "Keeping existing TLS certificates in /etc/electrumx-grs"
		return 0
	fi
	if ! which openssl > /dev/null 2>&1; then
		_info "OpenSSL not found. Skipping certificates.."
		return
	fi
	_DIR=$(pwd)
	mkdir -p /etc/electrumx-grs/
	cd /etc/electrumx-grs
	openssl genrsa -aes256 -passout pass:xxxx -out server.pass.key 2048
	openssl rsa -passin pass:xxxx -in server.pass.key -out server.key
	rm server.pass.key
	openssl req -new -key server.key -batch -out server.csr
	openssl x509 -req -days 1825 -in server.csr -signkey server.key -out server.crt
	rm server.csr
	chown electrumx-grs:electrumx-grs /etc/electrumx-grs -R
	chmod 600 /etc/electrumx-grs/server*
	cd $_DIR
}

function ver { printf "%03d%03d%03d%03d" $(echo "$1" | tr '.' ' '); }
