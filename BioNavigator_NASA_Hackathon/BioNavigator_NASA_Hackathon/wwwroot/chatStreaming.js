window.chatStreaming = {
    streamText: async function (url, dotnetRef, prompt) {
        const response = await fetch(url, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ input: prompt })
        });

        const reader = response.body.getReader();
        const decoder = new TextDecoder('utf-8');
        let fullText = '';

        while (true) {
            const { done, value } = await reader.read();
            if (done) break;

            const chunk = decoder.decode(value, { stream: true });
            fullText += chunk;

            // Buffer for grouping characters (e.g. 5 characters at a time)
            let buffer = '';
            for (let char of chunk) {
                buffer += char;

                // Once buffer reaches 5 characters, send to .NET and reset buffer
                if (buffer.length >= 5) {
                    await dotnetRef.invokeMethodAsync('ReceiveChunk', buffer);
                    buffer = '';
                    await new Promise(resolve => setTimeout(resolve, 5)); // Typing delay
                }
            }
            // Send any remaining characters that didn’t reach buffer limit
            if (buffer.length > 0) {
                await dotnetRef.invokeMethodAsync('ReceiveChunk', buffer);
            }

        }

        await dotnetRef.invokeMethodAsync('ReceiveFinal', fullText);
    }
};