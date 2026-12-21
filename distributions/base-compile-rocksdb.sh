function install_rocksdb {
	if ! declare -f install_rocksdb_dependencies > /dev/null; then
		_error "install_rocksdb_dependencies needs to be declared in order to use compile-rocksdb/install_rocksdb" 3
	fi
	install_rocksdb_dependencies
	_DIR=$(pwd)
	rm -rf /tmp/rocksdb
	# rocksdb-ng supports RocksDB 8-11.
	_info "Loading RocksDB source"
	git clone --depth 1 --branch v9.10.0 https://github.com/facebook/rocksdb.git /tmp/rocksdb || _error "Could not clone rocksdb" 1
	cd /tmp/rocksdb
	_info "Compiling RocksDB... This will take a while."
	make shared_lib -j 2 || _error "Could not compile rocksdb" 1
	make install-shared INSTALL_PATH=/usr || _error "Could not install rocksdb" 1
	cd "$_DIR"
}
