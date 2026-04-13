-- =============================================================================
-- 02_credentials.sql
-- Creates credentials for Gemini API and OCI Object Storage.
-- Run as ADMIN.
-- =============================================================================

-- Gemini API credential
-- Get your API key at: https://aistudio.google.com/apikey
BEGIN
  DBMS_CLOUD.CREATE_CREDENTIAL(
    credential_name => 'GEMINI_CRED',
    username        => 'GEMINI',
    password        => '<YOUR_GEMINI_API_KEY>'
  );
END;
/

-- OCI Object Storage credential
-- Username: value from OCI Console -> My Profile -> Username
-- Password: Auth Token from OCI Console -> My Profile -> Tokens and keys
--
-- Username format varies:
--   Default Identity Domain:           your@email.com
--   Federated (IDCS):                  oracleidentitycloudservice/your@email.com
BEGIN
  DBMS_CLOUD.CREATE_CREDENTIAL(
    credential_name => 'OCI_CRED',
    username        => '<YOUR_OCI_EMAIL>',
    password        => '<YOUR_OCI_AUTH_TOKEN>'
  );
END;
/

-- Verify credentials
SELECT credential_name, username, enabled
FROM   user_credentials
WHERE  credential_name IN ('GEMINI_CRED', 'OCI_CRED');
