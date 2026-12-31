#!/usr/bin/env bash

set -e

# @describe OpenRouter models management tool
# @env OPENROUTER_API_KEY! Your OpenRouter API key
# @meta version 1.0.0
# @meta require-tools curl,python3

# Colors for terminal output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# @cmd List all available OpenRouter models
# @option --format[table|json] Output format (default: table)
# @flag --verbose Show detailed model information
list() {
  echo -e "${GREEN}Fetching Available Models from OpenRouter${NC}"

  # Fetch models from API
  curl -s -X GET "https://openrouter.ai/api/v1/models" \
    -H "Authorization: Bearer $OPENROUTER_API_KEY" > /tmp/openrouter_models.json

  if [ "$argc_format" == "json" ]; then
    cat /tmp/openrouter_models.json
    rm /tmp/openrouter_models.json
    return
  fi

  # Parse and display models in table format
  python3 <<'EOF'
import json

with open('/tmp/openrouter_models.json', 'r') as f:
    data = json.load(f)

models = data.get('data', [])

# Group models by provider
models_by_provider = {}
for model in models:
    model_id = model['id']
    provider = model_id.split('/')[0] if '/' in model_id else 'unknown'

    if provider not in models_by_provider:
        models_by_provider[provider] = []

    models_by_provider[provider].append(model)

# Print table
print(f"{'=' * 100}")
print(f"{'PROVIDER':<20} {'MODEL ID':<50} {'CONTEXT':<15} {'PRICING (IN/OUT)'}")
print(f"{'-' * 100}")

for provider, provider_models in sorted(models_by_provider.items()):
    for model in sorted(provider_models, key=lambda x: x['id']):
        model_id = model['id']
        context_length = f"{model['context_length']:,}"

        pricing = model.get('pricing', {})
        prompt_price = float(pricing.get('prompt', 0))
        completion_price = float(pricing.get('completion', 0))
        pricing_str = f"${prompt_price:.8f}/${completion_price:.8f}"

        print(f"{provider:<20} {model_id:<50} {context_length:<15} {pricing_str}")

    print(f"{'-' * 100}")

print("\nUSAGE:")
print('client.chat.completions.create(model="anthropic/claude-3.5-sonnet", messages=[...])')
EOF

  rm /tmp/openrouter_models.json
}

# @cmd Find free models on OpenRouter
# @flag --all Show all free models (not just top 10)
# @flag --tool-calling Only show models with tool-calling capability
free() {
  echo -e "${GREEN}Finding free models on OpenRouter...${NC}"

  # Fetch models from API
  curl -s \
    -H "Authorization: Bearer $OPENROUTER_API_KEY" \
    -H "Content-Type: application/json" \
    "https://openrouter.ai/api/v1/models" > /tmp/models.json

  # Process with Python
  python3 <<END_PYTHON
import json

# Load models data
with open("/tmp/models.json") as f:
    data = json.load(f)
models = data.get("data", [])

# Find free models
free_models = []
for model in models:
    pricing = model.get("pricing", {})

    is_free = True
    for price_type, price in pricing.items():
        if float(price) > 0:
            is_free = False
            break

    if is_free and pricing:
        # Check tool-calling requirement if flag is set
        if "$argc_tool_calling" == "1":
            if "tool-calling" not in model.get("capabilities", []):
                continue
        free_models.append(model)

# Sort free models by context length (highest first)
if free_models:
    sorted_models = sorted(free_models,
                        key=lambda x: (x.get("context_length", 0), x.get("created", 0)),
                        reverse=True)

    best_model = sorted_models[0]

    print("\n=== BEST FREE MODEL ===")
    print("ID:", best_model["id"])
    print("Name:", best_model["name"])
    print("Context Length:", best_model["context_length"], "tokens")

    capabilities = best_model.get("capabilities", [])
    if capabilities:
        print("Capabilities:", ", ".join(capabilities))

    print("\nPython Example:")
    print("client.chat.completions.create(")
    print("    model=\"" + best_model["id"] + "\",")
    print("    messages=[{\"role\": \"user\", \"content\": \"Hello\"}]")
    print(")")

    # Show other free models
    if len(sorted_models) > 1:
        print("\n=== OTHER FREE MODELS ===")
        limit = None if "$argc_all" == "1" else 10
        for model in sorted_models[1:limit]:
            caps = ", ".join(model.get("capabilities", []))
            print("- " + model["id"] + " (Context: " + str(model["context_length"]) + ")")
            if caps:
                print("  Capabilities: " + caps)

        if limit and len(sorted_models) > limit + 1:
            print(f"... and {len(sorted_models) - limit - 1} more free models available")
            print("Use --all to see all free models")
else:
    # Find cheapest models instead
    def get_combined_cost(model):
        pricing = model.get("pricing", {})
        prompt_cost = float(pricing.get("prompt", 0))
        completion_cost = float(pricing.get("completion", 0))
        return prompt_cost + completion_cost

    cheap_models = sorted(models, key=get_combined_cost)[:5]

    print("No free models found. Here are the cheapest models:")
    print("-------------------------------------------------")

    for model in cheap_models:
        pricing = model.get("pricing", {})
        prompt_cost = float(pricing.get("prompt", 0))
        completion_cost = float(pricing.get("completion", 0))

        print(model["id"], "- Input: \$" + "{:.8f}".format(prompt_cost), "Output: \$" + "{:.8f}".format(completion_cost))
END_PYTHON

  # Clean up
  rm /tmp/models.json
}

# @cmd Search for specific models
# @arg query! Search term (e.g., "claude", "gpt-4", "llama")
# @flag --free Only show free models matching search
search() {
  echo -e "${GREEN}Searching for models matching: $argc_query${NC}"

  # Fetch models from API
  curl -s \
    -H "Authorization: Bearer $OPENROUTER_API_KEY" \
    -H "Content-Type: application/json" \
    "https://openrouter.ai/api/v1/models" > /tmp/models.json

  python3 <<END_PYTHON
import json

query = "$argc_query".lower()
show_free_only = "$argc_free" == "1"

with open("/tmp/models.json") as f:
    data = json.load(f)
models = data.get("data", [])

# Filter models matching search query
matching = []
for model in models:
    if query in model["id"].lower() or query in model["name"].lower():
        pricing = model.get("pricing", {})

        if show_free_only:
            is_free = all(float(price) == 0 for price in pricing.values())
            if not is_free:
                continue

        matching.append(model)

if matching:
    print(f"\nFound {len(matching)} matching model(s):\n")
    for model in sorted(matching, key=lambda x: x["id"]):
        print("=" * 80)
        print("ID:", model["id"])
        print("Name:", model["name"])
        print("Context Length:", f"{model['context_length']:,} tokens")

        pricing = model.get("pricing", {})
        prompt_cost = float(pricing.get("prompt", 0))
        completion_cost = float(pricing.get("completion", 0))

        if prompt_cost == 0 and completion_cost == 0:
            print("Pricing: FREE")
        else:
            print(f"Pricing: Input \${prompt_cost:.8f} / Output \${completion_cost:.8f}")

        capabilities = model.get("capabilities", [])
        if capabilities:
            print("Capabilities:", ", ".join(capabilities))
else:
    print(f"\nNo models found matching '{query}'")
END_PYTHON

  rm /tmp/models.json
}

eval "$(argc --argc-eval "$0" "$@")"
