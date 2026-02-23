-- Script to fix duplicate matches and prevent them in the future

-- 1. Merge duplicates (Logic: Identical team_a, team_b, and start_at)
DO $$
DECLARE
    r RECORD;
    keep_id UUID;
BEGIN
    -- Loop through identifying groups of duplicates
    FOR r IN 
        SELECT array_agg(id ORDER BY created_at ASC) as ids, team_a, team_b, start_at
        FROM matches 
        GROUP BY team_a, team_b, start_at 
        HAVING count(*) > 1
    LOOP
        -- We keep the first one (oldest created)
        keep_id := r.ids[1];
        
        RAISE NOTICE 'Fixing duplicates for % vs % at %. Keeping ID: %', r.team_a, r.team_b, r.start_at, keep_id;

        -- 2. Move predictions from duplicate matches to the one we keep
        -- Note: If this causes a conflict (user predicted on both copies), we might need to delete one prediction.
        -- For simplicity here, we assume valid unique constraints on predictions might trigger.
        -- We'll try to update, and if it fails, we might just delete those predictions or let it fail for manual review.
        BEGIN
            UPDATE predictions 
            SET match_id = keep_id 
            WHERE match_id = ANY(r.ids[2:]);
        EXCEPTION WHEN unique_violation THEN
            -- User predicted on both duplicates? Delete the ones on the implementation to be deleted.
            DELETE FROM predictions WHERE match_id = ANY(r.ids[2:]);
        END;
        
        -- 3. Delete the duplicate matches
        DELETE FROM matches 
        WHERE id = ANY(r.ids[2:]);
        
    END LOOP;
END $$;

-- 4. Add Constraint to prevent future duplicates
ALTER TABLE matches 
DROP CONSTRAINT IF EXISTS unique_match_schedule;

ALTER TABLE matches 
ADD CONSTRAINT unique_match_schedule 
UNIQUE (team_a, team_b, start_at);
