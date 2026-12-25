{#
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
 #}

<script>
    $(document).ready(function () {
        mapDataToFormUI({'frm_settings': '/api/syslog_https/settings/get'}).done(function () {
            formatTokenizersUI();
            $('.selectpicker').selectpicker('refresh');
        });

        function saveSettings() {
            const dfObj = new $.Deferred();
            $('#testMsg').addClass('hidden');
            saveFormToEndpoint(
                '/api/syslog_https/settings/set',
                'frm_settings',
                function () { dfObj.resolve(); },
                true,
                function () { dfObj.reject(); }
            );
            return dfObj;
        }

        $('#reconfigureAct').SimpleActionButton({onPreAction: saveSettings});

        $('#testAct').SimpleActionButton({
            onPreAction: saveSettings,
            onAction: function (data) {
                if (data && data.status === 'ok') {
                    $('#testMsg').text(data.status_msg).removeClass('hidden');
                }
            }
        });
    });
</script>

<div class="alert alert-info hidden" role="alert" id="testMsg"></div>

<div class="content-box">
    {{ partial('layout_partials/base_form', ['fields': formSettings, 'id': 'frm_settings']) }}
    <div class="col-md-12">
        <button class="btn btn-default" id="testAct" type="button"
            data-endpoint="/api/syslog_https/service/test"
            data-label="{{ lang._('Save and test') }}"
            data-error-title="{{ lang._('Test failed') }}">
        </button>
        <br/><br/>
    </div>
</div>

{{ partial('layout_partials/base_apply_button', {'data_endpoint': '/api/syslog_https/service/reconfigure'}) }}
