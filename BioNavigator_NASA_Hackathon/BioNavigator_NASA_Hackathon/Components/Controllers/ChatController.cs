using Microsoft.AspNetCore.Mvc;
using Microsoft.SemanticKernel;
using System.Text;

namespace BioNavigator_NASA_Hackathon.Controllers;

[ApiController]
[Route("api/[controller]")]
public class ChatController : ControllerBase
{
    private readonly Kernel _kernel;

    public ChatController(Kernel kernel)
    {
        _kernel = kernel;
    }

    [HttpPost]
    public async Task Chat([FromBody] ChatRequest request)
    {
        // Set response headers for plain text streaming
        Response.ContentType = "text/plain"; // For line-based streaming
        Response.Headers.Append("Cache-Control", "no-cache"); // Disable response caching
        Response.Headers.Append("X-Accel-Buffering", "no"); // Disable buffering

        // Start sending response immediately
        await Response.StartAsync();

        var writer = new StreamWriter(Response.Body, Encoding.UTF8, leaveOpen: true);

        try
        {
            // Stream AI response chunks one by one
            await foreach (var chunk in _kernel.InvokePromptStreamingAsync<string>(request.Input))
            {
                if (!string.IsNullOrWhiteSpace(chunk))
                {
                    await writer.WriteAsync(chunk);
                    await writer.FlushAsync(); // Non-blocking flush (avoid sync I/O errors)
                }
            }
        }
        finally
        {
            await writer.FlushAsync();   // Final flush
            await writer.DisposeAsync(); // Dispose writer async to avoid sync exception
        }
    }

    public class ChatRequest
    {
        public string Input { get; set; } = string.Empty;
    }
}
