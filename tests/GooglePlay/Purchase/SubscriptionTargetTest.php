<?php

declare(strict_types=1);

namespace Imdhemy\Purchases\Tests\GooglePlay\Purchase;

use Imdhemy\Purchases\GooglePlay\Purchase\SubscriptionTarget;
use Imdhemy\Purchases\Tests\TestCase;
use LogicException;
use PHPUnit\Framework\Attributes\Test;

final class SubscriptionTargetTest extends TestCase
{
    #[Test]
    public function it_exposes_a_valid_package_name_and_purchase_token(): void
    {
        $target = SubscriptionTarget::from('com.example.app', 'purchase-token');

        $this->assertSame('com.example.app', $target->packageName);
        $this->assertSame('purchase-token', $target->token);
    }

    #[Test]
    public function it_requires_a_purchase_token(): void
    {
        $this->expectException(LogicException::class);
        $this->expectExceptionMessage('A purchase token is required.');

        SubscriptionTarget::from('com.example.app', '');
    }

    #[Test]
    public function it_requires_a_package_name(): void
    {
        $this->expectException(LogicException::class);
        $this->expectExceptionMessage('An application package name is required.');

        SubscriptionTarget::from('', 'purchase-token');
    }
}
