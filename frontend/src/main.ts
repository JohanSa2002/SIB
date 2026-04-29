import { createApp } from 'vue'
import { createPinia } from 'pinia'
import piniaPluginPersistedstate from 'pinia-plugin-persistedstate'
import router from './router'
import i18n from './i18n'
import './style.css'
import App from './App.vue'

const app = createApp(App)
const pinia = createPinia()

// Plugin de Higiene Global SIBU
pinia.use(({ store }) => {
    // Cada vez que un store es inicializado, se suscribe automáticamente
    // al evento de reseteo del navegador cuando vuelve de background
    if (typeof window !== 'undefined') {
        window.addEventListener('app-reset-loading', () => {
            const keysToReset = ['isLoading', 'isLoadingRoutes', 'isLoadingStops']
            const patchObj: any = {}
            let doPatch = false
            keysToReset.forEach(k => {
                // Solo apagamos los estados que existen y se quedaron en "true"
                if (store.$state && k in store.$state && store.$state[k] === true) {
                    patchObj[k] = false
                    doPatch = true
                }
            })
            if (doPatch) {
                store.$patch(patchObj)
                console.log(`SIB | ✅ Reseteado loading en el store: ${store.$id}`)
            }
        })
    }
})

pinia.use(piniaPluginPersistedstate)

app.use(pinia)
app.use(router)
app.use(i18n)

app.config.errorHandler = (err, _vm, info) => {
    console.error('Global Error Handler:', err, info)
    // Display error on screen if possible or alert for dev
    if (import.meta.env.DEV) {
        alert('Frontend Error: ' + err)
    }
}

app.mount('#app')
