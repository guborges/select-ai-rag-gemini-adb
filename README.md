# Select AI with RAG on Oracle Autonomous Database — Google Gemini

Hands-on lab implementing **Retrieval-Augmented Generation (RAG)** on Oracle Autonomous Database 26ai using **Google Gemini** as the LLM provider (free tier, no credit card required).

Ask your PDFs questions in natural language. The database handles chunking, embeddings, vector search, and LLM orchestration — all inside `DBMS_CLOUD_AI`.

---

## Why Gemini instead of OpenAI

Most Select AI tutorials use OpenAI, which requires paid credits from the first token. Gemini offers a real free tier with generous limits, making it ideal for labs, proofs of concept, and learning environments.

| Provider | Free Tier | Credit Card Required |
|----------|-----------|----------------------|
| OpenAI | No | Yes |
| Google Gemini | Yes | No |
| xAI (Grok) | Credits only with data sharing | Yes |
| Anthropic | Limited trial | Yes |

---

## Architecture

```
  PDF in OCI Object Storage
           |
           v
  Autonomous Database reads file
           |
           v
  Splits into chunks (1024 chars, 128 overlap)
           |
           v
  Generates embeddings via Gemini (gemini-embedding-001, 3072 dims)
           |
           v
  Stores vectors + text in Oracle Vector Store
           |
           v
  SELECT AI queries vectors + Gemini -> answer grounded in your docs
```

---

## Prerequisites

- Oracle Autonomous Database 26ai (Always Free tier works)
- Wallet downloaded and a working connection as `ADMIN`
- OCI Object Storage bucket with at least one PDF
- Google AI Studio account with API key from https://aistudio.google.com/apikey
- OCI Auth Token generated at: Console -> My Profile -> Tokens and keys -> Generate token

---

## Quick Start

Run the scripts in order as the `ADMIN` user:

```bash
scripts/01_network_acl.sql       # Allow ADB to call Gemini API
scripts/02_credentials.sql       # Store Gemini API key and OCI Auth Token
scripts/03_create_profile.sql    # Define the AI profile
scripts/04_vector_index.sql      # Create and populate the vector index
scripts/05_test_queries.sql      # Ask questions in natural language
```

Replace the placeholders before running:

- `<YOUR_GEMINI_API_KEY>` — from Google AI Studio
- `<YOUR_OCI_EMAIL>` — the Username shown in OCI Console -> My Profile
- `<YOUR_OCI_AUTH_TOKEN>` — generated in OCI Console
- `<YOUR_NAMESPACE>` — Object Storage namespace (shown in bucket details)
- `<YOUR_BUCKET>` — bucket name
- `<YOUR_REGION>` — e.g. `sa-saopaulo-1`

---

## Model Choice

This lab uses `gemini-2.5-flash` for inference and `gemini-embedding-001` for embeddings.

The common mistake is using `gemini-2.0-flash`, which has a stricter daily quota that burns out quickly during index creation. `gemini-2.5-flash` has separate quota pools and handles lab workloads comfortably on the free tier.

Key attribute for the embedding model: **3072 dimensions**. This must match `vector_dimension` in the index creation step, or queries will fail.

---

## Gotchas Found During the Lab

These are the errors I hit and how to fix them. If you see the same thing, here is the map.

| Error | Root Cause | Fix |
|-------|-----------|-----|
| `ORA-24247: Network access denied by ACL` | Host not listed or wrong principal | Run the ACL script as `ADMIN` with the correct `principal_name` |
| `ORA-20401: Authorization failed for URI` (Gemini) | Invalid API key | Regenerate in AI Studio, recreate credential |
| `ORA-20401: Authorization failed for URI` (Object Storage) | Wrong OCI username format OR stale Auth Token | Confirm Username in "My Profile", regenerate Auth Token |
| `ORA-20046: Profile does not exist` | Profile created in a different schema | Recreate in the schema you are connected to |
| `ORA-20022: Credential already exists` | Previous run left artifacts | Drop credential before recreating |
| `ORA-20404: Object not found` on embedding endpoint | Deprecated embedding model | Use `gemini-embedding-001`, not `text-embedding-004` |
| `ORA-20429: HTTP 429` | Free tier quota exhausted | Switch to `gemini-2.5-flash` or wait for daily reset |
| `ORA-00923: FROM keyword not found` on `SELECT AI narrate` | Tool does not parse Select AI syntax | Use `DBMS_CLOUD_AI.GENERATE` instead |

---

## Testing Without Burning Quota

Before running RAG queries (which consume more tokens), validate the setup with a plain chat call:

```sql
SELECT DBMS_CLOUD_AI.GENERATE(
         prompt       => 'say hello in one word',
         profile_name => 'GEMINI_ORACLE',
         action       => 'chat'
       ) AS response
FROM dual;
```

For testing the Gemini key directly without touching the database, use the curl snippet in `scripts/test_gemini_api.sh`.

---

## Project Structure

```
select-ai-rag-gemini-adb/
├── README.md
├── .gitignore
└── scripts/
    ├── 01_network_acl.sql
    ├── 02_credentials.sql
    ├── 03_create_profile.sql
    ├── 04_vector_index.sql
    ├── 05_test_queries.sql
    ├── 99_cleanup.sql
    └── test_gemini_api.sh
```

---

## References

- [Announcing Select AI with RAG on ADB](https://blogs.oracle.com/database/announcing-select-ai-with-rag-on-adb)
- [DBMS_CLOUD_AI Package Reference](https://docs.oracle.com/en-us/iaas/autonomous-database-serverless/doc/dbms-cloud-ai-package.html)
- [Announcing Additional AI Providers for Select AI](https://blogs.oracle.com/machinelearning/announcing-additional-ai-providers-for-oracle-autonomous-database-select-ai)
- [Google Gemini API Docs](https://ai.google.dev/gemini-api/docs)

---

## Author

**Gustavo Borges** — Senior DBA, Oracle ACE Associate, OCP
- Blog: [dbagustavoborges.com.br](https://dbagustavoborges.com.br)
- YouTube: DBA Gustavo Borges

---

## License

MIT
