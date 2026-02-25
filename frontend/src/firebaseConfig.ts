import { initializeApp } from 'firebase/app';
import {
    getAuth,
    GoogleAuthProvider,
    signInWithPopup,
    signInWithRedirect,
    getRedirectResult
} from 'firebase/auth';

const firebaseConfig = {
    apiKey: "AIzaSyAG8nmGLHYmXGkl018NjW2sMcIiutM4ne0",
    authDomain: "sibu2-0-transport-2026.firebaseapp.com",
    projectId: "sibu2-0-transport-2026",
    storageBucket: "sibu2-0-transport-2026.firebasestorage.app",
    messagingSenderId: "1015760260932",
    appId: "1:1015760260932:web:5657b544bc8099ab54d111"
};

const app = initializeApp(firebaseConfig);
export const auth = getAuth(app);
export const googleProvider = new GoogleAuthProvider();
googleProvider.setCustomParameters({
    prompt: 'select_account'
});

// Detect if the user is on a mobile device
const isMobile = () => {
    return /Android|iPhone|iPad|iPod|Opera Mini|IEMobile|WPDesktop/i.test(navigator.userAgent);
};

/**
 * Signs in with Google.
 * - Uses signInWithPopup on desktop (fast, no page reload)
 * - Uses signInWithRedirect on mobile (avoids popup blocking on mobile browsers)
 */
export const signInWithGoogle = async (): Promise<{ user: any; token: string }> => {
    try {
        if (isMobile()) {
            console.log("DEBUG: Intentando signInWithRedirect...");
            await signInWithRedirect(auth, googleProvider);
            // On mobile, the page reloads, so we return a promise that doesn't resolve
            // here as the app will re-initialize on the callback URL.
            return new Promise(() => { });
        } else {
            console.log("DEBUG: Intentando signInWithPopup...");
            const result = await signInWithPopup(auth, googleProvider);
            const token = await result.user.getIdToken(true); // Force refresh to get fresh token
            return { user: result.user, token };
        }
    } catch (error: any) {
        console.error("DEBUG: Error al iniciar Google:", error);
        throw error;
    }
};

/**
 * Call this once when the app loads (e.g., in AuthView.vue) to
 * handle the result from a Google redirect login on mobile.
 */
export const getGoogleRedirectResult = async (): Promise<{ user: any; token: string } | null> => {
    try {
        const result = await getRedirectResult(auth);
        if (result && result.user) {
            const token = await result.user.getIdToken(true);
            console.log("DEBUG: Redirect result obtained for:", result.user.email);
            return { user: result.user, token };
        }
        return null;
    } catch (error: any) {
        console.error("DEBUG: Error en getRedirectResult:", error);
        // Throw the error so the UI can catch it and show a message
        throw error;
    }
};
