if [ "$VERSION_ID" != "9" ] && [ "$VERSION_ID" != "10" ]; then
	_warning "Only CentOS Stream 9 and 10 are officially supported (but this might work)"
fi

. distributions/base-rhel.sh
