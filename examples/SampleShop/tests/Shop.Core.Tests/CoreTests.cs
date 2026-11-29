using Shop.Core;

namespace Shop.Core.Tests;

public class PagingTests
{
    [Fact]
    public void First_page_starts_with_first_item() =>
        Assert.Equal([1, 2], Paging.Page(Enumerable.Range(1, 5), 1, 2));
}

public class PriceCalculatorTests
{
    [Fact]
    public void Total_rounds_half_away_from_zero() =>
        Assert.Equal(0.13m, PriceCalculator.Total(0.125m, 1, 0m));
}

public class SlugifierTests
{
    [Fact]
    public void Joins_words_with_hyphens() =>
        Assert.Equal("hello-world", Slugifier.Slugify("Hello  World"));
}

public class OrderServiceTests
{
    [Fact]
    public async Task Summary_contains_total()
    {
        var service = new OrderService(new InMemoryOrderRepository());
        var summary = await service.GetSummaryAsync(1);
        Assert.Equal(29.97m, summary!.Total);
    }
}
