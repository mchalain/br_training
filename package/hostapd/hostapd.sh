#!/bin/sh

DAEMON="hostapd"
PIDFILE="/var/run/$DAEMON.pid"

HOSTAPD_CONF="/etc/hostapd.conf"
HOSTAPD_ARGS="-f /var/log/$DAEMON.log"
DEFAULTCHANNEL=1

APIF=wlan0

# shellcheck source=/dev/null
[ -r "/etc/default/$DAEMON" ] && . "/etc/default/$DAEMON"


start() {
	printf 'Starting %s: ' "$DAEMON"
	ifup ${APIF}

	start-stop-daemon -b -m -S -q -p "$PIDFILE" -x "/usr/sbin/$DAEMON" \
		-- ${HOSTAPD_ARGS} ${HOSTAPD_CONF}
#	/usr/sbin/$DAEMON -B -P "${PIDFILE}" ${HOSTAPD_ARGS} ${HOSTAPD_CONF}
	status=$?
	if [ "$status" -eq 0 ]; then
		echo "OK"
	else
		echo "FAIL"
	fi
	return "$status"
}

stop() {
	printf 'Stopping %s: ' "$DAEMON"
	if ip link show dev ${APIF} | grep -q UP ; then
		ifdown ${APIF}
	fi
	if [ -e $PIDFILE ]; then
		printf 'Stopping %s: ' "$DAEMON"
		start-stop-daemon -K -q -p "$PIDFILE"
		status=$?
	else
		return 0
	fi
	if [ "$status" -eq 0 ]; then
		rm -f "$PIDFILE"
		echo "OK"
	else
		echo "FAIL"
	fi
	return "$status"
}

restart() {
	stop
	sleep 1
	start
}

case "$1" in
	start|stop|restart)
		"$1";;
	reload)
		# Restart, since there is no true "reload" feature.
		restart;;
	*)
		echo "Usage: $0 {start|stop|restart|reload}"
		exit 1
esac
