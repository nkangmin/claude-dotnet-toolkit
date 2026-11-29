using Shop.Core;

namespace Shop.Core.Tests;

public class Hidden04
{
    private sealed class Spy : IOrderRepository
    {
        public CancellationToken Seen;

        public Task<Order?> FindAsync(int id, CancellationToken cancellationToken)
        {
            Seen = cancellationToken;
            return Task.FromResult<Order?>(null);
        }
    }

    [Fact]
    public async Task Service_passes_token_to_repository()
    {
        using var source = new CancellationTokenSource();
        var spy = new Spy();
        await new OrderService(spy).GetSummaryAsync(1, source.Token);
        Assert.Equal(source.Token, spy.Seen);
    }

    [Fact]
    public async Task Cancelled_token_cancels_lookup() =>
        await Assert.ThrowsAnyAsync<OperationCanceledException>(() =>
            new OrderService(new InMemoryOrderRepository()).GetSummaryAsync(1, new CancellationToken(true)));
}
