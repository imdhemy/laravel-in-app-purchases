<?php

declare(strict_types=1);

namespace Imdhemy\Purchases\Tests\Events;

use Imdhemy\Purchases\Events\AppStore\Subscribed;
use Imdhemy\Purchases\ServiceProviders\EventServiceProvider;
use Imdhemy\Purchases\Tests\TestCase;
use PHPUnit\Framework\Attributes\Test;

final class EventServiceProviderTest extends TestCase
{
    #[Test]
    public function it_registers_listeners_from_configuration(): void
    {
        $mapping = [Subscribed::class => ['App\\Listeners\\FakeListener']];
        config()->set('liap.eventListeners', $mapping);

        $provider = new EventServiceProvider($this->app);

        $this->assertSame($mapping, $provider->listens());
    }
    #[Test]
    public function it_registers_no_listeners_when_configuration_is_empty(): void
    {
        config()->set('liap.eventListeners',[]);

        $provider = new EventServiceProvider($this->app);

        $provider->listens();

        $this->assertEmpty($provider->listens());
    }
}   
