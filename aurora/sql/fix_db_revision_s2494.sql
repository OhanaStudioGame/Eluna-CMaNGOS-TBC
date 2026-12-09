-- Aligns tbcmangos on the core revision s2492 when tbc-db is ahead (s2494, ImmunityFlags).
-- Only run this while src/shared/revision_sql.h still expects s2492.
ALTER TABLE creature_template DROP COLUMN ImmunityFlags;
ALTER TABLE db_version CHANGE COLUMN required_s2494_01_mangos_creature_immunity_flags required_s2492_01_mangos_gobject_near_link bit;
