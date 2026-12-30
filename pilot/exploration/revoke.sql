-- DRAFT: isolate access immediately; provisioned output and caller memberships are not dropped.
BEGIN;
REVOKE SELECT ON nh_story_output.chrudim, nh_story_output.stock, nh_story_output.targets,
  nh_story_output.season, nh_story_output.tv, nh_story_output.visits, nh_story_output.stores,
  nh_story_output.loans, nh_story_output.refunds FROM nh_story_reader;
REVOKE USAGE ON SCHEMA nh_story_output FROM nh_story_reader;
COMMIT;
