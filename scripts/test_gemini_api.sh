#!/usr/bin/env bash
# =============================================================================
# test_gemini_api.sh
# Quickly validates a Gemini API key outside of Oracle.
# Useful for isolating whether an error comes from Google or from the database.
# =============================================================================

API_KEY="${GEMINI_API_KEY:-<YOUR_GEMINI_API_KEY>}"
MODEL="${GEMINI_MODEL:-gemini-2.5-flash}"

curl -s "https://generativelanguage.googleapis.com/v1beta/models/${MODEL}:generateContent?key=${API_KEY}" \
  -H "Content-Type: application/json" \
  -d '{"contents":[{"parts":[{"text":"say hello in one word"}]}]}'

# Expected: HTTP 200 with a "candidates" array.
# HTTP 400 "API key not valid" -> key is wrong or has a typo.
# HTTP 429 "RESOURCE_EXHAUSTED" -> free tier quota exhausted. Switch model or wait.
# HTTP 403 -> key blocked or project restricted.
