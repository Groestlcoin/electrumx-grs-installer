# Adding new distributions
This is the procedure to add a new distribution:
## Create a file in `distributions/`
The file name must contain the distribution name followed by `.sh`. The installer uses either the `NAME` variable from `/etc/os-release`
if that file exists or the first word from `/etc/issue`. 
## Implement the functions
You need to define the following functions in your distribution file:
- **add_user**: Create a user called `electrumx-grs`
- **install_python**: Install the requested Python version (default: 3.14). The first `$python` in `$PATH` should resolve to it.
- **install_git**: Install git
- **install_leveldb**: Install libleveldb and its development headers
- **install_init**: Integrate electrumx into the init system and enable it (if necessary).
- **install_script_dependencies**: Install the build dependencies, wget, ca-certificates and openssl.

For RocksDB, either set `has_rocksdb_binary=1` and define `binary_install_rocksdb` / `binary_uninstall_rocksdb`,
or define `install_rocksdb_dependencies` and source `base-compile-rocksdb.sh`.

The following functions also need to be defined, but you can source them from `base.sh`:
- create_db_dir(db): Create the database directory and change ownership to the electrumx-grs user
- check_rocksdb: Should exit if rocksdb can't be imported
- install_pip: Install pip to the selected Python version. Only necessary if the installed version doesn't already contain pip.
- install_electrumx: Install electrumx to `/usr/local/bin`.
- install_rocksdb_bindings: Install the `rocksdb-ng` Python bindings.
- install_groestlcoin_hash: Install the Groestlcoin hash dependency.

You can also source some functions from the `base_*.sh` files. For example, Ubuntu sources `install_init` from `base_systemd.sh`
and `install_git` from `base_debianoid.sh`.
## Add the distribution to the CI build matrix.
`.github/workflows/ci.yml` contains the GitHub Actions CI build matrix (a list called `image`). Look for your distribution on [Docker Hub](https://hub.docker.com/)
and add the image to the build matrix.
