<?php

declare(strict_types=1);

namespace App\Controller;

use Psr\Http\Message\ResponseInterface as Response;
use Psr\Http\Message\ServerRequestInterface as Request;
use Ubix\Controller\AbstractController as Controller;

/**
 * Greeting controller for the HelloApi app
 *
 * @see \App\Tests\Controller\GreetingControllerTest PHPUnit test case
 */
final class GreetingController extends Controller
{
    /**
     * Greet the name in the URL: route parameters arrive by name
     *
     * @param Request  $request  PSR request
     * @param Response $response PSR response
     * @param string   $name     The {name} segment of /hello/{name}
     *
     * @return Response
     */
    public function greet(Request $request, Response $response, string $name): Response // phpcs:ignore SlevomatCodingStandard.Functions.UnusedParameter.UnusedParameter -- Slim passes the request to every action
    {
        return $this->renderJson($response, ['message' => 'Hello, ' . $name . '!']);
    }
}
