<?php
http_response_code(503);
header('Content-Type: text/plain; charset=UTF-8');
header('Cache-Control: no-store');
echo 'Self-service password reset is unavailable. Contact your clinic administrator.';
