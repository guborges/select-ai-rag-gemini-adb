-- =============================================================================
-- 03_create_profile.sql
-- Creates the AI profile that ties together the Gemini LLM, the embedding
-- model, and the vector index used by RAG.
-- Run as ADMIN.
-- =============================================================================

-- Models used:
--   gemini-2.5-flash        -> inference (chat, narrate, showsql, runsql)
--   gemini-embedding-001    -> embeddings (3072 dimensions)
--
-- IMPORTANT: gemini-2.5-flash has separate quota from gemini-2.0-flash on the
-- free tier. Use 2.5-flash for labs to avoid hitting daily limits.

BEGIN
  DBMS_CLOUD_AI.CREATE_PROFILE(
    profile_name => 'GEMINI_ORACLE',
    attributes   => '{"provider": "google",
                      "credential_name": "GEMINI_CRED",
                      "vector_index_name": "MY_INDEX",
                      "model": "gemini-2.5-flash",
                      "embedding_model": "gemini-embedding-001",
                      "temperature": 1,
                      "max_tokens": 4096
                     }'
  );
END;
/

-- Activate the profile in the current session.
-- Note: SET_PROFILE is session-scoped. Every new session needs it again.
EXEC DBMS_CLOUD_AI.SET_PROFILE('GEMINI_ORACLE');

-- Verify
SELECT profile_name, status FROM user_cloud_ai_profiles;
SELECT SYS_CONTEXT('CLOUD_AI','PROFILE_NAME') AS active_profile FROM dual;
