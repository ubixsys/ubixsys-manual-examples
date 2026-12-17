<?php
// Read one secret from uBixVault over its HTTP API, with PHP's curl extension.
// Usage: UBIXVAULT_ADDR=http://127.0.0.1:8200 VAULT_TOKEN=<scoped token> php read.php
declare(strict_types=1);

$addr  = rtrim(getenv('UBIXVAULT_ADDR') ?: 'http://127.0.0.1:8200', '/');
$token = getenv('VAULT_TOKEN') ?: exit("set VAULT_TOKEN\n");

// KV v2: the API path has /data/ after the mount, here secret/data/app.
$ch = curl_init("$addr/v1/secret/data/app");
curl_setopt_array($ch, [
    CURLOPT_RETURNTRANSFER => true,
    CURLOPT_HTTPHEADER     => ["X-Vault-Token: $token"],
    CURLOPT_TIMEOUT        => 10,
]);
$body = curl_exec($ch);
$code = curl_getinfo($ch, CURLINFO_RESPONSE_CODE);

if ($body === false || $code !== 200) {
    // 403: the token's policies do not grant read on this path.
    fwrite(STDERR, "uBixVault returned $code\n");
    exit(1);
}

// The secret sits under data.data; data.metadata holds its version.
$secret = json_decode($body, true, flags: JSON_THROW_ON_ERROR)['data'];
echo "api_key from version {$secret['metadata']['version']}: {$secret['data']['api_key']}\n";
