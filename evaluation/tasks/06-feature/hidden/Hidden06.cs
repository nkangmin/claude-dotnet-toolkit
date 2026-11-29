using Shop.Core;

namespace Shop.Core.Tests;

public class Hidden06
{
    [Fact]
    public void Applies_discount_then_tax() => Assert.Equal(29.70m, PriceCalculator.TotalWithTax(10m, 3, 0.1m, 0.1m));

    [Fact]
    public void Rounds_once_at_the_end() => Assert.Equal(2.01m, PriceCalculator.TotalWithTax(1.004m, 1, 0m, 1m));

    [Fact]
    public void Rounds_half_away_from_zero() => Assert.Equal(0.13m, PriceCalculator.TotalWithTax(0.125m, 1, 0m, 0m));
}
