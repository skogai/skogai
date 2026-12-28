#!/usr/bin/env python3
"""
Custom script for SkogCLI.
"""


def main(args=None):
    # !pip install smolagents[litellm]

    # Initialize OpenRouter model
    # Make sure OPENAI_API_KEY env var is set to your OpenRouter API key
    # and OPENAI_BASE_URL is set to https://openrouter.ai/api/v1
    model = OpenAIServerModel(model_id="anthropic/claude-sonnet-4")

    # Simple tool example
    @tool
    def calculator(expression: str) -> str:
        """
        Evaluates a simple mathematical expression.

        Args:
            expression: A mathematical expression to evaluate (e.g., "2 + 2")

        Returns:
            The result of the calculation.
        """
        try:
            result = eval(expression)
            return f"The result is: {result}"
        except Exception as e:
            return f"Error: {str(e)}"

    # Create agent with the tool
    agent = CodeAgent(
        tools=[calculator],
        model=model,
        stream_outputs=True,
    )

    # Run a simple query
    query = input("Enter your query: ")
    agent.run(query)

    """Main entry point for the script."""
    if args is None:
        args = []

    from smolagents import CodeAgent, LiteLLMModel

    model = LiteLLMModel(
        model_id="ollama_chat/llama3.2",  # This model is a bit weak for agentic behaviours though
        api_base="http://localhost:11434",  # replace with 127.0.0.1:11434 or remote open-ai compatible server if necessary
        num_ctx=8192,  # ollama default is 2048 which will fail horribly. 8192 works for easy tasks, more is better. Check https://huggingface.co/spaces/NyxKrage/LLM-Model-VRAM-Calculator to calculate how much VRAM this will need for the selected model.
    )

    agent = CodeAgent(tools=[], model=model, add_base_tools=True)

    agent.run
    ("Could you give me the 118th number in the Fibonacci sequence?",)


if __name__ == "__main__":
    import sys

    main(sys.argv[1:])
