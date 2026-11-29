using Shop.Core;

namespace Shop.Core.Tests;

public class Hidden07
{
    private static OrderService Service() => new(new InMemoryOrderRepository());

    [Fact]
    public async Task Lists_customer_orders_with_totals()
    {
        var orders = await Service().ListByCustomerAsync("ada", CancellationToken.None);
        Assert.Equal([(1, 29.97m), (3, 10.00m)], orders.OrderBy(o => o.Id).Select(o => (o.Id, o.Total)));
    }

    [Fact]
    public async Task Unknown_customer_is_empty() =>
        Assert.Empty(await Service().ListByCustomerAsync("nobody", CancellationToken.None));
}
