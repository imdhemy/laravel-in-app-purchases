<?php

declare(strict_types=1);

namespace Imdhemy\Purchases\GooglePlay\Purchase;

use LogicException;

/** @internal */
final readonly class SubscriptionTarget
{
    private function __construct(
        public string $packageName,
        public string $token,
    ) {
    }

    public static function from(?string $packageName, ?string $token): self
    {
        if (null === $token || '' === $token) {
            throw new LogicException('A purchase token is required.');
        }

        if (null === $packageName || '' === $packageName) {
            throw new LogicException('An application package name is required.');
        }

        return new self($packageName, $token);
    }
}
