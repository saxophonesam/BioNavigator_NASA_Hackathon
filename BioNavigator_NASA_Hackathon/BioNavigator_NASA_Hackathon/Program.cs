using BioNavigator_NASA_Hackathon.Client.Pages;
using BioNavigator_NASA_Hackathon.Components;
using BioNavigator_NASA_Hackathon.Model;
using Microsoft.SemanticKernel;

var builder = WebApplication.CreateBuilder(args);

// Read API Key and AI Model
var apiKey = AI_Config.GetApiKey(builder.Configuration);
var aimodel = AI_Config.GetDefaultModel();

// Register the Kernel only if the API Key is available
if (!string.IsNullOrWhiteSpace(apiKey))
{
    // Register Kernel as Scoped
    builder.Services.AddScoped<Kernel>(sp =>
    {
        var config = sp.GetRequiredService<IConfiguration>();
        var kernelBuilder = Kernel.CreateBuilder();
        kernelBuilder.Services.AddHttpClient();
        kernelBuilder.AddOpenAIChatCompletion(
            modelId: aimodel,
            apiKey: apiKey
        );
        return kernelBuilder.Build();
    });
}
else
{
    Console.WriteLine("Skipping AddOpenAIChatCompletion because apiKey is missing or empty.");
}

builder.Services.AddHttpContextAccessor();
builder.Services.AddScoped<HttpClient>(sp =>
{
    var http = sp.GetRequiredService<IHttpContextAccessor>().HttpContext;
    var baseUri = $"{http?.Request.Scheme}://{http?.Request.Host}/";
    return new HttpClient { BaseAddress = new Uri(baseUri) };
});


// Add services to the container.
builder.Services.AddRazorComponents()
    .AddInteractiveWebAssemblyComponents();

// Add Web API controller support
builder.Services.AddControllers();

// Automatically match current request scheme (HTTP or HTTPS)
builder.Services.AddAntiforgery(options =>
{
    options.Cookie.SecurePolicy = CookieSecurePolicy.SameAsRequest;
});

var app = builder.Build();

// Configure the HTTP request pipeline.
if (app.Environment.IsDevelopment())
{
    app.UseWebAssemblyDebugging();
}
else
{
    app.UseExceptionHandler("/Error", createScopeForErrors: true);
    // The default HSTS value is 30 days. You may want to change this for production scenarios, see https://aka.ms/aspnetcore-hsts.
    app.UseHsts();
}

app.UseHttpsRedirection();
app.UseAntiforgery();

// Serve static files and Blazor components
app.MapStaticAssets();
app.MapRazorComponents<App>()
    .AddInteractiveWebAssemblyRenderMode()
    .AddAdditionalAssemblies(typeof(BioNavigator_NASA_Hackathon.Client._Imports).Assembly);

// Register Web API routes (e.g. /api/chat)
app.MapControllers();

app.Run();
