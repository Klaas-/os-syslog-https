<?php

/*
 * Copyright (C) 2026 Klaas Weyermann
 * All rights reserved.
 *
 * Redistribution and use in source and binary forms, with or without
 * modification, are permitted provided that the following conditions are met:
 *
 * 1. Redistributions of source code must retain the above copyright notice,
 *    this list of conditions and the following disclaimer.
 *
 * 2. Redistributions in binary form must reproduce the above copyright
 *    notice, this list of conditions and the following disclaimer in the
 *    documentation and/or other materials provided with the distribution.
 *
 * THIS SOFTWARE IS PROVIDED ``AS IS'' AND ANY EXPRESS OR IMPLIED WARRANTIES,
 * INCLUDING, BUT NOT LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY
 * AND FITNESS FOR A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE
 * AUTHOR BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY,
 * OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF
 * SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS
 * INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN
 * CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE)
 * ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE
 * POSSIBILITY OF SUCH DAMAGE.
 */

namespace OPNsense\SyslogHttps\Api;

use OPNsense\Base\ApiControllerBase;
use OPNsense\Core\Backend;

class ServiceController extends ApiControllerBase
{
    /**
     * write the configuration and have syslog-ng load it
     * @return array status
     */
    public function reconfigureAction()
    {
        if (!$this->request->isPost()) {
            return ['status' => 'failed'];
        }

        $backend = new Backend();
        if (trim($backend->configdRun('template reload OPNsense/SyslogHttps')) != 'OK') {
            return ['status' => 'failed', 'status_msg' => gettext('Unable to write the configuration.')];
        }
        if (trim($backend->configdRun('syslog_https apply')) != 'OK') {
            return [
                'status' => 'failed',
                'status_msg' => gettext('syslog-ng rejected the configuration, see the general system log.')
            ];
        }

        return ['status' => 'ok'];
    }

    /**
     * send a test message with the saved settings, whether enabled or not
     * @return array status
     */
    public function testAction()
    {
        if (!$this->request->isPost()) {
            return ['status' => 'failed'];
        }

        $backend = new Backend();
        if (trim($backend->configdRun('template reload OPNsense/SyslogHttps')) != 'OK') {
            return ['status' => 'failed', 'status_msg' => gettext('Unable to write the configuration.')];
        }

        /* either an HTTP status code or an error message from curl */
        $result = trim($backend->configdRun('syslog_https test'));
        if (preg_match('/^2\d\d$/', $result)) {
            return ['status' => 'ok', 'status_msg' => gettext('The server accepted a test message.')];
        } elseif (preg_match('/^\d{3}$/', $result)) {
            $result = sprintf(gettext('The server refused the test message with HTTP status %s.'), $result);
        } elseif ($result == '') {
            $result = gettext('A URL is required.');
        }

        return ['status' => 'failed', 'status_msg' => $result];
    }
}
