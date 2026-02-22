import { initializeApp } from 'firebase/app';
import { getAuth, GoogleAuthProvider, signInWithPopup } from 'firebase/auth';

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

export const signInWithGoogle = async () => {
    try {
        const result = await signInWithPopup(auth, googleProvider);
        // This gives you a Google Access Token. You can use it to access the Google API.
        const token = await result.user.getIdToken();
        return {
            user: result.user,
            token: token
        };
    } catch (error) {
        console.error("Error signing in with Google", error);
        throw error;
    }
};
