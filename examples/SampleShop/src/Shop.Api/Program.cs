using Shop.Core;

var builder = WebApplication.CreateBuilder(args);
builder.Services.AddSingleton<IOrderRepository, InMemoryOrderRepository>();
builder.Services.AddSingleton<OrderService>();

var app = builder.Build();

app.MapGet("/orders/{id:int}", async (int id, OrderService orders) =>
    await orders.GetSummaryAsync(id) is { } summary ? Results.Ok(summary) : Results.NotFound());

app.Run();
