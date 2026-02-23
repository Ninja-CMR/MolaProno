<script setup>
import { computed, ref, onMounted, onUnmounted } from 'vue'
import { isPredictionLocked } from '../services/scoreService.js'

const props = defineProps({
  match: {
    type: Object,
    required: true
  },
  userPrediction: {
    type: String, // 'team_a', 'draw', 'team_b'
    default: null
  }
})

const emit = defineEmits(['predict'])

const timeRemaining = ref('')
const locked = ref(false)
let timerInterval = null

// Helper to format remaining time
const updateTimer = () => {
  const now = new Date()
  const start = new Date(props.match.start_at)
  const diff = start - now
  
  locked.value = isPredictionLocked(props.match.start_at)

  if (diff <= 0) {
    timeRemaining.value = 'En cours / Terminé'
    return
  }

  const days = Math.floor(diff / (1000 * 60 * 60 * 24))
  const hours = Math.floor((diff % (1000 * 60 * 60 * 24)) / (1000 * 60 * 60))
  const minutes = Math.floor((diff % (1000 * 60 * 60)) / (1000 * 60))

  if (days > 0) {
    timeRemaining.value = `${days}j ${hours}h`
  } else {
    timeRemaining.value = `${hours}h ${minutes}m`
  }
}

onMounted(() => {
  updateTimer()
  timerInterval = setInterval(updateTimer, 60000) // Update every minute
})

onUnmounted(() => {
  if (timerInterval) clearInterval(timerInterval)
})

const selectPrediction = (selection) => {
  if (locked.value) return
  emit('predict', selection)
}

const isSelected = (selection) => props.userPrediction === selection

const imgErrorA = ref(false)
const imgErrorB = ref(false)

</script>

<template>
  <div class="bg-slate-800 rounded-xl p-4 shadow-lg border border-slate-700 relative overflow-hidden">
    <!-- Status / Timer Header / Group -->
    <div class="flex justify-between items-center mb-4 text-[10px] font-semibold uppercase tracking-wider">
        <span :class="locked ? 'text-red-500' : 'text-sport-green'">
            {{ locked ? 'Verrouillé' : 'Ouvert' }}
        </span>
        <span class="text-slate-400">{{ match.group_name }} • {{ timeRemaining }}</span>
    </div>

    <!-- Teams Display -->
    <div class="flex justify-between items-center mb-6">
        <!-- Team A -->
        <div class="flex flex-col items-center w-1/3">
            <div class="w-12 h-12 rounded-full bg-slate-700 mb-2 overflow-hidden flex items-center justify-center border-2 border-slate-600 shadow-inner">
                <img 
                    v-if="match.flag_a_url && !imgErrorA" 
                    :src="match.flag_a_url" 
                    :alt="match.team_a" 
                    class="w-full h-full object-cover"
                    @error="imgErrorA = true"
                >
                <span v-else class="text-xs font-bold text-slate-400">{{ match.team_a.substring(0,3).toUpperCase() }}</span>
            </div>
            <span class="text-xs font-bold text-center leading-tight truncate w-full text-slate-100">{{ match.team_a }}</span>
        </div>

        <!-- VS / Score -->
        <div class="flex flex-col items-center w-1/3">
            <div v-if="match.status === 'live' || match.status === 'finished'" class="text-2xl font-mono font-bold tracking-widest text-white">
                {{ match.score_a }} - {{ match.score_b }}
            </div>
            <div v-else class="text-slate-600 font-black text-lg italic opacity-50">VS</div>
        </div>

        <!-- Team B -->
        <div class="flex flex-col items-center w-1/3">
            <div class="w-12 h-12 rounded-full bg-slate-700 mb-2 overflow-hidden flex items-center justify-center border-2 border-slate-600 shadow-inner">
                 <img 
                    v-if="match.flag_b_url && !imgErrorB" 
                    :src="match.flag_b_url" 
                    :alt="match.team_b" 
                    class="w-full h-full object-cover"
                    @error="imgErrorB = true"
                >
                <span v-else class="text-xs font-bold text-slate-400">{{ match.team_b.substring(0,3).toUpperCase() }}</span>
            </div>
            <span class="text-xs font-bold text-center leading-tight truncate w-full text-slate-100">{{ match.team_b }}</span>
        </div>
    </div>

    <!-- Prediction Buttons -->
    <div v-if="!locked || userPrediction" class="grid grid-cols-3 gap-2">
      <button 
        @click="selectPrediction('team_a')"
        :disabled="locked"
        :class="[
          'py-3 rounded-lg font-bold text-[10px] uppercase transition-all active:scale-95',
          isSelected('team_a') 
            ? 'bg-sport-green text-white shadow-[0_0_15px_rgba(16,185,129,0.3)]' 
            : 'bg-slate-700 text-slate-400 hover:bg-slate-600 hover:text-white',
           locked && !isSelected('team_a') ? 'opacity-30 cursor-not-allowed' : ''
        ]"
      >
        {{ match.team_a }}
      </button>

      <button 
        @click="selectPrediction('draw')"
        :disabled="locked"
        :class="[
          'py-3 rounded-lg font-bold text-[10px] uppercase transition-all active:scale-95',
          isSelected('draw') 
             ? 'bg-sport-green text-white shadow-[0_0_15px_rgba(16,185,129,0.3)]' 
             : 'bg-slate-700 text-slate-400 hover:bg-slate-600 hover:text-white',
           locked && !isSelected('draw') ? 'opacity-30 cursor-not-allowed' : ''
        ]"
      >
        Nul
      </button>

      <button 
        @click="selectPrediction('team_b')"
        :disabled="locked"
        :class="[
          'py-3 rounded-lg font-bold text-[10px] uppercase transition-all active:scale-95',
          isSelected('team_b') 
             ? 'bg-sport-green text-white shadow-[0_0_15px_rgba(16,185,129,0.3)]' 
             : 'bg-slate-700 text-slate-400 hover:bg-slate-600 hover:text-white',
           locked && !isSelected('team_b') ? 'opacity-30 cursor-not-allowed' : ''
        ]"
      >
        {{ match.team_b }}
      </button>
    </div>
    
    <div v-else class="text-center text-xs text-slate-500 italic mt-2 bg-slate-900/30 py-2 rounded-lg">
        Les pronostics sont fermés.
    </div>
  </div>
</template>
