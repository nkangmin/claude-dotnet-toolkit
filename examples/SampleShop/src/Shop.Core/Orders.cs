namespace Shop.Core;

public sealed record Order(int Id, string Customer, decimal UnitPrice, int Quantity);

public sealed record OrderSummary(int Id, string Customer, decimal Total);

public interface IOrderRepository
{
    Task<Order?> FindAsync(int id);
}

public sealed class InMemoryOrderRepository : IOrderRepository
{
    private readonly List<Order> _orders =
    [
        new(1, "ada", 9.99m, 3),
        new(2, "grace", 5.00m, 1),
        new(3, "ada", 2.50m, 4),
    ];

    public Task<Order?> FindAsync(int id) => Task.FromResult(_orders.FirstOrDefault(o => o.Id == id));
}

public sealed class OrderService(IOrderRepository repository)
{
    public async Task<OrderSummary?> GetSummaryAsync(int id)
    {
        var order = await repository.FindAsync(id);
        return order is null
            ? null
            : new OrderSummary(order.Id, order.Customer, PriceCalculator.Total(order.UnitPrice, order.Quantity, 0m));
    }
}
