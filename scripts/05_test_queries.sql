-- =============================================================================
-- 05_test_queries.sql
-- RAG queries against the indexed PDFs.
-- =============================================================================

-- Make sure the profile is active in this session
EXEC DBMS_CLOUD_AI.SET_PROFILE('GEMINI_ORACLE');

-- ------------------------------------------------------------
-- Option A: SELECT AI syntax (SQLcl, SQL*Plus, SQL Developer Extension)
-- ------------------------------------------------------------
-- If you get ORA-00923, your tool does not parse SELECT AI syntax.
-- Use Option B instead.

-- SELECT AI chat what is Oracle Autonomous Database;
-- SELECT AI narrate how can I deploy an oracle machine learning model;
-- SELECT AI showsql list all users created in the last 30 days;


-- ------------------------------------------------------------
-- Option B: DBMS_CLOUD_AI.GENERATE function (works everywhere)
-- ------------------------------------------------------------
-- Functionally identical to SELECT AI. Runs as plain SQL.

-- Chat (no RAG, just LLM)
SELECT DBMS_CLOUD_AI.GENERATE(
         prompt       => 'what is Oracle Autonomous Database in one sentence',
         profile_name => 'GEMINI_ORACLE',
         action       => 'chat'
       ) AS response
FROM dual;

-- Narrate (RAG: retrieves from vector index, grounds answer in your PDFs)
SELECT DBMS_CLOUD_AI.GENERATE(
         prompt       => 'how can I deploy an oracle machine learning model',
         profile_name => 'GEMINI_ORACLE',
         action       => 'narrate'
       ) AS response
FROM dual;

-- More examples
SELECT DBMS_CLOUD_AI.GENERATE(
         prompt       => 'what are the benefits of OML model management',
         profile_name => 'GEMINI_ORACLE',
         action       => 'narrate'
       ) AS response
FROM dual;

SELECT DBMS_CLOUD_AI.GENERATE(
         prompt       => 'how to manage models in Oracle Autonomous Database',
         profile_name => 'GEMINI_ORACLE',
         action       => 'narrate'
       ) AS response
FROM dual;
