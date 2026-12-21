#!/bin/bash

RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0,34m'
NC='\033[0m' # No Color

DB_DIR="/db"
UPDATE_ONLY=0
UPDATE_PYTHON=0
VERBOSE=0
USE_ROCKSDB=1
ELECTRUMX_GIT_URL="https://github.com/spesmilo/electrumx"
# v1.x is currently ElectrumX 1.20.1. Do not use master, which is 2.x.
ELECTRUMX_GIT_BRANCH="v1.x"
DEFAULT_PYTHON_VERSION="3.14"
SUPPORTED_PYTHON_VERSIONS="3.14 3.13 3.12 3.11 3.10"

installer=$(realpath $0)

cd "$(dirname "$0")"

# Self-update
if which git > /dev/null 2>&1; then
    _version_now=$(git rev-parse HEAD)
    git pull > /dev/null 2>&1
    if [ $_version_now != $(git rev-parse HEAD) ]; then
        echo "Updated installer."
        exec $installer "$@"
    fi
fi

while [[ $# -gt 0 ]]; do
	key="$1"
	case $key in
		-h|--help)
		cat >&2 <<HELP
Usage: install.sh [OPTIONS]

Install electrumx-grs.

 -h --help                         Show this help
 -v --verbose                      Enable verbose logging
 -d --dbdir dir                    Set database directory (default: /db/)
 --update                          Update previously installed version
 --update-python                   Install Python 3.14 and use with electrumx-grs (doesn't remove system installation of Python 3)
 --leveldb                         Use LevelDB instead of RocksDB
 --electrumx-grs-git-url url        Install ElectrumX-grs from this URL instead
 --electrumx-grs-git-branch branch  Install specific branch of ElectrumX-grs repository (default: v1.x)
HELP
		exit 0
		;;
	    -d|--dbdir)
	    DB_DIR="$2"
	    shift # past argument
	    ;;
		-v|--verbose)
		VERBOSE=1
		;;
	    --update)
	    UPDATE_ONLY=1
	    ;;
		--update-python)
	    UPDATE_PYTHON=1
	    ;;
	    --leveldb)
	    USE_ROCKSDB=0
	    ;;
		--electrumx-grs-git-url)
		ELECTRUMX_GIT_URL="$2"
		shift
		;;
		--electrumx-grs-git-branch)
		ELECTRUMX_GIT_BRANCH="$2"
		shift
		;;
	    *)
	    echo "WARNING: Unknown option $key" >&2
	    exit 12
	    ;;
	esac
	shift # past argument or value
done

# redirect child output
echo "" > /tmp/electrumx-grs-installer-$$.log
exec 3>&1 4>&2 2>/tmp/electrumx-grs-installer-$$.log >&2

if [ $VERBOSE == 1 ]; then
	tail -f /tmp/electrumx-grs-installer-$$.log >&4 &
fi


function _error {
        if [ -s /tmp/electrumx-grs-installer-$$.log ]; then
	  echo -en "\n---- LOG OUTPUT BELOW ----\n" >&4
	  tail -n 50 /tmp/electrumx-grs-installer-$$.log >&4
	  echo -en "\n---- LOG OUTPUT ABOVE ----\n" >&4
        fi
	printf "\r${RED}ERROR:${NC}   ${1}\n" >&4
	if (( ${2:--1} > -1 )); then
		exit $2
	fi
}

function _warning {
	printf "\r${YELLOW}WARNING:${NC} ${1}\n" >&3
}

function _info {
	printf "\r${BLUE}INFO:${NC}    ${1}\n" >&3
}

function _status {
	echo -en "\r$1" >&3
	printf "%-75s" " " >&3
	echo -en "\n" >&3
	_progress
}

_progress_count=0
_progress_total=8
function _progress {
	_progress_count=$(( $_progress_count + 1 ))
	_pstr="[=======================================================================]"
	_pd=$(( $_progress_count * 73 / $_progress_total ))
	printf "\r%3d.%1d%% %.${_pd}s" $(( $_progress_count * 100 / $_progress_total )) $(( ($_progress_count * 1000 / $_progress_total) % 10 )) $_pstr >&3
}

rocksdb_compile=1

if [[ $EUID -ne 0 ]]; then
   _error "This script must be run as root (e.g. sudo -H $0)" 1
fi

if [ -f /etc/os-release ]; then
	# Load release information
	. /etc/os-release
elif [ -f /etc/issue ]; then
	NAME=$(cat /etc/issue | head -n +1 | awk '{print $1}')
else
	_error "Unable to identify Operating System" 2
fi

NAME=$(echo $NAME | tr -cd '[[:alnum:]]._-')

if [ -f "./distributions/$NAME.sh" ]; then
	. ./distributions/$NAME.sh
else
	_error "'$NAME' is not yet supported" 3
fi

python=""
python_version=""

# Prefer the newest available Python that ElectrumX 1.20.1 supports (3.10 - 3.14).
for _version in $SUPPORTED_PYTHON_VERSIONS; do
	_python="python$_version"
	if command -v "$_python" > /dev/null 2>&1; then
		python="$_python"
		python_version="$_version"
		break
	fi
done

# Fall back to python3 if it is in the supported range.
if [ -z "$python" ] && command -v python3 > /dev/null 2>&1; then
	_python3_version=$(python3 -c 'import sys; print("%d.%d" % sys.version_info[:2])' 2>/dev/null)
	case " $SUPPORTED_PYTHON_VERSIONS " in
		*" $_python3_version "*)
			python="python3"
			python_version="$_python3_version"
			;;
	esac
fi

function python_ok_for_electrumx {
	# ElectrumX 1.20.1 requires Python >= 3.10.
	[ -n "$python_version" ] && [ $(ver "$python_version") -ge $(ver "3.10") ]
}

if [ $UPDATE_ONLY == 1 ] && [ $UPDATE_PYTHON == 0 ] && ! python_ok_for_electrumx; then
	_error "ElectrumX 1.20.1 requires Python >= 3.10. Use --update-python to install Python $DEFAULT_PYTHON_VERSION." 4
fi

if [ $UPDATE_ONLY == 0 ] || [ $UPDATE_PYTHON == 1 ]; then
	if which electrumx_server > /dev/null 2>&1 && [ $UPDATE_PYTHON == 0 ]; then
		_error "electrumx-grs is already installed. Use $0 --update to... update." 9
	fi
	_status "Installing installer dependencies"
	install_script_dependencies
	_status "Adding new user for electrumx-grs"
	add_user
	_status "Creating database directory in $DB_DIR"
	create_db_dir $DB_DIR

	if [ $UPDATE_PYTHON == 1 ]; then
		_status "Installing Python $DEFAULT_PYTHON_VERSION"
		python="python$DEFAULT_PYTHON_VERSION"
		python_version="$DEFAULT_PYTHON_VERSION"
		install_python "$DEFAULT_PYTHON_VERSION"
		if [[ $($python -V 2>&1) == *"Python $DEFAULT_PYTHON_VERSION"* ]]; then
			_info "Python $DEFAULT_PYTHON_VERSION successfully installed"
		else
			_error "Unable to install Python $DEFAULT_PYTHON_VERSION" 4
		fi
	elif python_ok_for_electrumx; then
		_info "Python $python_version is already installed."
	else
		_status "Installing Python $DEFAULT_PYTHON_VERSION"
		python="python$DEFAULT_PYTHON_VERSION"
		python_version="$DEFAULT_PYTHON_VERSION"
		install_python "$DEFAULT_PYTHON_VERSION"
		if [[ $($python -V 2>&1) == *"Python $DEFAULT_PYTHON_VERSION"* ]]; then
			_info "Python $DEFAULT_PYTHON_VERSION successfully installed"
		else
			_error "Unable to install Python $DEFAULT_PYTHON_VERSION" 4
		fi
	fi


	_status "Installing git"
	install_git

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

	if [ $USE_ROCKSDB == 1 ]; then
		_progress_total=$(( $_progress_total + 3 ))
		_status "Installing RocksDB"
		if [ ! -z $has_rocksdb_binary ]; then
			binary_install_rocksdb
		else
			install_rocksdb
		fi
		_status "Installing rocksdb-ng"
		install_rocksdb_bindings
		_status "Checking rocksdb installation"
		if ! check_rocksdb; then
			if [ ! -z $has_rocksdb_binary ]; then
				_status "System RocksDB libraries don't work - compiling instead"
				binary_uninstall_rocksdb
				install_rocksdb
				pip_install --force-reinstall --no-cache-dir "rocksdb-ng"
				if ! check_rocksdb; then
					_error "rocksdb-ng installation still doesn't work" 7
				fi
			else
				_error "rocksdb-ng installation doesn't work" 6
			fi
		fi
	else
		_status "Installing leveldb"
		install_leveldb
	fi

	_status "Installing electrumx-grs"
	install_electrumx

  _status "Installing groestlcoin_hash"
  install_groestlcoin_hash

	if [ $UPDATE_PYTHON == 0 ]; then

		_status "Installing init scripts"
		install_init

		_status "Generating TLS certificates"
		generate_cert

	fi

  if declare -f package_cleanup > /dev/null; then
		_status "Cleaning up"
		package_cleanup
	fi
	_info "electrumx-grs has been installed successfully. Edit /etc/electrumx-grs.conf to configure it."
else
	_info "Updating electrumx-grs"
	for _pkg in electrumx-grs electrumx e-x; do
		i=0
		while $python -m pip show "$_pkg" > /dev/null 2>&1; do
			pip_uninstall -y "$_pkg" || true
			i=$((i + 1))
			if [ "$i" -gt 5 ]; then
				break
			fi
		done
	done
	if [ -f /etc/systemd/system/electrumx-grs.service ]; then
		if grep -q '/usr/local/bin/electrumx_server.py' /etc/systemd/system/electrumx-grs.service; then
			_info "Updating pre-1.5 systemd configuration to new binary names"
			sed -i -- 's/_server.py/_server/g' /etc/systemd/system/electrumx-grs.service
		fi
		sed -i 's/^User=electrumx$/User=electrumx-grs/' /etc/systemd/system/electrumx-grs.service
		sed -i 's#^EnvironmentFile=/etc/electrumx.conf#EnvironmentFile=/etc/electrumx-grs.conf#' /etc/systemd/system/electrumx-grs.service
		if command -v systemctl > /dev/null 2>&1; then
			systemctl daemon-reload || true
		fi
	fi
	install_electrumx
	_info "Installed $($python -m pip freeze | grep -iE '^(e-x|electrumx)' | head -n 1)"
fi
