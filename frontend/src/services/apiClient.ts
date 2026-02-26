/** Base API client for making HTTP requests to the backend */
import axios from 'axios'

export const API_URL = import.meta.env.VITE_API_URL || 'http://localhost:8000'

const client = axios.create({
    baseURL: API_URL,
    headers: {
        'Content-Type': 'application/json',
    },
    timeout: 60000,
})

// Request interceptor
client.interceptors.request.use(
    (config) => {
        const token = localStorage.getItem('auth_token')
        if (token) {
            config.headers.Authorization = `Bearer ${token}`
        }
        return config
    },
    (error) => {
        return Promise.reject(error)
    }
)

// Response interceptor
client.interceptors.response.use(
    (response) => response,
    (error) => {
        if (error.response) {
            console.error('API Error:', error.response.status, error.response.data)
            // Si el token expiró o es inválido, limpiar sesión y redirigir al login
            if (error.response.status === 401) {
                const currentPath = window.location.pathname
                // Solo redirigir si no estamos ya en la página de login
                if (!currentPath.includes('/auth') && !currentPath.includes('/login')) {
                    localStorage.removeItem('auth_token')
                    localStorage.removeItem('user_role')
                    localStorage.removeItem('user_name')
                    localStorage.removeItem('profile_photo_url')
                    // Redirigir al login con mensaje
                    window.location.href = '/auth?reason=session_expired'
                }
            }
        } else if (error.request) {
            // La solicitud fue hecha pero no hubo respuesta (timeout, servidor dormido, etc.)
            console.error('Network Error: No response from server', error.message)
        }
        return Promise.reject(error)
    }
)

export const apiClient = client
export default apiClient
