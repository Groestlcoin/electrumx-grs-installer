APT="apt-get"

function install_git {
	$APT install -y git || _error "Could not install packages"
}

function install_script_dependencies {
	$APT update
	$APT install -y openssl wget ca-certificates python3-dev python3-pip || _error "Could not install packages"
}

function install_rocksdb_dependencies {
	$APT install -y build-essential pkg-config libsnappy-dev zlib1g-dev libbz2-dev libgflags-dev liblz4-dev || _error "Could not install packages"
}

function install_compiler {
	$APT update
	$APT install -y bzip2 build-essential gcc g++ make ca-certificates || _error "Could not install packages"
}
