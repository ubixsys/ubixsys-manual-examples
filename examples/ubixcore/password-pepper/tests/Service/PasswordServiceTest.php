<?php

declare(strict_types=1);

namespace App\Tests\Service;

use App\Service\PasswordService;
use InvalidArgumentException;
use Psr\Log\NullLogger;
use Ubix\DataType\String\Password;
use Ubix\DataType\String\PresentedPassword;
use Ubix\Tests\AbstractUbixConcreteClassOrEnumTestCase as UbixConcreteClassOrEnumTestCase;
use Ubix\Tests\UbixConcreteClassOrEnumTestCaseInterface as IUbixConcreteClassOrEnumTestCase;

/**
 * PHPUnit test case for \App\Service\PasswordService
 *
 * @coversDefaultClass \App\Service\PasswordService
 */
final class PasswordServiceTest extends UbixConcreteClassOrEnumTestCase implements IUbixConcreteClassOrEnumTestCase
{
    private const string PEPPER = 'a-test-pepper-that-is-32-bytes-long!';

    /**
     * Test that the class is following uBix standards
     *
     * @return void
     */
    public function testFollowingUbixStandards(): void
    {
        $this->testClassFollowingUbixStandards(PasswordService::class);
    }

    /**
     * A hash verifies with the right password and pepper, and with nothing else
     *
     * @return void
     */
    public function testHashThenVerify(): void
    {
        $service = new PasswordService(new NullLogger(), self::PEPPER);
        $hash    = $service->hash(new Password('correct horse battery staple'));

        $this->assertStringStartsWith('$argon2id$', $hash->value);
        $this->assertTrue($service->verify(new PresentedPassword('correct horse battery staple'), $hash));
        $this->assertFalse($service->verify(new PresentedPassword('correct horse battery stapler'), $hash));
        $this->assertFalse((new PasswordService(new NullLogger(), self::PEPPER . 'x'))->verify(new PresentedPassword('correct horse battery staple'), $hash));
        $this->assertFalse($service->needsRehash($hash));
    }

    /**
     * The same password hashes differently each time: password_hash() salts it
     *
     * @return void
     */
    public function testEachHashIsSalted(): void
    {
        $service = new PasswordService(new NullLogger(), self::PEPPER);

        $this->assertNotSame(
            $service->hash(new Password('correct horse battery staple'))->value,
            $service->hash(new Password('correct horse battery staple'))->value,
        );
    }

    /**
     * A short pepper is refused
     *
     * @return void
     */
    public function testShortPepperIsRefused(): void
    {
        $this->expectException(InvalidArgumentException::class);
        new PasswordService(new NullLogger(), 'too-short');
    }
}
