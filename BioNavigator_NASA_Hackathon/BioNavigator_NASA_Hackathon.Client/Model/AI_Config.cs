namespace BioNavigator_NASA_Hackathon.Model
{
    public static class AI_Config
    {
        public static string Provider { get; set; } = "OpenAI";

        public static string GetApiKey(IConfiguration config)
        {
            var key = Provider switch
            {
                "OpenAI" => config["OPENAI_APIKEY"],
                _ => null
            };

            if (string.IsNullOrWhiteSpace(key))
            {
                Console.WriteLine("OPENAI_APIKEY is missing. You can set it using:");
                Console.WriteLine(" fly secrets set OPENAI_APIKEY=your_key");
            }

            return key ?? "";
        }

        public static string GetDefaultModel()
        {
            return Provider switch
            {
                "OpenAI" => "gpt-4o-mini",
                _ => throw new Exception($"Invalid Provider '{Provider}' in AI_Config")

                //*** Paid AI Model From OpenAI ***//
                /* Up to 2.5 M tokens per day */
                //gpt-5-mini
                //gpt-5-nano
                //gpt-5-nano
                //gpt-4.1-mini
                //gpt-4.1-nano
                //gpt-4o-mini
                //o1-mini
                //o3-mini
                //o4-mini
                //codex-mini-latest

                /* Up to 250 k tokens per day */
                //gpt-5
                //gpt-5-codex
                //gpt-5-chat-latest
                //gpt-4.1
                //gpt-4o
                //o1
                //o3
            };
        }

    }

}
