<?php

declare(strict_types=1);

namespace App\Service;

use InvalidArgumentException;
use Psr\Log\LoggerInterface as Logger;
use SensitiveParameter;
use Ubix\DataType\String\Password;
use Ubix\DataType\String\PasswordHash;
use Ubix\DataType\String\PresentedPassword;

/**
 * Hash and check passwords with Argon2id and a server-side pepper
 *
 * The pepper is HMAC-SHA256'd into the password before Argon2id, so a leaked database
 * alone cannot be brute-forced: the pepper lives in uBixVault, never in the database.
 * password_hash() makes and stores a random salt per password itself.
 *
 * @see \App\Tests\Service\PasswordServiceTest PHPUnit test case
 */
final class PasswordService
{
    /**
     * Shortest pepper accepted, in bytes
     */
    public const int PEPPER_MINIMUM_BYTES = 32;

    /**
     * Constructor
     *
     * @param Logger $logger PSR logger
     * @param string $pepper Server-side secret from uBixVault, at least 32 bytes
     *
     * @throws InvalidArgumentException When the pepper is too short
     */
    public function __construct(
        private Logger $logger,
        #[SensitiveParameter]
        private string $pepper,
    ) {
        if (strlen($pepper) < self::PEPPER_MINIMUM_BYTES) {
            $this->logger->critical('The password pepper is missing or shorter than ' . self::PEPPER_MINIMUM_BYTES . ' bytes');

            throw new InvalidArgumentException('The password pepper must be at least ' . self::PEPPER_MINIMUM_BYTES . ' bytes');
        }
    }

    /**
     * Hash a new password for storage
     *
     * @param Password $password A new password: uBixCore has already checked its length and strength
     *
     * @return PasswordHash
     */
    public function hash(#[SensitiveParameter]
    Password $password,): PasswordHash
    {
        return new PasswordHash(password_hash($this->peppered($password->value), PASSWORD_ARGON2ID));
    }

    /**
     * Check a password presented at sign-in against its stored hash
     *
     * @param PresentedPassword $presented The password as typed
     * @param PasswordHash      $hash      The stored hash
     *
     * @return bool
     */
    public function verify(#[SensitiveParameter]
    PresentedPassword $presented, PasswordHash $hash,): bool
    {
        return password_verify($this->peppered($presented->value), $hash->value);
    }

    /**
     * Whether a stored hash should be replaced at the next successful sign-in
     *
     * @param PasswordHash $hash The stored hash
     *
     * @return bool
     */
    public function needsRehash(PasswordHash $hash): bool
    {
        return password_needs_rehash($hash->value, PASSWORD_ARGON2ID);
    }

    /**
     * Mix the pepper in; base64 keeps the input free of NUL bytes
     *
     * @param string $password The password
     *
     * @return string
     */
    private function peppered(#[SensitiveParameter]
    string $password,): string
    {
        return base64_encode(hash_hmac('sha256', $password, $this->pepper, true));
    }
}
