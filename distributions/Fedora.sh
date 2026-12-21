. distributions/base-rhel.sh

if [ $(ver "$VERSION_ID") -lt $(ver "40") ]; then
	_warning "Fedora 40 or newer is recommended (but this might work)"
fi

has_rocksdb_binary=1

function binary_install_rocksdb {
	dnf -y install redhat-rpm-config python3-devel snappy-devel zlib-devel rocksdb-devel lz4-devel bzip2-devel gflags-devel gcc-c++ gcc pkgconf-pkg-config || _error "Unable to install rocksdb" 1
}

function binary_uninstall_rocksdb {
	dnf -y remove rocksdb rocksdb-devel || true
}
