-- =============================================================================
-- 04_vector_index.sql
-- Creates the vector index over PDFs in the OCI Object Storage bucket.
-- The index runs as a background pipeline: reads files, chunks them,
-- generates embeddings via Gemini, and stores them in Oracle Vector Store.
-- Run as ADMIN.
-- =============================================================================

-- Replace the placeholders in the "location" URL:
--   <YOUR_REGION>     e.g. sa-saopaulo-1
--   <YOUR_NAMESPACE>  shown in the bucket details page
--   <YOUR_BUCKET>     bucket name

BEGIN
  DBMS_CLOUD_AI.CREATE_VECTOR_INDEX(
    index_name          => 'MY_INDEX',
    wait_for_completion => FALSE,
    attributes => '{"vector_db_provider": "oracle",
                    "location": "https://objectstorage.<YOUR_REGION>.oraclecloud.com/n/<YOUR_NAMESPACE>/b/<YOUR_BUCKET>/o/",
                    "object_storage_credential_name": "OCI_CRED",
                    "profile_name": "GEMINI_ORACLE",
                    "vector_dimension": 3072,
                    "vector_distance_metric": "cosine",
                    "chunk_overlap": 128,
                    "chunk_size": 1024
                   }'
  );
END;
/

-- Monitor status. Expected flow: CREATING -> INDEXING -> ENABLED
-- Indexing runs in the background and can take 1-5 minutes per PDF.
SELECT index_name, status FROM user_cloud_vector_indexes;

-- Count chunks as they are indexed (keep running until count stabilizes)
-- SELECT COUNT(*) FROM MY_INDEX$VECTAB;
