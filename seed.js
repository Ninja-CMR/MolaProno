
// Scripts/seed.js
import { createClient } from '@supabase/supabase-js'
import dotenv from 'dotenv'
import fs from 'fs'

// Load environment variables from .env.local
const envConfig = dotenv.parse(fs.readFileSync('.env.local'))
const supabaseUrl = envConfig.VITE_SUPABASE_URL
const supabaseKey = envConfig.VITE_SUPABASE_ANON_KEY

if (!supabaseUrl || !supabaseKey) {
    console.error("Missing Supabase URL or Key in .env.local")
    process.exit(1)
}

const supabase = createClient(supabaseUrl, supabaseKey)

const matchesCSV = `Mexique,Afrique du Sud,2026-06-11T21:00:00+01:00,,poules,https://flagcdn.com/w40/mx.png,https://flagcdn.com/w40/za.png
Corée du Sud,Vainqueur Barrages D,2026-06-12T04:00:00+01:00,,poules,https://flagcdn.com/w40/kr.png,
Canada,Vainqueur Barrages A,2026-06-12T21:00:00+01:00,,poules,https://flagcdn.com/w40/ca.png,
USA,En attente,2026-06-12T21:00:00+01:00,,poules,https://flagcdn.com/w40/us.png,
Australie,Vainqueur Barrages C,2026-06-13T21:00:00+01:00,,poules,https://flagcdn.com/w40/au.png,
Allemagne,Curaçao,2026-06-14T21:00:00+01:00,,poules,https://flagcdn.com/w40/de.png,https://flagcdn.com/w40/cw.png
Pays-Bas,Japon,2026-06-14T21:00:00+01:00,,poules,https://flagcdn.com/w40/nl.png,https://flagcdn.com/w40/jp.png
Arabie Saoudite,Uruguay,2026-06-15T21:00:00+01:00,,poules,https://flagcdn.com/w40/sa.png,https://flagcdn.com/w40/uy.png
Angleterre,Croatie,2026-06-17T21:00:00+01:00,,poules,https://flagcdn.com/w40/gb-eng.png,https://flagcdn.com/w40/hr.png
Portugal,Vainqueur Barrages Inter,2026-06-17T21:00:00+01:00,,poules,https://flagcdn.com/w40/pt.png,
Ghana,Panama,2026-06-17T21:00:00+01:00,,poules,https://flagcdn.com/w40/gh.png,https://flagcdn.com/w40/pa.png
Canada,Qatar,2026-06-18T22:00:00+01:00,,poules,https://flagcdn.com/w40/ca.png,https://flagcdn.com/w40/qa.png
Brésil,Écosse,2026-06-24T19:00:00+01:00,,poules,https://flagcdn.com/w40/br.png,https://flagcdn.com/w40/gb-sct.png`

async function seed() {
    console.log("Starting seed...")
    const lines = matchesCSV.split('\n').filter(l => l.trim())

    for (const line of lines) {
        const [team_a, team_b, start_at, status, phase, flag_a_url, flag_b_url] = line.split(',')

        // Use UPSERT logic (requires unique constraint on team_a, team_b, start_at)
        const { error } = await supabase
            .from('matches')
            .upsert({
                team_a: team_a.trim(),
                team_b: team_b.trim(),
                start_at: start_at.trim(),
                phase: phase ? phase.trim() : 'poules',
                flag_a_url: flag_a_url ? flag_a_url.trim() : null,
                flag_b_url: flag_b_url ? flag_b_url.trim() : null,
                status: 'pending' // Force status for now
            }, {
                onConflict: 'team_a, team_b, start_at' // Requires the UNIQUE constraint
            })

        if (error) {
            console.error(`Error inserting ${team_a} vs ${team_b}:`, error.message)
        } else {
            console.log(`Upserted: ${team_a} vs ${team_b}`)
        }
    }
    console.log("Seed complete.")
}

seed()
