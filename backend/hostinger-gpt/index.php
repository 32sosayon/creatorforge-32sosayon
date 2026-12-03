<?php
declare(strict_types=1);

// Deploy this file behind HTTPS on Hostinger. Configure OPENAI_API_KEY
// privately in Hostinger; never commit the key or put it in the Godot app.
header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Headers: Content-Type');
header('Access-Control-Allow-Methods: POST, OPTIONS');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(204);
    exit;
}
if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    respond(405, ['error' => 'Only POST is supported']);
}

$apiKey = getenv('OPENAI_API_KEY') ?: '';
if ($apiKey === '') {
    respond(503, ['error' => 'OPENAI_API_KEY is not configured on the server']);
}

$body = json_decode(file_get_contents('php://input'), true);
if (!is_array($body) || !is_array($body['messages'] ?? null)) {
    respond(400, ['error' => 'Expected JSON with a messages array']);
}

$model = trim((string)($body['model'] ?? 'gpt-4o-mini'));
$payload = [
    'model' => $model !== '' ? $model : 'gpt-4o-mini',
    'messages' => $body['messages'],
    'temperature' => (float)($body['temperature'] ?? 0.7),
    'max_tokens' => min(500, max(20, (int)($body['max_tokens'] ?? 180))),
];

$ch = curl_init('https://api.openai.com/v1/chat/completions');
curl_setopt_array($ch, [
    CURLOPT_POST => true,
    CURLOPT_RETURNTRANSFER => true,
    CURLOPT_TIMEOUT => 45,
    CURLOPT_HTTPHEADER => [
        'Content-Type: application/json',
        'Authorization: Bearer ' . $apiKey,
    ],
    CURLOPT_POSTFIELDS => json_encode($payload),
]);
$response = curl_exec($ch);
$status = (int)curl_getinfo($ch, CURLINFO_HTTP_CODE);
$curlError = curl_error($ch);
curl_close($ch);

if ($response === false) {
    respond(502, ['error' => 'Upstream request failed', 'detail' => $curlError]);
}
http_response_code($status > 0 ? $status : 502);
echo $response;

function respond(int $status, array $payload): never
{
    http_response_code($status);
    echo json_encode($payload, JSON_UNESCAPED_UNICODE);
    exit;
}
