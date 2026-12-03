<?php
declare(strict_types=1);

// Safe bridge for a Custom GPT Action or CreatorForge.
// It deliberately does not execute shell commands, manage passwords, or
// modify DNS/hosting settings. Configure ASSISTANT_ACTION_TOKEN privately.
header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Headers: Content-Type, X-Assistant-Token');
header('Access-Control-Allow-Methods: GET, POST, OPTIONS');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(204);
    exit;
}

$expectedToken = getenv('ASSISTANT_ACTION_TOKEN') ?: '';
$providedToken = (string)($_SERVER['HTTP_X_ASSISTANT_TOKEN'] ?? '');
if ($expectedToken === '' || !hash_equals($expectedToken, $providedToken)) {
    respond(401, ['error' => 'Unauthorized']);
}

$action = trim((string)($_GET['action'] ?? 'status'));
if ($_SERVER['REQUEST_METHOD'] === 'GET' && $action === 'status') {
    respond(200, [
        'ok' => true,
        'service' => 'creatorforge-hostinger-bridge',
        'time' => gmdate('c'),
        'allowed_actions' => ['status', 'create_content_brief', 'queue_task'],
    ]);
}

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    respond(405, ['error' => 'Use GET for status or POST for an allowed action']);
}

$body = json_decode(file_get_contents('php://input'), true);
if (!is_array($body)) {
    respond(400, ['error' => 'Expected a JSON object']);
}
$action = trim((string)($body['action'] ?? ''));

if ($action === 'create_content_brief') {
    $game = clean_text($body['game'] ?? '', 120);
    $idea = clean_text($body['idea'] ?? '', 500);
    if ($game === '' || $idea === '') {
        respond(400, ['error' => 'game and idea are required']);
    }
    respond(200, [
        'ok' => true,
        'type' => 'content_brief',
        'channel' => '32sosayon',
        'game' => $game,
        'idea' => $idea,
        'next_step' => 'Review the brief in CreatorForge before recording or publishing.',
    ]);
}

if ($action === 'queue_task') {
    $task = clean_text($body['task'] ?? '', 500);
    if ($task === '') {
        respond(400, ['error' => 'task is required']);
    }
    // Store only in a private directory outside public_html when possible.
    $directory = getenv('CREATORFORGE_PRIVATE_DIR') ?: dirname(__DIR__, 3) . '/creatorforge-private';
    if (!is_dir($directory) && !mkdir($directory, 0700, true)) {
        respond(500, ['error' => 'Private task directory could not be created']);
    }
    $record = json_encode([
        'task' => $task,
        'created_at' => gmdate('c'),
    ], JSON_UNESCAPED_UNICODE) . PHP_EOL;
    if (file_put_contents($directory . '/tasks.jsonl', $record, FILE_APPEND | LOCK_EX) === false) {
        respond(500, ['error' => 'Task could not be queued']);
    }
    respond(202, ['ok' => true, 'queued' => true, 'message' => 'Task queued for manual review']);
}

respond(400, ['error' => 'Action not allowed']);

function clean_text(mixed $value, int $limit): string
{
    $text = trim((string)$value);
    return function_exists('mb_substr')
        ? mb_substr($text, 0, $limit)
        : substr($text, 0, $limit);
}

function respond(int $status, array $payload): never
{
    http_response_code($status);
    echo json_encode($payload, JSON_UNESCAPED_UNICODE);
    exit;
}
