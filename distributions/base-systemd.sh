function install_init {
	if [ ! -d /etc/systemd/system ] || ! command -v systemctl > /dev/null 2>&1; then
		_warning "systemd not found. Skipping init script installation."
		return
	fi
	create_config
	cp /tmp/electrumx-grs/contrib/systemd/electrumx.service /etc/systemd/system/electrumx-grs.service
	sed -i 's/^User=electrumx$/User=electrumx-grs/' /etc/systemd/system/electrumx-grs.service
	sed -i 's#^EnvironmentFile=/etc/electrumx.conf#EnvironmentFile=/etc/electrumx-grs.conf#' /etc/systemd/system/electrumx-grs.service
	systemctl daemon-reload || true
	systemctl enable electrumx-grs || true
	systemctl status electrumx-grs || true
	_info "Use service electrumx-grs start to start electrumx-grs once it's configured"
}
