<script setup>
import { ref, onMounted, computed, watch } from 'vue'
import { supabase } from './supabase'
import MatchCard from './components/MatchCard.vue'
import AuthView from './views/AuthView.vue'

const session = ref(null)
const userProfile = ref(null)
const matches = ref([])
const loading = ref(true)
const selectedGroup = ref('All')

const groups = [
  'All', 'Groupe A', 'Groupe B', 'Groupe C', 'Groupe D', 'Groupe E', 'Groupe F',
  'Groupe G', 'Groupe H', 'Groupe I', 'Groupe J', 'Groupe K', 'Groupe L'
]

const filteredMatches = computed(() => {
  if (selectedGroup.value === 'All') return matches.value
  return matches.value.filter(m => m.group_name === selectedGroup.value)
})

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

const fetchUserProfile = async () => {
  if (!session.value) return
  try {
    const { data, error } = await supabase
      .from('profiles')
      .select('*')
      .eq('id', session.value.user.id)
      .single()
    
    if (error) throw error
    userProfile.value = data
  } catch (error) {
    console.error('Error fetching profile:', error.message)
  }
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
        if (session.value) {
          fetchMatches()
          fetchUserProfile()
        }
    })

    supabase.auth.onAuthStateChange((event, _session) => {
        session.value = _session
        if (_session) {
          fetchMatches()
          fetchUserProfile()
        } else {
          matches.value = []
          userProfile.value = null
        }
    })
})
</script>

<template>
  <!-- Auth State: If no session, show AuthView -->
  <AuthView v-if="!session" />

  <!-- Main App State -->
  <div v-else class="min-h-screen bg-slate-900 text-slate-100 flex flex-col md:flex-row font-sans">
    <!-- Desktop Sidebar -->
    <aside class="hidden md:flex w-64 bg-slate-800 border-r border-slate-700 flex-col p-6 fixed h-full z-50">
      <div class="mb-10">
        <h1 class="text-2xl font-black text-sport-accent italic tracking-tighter">MOLA PRONOS 🇨🇲</h1>
        <div class="h-1 w-12 bg-sport-green mt-1 rounded-full"></div>
        <p class="text-[10px] text-slate-500 mt-2 uppercase font-bold tracking-widest">Coupe du Monde 2026</p>
      </div>

      <nav class="flex-1 space-y-2">
        <button class="w-full flex items-center gap-3 px-4 py-3 bg-sport-green/10 text-sport-green rounded-xl font-bold transition-all border border-sport-green/20">
          <span class="text-xl">⚽</span> Matchs
        </button>
        <button class="w-full flex items-center gap-3 px-4 py-3 text-slate-400 hover:bg-slate-700/50 hover:text-white rounded-xl transition-all">
          <span class="text-xl">🏆</span> Classement
        </button>
        <button class="w-full flex items-center gap-3 px-4 py-3 text-slate-400 hover:bg-slate-700/50 hover:text-white rounded-xl transition-all">
          <span class="text-xl">👥</span> Ma Ligue
        </button>
        <button class="w-full flex items-center gap-3 px-4 py-3 text-slate-400 hover:bg-slate-700/50 hover:text-white rounded-xl transition-all">
          <span class="text-xl">👤</span> Mon Profil
        </button>
      </nav>

      <div class="mt-auto pt-6 border-t border-slate-700">
        <button 
          @click="supabase.auth.signOut()"
          class="w-full flex items-center gap-3 px-4 py-3 text-slate-500 hover:text-red-400 hover:bg-red-400/5 rounded-xl transition-all group"
        >
          <span class="group-hover:scale-110 transition-transform">👋</span> Se déconnecter
        </button>
      </div>
    </aside>

    <!-- Main Content Area -->
    <div class="flex-1 md:ml-64 flex flex-col min-h-screen">
      <!-- Mobile Header (hidden on md+) -->
      <header class="md:hidden flex items-center justify-between p-4 bg-slate-800 border-b border-slate-700 sticky top-0 z-40">
        <h1 class="text-xl font-black text-sport-accent italic tracking-tighter">MOLA PRONOS 🇨🇲</h1>
        <div 
          @click="supabase.auth.signOut()"
          class="h-8 w-8 bg-slate-700 rounded-full flex items-center justify-center cursor-pointer border border-slate-600"
        >
          <span class="text-xs">👋</span>
        </div>
      </header>

      <!-- Desktop Top Bar (hidden on mobile) -->
      <div class="hidden md:flex items-center justify-between p-6 bg-slate-900/50 backdrop-blur-md border-b border-slate-800 sticky top-0 z-10">
        <div>
          <h2 class="text-xl font-bold text-white">Tableau de bord</h2>
          <p class="text-xs text-slate-500">Gérez vos pronostics et grimpez au classement</p>
        </div>
        <div class="flex items-center gap-4 bg-slate-800/80 px-5 py-2 rounded-2xl border border-slate-700/50 shadow-lg">
          <div class="flex flex-col items-end">
             <span class="text-[9px] text-slate-500 uppercase font-black tracking-widest leading-none">Score total</span>
             <span class="text-lg font-black text-sport-green leading-none mt-1">
                {{ userProfile?.total_points || 0 }} 
                <span class="text-[10px] text-slate-400">pts</span>
             </span>
          </div>
          <div class="w-10 h-10 bg-gradient-to-br from-sport-green to-emerald-700 rounded-xl flex items-center justify-center font-black text-white shadow-lg border border-white/10">
            {{ userProfile?.username?.[0]?.toUpperCase() || session?.user?.email?.[0]?.toUpperCase() }}
          </div>
        </div>
      </div>

      <!-- Main Scrollable Area -->
      <main class="md:p-8 p-4 md:max-w-6xl w-full mx-auto md:pb-8 pb-24">
        <div class="flex flex-col lg:flex-row lg:items-center justify-between mb-8 gap-6 text-white bg-slate-800/40 p-6 rounded-3xl border border-slate-700/50 shadow-xl">
          <div class="flex-1">
            <h2 class="text-2xl font-black mb-1 flex items-center gap-2">
                <span class="text-sport-green">●</span> Matchs à venir
            </h2>
            <p class="text-slate-400 text-xs">Phase de groupes - Pronostiquez pour gagner des points !</p>
          </div>
          
          <!-- Group Filters -->
          <div class="flex gap-2 overflow-x-auto pb-2 scrollbar-none max-w-full lg:max-w-md xl:max-w-2xl no-scrollbar">
            <button 
              v-for="group in groups" 
              :key="group"
              @click="selectedGroup = group"
              :class="[
                'whitespace-nowrap px-4 py-2 rounded-xl text-[10px] items-center justify-center flex font-black uppercase tracking-widest transition-all border',
                selectedGroup === group 
                  ? 'bg-sport-green text-white border-sport-green shadow-[0_0_15px_rgba(16,185,129,0.3)]' 
                  : 'bg-slate-700 text-slate-400 border-slate-600 hover:border-slate-400 hover:text-white'
              ]"
            >
              {{ group === 'All' ? 'Tous' : group.replace('Groupe ', '') }}
            </button>
          </div>
        </div>
        
        <div v-if="loading" class="flex flex-col items-center justify-center py-20 text-slate-500 gap-4">
            <div class="w-12 h-12 border-4 border-sport-green border-t-transparent rounded-full animate-spin shadow-[0_0_20px_rgba(16,185,129,0.2)]"></div>
            <p class="animate-pulse text-xs font-bold uppercase tracking-widest">Chargement des matchs...</p>
        </div>

        <div v-else-if="filteredMatches.length === 0" class="text-center py-20 text-slate-500 bg-slate-800/30 rounded-3xl border-2 border-dashed border-slate-700/50">
            <span class="text-4xl mb-4 block filter grayscale opacity-50">🏟️</span>
            <p class="font-bold uppercase tracking-widest text-xs">Aucun match trouvé pour {{ selectedGroup === 'All' ? 'ce moment' : selectedGroup }}.</p>
        </div>

        <!-- Responsive Grid for matches -->
        <div v-else class="grid grid-cols-1 md:grid-cols-2 xl:grid-cols-3 gap-6 transition-all">
          <MatchCard 
            v-for="match in filteredMatches"
            :key="match.id"
            :match="match"
            :user-prediction="userPredictions[match.id]"
            @predict="(selection) => handlePrediction(match.id, selection)"
          />
        </div>
      </main>
    </div>

    <!-- Mobile Bottom Nav (hidden on md+) -->
    <nav class="md:hidden fixed bottom-0 left-0 right-0 bg-slate-800/95 backdrop-blur-xl border-t border-slate-700/50 p-4 safe-pb flex justify-around items-center z-50 shadow-[0_-10px_30px_rgba(0,0,0,0.5)]">
      <button class="flex flex-col items-center gap-1 text-sport-green relative">
        <span class="text-2xl">⚽</span>
        <span class="text-[10px] font-black uppercase tracking-tighter">Matchs</span>
        <div class="absolute -top-1 -right-1 w-2 h-2 bg-sport-green rounded-full shadow-[0_0_10px_#10b981]"></div>
      </button>
      <button class="flex flex-col items-center gap-1 text-slate-500">
        <span class="text-2xl opacity-50 text-white">🏆</span>
        <span class="text-[10px] font-bold uppercase tracking-tighter">{{ userProfile?.total_points || 0 }} pts</span>
      </button>
      <button class="flex flex-col items-center gap-1 text-slate-500">
        <span class="text-2xl opacity-50">👥</span>
        <span class="text-[10px] font-bold uppercase tracking-tighter">Ligue</span>
      </button>
      <button class="flex flex-col items-center gap-1 text-slate-500">
        <span class="text-2xl opacity-50">👤</span>
        <span class="text-[10px] font-bold uppercase tracking-tighter">Profil</span>
      </button>
    </nav>
  </div>
</template>

<style scoped>
.shadow-up {
    box-shadow: 0 -4px 6px -1px rgba(0, 0, 0, 0.1), 0 -2px 4px -1px rgba(0, 0, 0, 0.06);
}
.scrollbar-none::-webkit-scrollbar {
  display: none;
}
.scrollbar-none {
  -ms-overflow-style: none;
  scrollbar-width: none;
}
.no-scrollbar::-webkit-scrollbar {
  display: none;
}
.no-scrollbar {
  -ms-overflow-style: none; /* IE and Edge */
  scrollbar-width: none; /* Firefox */
}
</style>
