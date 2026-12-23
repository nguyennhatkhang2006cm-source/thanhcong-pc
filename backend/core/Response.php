<?php
declare(strict_types=1);

namespace App\Core;

class Response
{
    public static function applyCors(): void
    {
        $origin = (string)($_SERVER['HTTP_ORIGIN'] ?? '');
        if ($origin === '') {
            return;
        }
        $allowed = $GLOBALS['APP_CONFIG']['cors_origins'] ?? [];
        $currentBase = Security::baseUrl();
        $parsedCurrent = parse_url($currentBase);
        $sameOrigin = ($parsedCurrent['scheme'] ?? 'http') . '://' . ($parsedCurrent['host'] ?? '')
            . (isset($parsedCurrent['port']) ? ':' . $parsedCurrent['port'] : '');

        if ($origin === $sameOrigin || in_array($origin, $allowed, true)) {
            header("Access-Control-Allow-Origin: {$origin}");
            header('Access-Control-Allow-Credentials: true');
            header('Access-Control-Allow-Methods: GET, POST, PUT, PATCH, DELETE, OPTIONS');
            header('Access-Control-Allow-Headers: Content-Type, X-CSRF-Token, X-Requested-With');
            header('Vary: Origin');
        }
    }

    public static function json(array $payload, int $status = 200): never
    {
        if (!headers_sent()) {
            self::applyCors();
            Security::sendSecurityHeaders();
            http_response_code($status);
            header('Content-Type: application/json; charset=utf-8');
            header('Cache-Control: no-store, no-cache, must-revalidate');
        }
        echo json_encode($payload, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
        exit;
    }

    public static function ok(mixed $data = null, string $message = 'Thành công', int $status = 200): never
    {
        self::json([
            'success' => true,
            'message' => $message,
            'data'    => $data,
        ], $status);
    }

    public static function error(string $message, int $status = 400, array $errors = []): never
    {
        $body = [
            'success' => false,
            'message' => $message,
        ];
        if (!empty($errors)) {
            $body['errors'] = $errors;
        }
        self::json($body, $status);
    }
}
