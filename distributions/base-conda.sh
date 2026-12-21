# This should be sourced after base.sh!

eval "base_$(declare -f install_electrumx)"
function install_electrumx {
	base_install_electrumx
	# We installed to /opt/python, so link it to $PATH
	ln -sf /opt/python/bin/electrumx* /usr/local/bin/
}

function install_python {
	local version="${1:-3.14}"
	if ! declare -f install_compiler > /dev/null; then
		_error "install_compiler needs to be declared in order to use conda/install_python" 3
	fi
	install_compiler
	wget https://repo.anaconda.com/miniconda/Miniconda3-latest-Linux-x86_64.sh -O /tmp/conda.sh || _error "while getting conda" 1
	bash /tmp/conda.sh -b -p /opt/python || _error "Could not install conda" 1
	/opt/python/bin/conda install -y "python=$version" || _error "Could not install Python $version" 1
	ln -sf /opt/python/bin/python3 /usr/local/bin/python$version
}
