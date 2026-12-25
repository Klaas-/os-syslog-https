#!/bin/sh

# Copyright (C) 2026 Klaas Weyermann
# All rights reserved.
#
# Redistribution and use in source and binary forms, with or without
# modification, are permitted provided that the following conditions are met:
#
# 1. Redistributions of source code must retain the above copyright notice,
#    this list of conditions and the following disclaimer.
#
# 2. Redistributions in binary form must reproduce the above copyright
#    notice, this list of conditions and the following disclaimer in the
#    documentation and/or other materials provided with the distribution.
#
# THIS SOFTWARE IS PROVIDED ``AS IS'' AND ANY EXPRESS OR IMPLIED WARRANTIES,
# INCLUDING, BUT NOT LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY
# AND FITNESS FOR A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE
# AUTHOR BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY,
# OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF
# SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS
# INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN
# CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE)
# ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE
# POSSIBILITY OF SUCH DAMAGE.

# Send one message the way syslog-ng does. Prints the HTTP status, or why there
# is none. URL and token come from a file, so that they don't show up in "ps".

CONF=/usr/local/etc/syslog-https-test.conf

if [ ! -s "${CONF}" ]; then
	exit 0
fi

BODY=$(printf '{"timestamp":"%s","hostname":"%s","app_name":"syslog_https","proc_id":"%s","facility":"daemon","severity":"info","message":"Test message"}' \
    "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$(hostname)" "$$")

if RESULT=$(/usr/local/bin/curl --config "${CONF}" --globoff --silent --show-error \
    --max-time 10 --capath /etc/ssl/certs --data-binary "${BODY}" \
    --output /dev/null --write-out '%{http_code}' 2>&1); then
	echo "${RESULT}"
else
	echo "${RESULT}" | grep "^curl:"
fi
exit 0
