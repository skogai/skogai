#!/bin/bash
# Custom script for SkogCLI
#
# smolagent --api-key="$OPENROUTER_API_KEY" --api-base="https://openrouter.ai/api/v1/" --model-type="OpenAIServerModel" --model-id="google/gemini-2.5-flash" "$*"
smolagent --api-key="$OPENROUTER_API_KEY" --api-base="https://openrouter.ai/api/v1/" --model-type="OpenAIServerModel" --model-id="meta-llama/llama-3.2-3b-instruct" "$*"
