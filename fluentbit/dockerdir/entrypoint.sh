#!/bin/sh
set -e
set -o xtrace

export PATH=$PATH:/opt/fluent-bit/bin

if [  "$1" = 'logrotate' ]; then
    if [[ $EUID != 1001 ]]; then
        # logrotate requires UID in /etc/passwd
        sed -e "s^x:1001:^x:$EUID:^" /etc/passwd > /tmp/passwd
        cat /tmp/passwd > /etc/passwd
        rm -rf /tmp/passwd
    fi
    # Use flock to prevent concurrent logrotate runs. The lock lives in /tmp: the
    # container runs as mysql (uid 1001, or another UID), and /var/lock (/run/lock)
    # is root-only, so flock there failed on every run and logrotate never ran
    # (PCD-11450). /tmp is writable by every user.
    exec go-cron "0 */6 * * *" sh -c "flock -n /tmp/logrotate-mysql.lock logrotate -s /opt/percona/logrotate/logrotate.status /opt/percona/logrotate/logrotate-$SERVICE_TYPE.conf; /usr/bin/find /var/lib/mysql/ -name GRA_*.log -mtime +7 -delete"
else
    if [ "$1" = 'fluent-bit' ]; then
        fluentbit_opt+='-c /etc/fluentbit/fluentbit.conf'
    fi

    test -e /opt/percona/hookscript/hook.sh && source /opt/percona/hookscript/hook.sh
    exec "$@" $fluentbit_opt
fi

