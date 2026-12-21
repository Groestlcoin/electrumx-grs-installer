if [ "$VERSION_ID" != "24.04" ] && [ "$VERSION_ID" != "26.04" ]; then
	_warning "Only Ubuntu 24.04 and Ubuntu 26.04 are officially supported (but this will probably work)"
fi

. distributions/base.sh
. distributions/base-systemd.sh
. distributions/base-debianoid.sh
. distributions/base-compile-rocksdb.sh

has_rocksdb_binary=1

function install_python {
	local version="${1:-3.14}"
	$APT install -y software-properties-common || _error "Could not install package" 5
	add-apt-repository -y ppa:deadsnakes/ppa
	$APT update
	local packages="python${version} python${version}-dev python${version}-venv"
	$APT install -y $packages || _error "Could not install package python${version}" 1
}

function binary_install_rocksdb {
	$APT install -y librocksdb-dev liblz4-dev build-essential pkg-config libsnappy-dev zlib1g-dev libbz2-dev libgflags-dev || _error "Could not install packages" 1
}

function binary_uninstall_rocksdb {
	$APT remove -y librocksdb-dev || _error "Could not remove rocksdb" 1
}

function install_leveldb {
	$APT install -y libleveldb-dev build-essential || _error "Could not install packages" 1
}
