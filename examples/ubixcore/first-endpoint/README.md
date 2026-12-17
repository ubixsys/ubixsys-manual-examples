# uBixCore: your first endpoint

Manual section: the uBixCore page, "Your first endpoint".
Based on uBixCore v0.47.0 (`ubixsys/ubixcore`).

**Needs:** PHP 8.5+ and Composer 2. No running service.

Adds `GET /hello/{name}` to the skeleton's `HelloApi` app: a route, a controller
and the test case uBixCore's standard requires for every class. The files sit at
the same paths as in a new project; copy them over the skeleton's.

| File | What changes |
| --- | --- |
| [`app/HelloApi/src/Routes.php`](app/HelloApi/src/Routes.php) | one `map()` line, column-aligned with `/health` |
| [`php/App/Controller/GreetingController.php`](php/App/Controller/GreetingController.php) | the action; `{name}` arrives as `string $name` |
| [`tests/Controller/GreetingControllerTest.php`](tests/Controller/GreetingControllerTest.php) | the standards test every class needs |

```sh
composer create-project ubixsys/ubixcore-skeleton acme
cd acme
composer require 'ubixsys/ubixcore:^0.47'   # see the note below
cp -R <this directory>/app <this directory>/php <this directory>/tests .
APP_NAME=HelloApi php -S 127.0.0.1:8080 -t public &
curl 127.0.0.1:8080/hello/Ada
php bin/ubix code:review
```

## Expected output

```text
{"message":"Hello, Ada!"}
```

and from `code:review`:

```text
✔ phpcs
✔ phpstan
✔ phpunit 3 tests, 170 assertions
0 violations found
```

Run on 2026-12-17 with PHP 8.5.4 and uBixCore v0.47.0: this is the real output.

**Note:** on 2026-12-17, `composer create-project ubixsys/ubixcore-skeleton`
installed framework v0.2.1, because the skeleton's `composer.json` requires
`ubixsys/ubixcore: ^0.2`. The `composer require` line above moves it to v0.47.
Drop that line once the skeleton is republished with a current constraint.
