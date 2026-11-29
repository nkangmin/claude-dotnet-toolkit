namespace Shop.Core;

public static class PriceCalculator
{
    /// <summary>Total price, rounded to cents with halves rounded away from zero.</summary>
    public static decimal Total(decimal unitPrice, int quantity, decimal discountRate)
    {
        var raw = unitPrice * quantity * (1 - discountRate);
        return Math.Round(raw, 2, MidpointRounding.AwayFromZero);
    }
}
