-- =============================================================================
-- 99_cleanup.sql
-- Removes everything created by the lab. Useful for re-running from scratch.
-- Run as ADMIN.
-- =============================================================================

-- Drop the vector index (include_data = TRUE also drops the underlying table)
BEGIN
  DBMS_CLOUD_AI.DROP_VECTOR_INDEX(
    index_name   => 'MY_INDEX',
    include_data => TRUE
  );
EXCEPTION WHEN OTHERS THEN NULL;
END;
/

-- Drop the AI profile
BEGIN
  DBMS_CLOUD_AI.DROP_PROFILE('GEMINI_ORACLE');
EXCEPTION WHEN OTHERS THEN NULL;
END;
/

-- Drop credentials
BEGIN DBMS_CLOUD.DROP_CREDENTIAL('GEMINI_CRED'); EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN DBMS_CLOUD.DROP_CREDENTIAL('OCI_CRED');    EXCEPTION WHEN OTHERS THEN NULL; END;
/

-- Remove the ACL entry for Gemini
BEGIN
  DBMS_NETWORK_ACL_ADMIN.REMOVE_HOST_ACE(
    host            => 'generativelanguage.googleapis.com',
    ace             => xs$ace_type(
                         privilege_list => xs$name_list('http'),
                         principal_name => 'ADMIN',
                         principal_type => xs_acl.ptype_db),
    remove_empty_acl => TRUE
  );
EXCEPTION WHEN OTHERS THEN NULL;
END;
/

-- Confirm everything is gone
SELECT 'profiles'    AS obj, COUNT(*) AS remaining FROM user_cloud_ai_profiles    WHERE profile_name = 'GEMINI_ORACLE'
UNION ALL
SELECT 'indexes'     AS obj, COUNT(*) FROM user_cloud_vector_indexes WHERE index_name = 'MY_INDEX'
UNION ALL
SELECT 'credentials' AS obj, COUNT(*) FROM user_credentials          WHERE credential_name IN ('GEMINI_CRED','OCI_CRED');
