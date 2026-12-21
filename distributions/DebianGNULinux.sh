if [ "$VERSION_ID" != "12" ] && [ "$VERSION_ID" != "13" ]; then
	_warning "Only Debian 12 (Bookworm) and Debian 13 (Trixie) are officially supported (but this might work)"
fi

. distributions/base.sh
. distributions/base-systemd.sh
. distributions/base-debianoid.sh
. distributions/base-compile-rocksdb.sh
. distributions/base-conda.sh

APT="apt-get"

if [ $(ver "$VERSION_ID") -ge $(ver "13") ]; then
	has_rocksdb_binary=1
fi

function binary_install_rocksdb {
	$APT install -y librocksdb-dev liblz4-dev build-essential pkg-config libsnappy-dev zlib1g-dev libbz2-dev libgflags-dev || _error "Could not install packages" 1
}

function binary_uninstall_rocksdb {
	$APT remove -y librocksdb-dev || _error "Could not remove rocksdb" 1
}

function install_leveldb {
	$APT install -y libleveldb-dev build-essential || _error "Could not install packages" 1
}
