-- =============================================================================
-- 01_network_acl.sql
-- Allows Autonomous Database to call external APIs.
-- Run as ADMIN.
-- =============================================================================

-- Gemini API endpoint
BEGIN
  DBMS_NETWORK_ACL_ADMIN.APPEND_HOST_ACE(
    host => 'generativelanguage.googleapis.com',
    ace  => xs$ace_type(
              privilege_list => xs$name_list('http'),
              principal_name => 'ADMIN',
              principal_type => xs_acl.ptype_db)
  );
END;
/

-- Verify the ACL was created
SELECT host, lower_port, upper_port
FROM   dba_network_acls
WHERE  host = 'generativelanguage.googleapis.com';

SELECT acl, principal, privilege, is_grant
FROM   dba_network_acl_privileges
WHERE  acl IN (SELECT acl FROM dba_network_acls
               WHERE host = 'generativelanguage.googleapis.com');
