namespace Shop.Core;

public static class Paging
{
    /// <summary>Returns one page. <paramref name="pageNumber"/> starts at 1.</summary>
    public static IReadOnlyList<T> Page<T>(IEnumerable<T> items, int pageNumber, int pageSize)
    {
        ArgumentOutOfRangeException.ThrowIfLessThan(pageNumber, 1);
        ArgumentOutOfRangeException.ThrowIfLessThan(pageSize, 1);
        return items.Skip((pageNumber - 1) * pageSize).Take(pageSize).ToList();
    }
}
