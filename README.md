# electrumx-grs-installer
A script to automate the installation of electrumx-grs 🤖

Installing electrumx-grs isn't really straight-forward (yet). You have to install the latest version of Python and various dependencies for one of the database engines. Then you have to integrate electrumx into your init system.

`electrumx-grs-installer` simplifies this process to running a single command. All that's left to do for you
is to customise the configuration and to start electrumx-grs.

## Usage
This installs electrumx using the default options:

    wget https://raw.githubusercontent.com/Groestlcoin/electrumx-grs-installer/master/bootstrap.sh -O - | bash

You can also set some options if you want more control:

| Option          | Description                                      |
|-----------------|--------------------------------------------------|
| -d --dbdir      | Set database directory (default: /db/)           |
| --update        | Update previously installed version              |
| --leveldb       | Use LevelDB instead of RocksDB                   |
| --update-python | Install Python 3.14 and use it for electrumx-grs |

For example:

    wget https://raw.githubusercontent.com/Groestlcoin/electrumx-grs-installer/master/bootstrap.sh -O - | bash -s - -d /media/ssd/electrum-db

The installer installs ElectrumX from the [`spesmilo/electrumx` `v1.x` branch](https://github.com/spesmilo/electrumx/tree/v1.x), which currently provides ElectrumX 1.20.1. It does not install the 2.x releases from the `master` branch.

## Python support

ElectrumX 1.20.1 requires Python 3.10 or newer. The installer supports Python 3.10 through 3.14, prefers the newest installed version, and installs Python 3.14 if no supported Python is available.

## Operating System Compatibility

The following operating systems are officially supported:

| OS                   | Notes                  |
|----------------------|------------------------|
| Ubuntu 24.04 LTS     | Supported              |
| Ubuntu 26.04 LTS     | Supported              |
| Debian 12 (Bookworm) | Supported              |
| Debian 13 (Trixie)   | Supported              |
| Fedora 40+           | Supported              |
| CentOS Stream 9/10   | Supported              |
| Alpine Linux (edge)  | Supported (containers) |

Ubuntu 18.04 and Ubuntu 20.04 are no longer supported.

If you prefer a different operating system that's not listed here, see
[`distributions/README.md`](https://github.com/Groestlcoin/electrumx-grs-installer/blob/master/distributions/README.md) to find out how to add it.
Or open an [issue](https://github.com/Groestlcoin/electrumx-grs-installer/issues/new) if you'd rather not do that yourself.
