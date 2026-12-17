<?php

declare(strict_types=1);

use App\Controller\GreetingController;
use App\Controller\HealthController;
use Psr\Http\Message\ServerRequestInterface as Request;
use Slim\App;
use Slim\Exception\HttpNotFoundException;

/**
 * Register the HelloApi routes
 *
 * @param App<\Psr\Container\ContainerInterface> $app The Slim Framework application
 *
 * @return void
 */

return static function (App $app): void {
    // phpcs:disable Generic.Functions.FunctionCallArgumentSpacing.TooMuchSpaceAfterComma -- routes are column-aligned
    $app->map(['GET'], '/health',       HealthController::class . ':health');
    $app->map(['GET'], '/hello/{name}', GreetingController::class . ':greet');
    // phpcs:enable Generic.Functions.FunctionCallArgumentSpacing.TooMuchSpaceAfterComma

    //
    //  Anything else is a 404 rendered by the JSON error handler
    //
    $app->map(
        ['GET', 'POST', 'PUT', 'PATCH', 'DELETE', 'OPTIONS'],
        '/{routes:.+}',
        static function (Request $request): void {
            throw new HttpNotFoundException($request);
        },
    );
};
