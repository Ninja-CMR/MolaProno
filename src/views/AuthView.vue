<script setup>
import { ref } from 'vue'
import { supabase } from '../supabase'

const loading = ref(false)
const email = ref('')
const password = ref('')
const username = ref('') // Only for sign up
const isSignUp = ref(false)
const message = ref('')
const errorMsg = ref('')

const handleAuth = async () => {
  try {
    loading.value = true
    message.value = ''
    errorMsg.value = ''

    if (isSignUp.value) {
      if (!username.value || username.value.length < 3) {
        throw new Error('Le nom d\'utilisateur doit avoir au moins 3 caractères.')
      }

      const { error } = await supabase.auth.signUp({
        email: email.value,
        password: password.value,
        options: {
          data: {
            username: username.value,
            // default avatar or other meta data can go here
          }
        }
      })
      if (error) throw error
      message.value = 'Inscription réussie ! Vérifiez vos emails si nécessaire.'
    } else {
      const { error } = await supabase.auth.signInWithPassword({
        email: email.value,
        password: password.value
      })
      if (error) throw error
    }
  } catch (error) {
    errorMsg.value = error.message
  } finally {
    loading.value = false
  }
}
</script>

<template>
  <div class="min-h-screen flex items-center justify-center bg-slate-900 p-4">
    <div class="w-full max-w-md bg-slate-800 rounded-xl p-8 shadow-2xl border border-slate-700">
      <h2 class="text-2xl font-bold text-center mb-6 text-white">
        {{ isSignUp ? 'Créer un compte' : 'Connexion' }}
      </h2>
      
      <form @submit.prevent="handleAuth" class="space-y-4">
        <div v-if="isSignUp">
            <label class="block text-sm font-medium text-slate-300 mb-1">Nom d'utilisateur</label>
            <input 
              v-model="username"
              type="text" 
              required
              class="w-full bg-slate-700 border-slate-600 rounded-lg p-3 text-white focus:ring-2 focus:ring-sport-green focus:border-transparent outline-none transition-all"
              placeholder="Votre pseudo"
            />
        </div>

        <div>
          <label class="block text-sm font-medium text-slate-300 mb-1">Email</label>
          <input 
            v-model="email"
            type="email" 
            required
            class="w-full bg-slate-700 border-slate-600 rounded-lg p-3 text-white focus:ring-2 focus:ring-sport-green focus:border-transparent outline-none transition-all"
            placeholder="exemple@email.com"
          />
        </div>

        <div>
           <label class="block text-sm font-medium text-slate-300 mb-1">Mot de passe</label>
          <input 
            v-model="password"
            type="password" 
            required
            class="w-full bg-slate-700 border-slate-600 rounded-lg p-3 text-white focus:ring-2 focus:ring-sport-green focus:border-transparent outline-none transition-all"
            placeholder="••••••••"
          />
        </div>

        <div v-if="errorMsg" class="text-red-400 text-sm text-center bg-red-900/20 p-2 rounded">
          {{ errorMsg }}
        </div>
        <div v-if="message" class="text-green-400 text-sm text-center bg-green-900/20 p-2 rounded">
          {{ message }}
        </div>

        <button 
          type="submit" 
          :disabled="loading"
          class="w-full bg-sport-green hover:bg-green-600 text-white font-bold py-3 rounded-lg transition-all transform active:scale-95 disabled:opacity-50 disabled:cursor-not-allowed"
        >
          {{ loading ? 'Chargement...' : (isSignUp ? "S'inscrire" : 'Se connecter') }}
        </button>
      </form>

      <div class="mt-6 text-center text-sm text-slate-400">
        <span v-if="isSignUp">Déjà un compte ?</span>
        <span v-else>Pas encore de compte ?</span>
        <button 
          @click="isSignUp = !isSignUp"
          class="text-sport-green hover:underline ml-1 font-semibold"
        >
          {{ isSignUp ? 'Se connecter' : "S'inscrire" }}
        </button>
      </div>
    </div>
  </div>
</template>
