<script setup>
import { ref, onMounted } from 'vue'
import { supabase } from './supabase'
import MatchCard from './components/MatchCard.vue'
import AuthView from './views/AuthView.vue'

const session = ref(null)
const matches = ref([])
const loading = ref(true)

// Fetch matches from Supabase
const fetchMatches = async () => {
    try {
        loading.value = true
        const { data, error } = await supabase
            .from('matches')
            .select('*')
            .order('start_at', { ascending: true })
        
        if (error) throw error
        matches.value = data
        
        // Load user's predictions
        await fetchUserPredictions()
    } catch (e) {
        console.error('Error fetching matches:', e.message)
    } finally {
        loading.value = false
    }
}

const userPredictions = ref({}) // Map match_id -> prediction

const fetchUserPredictions = async () => {
    if (!session.value) return
    const { data, error } = await supabase
        .from('predictions')
        .select('match_id, predicted_winner')
        .eq('user_id', session.value.user.id)
    
    if (error) {
        console.error('Error fetching predictions:', error)
        return
    }

    // Convert to map for easy lookup
    userPredictions.value = data.reduce((acc, curr) => {
        acc[curr.match_id] = curr.predicted_winner
        return acc
    }, {})
}

const handlePrediction = async (matchId, selection) => {
  if (!session.value) return

  try {
      const updates = {
          user_id: session.value.user.id,
          match_id: matchId,
          predicted_winner: selection
      }

      // Upsert: Insert or Update
      const { error } = await supabase
          .from('predictions')
          .upsert(updates)
      
      if (error) throw error

      // Update local state optimistic UI
      userPredictions.value[matchId] = selection

  } catch (error) {
      alert('Erreur lors du pronostic: ' + error.message)
  }
}

onMounted(() => {
    supabase.auth.getSession().then(({ data }) => {
        session.value = data.session
        if (session.value) fetchMatches()
    })

    supabase.auth.onAuthStateChange((_, _session) => {
        session.value = _session
        if (_session) fetchMatches()
        else matches.value = []
    })
})
</script>

<template>
  <!-- Auth State: If no session, show AuthView -->
  <AuthView v-if="!session" />

  <!-- Main App State -->
  <div v-else class="max-w-md mx-auto min-h-screen p-4 pb-20">
    <header class="flex items-center justify-between mb-6">
      <h1 class="text-2xl font-bold text-sport-accent">Mola Pronos 🇨🇲</h1>
      <div 
        @click="supabase.auth.signOut()"
        class="h-8 w-8 bg-slate-700 rounded-full flex items-center justify-center cursor-pointer hover:bg-slate-600"
        title="Se déconnecter"
      >
        <span class="text-xs">👋</span>
      </div>
    </header>

    <main class="space-y-4">
      <h2 class="text-lg font-semibold mb-2">Matchs à venir</h2>
      
      <div v-if="loading" class="text-center py-10 text-slate-500">
          Chargement des matchs...
      </div>

      <div v-else-if="matches.length === 0" class="text-center py-10 text-slate-500 bg-slate-800 rounded-xl border border-slate-700">
          Aucun match programmé pour le moment.
      </div>

      <MatchCard 
        v-for="match in matches"
        :key="match.id"
        :match="match"
        :user-prediction="userPredictions[match.id]"
        @predict="(selection) => handlePrediction(match.id, selection)"
      />
    </main>

    <nav class="fixed bottom-0 left-0 right-0 bg-slate-900 border-t border-slate-800 p-4 safe-pb flex justify-around items-center z-50 shadow-up">
      <button class="flex flex-col items-center gap-1 text-sport-green">
        <span class="text-xl">⚽</span>
        <span class="text-[10px] font-bold">Matchs</span>
      </button>
      <button class="flex flex-col items-center gap-1 text-slate-500">
        <span class="text-xl">🏆</span>
        <span class="text-[10px] font-medium">Classement</span>
      </button>
      <button class="flex flex-col items-center gap-1 text-slate-500">
        <span class="text-xl">👥</span>
        <span class="text-[10px] font-medium">Ligue</span>
      </button>
      <button class="flex flex-col items-center gap-1 text-slate-500">
        <span class="text-xl">👤</span>
        <span class="text-[10px] font-medium">Profil</span>
      </button>
    </nav>
  </div>
</template>

<style scoped>
.shadow-up {
    box-shadow: 0 -4px 6px -1px rgba(0, 0, 0, 0.1), 0 -2px 4px -1px rgba(0, 0, 0, 0.06);
}
</style>
