if command -v dnf > /dev/null 2>&1; then
	RHEL_PKG_MANAGER="dnf"
else
	RHEL_PKG_MANAGER="yum"
fi

function install_compiler {
	$RHEL_PKG_MANAGER -y install gcc-c++ gcc bzip2 cmake make || _error "Could not install packages" 1
}

function install_script_dependencies {
	$RHEL_PKG_MANAGER -y install wget openssl ca-certificates python3-devel python3-pip || _error "Could not install packages" 1
}

PATH=$PATH:/usr/local/bin
. distributions/base.sh
. distributions/base-systemd.sh
. distributions/base-conda.sh
. distributions/base-compile-rocksdb.sh


function install_leveldb {
	$RHEL_PKG_MANAGER -y install leveldb-devel gcc-c++ make || _error "Could not install packages" 3
}

function install_git {
	$RHEL_PKG_MANAGER -y install git || _error "Could not install packages" 2
}

function install_rocksdb_dependencies {
	# /usr/lib is not always included?
	export LD_LIBRARY_PATH=$LD_LIBRARY_PATH:/usr/lib
	$RHEL_PKG_MANAGER -y install snappy snappy-devel zlib zlib-devel bzip2-libs bzip2-devel gflags-devel lz4-devel gcc-c++ gcc make cmake pkgconf-pkg-config || _error "Could not install packages" 4
}
